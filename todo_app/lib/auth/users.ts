import { Prisma } from "@/generated/prisma/client";

import { credentialsSchema, normalizeEmail } from "@/lib/auth/credentials";
import { hashPassword } from "@/lib/auth/password";
import { db } from "@/lib/db";

export class EmailAlreadyInUseError extends Error {
  constructor() {
    super("A user with that email already exists.");
    this.name = "EmailAlreadyInUseError";
  }
}

export async function registerUser(input: unknown) {
  const parsedInput = credentialsSchema.parse(input);

  try {
    return await db.user.create({
      data: {
        email: normalizeEmail(parsedInput.email),
        passwordHash: await hashPassword(parsedInput.password),
      },
      select: {
        id: true,
        email: true,
      },
    });
  } catch (error) {
    if (
      error instanceof Prisma.PrismaClientKnownRequestError &&
      error.code === "P2002"
    ) {
      throw new EmailAlreadyInUseError();
    }

    throw error;
  }
}
