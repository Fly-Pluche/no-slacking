# Platform Adapters

Read this file when you need to install the skill or execute the harness on a
specific coding agent. CLI flags change faster than the core harness, so keep
project artifacts tool-agnostic and put platform-specific details here.

## Shared Strategy

- Install the skill once per user, then generate repo-local workflow files
- Keep the project workflow in `AGENTS.md` / `CLAUDE.md`, not only in prompts
- Draft `architecture.md` and `task.json`, get user approval, then code
- Treat a bare approval reply as approval plus the repo's default post-approval
  execution batch unless the user narrows scope
- Prefer a supervisor script that repeatedly launches explicit non-interactive
  sessions and stores logs on disk
- If a platform changes, update the launcher script before changing the task
  protocol

## Claude Code

### Skill locations

- Personal: `~/.claude/skills/no-slacking/`
- Project: `.claude/skills/no-slacking/`

### Repo instructions

- Use `CLAUDE.md` in the project root as the repo-local workflow file
- Personal defaults can live in `~/.claude/CLAUDE.md` if needed

### Common execution patterns

Interactive:

```bash
claude
```

Checkpoint pattern:

```bash
echo "Follow CLAUDE.md. If the plan is not approved, draft architecture.md and task.json, ask for approval, then stop. Otherwise complete one task." | \
  claude -p --dangerously-skip-permissions
```

Bare approval follow-up inside the same chat:

```text
approve
```

With this skill's defaults, that should record approval and start the repo's
configured initial batch automatically.

Continuous batch pattern:

```bash
echo "Follow CLAUDE.md in continuous batch mode. Keep going until blocked." | \
  claude -p --dangerously-skip-permissions
```

Supervisor loop pattern:

```bash
./run-automation.sh --agent claude
```

Claude Code ships quickly. Confirm flags with `claude --help` in the target
environment before baking them into automation.

### Browser testing

- Prefer Playwright MCP for UI regression checks
- The generated harness assumes browser checks for major UI work

## Codex

### Skill location

- Personal: `~/.codex/skills/no-slacking/`

This repo also ships `agents/openai.yaml` for Codex-style skill UIs.

### Repo instructions

- Use `AGENTS.md` in the project root as the repo-local workflow file

### Common execution patterns

Interactive:

```bash
codex
```

Checkpoint pattern:

```bash
codex -a never exec -s workspace-write \
  "Follow AGENTS.md. If the plan is not approved, draft architecture.md and task.json, ask for approval, then stop. Otherwise complete one task."
```

Bare approval follow-up inside the same chat:

```text
approve
```

With this skill's defaults, that should record approval and start the repo's
configured initial batch automatically.

Continuous batch pattern:

```bash
codex -a never exec -s workspace-write \
  "Follow AGENTS.md in continuous batch mode. Keep going until blocked."
```

Supervisor loop pattern:

```bash
./run-automation.sh --agent codex
```

`codex exec --full-auto` is still available, but explicit `-a never -s
workspace-write` avoids approval prompts during unattended runs.

### CLI drift

- Re-check `codex exec --help` when updating this repo
- Keep platform-specific flags inside `scripts/run-automation.sh`

## Installing This Skill

Use the bundled installer from the repo root or the skill directory:

```bash
bash no-slacking/scripts/install-skill.sh --target all --mode symlink
```

Targets:

- `codex`
- `claude`
- `all`

Modes:

- `symlink` for local development
- `copy` for a fixed snapshot

## Generated Project Files

- `architecture.md`, `task.json`, `CLAUDE.md`, and `AGENTS.md` should carry the
  same workflow, adapted only by platform filename
- Keep business logic in the project, not in user-global skill state

## When Compatibility Breaks

1. Fix the invocation command in `scripts/run-automation.sh`
2. Update this file and the README examples
3. Leave the task protocol unchanged unless the workflow itself is wrong
