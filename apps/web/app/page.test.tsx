import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import LoginPage from "./login/page";

describe("LoginPage", () => {
  it("renders the role-resolving sign-in entry point", () => {
    render(<LoginPage />);
    expect(
      screen.getByRole("heading", { name: "One secure entry point for every closure workflow" }),
    ).toBeTruthy();
    expect(screen.getByRole("textbox", { name: "Email registered with ClosureOS" })).toBeTruthy();
    expect(screen.getByRole("button", { name: "Continue securely" })).toBeTruthy();
  });
});
