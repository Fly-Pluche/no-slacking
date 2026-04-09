import { z } from "zod";

export const todoFilterSchema = z.enum(["all", "active", "completed"]);

const titleSchema = z
  .string()
  .trim()
  .min(1, "Title is required.")
  .max(160, "Title must be 160 characters or fewer.");

const descriptionSchema = z
  .string()
  .trim()
  .max(2000, "Description must be 2000 characters or fewer.");

export const createTodoSchema = z.object({
  title: titleSchema,
  description: descriptionSchema.optional().or(z.literal("")),
});

export const updateTodoSchema = z
  .object({
    title: titleSchema.optional(),
    description: descriptionSchema.optional().or(z.literal("")).or(z.null()),
    completed: z.boolean().optional(),
  })
  .refine(
    (value) =>
      value.title !== undefined ||
      value.description !== undefined ||
      value.completed !== undefined,
    {
      message: "Provide at least one field to update.",
    },
  );

export type TodoFilter = z.infer<typeof todoFilterSchema>;
