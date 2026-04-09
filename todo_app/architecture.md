# Todo App Architecture

## Product Summary

- Build a self-contained full-stack todo application in this directory.
- Users can sign up, sign in, sign out, and manage their own private todo list.
- The first version is intentionally narrow: one authenticated user account per person, one personal workspace per account, and no external SaaS dependencies required for local development.

## Requirements Snapshot

- Email-and-password authentication with persistent sessions.
- Protected application routes so unauthenticated users cannot access todo data.
- Todo CRUD: create, edit, toggle complete, delete, and list only the current user's items.
- Basic productivity affordances: filter by all, active, and completed; empty and loading states; newest-first ordering.
- Validation and user-facing error handling for auth and todo forms.
- Local persistence with a relational schema that can later move to PostgreSQL if needed.
- Verification through linting, production build, automated tests, and a browser smoke flow.

## Proposed Stack

- Next.js App Router with TypeScript for a single repo that owns both UI and server logic.
- Prisma ORM with SQLite for low-friction local development and durable relational modeling.
- Auth.js credentials flow with password hashing for self-hosted email/password authentication without an external provider.
- Zod for shared input validation across forms and server mutations.
- Tailwind CSS for fast, maintainable styling without introducing a separate component library up front.
- Vitest plus Testing Library for component and server logic tests, and Playwright for end-to-end browser verification.

## System Design

### Application Modules

- `app/(marketing)` for the public landing page and redirect logic.
- `app/(auth)` for sign-in and sign-up pages, backed by server actions or route handlers that validate input and create sessions.
- `app/(protected)/todos` for the authenticated dashboard that renders the current user's todos and mutation controls.
- `lib/auth` for Auth.js configuration, password hashing helpers, session lookups, and route-guard utilities.
- `lib/db` and `prisma/` for the database client, schema, and migrations.
- `lib/todos` for user-scoped query and mutation helpers that keep access control out of components.

### Data Model

- `User`
  - `id`
  - `email` with a uniqueness constraint
  - `passwordHash`
  - timestamps
- `Todo`
  - `id`
  - `userId` foreign key
  - `title`
  - `description` optional
  - `completed` boolean
  - timestamps

### Request Flow

- Sign-up validates the payload, hashes the password, creates the user row, and redirects to sign-in or directly establishes a session if the implementation proves simpler.
- Sign-in validates credentials through Auth.js and sets a secure session cookie.
- Protected routes resolve the current session on the server and redirect unauthenticated users to sign-in.
- Todo reads and writes always include the session user id, so cross-account access is denied at the query layer rather than only in the UI.
- Successful mutations refresh the dashboard view so the UI stays consistent without a separate real-time layer.

### Error Handling And Security

- Zod validation errors are mapped to inline form feedback.
- Auth failures return generic invalid-credentials messaging rather than leaking account existence details.
- Passwords are stored only as hashes.
- Server-side checks own authorization; the client never sends a user id for todo ownership.

## Delivery Plan

- Phase 1: scaffold the Next.js application and baseline tooling in this directory.
- Phase 2: add the relational schema and database client.
- Phase 3: implement credential authentication and protected routing.
- Phase 4: implement user-scoped todo data operations and the dashboard UI.
- Phase 5: add automated coverage, run full regression checks, and polish local developer docs.

## Risks And Open Questions

- SQLite is the right default for local, approval-gated delivery speed, but not the final answer for high-concurrency production workloads.
- This plan assumes a personal todo app, not collaborative workspaces or shared lists.
- This plan assumes credentials auth only. OAuth, password reset, and email verification are intentionally deferred.
- If you want due dates, priorities, tags, or drag-and-drop ordering in the first release, the backlog should be expanded before approval.

## Out Of Scope

- Team workspaces, invitations, or shared lists.
- OAuth providers, password reset emails, and account verification mail flows.
- Real-time sync, offline-first support, push notifications, or native mobile clients.
- Attachments, recurring tasks, comments, reminders, or admin dashboards.
