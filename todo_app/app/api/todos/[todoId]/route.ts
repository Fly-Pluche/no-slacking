import { NextResponse } from "next/server";
import { ZodError } from "zod";

import { auth } from "@/auth";
import {
  deleteTodo,
  TodoNotFoundError,
  updateTodo,
} from "@/lib/todos/service";

function unauthorizedResponse() {
  return NextResponse.json({ error: "unauthorized" }, { status: 401 });
}

function notFoundResponse() {
  return NextResponse.json({ error: "todo-not-found" }, { status: 404 });
}

type TodoRouteContext = {
  params: Promise<{
    todoId: string;
  }>;
};

export async function PATCH(request: Request, context: TodoRouteContext) {
  const session = await auth();

  if (!session?.user?.id) {
    return unauthorizedResponse();
  }

  try {
    const payload = await request.json();
    const { todoId } = await context.params;
    const todo = await updateTodo(session.user.id, todoId, payload);

    return NextResponse.json({ todo });
  } catch (error) {
    if (error instanceof ZodError) {
      return NextResponse.json(
        {
          error: "invalid-payload",
          fieldErrors: error.flatten().fieldErrors,
        },
        { status: 400 },
      );
    }

    if (error instanceof TodoNotFoundError) {
      return notFoundResponse();
    }

    throw error;
  }
}

export async function DELETE(_request: Request, context: TodoRouteContext) {
  const session = await auth();

  if (!session?.user?.id) {
    return unauthorizedResponse();
  }

  try {
    const { todoId } = await context.params;
    await deleteTodo(session.user.id, todoId);

    return new NextResponse(null, { status: 204 });
  } catch (error) {
    if (error instanceof TodoNotFoundError) {
      return notFoundResponse();
    }

    throw error;
  }
}
