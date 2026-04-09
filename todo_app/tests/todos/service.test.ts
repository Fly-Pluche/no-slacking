import { beforeEach, describe, expect, it, vi } from "vitest";

const { dbMock } = vi.hoisted(() => ({
  dbMock: {
    todo: {
      create: vi.fn(),
      delete: vi.fn(),
      findFirst: vi.fn(),
      findMany: vi.fn(),
      update: vi.fn(),
    },
  },
}));

vi.mock("@/lib/db", () => ({
  db: dbMock,
}));

import {
  createTodo,
  deleteTodo,
  listTodos,
  TodoNotFoundError,
  updateTodo,
} from "@/lib/todos/service";

describe("todo service", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it("lists todos newest-first for the requested filter", async () => {
    dbMock.todo.findMany.mockResolvedValue([]);

    await listTodos("user_1", "completed");

    expect(dbMock.todo.findMany).toHaveBeenCalledWith({
      where: {
        userId: "user_1",
        completed: true,
      },
      orderBy: {
        createdAt: "desc",
      },
    });
  });

  it("normalizes blank descriptions to null when creating", async () => {
    dbMock.todo.create.mockResolvedValue({ id: "todo_1" });

    await createTodo("user_1", {
      title: "Ship tests",
      description: "",
    });

    expect(dbMock.todo.create).toHaveBeenCalledWith({
      data: {
        userId: "user_1",
        title: "Ship tests",
        description: null,
      },
    });
  });

  it("throws when updating a todo the user does not own", async () => {
    dbMock.todo.findFirst.mockResolvedValue(null);

    await expect(
      updateTodo("user_1", "todo_1", { title: "Updated" }),
    ).rejects.toBeInstanceOf(TodoNotFoundError);
  });

  it("updates a todo after confirming ownership", async () => {
    dbMock.todo.findFirst.mockResolvedValue({ id: "todo_1", userId: "user_1" });
    dbMock.todo.update.mockResolvedValue({ id: "todo_1", title: "Updated" });

    await updateTodo("user_1", "todo_1", {
      title: "Updated",
      description: "",
      completed: true,
    });

    expect(dbMock.todo.update).toHaveBeenCalledWith({
      where: {
        id: "todo_1",
      },
      data: {
        title: "Updated",
        description: null,
        completed: true,
      },
    });
  });

  it("throws when deleting a todo the user does not own", async () => {
    dbMock.todo.findFirst.mockResolvedValue(null);

    await expect(deleteTodo("user_1", "todo_1")).rejects.toBeInstanceOf(
      TodoNotFoundError,
    );
  });
});
