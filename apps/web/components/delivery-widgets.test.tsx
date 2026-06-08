import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { fixtureData } from "../lib/fixtures";
import { DeliveryTrackingPanel, ShipmentProgress } from "./delivery-widgets";

describe("delivery widgets", () => {
  it("renders horizontal shipment progress with text status labels", () => {
    render(<ShipmentProgress order={fixtureData.deliveryOrder} />);
    expect(screen.getByRole("list", { name: "Shipment progress" })).toBeTruthy();
    expect(screen.getByLabelText("Status: Out for delivery")).toBeTruthy();
  });

  it("hides internal provider tracking from the former employee view", () => {
    render(
      <DeliveryTrackingPanel
        employeeView
        events={fixtureData.deliveryEvents}
        order={fixtureData.deliveryOrder}
      />,
    );
    expect(screen.getByRole("list", { name: "Delivery progress" })).toBeTruthy();
    expect(screen.queryByText(/DEMOAWB0001/)).toBeNull();
    expect(screen.getAllByText("Proof pending").length).toBeGreaterThan(0);
  });
});
