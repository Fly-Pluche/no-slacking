import Link from "next/link";
import { redirect } from "next/navigation";

import { auth } from "@/auth";
import { LoginForm } from "@/app/login/login-form";

type LoginPageProps = {
  searchParams: Promise<{
    email?: string | string[];
    redirectTo?: string | string[];
    registered?: string | string[];
  }>;
};

function readSearchParam(value?: string | string[]) {
  return Array.isArray(value) ? value[0] : value;
}

export default async function LoginPage({ searchParams }: LoginPageProps) {
  const session = await auth();

  if (session?.user) {
    redirect("/todos");
  }

  const params = await searchParams;
  const redirectTo = readSearchParam(params.redirectTo) ?? "/todos";
  const defaultEmail = readSearchParam(params.email) ?? "";
  const successMessage =
    readSearchParam(params.registered) === "1"
      ? "Account created. Sign in with the credentials you just set."
      : undefined;

  return (
    <main className="min-h-screen bg-[var(--surface-0)] text-[var(--ink-strong)]">
      <section className="mx-auto grid min-h-screen w-full max-w-6xl gap-10 px-6 py-16 sm:px-10 lg:grid-cols-[1.1fr_0.9fr] lg:items-center lg:px-12">
        <div className="space-y-8">
          <p className="inline-flex w-fit items-center rounded-full border border-[var(--border-soft)] bg-white/70 px-4 py-2 text-xs font-semibold uppercase tracking-[0.28em] text-[var(--ink-muted)] shadow-[0_12px_30px_rgba(15,23,42,0.06)] backdrop-blur">
            Credentials sign-in
          </p>
          <div className="space-y-5">
            <h1 className="max-w-3xl font-serif text-5xl leading-none tracking-[-0.04em] sm:text-6xl">
              Return to the private workspace.
            </h1>
            <p className="max-w-2xl text-base leading-7 text-[var(--ink-muted)] sm:text-lg">
              Sign in to reach your protected dashboard. This custom page sits
              on top of the server-side Auth.js and Prisma flow from the last
              task.
            </p>
          </div>
          <div className="flex flex-wrap gap-3 text-sm text-[var(--ink-muted)]">
            <span className="rounded-full border border-[var(--border-soft)] px-4 py-2">
              Session cookies
            </span>
            <span className="rounded-full border border-[var(--border-soft)] px-4 py-2">
              Hashed passwords
            </span>
            <span className="rounded-full border border-[var(--border-soft)] px-4 py-2">
              Protected dashboard
            </span>
          </div>
          <Link
            className="inline-flex text-sm font-semibold text-[var(--ink-strong)] underline decoration-[rgba(15,23,42,0.18)] underline-offset-4"
            href="/"
          >
            Back to the landing page
          </Link>
        </div>

        <aside className="relative overflow-hidden rounded-[2rem] border border-[var(--border-soft)] bg-[linear-gradient(145deg,rgba(255,255,255,0.96),rgba(242,236,226,0.92))] p-7 shadow-[0_24px_70px_rgba(15,23,42,0.08)]">
          <div className="absolute inset-x-0 top-0 h-24 bg-[radial-gradient(circle_at_top,rgba(189,146,79,0.25),transparent_70%)]" />
          <div className="relative space-y-6">
            <div className="space-y-2">
              <p className="text-xs font-semibold uppercase tracking-[0.24em] text-[var(--ink-soft)]">
                Sign in
              </p>
              <h2 className="font-serif text-3xl tracking-[-0.03em]">
                Access the protected route.
              </h2>
            </div>
            <LoginForm
              defaultEmail={defaultEmail}
              redirectTo={redirectTo}
              successMessage={successMessage}
            />
          </div>
        </aside>
      </section>
    </main>
  );
}
