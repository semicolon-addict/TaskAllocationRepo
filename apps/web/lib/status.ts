export type StatusTone = "neutral" | "progress" | "waiting" | "success" | "blocked" | "waived";

export type PortalKind = "internal" | "former";

export function statusTone(status: string): StatusTone {
  const normalized = status.toLowerCase();
  if (
    ["completed", "approved", "released", "delivered", "verified", "closed"].includes(normalized)
  ) {
    return "success";
  }
  if (
    ["in progress", "active", "submitted", "out for delivery", "in transit"].includes(normalized)
  ) {
    return "progress";
  }
  if (["waiting", "pending", "step-up required", "review"].includes(normalized)) {
    return "waiting";
  }
  if (["blocked", "overdue", "failed", "rejected", "revoked"].includes(normalized)) {
    return "blocked";
  }
  if (["waived", "returned"].includes(normalized)) {
    return "waived";
  }
  return "neutral";
}

export function formatDate(value: string): string {
  return new Intl.DateTimeFormat("en", { day: "2-digit", month: "short", year: "numeric" }).format(
    new Date(value),
  );
}

export function formatMoney(value: number): string {
  return new Intl.NumberFormat("en-IN", {
    currency: "INR",
    maximumFractionDigits: 0,
    style: "currency",
  }).format(value);
}

export function createIdempotencyKey(scope: string): string {
  const random = globalThis.crypto?.randomUUID?.() ?? `${Date.now()}-${Math.random()}`;
  return `${scope}:${random}`;
}
