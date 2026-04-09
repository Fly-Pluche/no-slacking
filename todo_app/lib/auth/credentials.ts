import { z } from "zod";

const emailSchema = z.string().trim().min(1).email().transform((value) => value.toLowerCase());

export const credentialsSchema = z.object({
  email: emailSchema,
  password: z.string().min(8).max(72),
});

export function normalizeEmail(email: string) {
  return emailSchema.parse(email);
}
