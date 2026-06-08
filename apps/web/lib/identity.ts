export type PrincipalKind = "internal" | "former";

export type InternalRole =
  | "demo_admin"
  | "hr_case_officer"
  | "manager"
  | "finance"
  | "technical_admin";

export type WorkspaceRole = InternalRole | "former_employee";

export interface WorkspaceIdentity {
  key: string;
  email: string;
  displayName: string;
  role: WorkspaceRole;
  roleLabel: string;
  principalKind: PrincipalKind;
  organisationName: string;
  destination: string;
  capabilities: readonly string[];
  allowedSections: readonly string[];
  demoPassword: string;
}

export interface LoginResolution {
  identity: WorkspaceIdentity;
  redirectTo: string;
}

export const FIXTURE_IDENTITY_COOKIE = "closureos_fixture_identity";
export const DEMO_FIXTURE_PASSWORD = "Demo@2026!";
export const DEFAULT_INTERNAL_IDENTITY_KEY = "admin";
export const DEFAULT_FORMER_IDENTITY_KEY = "former";

export const fixtureIdentities: readonly WorkspaceIdentity[] = [
  {
    key: "admin",
    email: "demo.admin@demo-company.test",
    displayName: "Demo Admin",
    role: "demo_admin",
    roleLabel: "Demo Admin",
    principalKind: "internal",
    organisationName: "Demo Company Pvt Ltd",
    destination: "/internal",
    capabilities: [
      "Administer demo roles",
      "Review compliance operations",
      "Track delivery exceptions",
    ],
    allowedSections: [
      "Dashboard",
      "Cases",
      "Tasks",
      "Approvals",
      "Exceptions",
      "Documents",
      "Deliveries",
      "Audit",
      "Settings",
    ],
    demoPassword: DEMO_FIXTURE_PASSWORD,
  },
  {
    key: "hr",
    email: "hr@demo-company.test",
    displayName: "Neha Verma",
    role: "hr_case_officer",
    roleLabel: "HR Case Officer",
    principalKind: "internal",
    organisationName: "Demo Company Pvt Ltd",
    destination: "/internal",
    capabilities: ["Create cases", "Coordinate clearances", "Resolve exceptions"],
    allowedSections: [
      "Dashboard",
      "Cases",
      "Tasks",
      "Approvals",
      "Exceptions",
      "Documents",
      "Deliveries",
      "Audit",
    ],
    demoPassword: DEMO_FIXTURE_PASSWORD,
  },
  {
    key: "manager",
    email: "manager@demo-company.test",
    displayName: "Rohan Mehta",
    role: "manager",
    roleLabel: "People Manager",
    principalKind: "internal",
    organisationName: "Demo Company Pvt Ltd",
    destination: "/internal/approvals",
    capabilities: ["Decide assigned approvals", "Assign team clearance owner", "Review evidence"],
    allowedSections: ["Dashboard", "Cases", "Tasks", "Approvals", "Settings"],
    demoPassword: DEMO_FIXTURE_PASSWORD,
  },
  {
    key: "finance",
    email: "finance@demo-company.test",
    displayName: "Priya Nair",
    role: "finance",
    roleLabel: "Finance Operations",
    principalKind: "internal",
    organisationName: "Demo Company Pvt Ltd",
    destination: "/internal/exceptions",
    capabilities: [
      "Review settlement blockers",
      "Attach payment evidence",
      "Resolve finance exceptions",
    ],
    allowedSections: ["Dashboard", "Cases", "Tasks", "Exceptions", "Audit"],
    demoPassword: DEMO_FIXTURE_PASSWORD,
  },
  {
    key: "former",
    email: "employee@demo-company.test",
    displayName: "Aisha Khan",
    role: "former_employee",
    roleLabel: "Former Employee",
    principalKind: "former",
    organisationName: "Demo Company Pvt Ltd",
    destination: "/portal",
    capabilities: ["View own journey", "Complete own tasks", "Download released documents"],
    allowedSections: ["Home", "Journey", "Tasks", "Documents", "Settlement", "Delivery", "Support"],
    demoPassword: DEMO_FIXTURE_PASSWORD,
  },
];

export function normalizeEmail(email: string): string {
  return email.trim().toLowerCase();
}

export function findIdentityByEmail(email: string): WorkspaceIdentity | undefined {
  const normalized = normalizeEmail(email);
  return fixtureIdentities.find((identity) => identity.email === normalized);
}

export function resolveFixtureLogin(email: string, password: string): LoginResolution | undefined {
  const identity = findIdentityByEmail(email);
  if (!identity || password !== identity.demoPassword) {
    return undefined;
  }
  return { identity, redirectTo: identity.destination };
}

export function findIdentityByKey(key: string | undefined): WorkspaceIdentity {
  return (
    fixtureIdentities.find((identity) => identity.key === key) ??
    fixtureIdentities.find((identity) => identity.key === DEFAULT_INTERNAL_IDENTITY_KEY) ??
    fixtureIdentities[0]
  );
}

export function canAccessSection(identity: WorkspaceIdentity, section: string): boolean {
  return identity.allowedSections.includes(section);
}

export function canManageRoles(identity: WorkspaceIdentity): boolean {
  return (
    identity.role === "demo_admin" ||
    identity.role === "technical_admin" ||
    identity.role === "manager"
  );
}

export function roleAssignmentScope(identity: WorkspaceIdentity): string {
  if (identity.role === "demo_admin" || identity.role === "technical_admin") {
    return "Organisation role administration";
  }
  if (identity.role === "manager") {
    return "Team clearance-owner assignment";
  }
  return "No role-assignment permission";
}
