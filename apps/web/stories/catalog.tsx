import {
  ApprovalPanel,
  CaseCard,
  ClassificationBadge,
  ConfirmationDialog,
  DocumentDownload,
  EmptyState,
  ErrorState,
  EvidenceUploader,
  ExceptionCard,
  JourneyStepper,
  MetricCard,
  PermissionDenied,
  ShipmentTimeline,
  StaleDataNotice,
  StatusBadge,
  TaskRow,
} from "../components/ui";
import { fixtureData } from "../lib/fixtures";

export const storyCatalog = [
  {
    name: "StatusBadge",
    states: [
      "Default",
      "Loading",
      "Empty",
      "Error",
      "PermissionDenied",
      "LongContent",
      "KeyboardFocus",
      "HighContrast",
      "ReducedMotion",
      "Mobile",
    ],
    render: <StatusBadge status="In progress" label="In progress" />,
  },
  {
    name: "CaseCard",
    states: ["Default", "Loading", "LongContent", "ReducedMotion", "Mobile"],
    render: <CaseCard item={fixtureData.cases[0]} />,
  },
  {
    name: "TaskRow",
    states: ["Default", "Error", "LongContent", "ReducedMotion", "Mobile"],
    render: <TaskRow item={fixtureData.tasks[0]} />,
  },
  {
    name: "ApprovalPanel",
    states: ["Default", "Conflict", "PermissionDenied", "ReducedMotion"],
    render: <ApprovalPanel item={fixtureData.approvals[0]} />,
  },
  {
    name: "DocumentDownload",
    states: ["Default", "StepUpRequired", "Error", "ReducedMotion"],
    render: <DocumentDownload item={fixtureData.documents[0]} employeeView />,
  },
  {
    name: "ShipmentTimeline",
    states: ["Default", "Empty", "ReducedMotion", "Mobile"],
    render: <ShipmentTimeline events={fixtureData.deliveryEvents} employeeView />,
  },
  {
    name: "JourneyStepper",
    states: ["Default", "ReducedMotion", "Mobile"],
    render: <JourneyStepper />,
  },
  {
    name: "EvidenceUploader",
    states: ["Default", "Error", "KeyboardFocus"],
    render: <EvidenceUploader />,
  },
  {
    name: "ExceptionCard",
    states: ["Default", "PermissionDenied"],
    render: <ExceptionCard item={fixtureData.exceptions[0]} />,
  },
  {
    name: "EmptyState",
    states: ["Empty"],
    render: <EmptyState title="No work" detail="Nothing needs action." />,
  },
  {
    name: "ErrorState",
    states: ["Error"],
    render: <ErrorState title="Unable to load" detail="Retry after refreshing." />,
  },
  { name: "PermissionDenied", states: ["PermissionDenied"], render: <PermissionDenied /> },
  { name: "StaleDataNotice", states: ["Stale"], render: <StaleDataNotice /> },
  {
    name: "ConfirmationDialog",
    states: ["KeyboardFocus", "ReducedMotion"],
    render: <ConfirmationDialog />,
  },
  {
    name: "MetricCard",
    states: ["Default", "LongContent"],
    render: <MetricCard metric={fixtureData.metrics[0]} />,
  },
  {
    name: "ClassificationBadge",
    states: ["Default"],
    render: <ClassificationBadge value="Confidential" />,
  },
];
