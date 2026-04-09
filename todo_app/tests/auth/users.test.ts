import { beforeEach, describe, expect, it, vi } from "vitest";

const { dbMock, hashPasswordMock } = vi.hoisted(() => ({
  dbMock: {
    user: {
      create: vi.fn(),
    },
  },
  hashPasswordMock: vi.fn(),
}));

vi.mock("@/lib/db", () => ({
  db: dbMock,
}));

vi.mock("@/lib/auth/password", () => ({
  hashPassword: hashPasswordMock,
}));

import { registerUser } from "@/lib/auth/users";

describe("registerUser", () => {
  beforeEach(() => {
    hashPasswordMock.mockResolvedValue("hashed-password");
    dbMock.user.create.mockReset();
  });

  it("stores a normalized email with a hashed password", async () => {
    dbMock.user.create.mockResolvedValue({
      id: "user_1",
      email: "test@example.com",
    });

    const user = await registerUser({
      email: " Test@Example.com ",
      password: "StrongPass123",
    });

    expect(hashPasswordMock).toHaveBeenCalledWith("StrongPass123");
    expect(dbMock.user.create).toHaveBeenCalledWith({
      data: {
        email: "test@example.com",
        passwordHash: "hashed-password",
      },
      select: {
        id: true,
        email: true,
      },
    });
    expect(user).toEqual({
      id: "user_1",
      email: "test@example.com",
    });
  });
});
