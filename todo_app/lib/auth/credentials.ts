import { z } from "zod";

const emailSchema = z
  .string()
  .trim()
  .min(1, "Email is required.")
  .email("Enter a valid email address.")
  .transform((value) => value.toLowerCase());

export const credentialsSchema = z.object({
  email: emailSchema,
  password: z
    .string()
    .min(8, "Use at least 8 characters.")
    .max(72, "Password is too long."),
});

export function normalizeEmail(email: string) {
  return emailSchema.parse(email);
}
