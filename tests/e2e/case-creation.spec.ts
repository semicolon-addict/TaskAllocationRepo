import { expect, test } from "@playwright/test";

test("internal user opens dashboard", async ({ page }) => {
  await page.goto("/internal");
  await expect(page.getByRole("heading", { name: "Internal operations dashboard" })).toBeVisible();
  await expect(page.getByText("Development fixture mode")).toBeVisible();
});

test("internal user filters case list", async ({ page }) => {
  await page.goto("/internal/cases");
  await page.getByRole("textbox", { name: "Search", exact: true }).fill("Aisha");
  await page.getByRole("button", { name: "Apply filters" }).press("Enter");
  await expect(page.getByRole("table", { name: "Authorised separation cases" })).toBeVisible();
});

test("HR user opens a case", async ({ page }) => {
  await page.goto("/internal/cases");
  await page.getByRole("link", { name: "CSE-2026-001" }).click();
  await expect(page.getByRole("heading", { level: 1, name: "Aisha Khan" })).toBeVisible();
});

test("manager sees approval conflict guidance", async ({ page }) => {
  await page.goto("/internal/approvals");
  await expect(page.getByText("Refresh before making irreversible decisions")).toBeVisible();
  await expect(page.getByText(/The server must confirm/)).toBeVisible();
});

test("former employee sees only their journey and cannot use internal navigation", async ({ page }) => {
  await page.goto("/portal/journey");
  await expect(page.getByRole("heading", { name: "My closure journey" })).toBeVisible();
  await expect(page.getByRole("navigation", { name: "Former employee portal" })).toBeVisible();
  await expect(page.getByRole("link", { name: "Audit" })).toHaveCount(0);
});

test("former employee views released documents with step-up before download", async ({ page }) => {
  await page.goto("/portal/documents");
  await expect(page.getByRole("heading", { name: "Documents" })).toBeVisible();
  await expect(page.getByRole("button", { name: "Reauthenticate" }).first()).toBeVisible();
});

test("former employee tracks delivery", async ({ page }) => {
  await page.goto("/portal/delivery");
  const deliveryProgress = page.getByRole("list", { name: "Delivery progress" });
  await expect(deliveryProgress).toBeVisible();
  await expect(deliveryProgress.getByLabel("Status: In transit")).toBeVisible();
});

test("keyboard navigation reaches primary flows", async ({ page }) => {
  await page.goto("/login");
  await page.keyboard.press("Tab");
  await expect(page.getByRole("textbox", { name: "Email registered with ClosureOS" })).toBeFocused();
});

test("reduced-motion mode keeps content visible without movement dependency", async ({ page }) => {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.goto("/portal");
  await expect(page.getByRole("heading", { name: /Welcome back/ })).toBeVisible();
  await expect(page.getByText("New").first()).toBeVisible();
});

test("registered manager email routes to the shared ERP approval workspace", async ({ page }) => {
  await page.goto("/login");
  await page
    .getByRole("textbox", { name: "Email registered with ClosureOS" })
    .fill("manager@demo-company.test");
  await page.getByLabel("Password").fill("Demo@2026!");
  await page.getByRole("button", { name: "Continue securely" }).click();
  await expect(page).toHaveURL(/\/internal\/approvals$/);
  await expect(
    page.getByLabel("Current workspace role").getByText("People Manager", { exact: true }),
  ).toBeVisible();
  await expect(page.getByRole("navigation", { name: "Internal ERP navigation" })).toBeVisible();
});

test("registered demo admin routes to the internal dashboard and role access", async ({ page }) => {
  await page.goto("/login");
  await page.getByRole("button", { name: /Demo Admin/ }).click();
  await expect(page).toHaveURL(/\/internal$/);
  await expect(page.getByRole("heading", { name: "Internal operations dashboard" })).toBeVisible();
  await page.getByRole("link", { name: "Settings" }).click();
  await expect(page.getByText("Organisation role administration")).toBeVisible();
});

test("registered former employee email routes to the former portal", async ({ page }) => {
  await page.goto("/login");
  await page
    .getByRole("textbox", { name: "Email registered with ClosureOS" })
    .fill("employee@demo-company.test");
  await page.getByLabel("Password").fill("Demo@2026!");
  await page.getByRole("button", { name: "Continue securely" }).click();
  await expect(page).toHaveURL(/\/portal$/);
  await expect(page.getByRole("navigation", { name: "Former employee portal" })).toBeVisible();
});
