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

## Session 4 — Task 3 Completed

### What was done
- Installed `next-auth@beta` and `zod` for the credentials-based auth flow
- Added password hashing and verification helpers using Node's `scrypt`
- Added Auth.js configuration in `auth.ts` with a credentials provider, JWT sessions, and session callbacks that expose the signed-in user id
- Added `POST /api/register` for validated user creation backed by Prisma
- Added the Auth.js route handler and a protected `/todos` page that resolves the session on the server and offers sign-out
- Added `AUTH_SECRET` to `.env.example` so the auth flow is reproducible on a fresh checkout

### Testing
- Ran `npm run lint`
- Ran `npm test`
- Ran `npm run build`
- Ran `./init.sh`
- Verified anonymous `GET /todos` redirected to `http://localhost:3000/api/auth/signin?callbackUrl=%2Ftodos`
- Created a new user through `POST /api/register`
- Fetched the built-in Auth.js credentials page, submitted the credentials form with the CSRF token, and verified the response redirected to `/todos`
- Requested `/todos` with the returned session cookie and verified the protected page rendered the signed-in email
- Posted to the sign-out flow and verified the session cookie was cleared and `/todos` redirected back to sign-in

### Issues encountered
- The Auth.js docs currently target the `next-auth@beta` package line, so the setup needed to follow the v5-style exports and server actions API
- Cookie domains were simplest to verify by using `localhost` consistently for the auth flow because the built-in Auth.js pages point form actions at `http://localhost:3000`

### Notes for next session
- Start Task 4 by replacing the built-in Auth.js pages with custom sign-up and sign-in screens that call the Task 3 backend flows
- Keep the built-in `/api/auth` routes and `POST /api/register`; Task 4 should layer UI on top rather than replacing the server behavior

### Current status
- 3/8 tasks passing

## Session 5 — Task 4 Completed

### What was done
- Added custom `/login` and `/register` pages that preserve the existing landing-page visual language instead of relying on the default Auth.js pages
- Added server actions for sign-in and registration so form submissions stay on the server and return inline validation or auth errors
- Wired Auth.js to use `/login` as the sign-in page and updated the protected `/todos` route to redirect there when a session is missing
- Updated the landing page copy and CTAs so the app advertises the live auth flow instead of the old placeholder state
- Kept the existing sign-out affordance on `/todos` and updated its copy to reflect the new custom auth pages

### Testing
- Ran `npm run lint`
- Ran `npm test`
- Ran `npm run build`
- Ran `./init.sh`
- Used `agent-browser` to open `/register` and verify the labeled fields and navigation links rendered correctly
- Used `agent-browser` to complete the sign-up flow and verify it redirected to `/login?registered=1...`
- Used `agent-browser` to sign in through the custom `/login` page and verify the browser landed on `/todos`
- Used `agent-browser` to confirm the protected page exposed a visible `Sign out` button
- Used `agent-browser` to submit invalid credentials on `/login` and verify the inline `Invalid email or password.` message rendered
- Used `agent-browser` to submit a too-short password on `/register` and verify the inline `Use at least 8 characters.` validation message rendered

### Issues encountered
- The browser automation output for App Router pages includes React Server Components transport text, so verification was done by checking the URL plus the specific visible phrases we needed rather than relying on the raw body dump alone
- Native browser email validation can block form submission before the server action runs, so the server-side validation check was done with a valid email and an invalid password length

### Notes for next session
- Start Task 5 by adding the user-scoped todo CRUD server operations on top of the authenticated session and Prisma layer
- Reuse the existing custom auth pages; the next task should focus on todo logic, not revisit the auth UI unless a regression appears

### Current status
- 4/8 tasks passing

## Session 6 — Task 5 Completed

### What was done
- Added authenticated todo route handlers at `GET/POST /api/todos` and `PATCH/DELETE /api/todos/[todoId]`
- Added shared todo validation schemas for create, update, and filter parameters
- Added a server-side todo service layer with newest-first listing, create, update, delete, and ownership-aware lookups
- Ensured unauthorized requests return `401` and cross-user access attempts resolve as `404` instead of leaking ownership information

### Testing
- Ran `npm run lint`
- Ran `npm test`
- Ran `npm run build`
- Ran `./init.sh`
- Registered two users and established two independent authenticated sessions
- Verified anonymous `GET /api/todos` returned `401`
- Verified invalid todo creation with an empty title returned `400`
- Verified user A could create a todo, list it, update its title/description/completed state, filter it through `?filter=completed`, and delete it
- Verified user B received `404` when attempting to patch user A's todo

### Issues encountered
- The custom `/login` page made curl-based session setup less direct than the earlier built-in Auth.js page, so authenticated API verification reused browser-exported session cookies from clean `agent-browser` sessions
- A contaminated browser session initially made the cross-user check look like an authorization bug until the second session state was fully cleared and re-created

### Notes for next session
- Start Task 6 by building the authenticated dashboard UI on top of the new `/api/todos` endpoints
- Reuse the server route handlers from this task instead of bypassing them with duplicated mutation logic in the UI

### Current status
- 5/8 tasks passing

## Session 7 — Task 6 Completed

### What was done
- Replaced the placeholder protected page with a real authenticated dashboard shell that fetches the signed-in user's todos on the server
- Added a client-side todo workspace with create, inline edit, complete/reopen, delete, filter, and empty-state behavior backed by the `/api/todos` routes
- Preserved the existing visual direction from the landing and auth pages while making the dashboard responsive and task-focused
- Kept the sign-out control in the authenticated header and surfaced status messaging for create and update actions

### Testing
- Ran `npm run lint`
- Ran `npm test`
- Ran `npm run build`
- Ran `./init.sh`
- Used `agent-browser` to create a fresh account, sign in, and land on `/todos`
- Used `agent-browser` to create a todo through the dashboard composer and verified the counts changed to `All 1`, `Active 1`, `Completed 0`
- Used `agent-browser` to edit the todo inline and verified the updated title/description rendered
- Used `agent-browser` to mark the todo complete and verified the counts changed to `All 1`, `Active 0`, `Completed 1`
- Used `agent-browser` to switch to the completed filter and verify the completed item stayed visible
- Used `agent-browser` to delete the todo and verified the dashboard returned to the empty state with `All 0`, `Active 0`, `Completed 0`

### Issues encountered
- The browser automation output for App Router pages includes React Server Components transport text, so the browser checks relied on URLs, interactive snapshots, and targeted visible phrases instead of raw page text alone
- After the auth UI task, the cleanest browser verification path for dashboard work was a fresh account in a fresh browser session so no previous state polluted the counts or filters

### Notes for next session
- Start Task 7 by adding automated coverage for the auth and todo flows, including at least one browser-level smoke test
- Preserve the current `/todos` interaction model while adding tests; if any adjustments are needed for test stability, keep them minimal and behaviorally neutral

### Current status
- 6/8 tasks passing

## Session 8 — Task 7 Completed

### What was done
- Added focused Vitest coverage for credential validation, password hashing, user registration behavior, and todo service logic
- Added a Playwright smoke test that signs in through the custom auth UI and completes a minimal todo lifecycle in the dashboard
- Added a dedicated Playwright runner script that migrates an isolated SQLite database, starts the built app on a test-only port, runs the smoke suite, and shuts the server down cleanly
- Updated npm scripts so `npm test` now runs both the unit/integration layer and the browser smoke layer

### Testing
- Ran `npm run test:unit`
- Ran `npm run test:e2e`
- Ran `npm test`
- Verified `npm test` completed successfully with 11 Vitest assertions and 1 passing Playwright smoke test

### Issues encountered
- Vitest initially collected the Playwright spec because the default glob was too broad, so `e2e/**` had to be excluded from the Vitest config
- Playwright's built-in `webServer` flow was unreliable alongside the long-running local dev server, so the repo now uses an explicit Node-based harness that runs `next start` on an isolated port for deterministic smoke tests

### Notes for next session
- Start Task 8 by polishing the README, local workflow documentation, and final regression path now that the app, auth flow, dashboard, and test suite are all in place
- Keep the Playwright harness isolated on `playwright.db` and port `3300`; it is already stable and should not be folded into the regular `init.sh` path

### Current status
- 7/8 tasks passing

## Session 9 — Task 8 Completed

### What was done
- Rewrote the local README so it now documents the actual app, stack, commands, database workflow, and test harness instead of the default `create-next-app` template
- Polished `init.sh` so it always prints the local landing, register, login, and dashboard URLs clearly, even when it reuses the existing dev server
- Verified the final release regression path in the browser against the finished auth and todo experience

### Testing
- Ran `./init.sh` and verified it printed the access URLs for `/`, `/register`, `/login`, and `/todos`
- Ran `npm test` successfully after the automated coverage task was in place
- Used `agent-browser` with a fresh account to sign in on `/login`, create a todo on `/todos`, mark it complete, and sign out back to `/`

### Issues encountered
- None

### Notes for next session
- The backlog is empty and `task.json` now reflects all tasks as passing
- If future work resumes, start from `README.md`, `progress.md`, and `task.json`, then treat the next change as a new planning or repair task instead of mutating the completed backlog

### Current status
- 8/8 tasks passing
