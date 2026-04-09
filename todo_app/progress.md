# Progress Log

## Session 0 — Todo App Plan Drafted

### What was done
- Drafted `architecture.md` for a personal authenticated todo app in this directory
- Created `task.json` with 8 dependency-ordered tasks sized for one-task commits
- Added a local `init.sh` placeholder for the future stack bootstrap
- Kept `approval.status` at `needs-user-approval`

### Current status
- 0/8 tasks passing
- Planning artifacts are ready for review
- No product implementation has started yet

### Next session should
- Wait for explicit user approval or requested revisions to the plan
- If revisions are requested, update `architecture.md` and `task.json`, then ask for approval again
- If the user replies with bare approval, record the approval metadata and start task 1 in checkpoint mode

## Session 1 — Task 1 Completed

### What was done
- Recorded the user's approval in `task.json` on 2026-04-09T21:23:56+0800
- Scaffolded a Next.js App Router project in this directory with TypeScript, Tailwind CSS, ESLint, and npm
- Replaced the default homepage with a project-specific landing placeholder for the todo app
- Added minimal Vitest-based test hooks so future tasks can add coverage without reworking scripts
- Reworked `init.sh` into an idempotent local bootstrap that installs dependencies and starts the app in a detached `screen` session

### Testing
- Ran `npm install`
- Ran `npm run lint`
- Ran `npm test`
- Ran `npm run build`
- Ran `./init.sh` and verified the app became reachable at `http://127.0.0.1:3000`
- Ran `./init.sh` again and verified it reused the existing `screen` session instead of starting a duplicate listener
- Ran `curl -fsS http://127.0.0.1:3000` and confirmed the scaffolded homepage content rendered

### Issues encountered
- `create-next-app` could not scaffold directly into the current non-empty directory, so a temporary subdirectory was generated and merged in
- `next dev` did not stay alive when launched as a plain background process from `init.sh`; switching to a detached `screen` session fixed the persistence problem

### Notes for next session
- Run the existing regression checks first: `npm run lint`, `npm run build`, and `./init.sh`
- Start task 2 by adding Prisma, the SQLite schema, and the initial migration
- Decide whether to keep the placeholder landing page as the future public route or replace it once auth screens are added

### Current status
- 1/8 tasks passing

## Session 2 — Task 1 Regression Repaired

### What was done
- Repaired the working tree after the committed Task 1 scaffold had been deleted from this directory
- Fixed `init.sh` so it validates readiness, tears down only stale managed listeners, and does not hang behind a dead `screen` session
- Updated `task.json.execution` so future bare approvals use `continuous-batch` instead of incorrectly stopping after one task

### Testing
- Ran `npm install`
- Ran `npm run lint`
- Ran `npm test`
- Ran `npm run build`
- Ran `./init.sh` and verified it restarted the app cleanly at `http://127.0.0.1:3000`
- Ran `./init.sh` again and verified it reused the active `screen` session without starting a duplicate process
- Ran `curl -fsS http://127.0.0.1:3000` and confirmed the scaffolded landing page rendered

### Issues encountered
- A stale `next-server` process from `/Users/edy/.Trash/todo_app` was still holding port `3000` after its original `screen` session disappeared
- The previous `init.sh` implementation treated any matching `screen` session as healthy, which masked the stale-process failure mode

### Notes for next session
- Start Task 2 by adding Prisma, the SQLite schema, and the first migration
- Keep using the Task 1 regression path (`npm run lint`, `npm run build`, `./init.sh`) before each new task

### Current status
- 1/8 tasks passing

## Session 3 — Task 2 Completed

### What was done
- Installed Prisma 7, the better-sqlite3 adapter, dotenv, and the SQLite type definitions needed for the database layer
- Added `prisma/schema.prisma` with `User` and `Todo` models, the user-to-todo relation, and supporting indexes
- Added `prisma.config.ts`, Prisma npm scripts, a tracked `.env.example`, and `lib/db.ts` with a reusable Prisma client singleton backed by the SQLite adapter
- Updated `init.sh` so a fresh checkout can generate the Prisma client and apply local migrations automatically
- Created and applied the first migration for the approved schema

### Testing
- Ran `npm run db:migrate -- --name init`
- Ran `npm run db:generate`
- Verified the SQLite database file was created locally at `dev.db`
- Verified the generated Prisma client was emitted under `generated/prisma`
- Ran `npm run lint`
- Ran `npm test`
- Ran `npm run build`
- Ran `./init.sh` and verified it generated the client, checked migrations, and left the dev server healthy

### Issues encountered
- Prisma 7's default init flow differs from older Prisma setups and requires a config file plus a driver adapter for SQLite
- The initial ignore rules expected the SQLite file under `prisma/`, but Prisma created `dev.db` at the project root with the current config

### Notes for next session
- Start Task 3 by implementing user registration, credential login, and session guards on top of the new Prisma data layer
- Reuse `lib/db.ts` rather than creating ad hoc Prisma clients inside route handlers or server actions

### Current status
- 2/8 tasks passing
