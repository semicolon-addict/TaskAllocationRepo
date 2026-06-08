import { describe, expect, it } from "vitest";

import {
  DEMO_FIXTURE_PASSWORD,
  canAccessSection,
  canManageRoles,
  findIdentityByEmail,
  findIdentityByKey,
  resolveFixtureLogin,
  roleAssignmentScope,
} from "./identity";

describe("workspace identity fixtures", () => {
  it("resolves registered emails without trusting case", () => {
    const identity = findIdentityByEmail(" Manager@Demo-Company.Test ");
    expect(identity?.destination).toBe("/internal/approvals");
    expect(identity?.roleLabel).toBe("People Manager");
  });

  it("routes former employees to the simpler portal", () => {
    const identity = findIdentityByEmail("employee@demo-company.test");
    expect(identity?.principalKind).toBe("former");
    expect(identity?.destination).toBe("/portal");
  });

  it("requires the demo password before resolving fixture login", () => {
    expect(resolveFixtureLogin("demo.admin@demo-company.test", "wrong")).toBeUndefined();
    expect(
      resolveFixtureLogin("demo.admin@demo-company.test", DEMO_FIXTURE_PASSWORD),
    ).toMatchObject({
      redirectTo: "/internal",
    });
  });

  it("scopes internal navigation by role", () => {
    const manager = findIdentityByKey("manager");
    const admin = findIdentityByKey("admin");
    expect(canAccessSection(manager, "Approvals")).toBe(true);
    expect(canAccessSection(manager, "Audit")).toBe(false);
    expect(canAccessSection(admin, "Settings")).toBe(true);
  });

  it("limits role assignment scope by role", () => {
    const manager = findIdentityByKey("manager");
    const hr = findIdentityByKey("hr");
    expect(canManageRoles(manager)).toBe(true);
    expect(roleAssignmentScope(manager)).toContain("Team");
    expect(canManageRoles(hr)).toBe(false);
  });
});
