import { execSync, spawn } from "node:child_process";
import { existsSync, rmSync } from "node:fs";

const playwrightDatabaseUrl = "file:./playwright.db";
const playwrightSecret = "playwright-test-secret";
const port = 3300;
const env = {
  ...process.env,
  DATABASE_URL: playwrightDatabaseUrl,
  AUTH_SECRET: playwrightSecret,
};

for (const file of ["playwright.db", "playwright.db-journal"]) {
  if (existsSync(file)) {
    rmSync(file);
  }
}

execSync("npx prisma migrate deploy", {
  stdio: "inherit",
  env,
});

execSync("npm run build", {
  stdio: "inherit",
  env,
});

const server = spawn(
  "npm",
  ["run", "start", "--", "--hostname", "127.0.0.1", "--port", String(port)],
  {
    stdio: "inherit",
    env,
    shell: process.platform === "win32",
  },
);

let shuttingDown = false;

async function waitForServer(url, timeoutMs) {
  const startedAt = Date.now();

  while (Date.now() - startedAt < timeoutMs) {
    try {
      const response = await fetch(url);

      if (response.ok) {
        return;
      }
    } catch {
      // Wait for the dev server to finish starting.
    }

    await new Promise((resolve) => setTimeout(resolve, 500));
  }

  throw new Error(`Timed out waiting for ${url}`);
}

async function shutdownServer() {
  if (shuttingDown) {
    return;
  }

  shuttingDown = true;

  if (!server.killed) {
    server.kill("SIGTERM");
  }

  await new Promise((resolve) => setTimeout(resolve, 1500));

  if (!server.killed && server.exitCode === null) {
    server.kill("SIGKILL");
  }
}

for (const signal of ["SIGINT", "SIGTERM"]) {
  process.on(signal, async () => {
    await shutdownServer();
    process.exit(1);
  });
}

try {
  await waitForServer(`http://127.0.0.1:${port}/login`, 120000);

  execSync("npx playwright test --config=playwright.config.ts", {
    stdio: "inherit",
    env,
  });
} finally {
  await shutdownServer();
}
