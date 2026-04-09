import { NextResponse } from "next/server";
import { ZodError } from "zod";

import { EmailAlreadyInUseError, registerUser } from "@/lib/auth/users";

export async function POST(request: Request) {
  try {
    const payload = await request.json();
    const user = await registerUser(payload);

    return NextResponse.json({ user }, { status: 201 });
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

    if (error instanceof EmailAlreadyInUseError) {
      return NextResponse.json(
        {
          error: "email-already-in-use",
        },
        { status: 409 },
      );
    }

    console.error("Registration failed", error);

    return NextResponse.json(
      {
        error: "internal-server-error",
      },
      { status: 500 },
    );
  }
}
