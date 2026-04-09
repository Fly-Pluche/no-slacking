"use client";

import Link from "next/link";
import { useActionState } from "react";
import { useFormStatus } from "react-dom";

import { createAccount, type RegisterFormState } from "@/app/register/actions";

const initialState: RegisterFormState = {};

function SubmitButton() {
  const { pending } = useFormStatus();

  return (
    <button
      className="w-full rounded-full bg-[var(--ink-strong)] px-5 py-3 text-sm font-semibold text-white transition hover:translate-y-[-1px] hover:shadow-[0_14px_32px_rgba(15,23,42,0.12)] disabled:cursor-not-allowed disabled:opacity-70"
      disabled={pending}
      type="submit"
    >
      {pending ? "Creating account..." : "Create account"}
    </button>
  );
}

export function RegisterForm() {
  const [state, formAction] = useActionState(createAccount, initialState);

  return (
    <form action={formAction} className="space-y-5">
      {state.error ? (
        <div className="rounded-[1.25rem] border border-[rgba(171,77,66,0.18)] bg-[rgba(250,240,236,0.92)] px-4 py-3 text-sm leading-6 text-[rgba(140,64,55,1)]">
          {state.error}
        </div>
      ) : null}

      <div className="space-y-2">
        <label
          className="text-sm font-semibold text-[var(--ink-strong)]"
          htmlFor="register-email"
        >
          Email
        </label>
        <input
          className="w-full rounded-[1.1rem] border border-[var(--border-soft)] bg-white px-4 py-3 text-sm text-[var(--ink-strong)] outline-none transition focus:border-[var(--border-strong)] focus:shadow-[0_0_0_4px_rgba(189,146,79,0.12)]"
          id="register-email"
          name="email"
          placeholder="you@example.com"
          type="email"
        />
        {state.fieldErrors?.email ? (
          <p className="text-sm text-[rgba(140,64,55,1)]">
            {state.fieldErrors.email[0]}
          </p>
        ) : null}
      </div>

      <div className="space-y-2">
        <label
          className="text-sm font-semibold text-[var(--ink-strong)]"
          htmlFor="register-password"
        >
          Password
        </label>
        <input
          className="w-full rounded-[1.1rem] border border-[var(--border-soft)] bg-white px-4 py-3 text-sm text-[var(--ink-strong)] outline-none transition focus:border-[var(--border-strong)] focus:shadow-[0_0_0_4px_rgba(189,146,79,0.12)]"
          id="register-password"
          name="password"
          placeholder="Use at least 8 characters"
          type="password"
        />
        {state.fieldErrors?.password ? (
          <p className="text-sm text-[rgba(140,64,55,1)]">
            {state.fieldErrors.password[0]}
          </p>
        ) : null}
      </div>

      <div className="space-y-3 pt-2">
        <SubmitButton />
        <p className="text-center text-sm text-[var(--ink-muted)]">
          Already have an account?{" "}
          <Link className="font-semibold text-[var(--ink-strong)]" href="/login">
            Sign in here
          </Link>
          .
        </p>
      </div>
    </form>
  );
}
