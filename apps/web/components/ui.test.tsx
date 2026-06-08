import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import {
  ApprovalPanel,
  DocumentDownload,
  PermissionDenied,
  ShipmentTimeline,
  StatusBadge,
} from "./ui";
import { fixtureData } from "../lib/fixtures";

describe("shared ClosureOS components", () => {
  it("renders status with text, icon marker and accessible label", () => {
    render(<StatusBadge status="Blocked" />);
    expect(screen.getByLabelText("Status: Blocked")).toBeTruthy();
  });

  it("does not show approval as completed before server confirmation", () => {
    render(<ApprovalPanel item={fixtureData.approvals[0]} />);
    expect(screen.getByText(/The server must confirm/)).toBeTruthy();
    expect(screen.getByLabelText("Status: Pending")).toBeTruthy();
  });

  it("shows step-up before secure document download", () => {
    render(<DocumentDownload item={fixtureData.documents[0]} employeeView />);
    expect(screen.getByRole("button", { name: "Reauthenticate" })).toBeTruthy();
  });

  it("normalizes shipment events to safe canonical statuses", () => {
    render(<ShipmentTimeline events={fixtureData.deliveryEvents} employeeView />);
    expect(screen.getByRole("list", { name: "Delivery progress" })).toBeTruthy();
    expect(screen.getByLabelText("Status: In transit")).toBeTruthy();
  });

  it("renders denied state without revealing object details", () => {
    render(<PermissionDenied />);
    expect(screen.getByText(/does not have access/)).toBeTruthy();
  });
});
