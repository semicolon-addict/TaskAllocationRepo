# Component Inventory and Contracts

## StatusBadge

**Props:** `status`, `label?`, `size`, `showIcon`, `tooltip?`  
**States:** default, hover when interactive, focus, disabled, loading, unknown status  
**Rules:** icon + text + semantic colour; never colour only. Unknown status renders Neutral and logs a
mapping warning.  
**Stories:** every canonical task/case/document/shipment status, long label, high contrast, dark
sidebar, reduced motion.

## CaseCard

**Props:** `caseNumber`, `employee`, `stage`, `status`, `owner`, `dueAt`, `blockers`, `progressSummary`,
`href`, `actions?`  
**States:** normal, selected, overdue, blocked, no owner, loading skeleton, permission redaction,
closed, empty metadata  
**Responsive:** card on employee/compact views; internal desktop list uses the same data in a table
row.  
**Motion:** hover elevation and 2 px translate only with motion enabled. Reduced motion uses border
emphasis with no translate.

## TaskRow

**Props:** `taskId`, `title`, `department`, `assignee`, `status`, `dueAt`, `blocking`,
`evidenceCount`, `availableActions`  
**States:** ready, in progress, waiting, submitted, returned, approved, overdue, disabled dependency,
loading, error  
**Interaction:** keyboard-selectable row with separate labelled action menu.  
**Motion:** status icon cross-fade 160 ms; reduced motion replaces instantly and announces status.

## ApprovalPanel

**Props:** `request`, `steps`, `evidence`, `decisionOptions`, `onDecide`, `readOnly`, `version`  
**States:** pending, submitting, approved, rejected, returned, conflict, expired, permission denied  
**Rules:** irreversible decision requires summary, reason where policy requires, expected row version
and confirmation. Never optimistic-complete.  
**Motion:** panel sections may expand/collapse; reduced motion changes height instantly while focus is
preserved.

## DocumentDownload

**Props:** `document`, `classification`, `version`, `releasedAt`, `protection`, `downloadPolicy`,
`onReauthenticate`, `onRequestCopy`  
**States:** unavailable, generating protected copy, ready, password reveal eligible, password already
revealed, expired, superseded, revoked, denied, error  
**Rules:** show classification, version, security notice and expiry. Never render a raw object URL in
the DOM before authorization.  
**Motion:** progress uses opacity only. Reduced motion uses static status text and no indeterminate
shimmer.

## ShipmentTimeline

**Props:** `shipment`, `canonicalStatus`, `events`, `estimatedDelivery`, `proof`, `issue`,
`employeeView`  
**States:** no shipment, pending pickup, in transit, attempt, delayed, delivered, returned, lost,
unknown provider status, loading/error  
**Rules:** chronological details plus a concise high-level progress indicator. Current and terminal
states use icon + text. Provider raw status may appear only to internal staff.  
**Motion:** newly arrived event fades/highlights for 240 ms; reduced motion adds a static “New” marker.

## JourneyStepper

**Props:** `steps`, `currentStep`, `completedSteps`, `blockedStep`, `orientation`  
**States:** future, current, complete, blocked, waived, cancelled  
**Motion:** connector fill 240 ms; reduced motion instantly updates and announces current step.

## DataTable

**Props:** typed columns, rows, sorting, filters, pagination/cursor, selection, density, rowActions  
**States:** loading, empty, error, partial data, stale data, no permission, selection  
**Rules:** virtualise only when measured; preserve semantic table and keyboard operation.

## EvidenceUploader

**Props:** accepted types, max size, classification, required count, scan status, existing evidence  
**States:** idle, uploading, scanning, verified, rejected, virus detected, network failure  
**Rules:** content-based file validation, no executable preview, explicit scan state.

## ExceptionCard

**Props:** type, severity, owner, employee visibility, due date, required resolution, evidence,
available actions  
**States:** open, remediation, overdue, resolved, waived, cancelled.

## Shared utility components

Button, IconButton, Input, Textarea, Select, Checkbox, Radio, Switch, Badge, Avatar, Tooltip, Dialog,
Drawer, Tabs, Skeleton, Spinner, EmptyState, ErrorState, PermissionDenied, StaleDataNotice,
ConfirmationDialog, Toast, FilterBar and CommandSearch.
