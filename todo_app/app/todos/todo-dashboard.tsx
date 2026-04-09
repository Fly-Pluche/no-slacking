"use client";

import { useState } from "react";

export type TodoViewModel = {
  id: string;
  title: string;
  description: string | null;
  completed: boolean;
  createdAt: string;
  updatedAt: string;
};

type TodoFilter = "all" | "active" | "completed";
type TodoFieldErrors = {
  title?: string[];
  description?: string[];
};

type TodoDraft = {
  title: string;
  description: string;
};

const filterLabels: Record<TodoFilter, string> = {
  all: "All",
  active: "Active",
  completed: "Completed",
};

function formatTimestamp(value: string) {
  return new Intl.DateTimeFormat(undefined, {
    month: "short",
    day: "numeric",
    hour: "numeric",
    minute: "2-digit",
  }).format(new Date(value));
}

function getFilterCount(filter: TodoFilter, todos: TodoViewModel[]) {
  if (filter === "active") {
    return todos.filter((todo) => !todo.completed).length;
  }

  if (filter === "completed") {
    return todos.filter((todo) => todo.completed).length;
  }

  return todos.length;
}

async function readError(response: Response, fallbackMessage: string) {
  try {
    const payload = (await response.json()) as {
      error?: string;
      fieldErrors?: TodoFieldErrors;
    };

    return {
      message: payload.error ?? fallbackMessage,
      fieldErrors: payload.fieldErrors ?? {},
    };
  } catch {
    return {
      message: fallbackMessage,
      fieldErrors: {},
    };
  }
}

export function TodoDashboard({
  initialTodos,
}: {
  initialTodos: TodoViewModel[];
}) {
  const [todos, setTodos] = useState(initialTodos);
  const [filter, setFilter] = useState<TodoFilter>("all");
  const [title, setTitle] = useState("");
  const [description, setDescription] = useState("");
  const [createErrors, setCreateErrors] = useState<TodoFieldErrors>({});
  const [statusMessage, setStatusMessage] = useState<string | null>(null);
  const [isCreating, setIsCreating] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [drafts, setDrafts] = useState<Record<string, TodoDraft>>({});
  const [pendingById, setPendingById] = useState<Record<string, string>>({});

  const filteredTodos = todos.filter((todo) => {
    if (filter === "active") {
      return !todo.completed;
    }

    if (filter === "completed") {
      return todo.completed;
    }

    return true;
  });

  async function handleCreateTodo(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setIsCreating(true);
    setCreateErrors({});
    setStatusMessage(null);

    try {
      const response = await fetch("/api/todos", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          title,
          description,
        }),
      });

      if (!response.ok) {
        const error = await readError(response, "Failed to create the todo.");
        setCreateErrors(error.fieldErrors);
        setStatusMessage(error.message);
        return;
      }

      const payload = (await response.json()) as { todo: TodoViewModel };
      setTodos((currentTodos) => [payload.todo, ...currentTodos]);
      setTitle("");
      setDescription("");
      setStatusMessage("Todo created.");
    } finally {
      setIsCreating(false);
    }
  }

  function beginEditing(todo: TodoViewModel) {
    setEditingId(todo.id);
    setDrafts((currentDrafts) => ({
      ...currentDrafts,
      [todo.id]: {
        title: todo.title,
        description: todo.description ?? "",
      },
    }));
    setStatusMessage(null);
  }

  async function handleToggle(todo: TodoViewModel) {
    setPendingById((current) => ({ ...current, [todo.id]: "Saving..." }));
    setStatusMessage(null);

    try {
      const response = await fetch(`/api/todos/${todo.id}`, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          completed: !todo.completed,
        }),
      });

      if (!response.ok) {
        const error = await readError(response, "Failed to update the todo.");
        setStatusMessage(error.message);
        return;
      }

      const payload = (await response.json()) as { todo: TodoViewModel };
      setTodos((currentTodos) =>
        currentTodos.map((currentTodo) =>
          currentTodo.id === todo.id ? payload.todo : currentTodo,
        ),
      );
    } finally {
      setPendingById((current) => {
        const next = { ...current };
        delete next[todo.id];
        return next;
      });
    }
  }

  async function handleDelete(todoId: string) {
    setPendingById((current) => ({ ...current, [todoId]: "Deleting..." }));
    setStatusMessage(null);

    try {
      const response = await fetch(`/api/todos/${todoId}`, {
        method: "DELETE",
      });

      if (!response.ok) {
        const error = await readError(response, "Failed to delete the todo.");
        setStatusMessage(error.message);
        return;
      }

      setTodos((currentTodos) =>
        currentTodos.filter((currentTodo) => currentTodo.id !== todoId),
      );

      if (editingId === todoId) {
        setEditingId(null);
      }
    } finally {
      setPendingById((current) => {
        const next = { ...current };
        delete next[todoId];
        return next;
      });
    }
  }

  async function handleSave(todoId: string) {
    const draft = drafts[todoId];

    if (!draft) {
      return;
    }

    setPendingById((current) => ({ ...current, [todoId]: "Saving..." }));
    setStatusMessage(null);

    try {
      const response = await fetch(`/api/todos/${todoId}`, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify(draft),
      });

      if (!response.ok) {
        const error = await readError(response, "Failed to save changes.");
        setStatusMessage(error.message);
        return;
      }

      const payload = (await response.json()) as { todo: TodoViewModel };
      setTodos((currentTodos) =>
        currentTodos.map((currentTodo) =>
          currentTodo.id === todoId ? payload.todo : currentTodo,
        ),
      );
      setEditingId(null);
      setStatusMessage("Todo updated.");
    } finally {
      setPendingById((current) => {
        const next = { ...current };
        delete next[todoId];
        return next;
      });
    }
  }

  return (
    <div className="grid gap-8 xl:grid-cols-[0.68fr_0.32fr] xl:items-start">
      <section className="space-y-6">
        <div className="flex flex-wrap items-center gap-3">
          {(["all", "active", "completed"] as TodoFilter[]).map((filterValue) => {
            const isActive = filterValue === filter;

            return (
              <button
                key={filterValue}
                className={`rounded-full px-4 py-2 text-sm font-semibold transition ${
                  isActive
                    ? "bg-[var(--ink-strong)] text-white shadow-[0_14px_32px_rgba(15,23,42,0.12)]"
                    : "border border-[var(--border-soft)] bg-white/70 text-[var(--ink-muted)] hover:bg-white"
                }`}
                onClick={() => setFilter(filterValue)}
                type="button"
              >
                {filterLabels[filterValue]}{" "}
                <span className={isActive ? "text-white/80" : "text-[var(--ink-soft)]"}>
                  {getFilterCount(filterValue, todos)}
                </span>
              </button>
            );
          })}
        </div>

        {statusMessage ? (
          <div className="rounded-[1.25rem] border border-[var(--border-soft)] bg-white/75 px-4 py-3 text-sm text-[var(--ink-muted)]">
            {statusMessage}
          </div>
        ) : null}

        {filteredTodos.length === 0 ? (
          <div className="rounded-[2rem] border border-dashed border-[var(--border-soft)] bg-white/60 px-6 py-12 text-center shadow-[0_18px_44px_rgba(15,23,42,0.04)]">
            <p className="text-xs font-semibold uppercase tracking-[0.24em] text-[var(--ink-soft)]">
              Empty state
            </p>
            <h2 className="mt-3 font-serif text-3xl tracking-[-0.03em]">
              {filter === "completed"
                ? "No completed todos yet."
                : filter === "active"
                  ? "Nothing active right now."
                  : "Create your first todo."}
            </h2>
            <p className="mt-4 text-sm leading-6 text-[var(--ink-muted)]">
              The dashboard is live. Use the composer to add a task, then come
              back here to edit, complete, or remove it.
            </p>
          </div>
        ) : (
          <div className="space-y-4">
            {filteredTodos.map((todo) => {
              const draft = drafts[todo.id];
              const isEditing = editingId === todo.id;
              const pendingLabel = pendingById[todo.id];

              return (
                <article
                  key={todo.id}
                  className={`rounded-[1.7rem] border px-5 py-5 shadow-[0_18px_44px_rgba(15,23,42,0.04)] transition ${
                    todo.completed
                      ? "border-[rgba(38,111,83,0.18)] bg-[rgba(241,248,244,0.9)]"
                      : "border-[var(--border-soft)] bg-white/80"
                  }`}
                >
                  <div className="flex items-start gap-4">
                    <button
                      aria-label={
                        todo.completed ? "Mark todo as active" : "Mark todo as completed"
                      }
                      className={`mt-1 flex h-6 w-6 shrink-0 items-center justify-center rounded-full border transition ${
                        todo.completed
                          ? "border-transparent bg-[rgba(38,111,83,1)] text-white"
                          : "border-[var(--border-soft)] bg-white text-transparent hover:border-[var(--border-strong)]"
                      }`}
                      disabled={Boolean(pendingLabel)}
                      onClick={() => void handleToggle(todo)}
                      type="button"
                    >
                      •
                    </button>

                    <div className="flex-1 space-y-4">
                      <div className="flex flex-wrap items-start justify-between gap-3">
                        <div className="space-y-2">
                          {isEditing ? (
                            <div className="space-y-3">
                              <input
                                className="w-full rounded-[1rem] border border-[var(--border-soft)] bg-white px-4 py-3 text-sm text-[var(--ink-strong)] outline-none transition focus:border-[var(--border-strong)] focus:shadow-[0_0_0_4px_rgba(189,146,79,0.12)]"
                                onChange={(event) =>
                                  setDrafts((currentDrafts) => ({
                                    ...currentDrafts,
                                    [todo.id]: {
                                      title: event.target.value,
                                      description: draft?.description ?? "",
                                    },
                                  }))
                                }
                                value={draft?.title ?? ""}
                              />
                              <textarea
                                className="min-h-[112px] w-full rounded-[1rem] border border-[var(--border-soft)] bg-white px-4 py-3 text-sm text-[var(--ink-strong)] outline-none transition focus:border-[var(--border-strong)] focus:shadow-[0_0_0_4px_rgba(189,146,79,0.12)]"
                                onChange={(event) =>
                                  setDrafts((currentDrafts) => ({
                                    ...currentDrafts,
                                    [todo.id]: {
                                      title: draft?.title ?? todo.title,
                                      description: event.target.value,
                                    },
                                  }))
                                }
                                value={draft?.description ?? ""}
                              />
                            </div>
                          ) : (
                            <>
                              <h2
                                className={`font-serif text-2xl tracking-[-0.03em] ${
                                  todo.completed ? "text-[rgba(38,111,83,1)]" : ""
                                }`}
                              >
                                {todo.title}
                              </h2>
                              {todo.description ? (
                                <p className="max-w-2xl text-sm leading-6 text-[var(--ink-muted)]">
                                  {todo.description}
                                </p>
                              ) : null}
                            </>
                          )}
                        </div>

                        <div className="rounded-full border border-[var(--border-soft)] bg-white/70 px-3 py-2 text-xs font-semibold uppercase tracking-[0.2em] text-[var(--ink-soft)]">
                          {todo.completed ? "Completed" : "Active"}
                        </div>
                      </div>

                      <div className="flex flex-wrap items-center justify-between gap-3 text-sm text-[var(--ink-muted)]">
                        <p>Updated {formatTimestamp(todo.updatedAt)}</p>
                        <div className="flex flex-wrap gap-2">
                          {isEditing ? (
                            <>
                              <button
                                className="rounded-full border border-[var(--border-soft)] px-4 py-2 font-semibold text-[var(--ink-strong)] transition hover:bg-white"
                                disabled={Boolean(pendingLabel)}
                                onClick={() => void handleSave(todo.id)}
                                type="button"
                              >
                                {pendingLabel ?? "Save"}
                              </button>
                              <button
                                className="rounded-full border border-transparent px-4 py-2 font-semibold text-[var(--ink-muted)] transition hover:border-[var(--border-soft)] hover:bg-white/60"
                                disabled={Boolean(pendingLabel)}
                                onClick={() => setEditingId(null)}
                                type="button"
                              >
                                Cancel
                              </button>
                            </>
                          ) : (
                            <>
                              <button
                                className="rounded-full border border-[var(--border-soft)] px-4 py-2 font-semibold text-[var(--ink-strong)] transition hover:bg-white"
                                disabled={Boolean(pendingLabel)}
                                onClick={() => beginEditing(todo)}
                                type="button"
                              >
                                Edit
                              </button>
                              <button
                                className="rounded-full border border-transparent px-4 py-2 font-semibold text-[rgba(140,64,55,1)] transition hover:border-[rgba(171,77,66,0.18)] hover:bg-[rgba(250,240,236,0.92)]"
                                disabled={Boolean(pendingLabel)}
                                onClick={() => void handleDelete(todo.id)}
                                type="button"
                              >
                                {pendingLabel === "Deleting..." ? pendingLabel : "Delete"}
                              </button>
                            </>
                          )}
                        </div>
                      </div>
                    </div>
                  </div>
                </article>
              );
            })}
          </div>
        )}
      </section>

      <aside className="rounded-[2rem] border border-[var(--border-soft)] bg-[linear-gradient(180deg,rgba(255,255,255,0.96),rgba(245,240,231,0.94))] p-6 shadow-[0_24px_70px_rgba(15,23,42,0.08)] xl:sticky xl:top-8">
        <div className="space-y-5">
          <div className="space-y-2">
            <p className="text-xs font-semibold uppercase tracking-[0.24em] text-[var(--ink-soft)]">
              Composer
            </p>
            <h2 className="font-serif text-3xl tracking-[-0.03em]">
              Add the next thing that matters.
            </h2>
            <p className="text-sm leading-6 text-[var(--ink-muted)]">
              New todos appear at the top of the list immediately after the
              authenticated API accepts them.
            </p>
          </div>

          <form className="space-y-4" onSubmit={(event) => void handleCreateTodo(event)}>
            <div className="space-y-2">
              <label
                className="text-sm font-semibold text-[var(--ink-strong)]"
                htmlFor="todo-title"
              >
                Title
              </label>
              <input
                className="w-full rounded-[1.1rem] border border-[var(--border-soft)] bg-white px-4 py-3 text-sm text-[var(--ink-strong)] outline-none transition focus:border-[var(--border-strong)] focus:shadow-[0_0_0_4px_rgba(189,146,79,0.12)]"
                id="todo-title"
                onChange={(event) => setTitle(event.target.value)}
                placeholder="Ship the first dashboard pass"
                value={title}
              />
              {createErrors.title ? (
                <p className="text-sm text-[rgba(140,64,55,1)]">
                  {createErrors.title[0]}
                </p>
              ) : null}
            </div>

            <div className="space-y-2">
              <label
                className="text-sm font-semibold text-[var(--ink-strong)]"
                htmlFor="todo-description"
              >
                Description
              </label>
              <textarea
                className="min-h-[160px] w-full rounded-[1.1rem] border border-[var(--border-soft)] bg-white px-4 py-3 text-sm text-[var(--ink-strong)] outline-none transition focus:border-[var(--border-strong)] focus:shadow-[0_0_0_4px_rgba(189,146,79,0.12)]"
                id="todo-description"
                onChange={(event) => setDescription(event.target.value)}
                placeholder="Add details, acceptance notes, or anything you need to remember."
                value={description}
              />
              {createErrors.description ? (
                <p className="text-sm text-[rgba(140,64,55,1)]">
                  {createErrors.description[0]}
                </p>
              ) : null}
            </div>

            <button
              className="w-full rounded-full bg-[var(--ink-strong)] px-5 py-3 text-sm font-semibold text-white transition hover:translate-y-[-1px] hover:shadow-[0_14px_32px_rgba(15,23,42,0.12)] disabled:cursor-not-allowed disabled:opacity-70"
              disabled={isCreating}
              type="submit"
            >
              {isCreating ? "Creating..." : "Create todo"}
            </button>
          </form>
        </div>
      </aside>
    </div>
  );
}
