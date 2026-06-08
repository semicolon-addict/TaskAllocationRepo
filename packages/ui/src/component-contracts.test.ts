import { describe, expect, it } from "vitest";
import type { StatusBadgeProps } from "./component-contracts";

describe("StatusBadge contract", () => {
  it("requires a textual status and semantic tone", () => {
    const props: StatusBadgeProps = {
      status: "APPROVED",
      tone: "success",
      showIcon: true,
    };
    expect(props.status).toBe("APPROVED");
    expect(props.tone).toBe("success");
  });
});
