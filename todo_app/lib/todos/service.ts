import { createTodoSchema, type TodoFilter, updateTodoSchema } from "@/lib/todos/schema";
import { db } from "@/lib/db";

export class TodoNotFoundError extends Error {
  constructor() {
    super("Todo not found.");
    this.name = "TodoNotFoundError";
  }
}

function normalizeDescription(description?: string | null) {
  if (description === undefined || description === null) {
    return null;
  }

  const trimmedDescription = description.trim();

  return trimmedDescription.length > 0 ? trimmedDescription : null;
}

export async function listTodos(userId: string, filter: TodoFilter) {
  return db.todo.findMany({
    where: {
      userId,
      ...(filter === "active" ? { completed: false } : {}),
      ...(filter === "completed" ? { completed: true } : {}),
    },
    orderBy: {
      createdAt: "desc",
    },
  });
}

export async function createTodo(userId: string, input: unknown) {
  const parsedInput = createTodoSchema.parse(input);

  return db.todo.create({
    data: {
      userId,
      title: parsedInput.title,
      description: normalizeDescription(parsedInput.description),
    },
  });
}

export async function updateTodo(userId: string, todoId: string, input: unknown) {
  const parsedInput = updateTodoSchema.parse(input);
  const existingTodo = await db.todo.findFirst({
    where: {
      id: todoId,
      userId,
    },
  });

  if (!existingTodo) {
    throw new TodoNotFoundError();
  }

  return db.todo.update({
    where: {
      id: todoId,
    },
    data: {
      ...(parsedInput.title !== undefined ? { title: parsedInput.title } : {}),
      ...(parsedInput.description !== undefined
        ? { description: normalizeDescription(parsedInput.description) }
        : {}),
      ...(parsedInput.completed !== undefined
        ? { completed: parsedInput.completed }
        : {}),
    },
  });
}

export async function deleteTodo(userId: string, todoId: string) {
  const existingTodo = await db.todo.findFirst({
    where: {
      id: todoId,
      userId,
    },
  });

  if (!existingTodo) {
    throw new TodoNotFoundError();
  }

  await db.todo.delete({
    where: {
      id: todoId,
    },
  });
}
