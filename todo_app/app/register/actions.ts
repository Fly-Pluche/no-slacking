"use server";

import { redirect } from "next/navigation";
import { ZodError } from "zod";

import { EmailAlreadyInUseError, registerUser } from "@/lib/auth/users";

export type RegisterFormState = {
  error?: string;
  fieldErrors?: {
    email?: string[];
    password?: string[];
  };
};

export async function createAccount(
  _previousState: RegisterFormState,
  formData: FormData,
): Promise<RegisterFormState> {
  try {
    const user = await registerUser({
      email: formData.get("email"),
      password: formData.get("password"),
    });

    redirect(`/login?registered=1&email=${encodeURIComponent(user.email)}`);
  } catch (error) {
    if (error instanceof ZodError) {
      return {
        fieldErrors: error.flatten().fieldErrors,
      };
    }

    if (error instanceof EmailAlreadyInUseError) {
      return {
        error: "An account with this email already exists.",
      };
    }

    throw error;
  }
}
