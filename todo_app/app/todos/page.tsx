import { redirect } from "next/navigation";

import { auth, signOut } from "@/auth";

export default async function TodosPage() {
  const session = await auth();

  if (!session?.user) {
    redirect("/login?redirectTo=%2Ftodos");
  }

  return (
    <main className="min-h-screen bg-[var(--surface-0)] px-6 py-16 text-[var(--ink-strong)] sm:px-10">
      <section className="mx-auto flex w-full max-w-4xl flex-col gap-8 rounded-[2rem] border border-[var(--border-soft)] bg-white/80 p-8 shadow-[0_24px_70px_rgba(15,23,42,0.08)] backdrop-blur">
        <div className="flex flex-col gap-5 sm:flex-row sm:items-start sm:justify-between">
          <div className="space-y-3">
            <p className="text-xs font-semibold uppercase tracking-[0.24em] text-[var(--ink-soft)]">
              Protected route
            </p>
            <div className="space-y-2">
              <h1 className="font-serif text-4xl tracking-[-0.04em]">
                Authentication is now backed by the database.
              </h1>
              <p className="max-w-2xl text-sm leading-6 text-[var(--ink-muted)] sm:text-base">
                You are signed in as <strong>{session.user.email}</strong>. Todo CRUD
                UI lands in the next tasks, but session guards and sign-out are
                already active.
              </p>
            </div>
          </div>

          <form
            action={async () => {
              "use server";
              await signOut({ redirectTo: "/" });
            }}
          >
            <button
              className="rounded-full border border-[var(--border-strong)] px-4 py-2 text-sm font-semibold text-[var(--ink-strong)] transition hover:bg-[var(--surface-1)]"
              type="submit"
            >
              Sign out
            </button>
          </form>
        </div>

        <div className="rounded-[1.5rem] border border-dashed border-[var(--border-soft)] bg-[var(--surface-1)] p-6 text-sm leading-6 text-[var(--ink-muted)]">
          Registration is available through the custom <code className="font-mono">/register</code>{" "}
          page and the underlying <code className="font-mono">POST /api/register</code>{" "}
          endpoint. Custom credentials sign-in now flows through <code className="font-mono">/login</code>.
        </div>
      </section>
    </main>
  );
}
