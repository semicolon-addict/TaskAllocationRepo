import { render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

import { fixtureData } from "../lib/fixtures";
import {
  ActivityTimeline,
  AutomationFailureNotice,
  CaseSummaryHeader,
  CommandSearch,
  DataTable,
  EmployeeSummary,
  ErrorState,
  FilterBar,
  FixtureModeNotice,
  PageHeader,
  SecureDocumentFlow,
  SettlementSummary,
  SLAIndicator,
  StaleDataNotice,
} from "./ui";

describe("remaining shared UI components", () => {
  it("renders case summary, employee summary and SLA with stable labels", () => {
    render(
      <>
        <CaseSummaryHeader item={fixtureData.currentCase} />
        <EmployeeSummary item={fixtureData.currentCase} />
        <SLAIndicator item={fixtureData.currentCase} />
      </>,
    );
    expect(screen.getByText("Classification")).toBeTruthy();
    expect(screen.getByText("Employee summary")).toBeTruthy();
    expect(screen.getAllByText("SLA").length).toBeGreaterThan(1);
  });

  it("renders table, filters and command search with accessible controls", () => {
    render(
      <>
        <CommandSearch />
        <FilterBar />
        <DataTable cases={fixtureData.cases} />
      </>,
    );
    expect(screen.getAllByRole("search").length).toBe(2);
    expect(screen.getByRole("table", { name: "Authorised separation cases" })).toBeTruthy();
    expect(screen.getByRole("button", { name: "Apply filters" })).toBeTruthy();
  });

  it("renders operational notices and page header", () => {
    render(
      <>
        <PageHeader title="Operations" description="Review operational state." />
        <AutomationFailureNotice />
        <StaleDataNotice />
        <ErrorState title="Unable to load" detail="Try again." />
      </>,
    );
    expect(screen.getByRole("heading", { name: "Operations" })).toBeTruthy();
    expect(screen.getByRole("alert")).toBeTruthy();
    expect(screen.getAllByRole("status").length).toBeGreaterThan(0);
  });

  it("renders secure document and settlement flows", () => {
    render(
      <>
        <SecureDocumentFlow documents={fixtureData.documents} />
        <SettlementSummary />
      </>,
    );
    expect(screen.getByText(/Password reveal is separated/)).toBeTruthy();
    expect(screen.getByText("Employee-visible net amount")).toBeTruthy();
  });

  it("renders activity timeline and does not silently show fixture banner in API mode", () => {
    vi.stubEnv("NEXT_PUBLIC_DATA_MODE", "api");
    render(
      <>
        <FixtureModeNotice />
        <ActivityTimeline events={fixtureData.activity} />
      </>,
    );
    expect(screen.queryByText(/Development fixture mode/)).toBeNull();
    expect(screen.getByText("Recent activity")).toBeTruthy();
  });
});
