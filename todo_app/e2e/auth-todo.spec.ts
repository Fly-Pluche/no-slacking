import { expect, test } from "@playwright/test";

test("signs in and completes a todo lifecycle", async ({ page, request }) => {
  const email = `playwright-${Date.now()}@example.com`;
  const password = "StrongPass123";

  const registerResponse = await request.post("/api/register", {
    data: {
      email,
      password,
    },
  });

  expect(registerResponse.ok()).toBeTruthy();

  await page.goto("/login");
  await expect(
    page.getByRole("heading", {
      name: "Return to the private workspace.",
    }),
  ).toBeVisible();

  await page.getByLabel("Email").fill(email);
  await page.getByLabel("Password").fill(password);
  await page.getByRole("button", { name: "Sign in" }).click();

  await expect(page).toHaveURL("/todos");
  await expect(page.getByText(email)).toBeVisible();

  await page.getByLabel("Title").fill("Playwright smoke todo");
  await page
    .getByLabel("Description")
    .fill("Ensure the auth flow and dashboard remain wired together.");
  await page.getByRole("button", { name: "Create todo" }).click();

  await expect(page.getByText("Todo created.")).toBeVisible();
  await expect(page.getByRole("heading", { name: "Playwright smoke todo" })).toBeVisible();
  await expect(page.getByRole("button", { name: "All 1" })).toBeVisible();
  await expect(page.getByRole("button", { name: "Active 1" })).toBeVisible();

  await page.getByRole("button", { name: "Mark todo as completed" }).click();
  await expect(page.getByRole("button", { name: "Completed 1" })).toBeVisible();

  await page.getByRole("button", { name: "Completed 1" }).click();
  await expect(page.getByRole("heading", { name: "Playwright smoke todo" })).toBeVisible();

  await page.getByRole("button", { name: "Delete" }).click();
  await expect(page.getByText("No completed todos yet.")).toBeVisible();
  await expect(page.getByRole("button", { name: "All 0" })).toBeVisible();
});
