import { describe, expect, it, vi } from "vitest";

import { ApiProblem, fetchJson, loadPortalData, resolveLoginDestination } from "./api";
import { DEMO_FIXTURE_PASSWORD } from "./identity";

describe("api client", () => {
  it("maps problem details into ApiProblem", async () => {
    vi.stubGlobal(
      "fetch",
      vi.fn(async () => ({
        ok: false,
        status: 409,
        json: async () => ({
          type: "https://errors.closureos.example/conflict",
          title: "Conflict",
          status: 409,
          code: "CONFLICT",
          detail: "Refresh before retrying.",
          request_id: "req-1",
          field_errors: [],
        }),
      })),
    );

    await expect(fetchJson("/api/v1/cases/case-1")).rejects.toBeInstanceOf(ApiProblem);
  });

  it("uses explicit fixture mode only when configured", async () => {
    vi.stubEnv("NEXT_PUBLIC_DATA_MODE", "fixtures");
    const data = await loadPortalData();
    expect(data.currentCase.caseNumber).toBe("CSE-2026-001");
  });

  it("resolves fixture login destinations by registered email", async () => {
    vi.stubEnv("NEXT_PUBLIC_DATA_MODE", "fixtures");
    await expect(
      resolveLoginDestination("demo.admin@demo-company.test", DEMO_FIXTURE_PASSWORD),
    ).resolves.toMatchObject({ redirectTo: "/internal" });
  });
});
