import { createIdempotencyKey } from "./status";
import { resolveFixtureLogin, type LoginResolution } from "./identity";
import type { ClosureCase, PortalData } from "./types";
import { fixtureData } from "./fixtures";

export type DataMode = "api" | "fixtures";

export interface ProblemDetail {
  type: string;
  title: string;
  status: number;
  code: string;
  detail: string;
  request_id: string;
  field_errors: readonly { field: string; message: string }[];
}

export class ApiProblem extends Error {
  constructor(readonly problem: ProblemDetail) {
    super(problem.detail);
  }
}

export function dataMode(): DataMode {
  if (process.env.NEXT_PUBLIC_DATA_MODE === "api") {
    return "api";
  }
  if (process.env.NEXT_PUBLIC_DATA_MODE === "fixtures") {
    return "fixtures";
  }
  return process.env.NODE_ENV === "production" ? "api" : "fixtures";
}

export async function fetchJson<T>(
  path: string,
  options: RequestInit & { retryRead?: boolean } = {},
): Promise<T> {
  const requestId = globalThis.crypto?.randomUUID?.() ?? `${Date.now()}`;
  const response = await fetch(path, {
    ...options,
    headers: {
      Accept: "application/json",
      "X-Request-ID": requestId,
      ...options.headers,
    },
  });
  if (!response.ok) {
    const body = (await response.json().catch(() => null)) as ProblemDetail | null;
    throw new ApiProblem(
      body ?? {
        type: "about:blank",
        title: "Request failed",
        status: response.status,
        code: "REQUEST_FAILED",
        detail: "The request could not be completed.",
        request_id: requestId,
        field_errors: [],
      },
    );
  }
  return (await response.json()) as T;
}

export async function loadPortalData(): Promise<PortalData> {
  if (dataMode() === "fixtures") {
    return fixtureData;
  }
  return {
    ...fixtureData,
    metrics: [],
    cases: [],
    tasks: [],
    approvals: [],
    documents: [],
    exceptions: [],
    deliveryEvents: [],
    activity: [],
  };
}

export async function loadCase(caseNumber: string): Promise<ClosureCase | undefined> {
  const data = await loadPortalData();
  return data.cases.find((item) => item.caseNumber === caseNumber);
}

export function approvalHeaders(): HeadersInit {
  return { "Idempotency-Key": createIdempotencyKey("approval.decide") };
}

export async function resolveLoginDestination(
  email: string,
  password: string,
): Promise<LoginResolution> {
  if (dataMode() === "fixtures") {
    const resolution = resolveFixtureLogin(email, password);
    if (!resolution) {
      throw new Error("Use a registered demo email and the development demo password.");
    }
    return resolution;
  }

  return fetchJson<LoginResolution>("/api/v1/auth/login-discovery", {
    method: "POST",
    body: JSON.stringify({ email, password }),
    headers: { "Content-Type": "application/json" },
  });
}
