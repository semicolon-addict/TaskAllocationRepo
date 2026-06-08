import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { fixtureData } from "../lib/fixtures";
import { OperationsQueue, PriorityTaskList } from "./dashboard-widgets";

describe("dashboard widgets", () => {
  it("renders the demo company operations queue as a semantic table", () => {
    render(<OperationsQueue cases={fixtureData.cases} />);
    expect(screen.getByRole("table", { name: "Demo company exit case queue" })).toBeTruthy();
    expect(screen.getByRole("list", { name: /Exit actions for CSE-2026-001/ })).toBeTruthy();
  });

  it("renders priority tasks with accessible status badges", () => {
    render(<PriorityTaskList tasks={fixtureData.tasks} />);
    expect(screen.getByRole("heading", { name: "Priority tasks" })).toBeTruthy();
    expect(screen.getByLabelText("Status: Returned")).toBeTruthy();
  });
});
