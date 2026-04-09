import Link from "next/link";
import { redirect } from "next/navigation";

import { auth } from "@/auth";
import { RegisterForm } from "@/app/register/register-form";

export default async function RegisterPage() {
  const session = await auth();

  if (session?.user) {
    redirect("/todos");
  }

  return (
    <main className="min-h-screen bg-[var(--surface-0)] text-[var(--ink-strong)]">
      <section className="mx-auto grid min-h-screen w-full max-w-6xl gap-10 px-6 py-16 sm:px-10 lg:grid-cols-[1.1fr_0.9fr] lg:items-center lg:px-12">
        <div className="space-y-8">
          <p className="inline-flex w-fit items-center rounded-full border border-[var(--border-soft)] bg-white/70 px-4 py-2 text-xs font-semibold uppercase tracking-[0.28em] text-[var(--ink-muted)] shadow-[0_12px_30px_rgba(15,23,42,0.06)] backdrop-blur">
            Account creation
          </p>
          <div className="space-y-5">
            <h1 className="max-w-3xl font-serif text-5xl leading-none tracking-[-0.04em] sm:text-6xl">
              Start with a private workspace of your own.
            </h1>
            <p className="max-w-2xl text-base leading-7 text-[var(--ink-muted)] sm:text-lg">
              Create an account to unlock the protected dashboard. Once you are
              signed in, later tasks will layer todo creation and editing on top
              of this same session.
            </p>
          </div>
          <div className="flex flex-wrap gap-3 text-sm text-[var(--ink-muted)]">
            <span className="rounded-full border border-[var(--border-soft)] px-4 py-2">
              Email validation
            </span>
            <span className="rounded-full border border-[var(--border-soft)] px-4 py-2">
              Duplicate-user checks
            </span>
            <span className="rounded-full border border-[var(--border-soft)] px-4 py-2">
              Redirect to sign-in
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
                Register
              </p>
              <h2 className="font-serif text-3xl tracking-[-0.03em]">
                Create your credentials.
              </h2>
            </div>
            <RegisterForm />
          </div>
        </aside>
      </section>
    </main>
  );
}
