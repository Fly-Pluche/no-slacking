import { redirect } from "next/navigation";

import { auth, signOut } from "@/auth";
import { TodoDashboard, type TodoViewModel } from "@/app/todos/todo-dashboard";
import { listTodos } from "@/lib/todos/service";

export default async function TodosPage() {
  const session = await auth();

  if (!session?.user) {
    redirect("/login?redirectTo=%2Ftodos");
  }

  const todos = await listTodos(session.user.id, "all");
  const initialTodos: TodoViewModel[] = todos.map((todo) => ({
    id: todo.id,
    title: todo.title,
    description: todo.description,
    completed: todo.completed,
    createdAt: todo.createdAt.toISOString(),
    updatedAt: todo.updatedAt.toISOString(),
  }));

  return (
    <main className="min-h-screen bg-[var(--surface-0)] text-[var(--ink-strong)]">
      <section className="mx-auto flex min-h-screen w-full max-w-6xl flex-col gap-10 px-6 py-14 sm:px-10 lg:px-12">
        <header className="grid gap-8 rounded-[2rem] border border-[var(--border-soft)] bg-[linear-gradient(145deg,rgba(255,255,255,0.96),rgba(242,236,226,0.92))] p-8 shadow-[0_24px_70px_rgba(15,23,42,0.08)] lg:grid-cols-[1.2fr_0.8fr] lg:items-end">
          <div className="space-y-5">
            <p className="inline-flex w-fit items-center rounded-full border border-[var(--border-soft)] bg-white/80 px-4 py-2 text-xs font-semibold uppercase tracking-[0.28em] text-[var(--ink-muted)]">
              Authenticated workspace
            </p>
            <div className="space-y-3">
              <h1 className="max-w-3xl font-serif text-4xl leading-none tracking-[-0.04em] sm:text-5xl">
                Your private todo board is ready for real work.
              </h1>
              <p className="max-w-2xl text-sm leading-7 text-[var(--ink-muted)] sm:text-base">
                Signed in as <strong>{session.user.email}</strong>. Create tasks,
                filter them by status, edit details inline, and keep the list in
                sync with the authenticated API.
              </p>
            </div>
          </div>

          <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-end lg:flex-col lg:items-end">
            <div className="rounded-[1.4rem] border border-[var(--border-soft)] bg-white/70 px-5 py-4 text-sm leading-6 text-[var(--ink-muted)]">
              Todos are newest-first and scoped to your account only.
            </div>
            <form
              action={async () => {
                "use server";
                await signOut({ redirectTo: "/" });
              }}
            >
              <button
                className="rounded-full border border-[var(--border-strong)] px-5 py-3 text-sm font-semibold text-[var(--ink-strong)] transition hover:bg-white/80"
                type="submit"
              >
                Sign out
              </button>
            </form>
          </div>
        </header>

        <TodoDashboard initialTodos={initialTodos} />
      </section>
    </main>
  );
}
