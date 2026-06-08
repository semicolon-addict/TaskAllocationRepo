import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { storyCatalog } from "./catalog";

describe("story catalog", () => {
  it("renders every shared component story from synthetic fixtures", () => {
    for (const story of storyCatalog) {
      render(
        <section>
          <h2>{story.name}</h2>
          {story.render}
        </section>,
      );
    }

    expect(screen.getByText("StatusBadge")).toBeTruthy();
    expect(screen.getByText("ApprovalPanel")).toBeTruthy();
    expect(screen.getByText("ClassificationBadge")).toBeTruthy();
  });
});
