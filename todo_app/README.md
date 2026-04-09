# Todo App

A full-stack todo application built with Next.js, Auth.js, Prisma, and SQLite.
Users can register, sign in, manage a private todo list, and sign out through a
custom auth flow and an authenticated dashboard UI.

## What Works

- Email/password registration with hashed passwords
- Credentials sign-in with Auth.js session cookies
- Protected `/todos` dashboard route
- Create, edit, complete, reopen, filter, and delete todos
- User-scoped todo API with ownership checks
- Vitest coverage for auth and todo logic
- Playwright smoke coverage for sign-in plus a todo lifecycle

## Stack

- Next.js App Router with TypeScript
- Auth.js credentials authentication
- Prisma 7 with SQLite and the better-sqlite3 adapter
- Tailwind CSS
- Vitest for unit/integration coverage
- Playwright for browser smoke coverage

## Quick Start

1. Install dependencies, generate the Prisma client, apply migrations, and start the dev server:

```bash
./init.sh
```

2. Open the app:

- Landing page: `http://127.0.0.1:3000`
- Register: `http://127.0.0.1:3000/register`
- Login: `http://127.0.0.1:3000/login`
- Dashboard: `http://127.0.0.1:3000/todos`

If `.env` is missing, `init.sh` creates it from `.env.example`.

## Local Commands

```bash
# Start the app manually
npm run dev -- --hostname 127.0.0.1 --port 3000

# Build the production app
npm run build

# Start the production build
npm run start -- --hostname 127.0.0.1 --port 3000

# Run the full automated suite
npm test

# Run only the unit/integration layer
npm run test:unit

# Run only the Playwright smoke test
npm run test:e2e
```

## Database Workflow

```bash
# Generate the Prisma client
npm run db:generate

# Create and apply a development migration
npm run db:migrate -- --name <migration-name>

# Apply committed migrations
npm run db:deploy

# Check migration status
npm run db:status

# Open Prisma Studio
npm run db:studio
```

Local development uses `dev.db` in the project root.

To reset local data:

```bash
rm -f dev.db dev.db-journal
npm run db:deploy
```

## Test Harness Notes

- `npm test` runs Vitest first, then Playwright.
- The Playwright runner uses an isolated SQLite database at `playwright.db`.
- The Playwright smoke server runs on `http://127.0.0.1:3300` and does not
  reuse the long-running dev server started by `./init.sh`.

## Auth Flow

- `POST /api/register` creates users
- `/login` handles sign-in through Auth.js
- `/todos` requires a valid session
- `/api/todos` and `/api/todos/[todoId]` require authentication and enforce
  per-user ownership
