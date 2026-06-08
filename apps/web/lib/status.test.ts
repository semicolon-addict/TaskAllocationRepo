import { describe, expect, it, vi } from "vitest";

import { createIdempotencyKey, formatMoney, statusTone } from "./status";

describe("status helpers", () => {
  it("maps canonical statuses to semantic tones", () => {
    expect(statusTone("In progress")).toBe("progress");
    expect(statusTone("Overdue")).toBe("blocked");
    expect(statusTone("Released")).toBe("success");
    expect(statusTone("Returned")).toBe("waived");
  });

  it("formats employee-visible money without frontend calculation", () => {
    expect(formatMoney(124850)).toContain("1,24,850");
  });

  it("creates scoped idempotency keys", () => {
    vi.spyOn(globalThis.crypto, "randomUUID").mockReturnValue("uuid-1");
    expect(createIdempotencyKey("approval.decide")).toBe("approval.decide:uuid-1");
  });
});
