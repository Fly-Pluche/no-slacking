import { NextResponse } from "next/server";
import { ZodError } from "zod";

import { auth } from "@/auth";
import { createTodo, listTodos } from "@/lib/todos/service";
import { todoFilterSchema } from "@/lib/todos/schema";

function unauthorizedResponse() {
  return NextResponse.json({ error: "unauthorized" }, { status: 401 });
}

export async function GET(request: Request) {
  const session = await auth();

  if (!session?.user?.id) {
    return unauthorizedResponse();
  }

  const url = new URL(request.url);
  const filterResult = todoFilterSchema.safeParse(url.searchParams.get("filter") ?? "all");

  if (!filterResult.success) {
    return NextResponse.json(
      {
        error: "invalid-filter",
      },
      { status: 400 },
    );
  }

  const todos = await listTodos(session.user.id, filterResult.data);

  return NextResponse.json({ todos });
}

export async function POST(request: Request) {
  const session = await auth();

  if (!session?.user?.id) {
    return unauthorizedResponse();
  }

  try {
    const payload = await request.json();
    const todo = await createTodo(session.user.id, payload);

    return NextResponse.json({ todo }, { status: 201 });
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

    throw error;
  }
}
