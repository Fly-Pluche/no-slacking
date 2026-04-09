import { describe, expect, it } from "vitest";

import { credentialsSchema, normalizeEmail } from "@/lib/auth/credentials";

describe("credentialsSchema", () => {
  it("normalizes a valid email", () => {
    const parsed = credentialsSchema.parse({
      email: " TEST@example.com ",
      password: "StrongPass123",
    });

    expect(parsed.email).toBe("test@example.com");
  });

  it("rejects short passwords with a friendly message", () => {
    const result = credentialsSchema.safeParse({
      email: "test@example.com",
      password: "short",
    });

    expect(result.success).toBe(false);

    if (!result.success) {
      expect(result.error.flatten().fieldErrors.password).toEqual([
        "Use at least 8 characters.",
      ]);
    }
  });
});

describe("normalizeEmail", () => {
  it("trims and lowercases email addresses", () => {
    expect(normalizeEmail(" Person@Example.com ")).toBe("person@example.com");
  });
});
