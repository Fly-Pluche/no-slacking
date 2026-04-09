import { describe, expect, it } from "vitest";

import { hashPassword, verifyPassword } from "@/lib/auth/password";

describe("password helpers", () => {
  it("hashes and verifies a password", async () => {
    const hash = await hashPassword("StrongPass123");

    expect(hash).not.toContain("StrongPass123");
    await expect(verifyPassword("StrongPass123", hash)).resolves.toBe(true);
  });

  it("rejects the wrong password", async () => {
    const hash = await hashPassword("StrongPass123");

    await expect(verifyPassword("WrongPass123", hash)).resolves.toBe(false);
  });
});
