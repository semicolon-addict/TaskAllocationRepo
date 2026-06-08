export type StatusTone = "neutral" | "progress" | "waiting" | "success" | "blocked" | "waived";

export interface StatusBadgeProps {
  status: string;
  label?: string;
  tone: StatusTone;
  size?: "sm" | "md";
  showIcon?: boolean;
  tooltip?: string;
}

export interface CaseCardProps {
  caseNumber: string;
  employeeName: string;
  currentStage: string;
  status: string;
  ownerName?: string;
  dueAt?: string;
  blockers: number;
  href: string;
  isSelected?: boolean;
  isLoading?: boolean;
}

export interface TaskRowProps {
  taskId: string;
  title: string;
  department?: string;
  assigneeName?: string;
  status: string;
  dueAt?: string;
  blocking: boolean;
  evidenceCount: number;
  availableActions: readonly string[];
}

export interface ApprovalPanelProps {
  requestId: string;
  status: string;
  expectedVersion: number;
  readOnly: boolean;
  requiredReason: boolean;
}

export interface DocumentDownloadProps {
  documentId: string;
  title: string;
  classification: "PUBLIC" | "INTERNAL" | "CONFIDENTIAL" | "RESTRICTED";
  version: number;
  status: string;
  expiresAt?: string;
  requiresStepUp: boolean;
}

export interface ShipmentTimelineEvent {
  id: string;
  status: string;
  title: string;
  occurredAt: string;
  location?: string;
  isNew?: boolean;
}

export interface ShipmentTimelineProps {
  shipmentId?: string;
  status: string;
  events: readonly ShipmentTimelineEvent[];
  estimatedDeliveryAt?: string;
  employeeView: boolean;
}
