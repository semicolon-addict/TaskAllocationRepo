export interface Metric {
  label: string;
  value: string;
  detail: string;
  status: string;
}

export interface ClosureCase {
  caseId: string;
  caseNumber: string;
  employeeName: string;
  employeeRole: string;
  department: string;
  separationType: string;
  currentStage: string;
  status: string;
  owner: string;
  blockers: number;
  dueDate: string;
  lastUpdated: string;
  sla: string;
  classification: "Internal" | "Confidential" | "Restricted";
  rowVersion: number;
}

export interface TaskItem {
  id: string;
  title: string;
  department: string;
  assignee: string;
  status: string;
  dueDate: string;
  blocking: boolean;
  evidenceCount: number;
}

export interface ApprovalRequest {
  id: string;
  caseNumber: string;
  employeeName: string;
  summary: string;
  status: string;
  requiredReason: boolean;
  rowVersion: number;
  evidence: string[];
  previousDecisions: string[];
}

export interface DocumentItem {
  id: string;
  title: string;
  classification: "Public" | "Internal" | "Confidential" | "Restricted";
  templateVersion: string;
  documentVersion: string;
  status: string;
  releaseDate?: string;
  expiry?: string;
  requiresStepUp?: boolean;
}

export interface TimelineEvent {
  id: string;
  title: string;
  status: string;
  occurredAt: string;
  detail: string;
  isNew?: boolean;
}

export interface DeliveryProgressStep {
  id: string;
  label: string;
  status: string;
  detail: string;
}

export interface DeliveryOrder {
  orderNumber: string;
  caseNumber: string;
  provider: string;
  awb: string;
  recipientName: string;
  maskedPhone: string;
  maskedAddress: string;
  postalCode: string;
  currentStatus: string;
  statusDetail: string;
  expectedDelivery: string;
  lastUpdated: string;
  packageSeal: string;
  serviceLevel: string;
  proofStatus: string;
  progress: DeliveryProgressStep[];
}

export interface ExceptionItem {
  id: string;
  severity: string;
  type: string;
  owner: string;
  employeeVisible: boolean;
  status: string;
  dueDate: string;
  requiredResolution: string;
}

export interface PortalData {
  currentCase: ClosureCase;
  metrics: Metric[];
  cases: ClosureCase[];
  tasks: TaskItem[];
  approvals: ApprovalRequest[];
  documents: DocumentItem[];
  exceptions: ExceptionItem[];
  deliveryOrder: DeliveryOrder;
  deliveryEvents: TimelineEvent[];
  activity: TimelineEvent[];
}
