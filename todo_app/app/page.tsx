export default function Home() {
  return (
    <main className="min-h-screen bg-[var(--surface-0)] text-[var(--ink-strong)]">
      <section className="mx-auto flex min-h-screen w-full max-w-6xl flex-col justify-center px-6 py-16 sm:px-10 lg:px-12">
        <div className="grid gap-10 lg:grid-cols-[1.35fr_0.85fr] lg:items-end">
          <div className="space-y-8">
            <p className="inline-flex w-fit items-center rounded-full border border-[var(--border-soft)] bg-white/70 px-4 py-2 text-xs font-semibold uppercase tracking-[0.28em] text-[var(--ink-muted)] shadow-[0_12px_30px_rgba(15,23,42,0.06)] backdrop-blur">
              Scaffolded foundation
            </p>
            <div className="space-y-5">
              <h1 className="max-w-3xl font-serif text-5xl leading-none tracking-[-0.04em] sm:text-6xl lg:text-7xl">
                Todo workflows with a real backend, not a throwaway demo.
              </h1>
              <p className="max-w-2xl text-base leading-7 text-[var(--ink-muted)] sm:text-lg">
                The application shell is in place. Authentication, protected
                routes, persistence, and the actual dashboard will land in the
                next tasks.
              </p>
            </div>
            <div className="flex flex-wrap gap-3 text-sm text-[var(--ink-muted)]">
              <span className="rounded-full border border-[var(--border-soft)] px-4 py-2">
                Next.js App Router
              </span>
              <span className="rounded-full border border-[var(--border-soft)] px-4 py-2">
                TypeScript
              </span>
              <span className="rounded-full border border-[var(--border-soft)] px-4 py-2">
                Tailwind CSS
              </span>
              <span className="rounded-full border border-[var(--border-soft)] px-4 py-2">
                Ready for Prisma + Auth.js
              </span>
            </div>
          </div>

          <aside className="relative overflow-hidden rounded-[2rem] border border-[var(--border-soft)] bg-[linear-gradient(145deg,rgba(255,255,255,0.96),rgba(242,236,226,0.92))] p-6 shadow-[0_24px_70px_rgba(15,23,42,0.08)]">
            <div className="absolute inset-x-0 top-0 h-24 bg-[radial-gradient(circle_at_top,rgba(189,146,79,0.25),transparent_70%)]" />
            <div className="relative space-y-5">
              <div className="space-y-2">
                <p className="text-xs font-semibold uppercase tracking-[0.24em] text-[var(--ink-soft)]">
                  Task 1 status
                </p>
                <h2 className="font-serif text-3xl tracking-[-0.03em]">
                  Project baseline is ready for feature work.
                </h2>
              </div>
              <ul className="space-y-3 text-sm leading-6 text-[var(--ink-muted)]">
                <li className="flex gap-3">
                  <span className="mt-1.5 h-2.5 w-2.5 rounded-full bg-[var(--accent)]" />
                  App Router structure committed in this directory.
                </li>
                <li className="flex gap-3">
                  <span className="mt-1.5 h-2.5 w-2.5 rounded-full bg-[var(--accent)]" />
                  Lint and production build are part of the verification path.
                </li>
                <li className="flex gap-3">
                  <span className="mt-1.5 h-2.5 w-2.5 rounded-full bg-[var(--accent)]" />
                  Test scripts are wired so coverage can be added without
                  reworking the toolchain.
                </li>
              </ul>
            </div>
          </aside>
        </div>
      </section>
    </main>
  );
}
