import { render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

vi.mock("../lib/server-session", async () => {
  const identity = await vi.importActual<typeof import("../lib/identity")>("../lib/identity");
  return {
    currentWorkspaceIdentity: vi.fn(async (kind: "internal" | "former") =>
      identity.findIdentityByKey(kind === "former" ? "former" : "manager"),
    ),
  };
});

import { FormerShell, InternalShell } from "./shells";

describe("application shells", () => {
  it("renders role-aware internal ERP navigation", async () => {
    render(await InternalShell({ children: <div>Approval work</div>, section: "Approvals" }));

    expect(screen.getByText("People Manager")).toBeTruthy();
    expect(screen.getByRole("navigation", { name: "Internal ERP navigation" })).toBeTruthy();
    expect(screen.getByRole("link", { name: "Approvals" }).getAttribute("aria-current")).toBe(
      "page",
    );
    expect(screen.queryByRole("link", { name: "Audit" })).toBeNull();
  });

  it("renders the simpler former-employee shell", async () => {
    render(await FormerShell({ children: <div>My journey</div>, section: "Home" }));

    expect(screen.getByRole("navigation", { name: "Former employee portal" })).toBeTruthy();
    expect(screen.getByText("Aisha Khan")).toBeTruthy();
    expect(screen.queryByRole("link", { name: "Audit" })).toBeNull();
  });
});
