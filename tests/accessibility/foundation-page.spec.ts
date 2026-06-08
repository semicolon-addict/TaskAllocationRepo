import AxeBuilder from "@axe-core/playwright";
import { expect, test } from "@playwright/test";

test("foundation page has no serious or critical axe violations", async ({ page }) => {
  await page.goto("/internal");
  const results = await new AxeBuilder({ page }).analyze();
  const blocking = results.violations.filter(
    (item) => item.impact === "serious" || item.impact === "critical",
  );
  expect(blocking).toEqual([]);
});

test("former employee portal has no serious or critical axe violations", async ({ page }) => {
  await page.goto("/portal");
  const results = await new AxeBuilder({ page }).analyze();
  const blocking = results.violations.filter(
    (item) => item.impact === "serious" || item.impact === "critical",
  );
  expect(blocking).toEqual([]);
});
