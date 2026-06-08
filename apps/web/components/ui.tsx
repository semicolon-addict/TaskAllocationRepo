import Link from "next/link";
import type { ReactNode } from "react";

import { dataMode } from "../lib/api";
import { formatDate, formatMoney, statusTone } from "../lib/status";
import type {
  ApprovalRequest,
  ClosureCase,
  DocumentItem,
  ExceptionItem,
  Metric,
  TaskItem,
  TimelineEvent,
} from "../lib/types";

export function FixtureModeNotice() {
  if (dataMode() !== "fixtures") {
    return null;
  }
  return (
    <div className="fixture-banner" role="status">
      Development fixture mode. Data is synthetic and not production-complete.
    </div>
  );
}

export function StatusBadge({ status, label = status }: { status: string; label?: string }) {
  return (
    <span className={`status status-${statusTone(status)}`} aria-label={`Status: ${label}`}>
      <span aria-hidden="true" className="status-dot" />
      {label}
    </span>
  );
}

export function ClassificationBadge({
  value,
}: {
  value: ClosureCase["classification"] | DocumentItem["classification"];
}) {
  return <span className="classification">{value}</span>;
}

export function EmptyState({ title, detail }: { title: string; detail: string }) {
  return (
    <section className="state state-empty" aria-labelledby="empty-title">
      <h2 id="empty-title">{title}</h2>
      <p>{detail}</p>
    </section>
  );
}

export function ErrorState({ title, detail }: { title: string; detail: string }) {
  return (
    <section className="state state-error" role="alert" aria-labelledby="error-title">
      <h2 id="error-title">{title}</h2>
      <p>{detail}</p>
    </section>
  );
}

export function PermissionDenied() {
  return (
    <section className="state state-denied" role="alert">
      <h1>Access denied</h1>
      <p>
        Your account does not have access to this workspace. Request access from your ClosureOS
        administrator.
      </p>
    </section>
  );
}

export function StaleDataNotice() {
  return (
    <div className="notice notice-stale" role="status">
      This view may be stale. Refresh before making irreversible decisions.
    </div>
  );
}

export function MetricCard({ metric }: { metric: Metric }) {
  return (
    <article className="metric-card">
      <div>
        <p>{metric.label}</p>
        <strong>{metric.value}</strong>
      </div>
      <StatusBadge status={metric.status} />
      <span>{metric.detail}</span>
    </article>
  );
}

export function AutomationFailureNotice() {
  return (
    <section className="notice notice-blocked" aria-labelledby="automation-title">
      <h2 id="automation-title">Failed automation needs review</h2>
      <p>
        Four committed jobs failed after retry exhaustion. External effects remain visible for
        manual recovery.
      </p>
      <Link className="button secondary" href="/internal/exceptions">
        Review failures
      </Link>
    </section>
  );
}

export function CaseSummaryHeader({ item }: { item: ClosureCase }) {
  return (
    <header className="case-header">
      <div>
        <p className="eyebrow">{item.caseNumber}</p>
        <h1>{item.employeeName}</h1>
        <p>{item.employeeRole}</p>
      </div>
      <dl className="summary-grid">
        <div>
          <dt>Stage</dt>
          <dd>{item.currentStage}</dd>
        </div>
        <div>
          <dt>Status</dt>
          <dd>
            <StatusBadge status={item.status} />
          </dd>
        </div>
        <div>
          <dt>Owner</dt>
          <dd>{item.owner}</dd>
        </div>
        <div>
          <dt>SLA</dt>
          <dd className="tabular">{item.sla}</dd>
        </div>
        <div>
          <dt>Classification</dt>
          <dd>
            <ClassificationBadge value={item.classification} />
          </dd>
        </div>
      </dl>
    </header>
  );
}

export function EmployeeSummary({ item }: { item: ClosureCase }) {
  return (
    <section className="panel">
      <h2>Employee summary</h2>
      <dl className="detail-list">
        <div>
          <dt>Employee</dt>
          <dd>{item.employeeName}</dd>
        </div>
        <div>
          <dt>Department</dt>
          <dd>{item.department}</dd>
        </div>
        <div>
          <dt>Separation type</dt>
          <dd>{item.separationType}</dd>
        </div>
        <div>
          <dt>Last working day</dt>
          <dd>{formatDate(item.dueDate)}</dd>
        </div>
      </dl>
    </section>
  );
}

export function SLAIndicator({ item }: { item: ClosureCase }) {
  return (
    <section className="panel">
      <h2>SLA</h2>
      <p className="large-number tabular">{item.sla}</p>
      <p>
        {item.blockers} active blocker{item.blockers === 1 ? "" : "s"}.
      </p>
    </section>
  );
}

export function CaseCard({ item }: { item: ClosureCase }) {
  return (
    <Link className="case-card" href={`/internal/cases/${item.caseNumber}`}>
      <span>
        <strong>{item.caseNumber}</strong>
        <small>{item.employeeName}</small>
      </span>
      <span>{item.currentStage}</span>
      <StatusBadge status={item.status} />
    </Link>
  );
}

export function FilterBar() {
  return (
    <form className="filter-bar" role="search">
      <label>
        <span>Search</span>
        <input name="q" placeholder="Search cases, employees or tasks" />
      </label>
      <label>
        <span>Status</span>
        <select name="status" defaultValue="">
          <option value="">All statuses</option>
          <option>In progress</option>
          <option>Waiting</option>
          <option>Blocked</option>
        </select>
      </label>
      <label>
        <span>Department</span>
        <select name="department" defaultValue="">
          <option value="">All departments</option>
          <option>Product</option>
          <option>Engineering</option>
          <option>Security</option>
        </select>
      </label>
      <button className="button secondary" type="submit">
        Apply filters
      </button>
    </form>
  );
}

export function DataTable({ cases }: { cases: ClosureCase[] }) {
  return (
    <div className="table-wrap">
      <table>
        <caption>Authorised separation cases</caption>
        <thead>
          <tr>
            <th>Case number</th>
            <th>Employee</th>
            <th>Department</th>
            <th>Stage</th>
            <th>Status</th>
            <th>Owner</th>
            <th>Blockers</th>
            <th>Due date</th>
            <th>Last updated</th>
          </tr>
        </thead>
        <tbody>
          {cases.map((item) => (
            <tr key={item.caseId}>
              <td>
                <Link href={`/internal/cases/${item.caseNumber}`}>{item.caseNumber}</Link>
              </td>
              <td>{item.employeeName}</td>
              <td>{item.department}</td>
              <td>{item.currentStage}</td>
              <td>
                <StatusBadge status={item.status} />
              </td>
              <td>{item.owner}</td>
              <td className="tabular">{item.blockers}</td>
              <td>{formatDate(item.dueDate)}</td>
              <td>{formatDate(item.lastUpdated)}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export function TaskRow({ item }: { item: TaskItem }) {
  return (
    <li className="queue-row">
      <div>
        <strong>{item.title}</strong>
        <span>
          {item.department} · {item.assignee}
        </span>
      </div>
      <StatusBadge status={item.status} />
      <span className="tabular">Due {formatDate(item.dueDate)}</span>
      <span>{item.evidenceCount} evidence</span>
      {item.blocking ? (
        <span className="pill danger">Blocking</span>
      ) : (
        <span className="pill">Non-blocking</span>
      )}
    </li>
  );
}

export function ApprovalPanel({ item }: { item: ApprovalRequest }) {
  return (
    <article className="approval-panel">
      <header>
        <div>
          <p className="eyebrow">{item.caseNumber}</p>
          <h2>{item.employeeName}</h2>
          <p>{item.summary}</p>
        </div>
        <StatusBadge status={item.status} />
      </header>
      <section>
        <h3>Evidence</h3>
        <ul>
          {item.evidence.map((entry) => (
            <li key={entry}>{entry}</li>
          ))}
        </ul>
      </section>
      <form className="decision-form">
        <label>
          <span>Decision reason {item.requiredReason ? "" : "(optional)"}</span>
          <textarea name="reason" rows={3} />
        </label>
        <div className="button-row">
          <button className="button" type="button">
            Approve
          </button>
          <button className="button secondary" type="button">
            Return
          </button>
          <button className="button danger" type="button">
            Reject
          </button>
        </div>
        <p className="form-note">
          Uses row version {item.rowVersion}. The server must confirm before status changes.
        </p>
      </form>
    </article>
  );
}

export function DocumentDownload({
  item,
  employeeView = false,
}: {
  item: DocumentItem;
  employeeView?: boolean;
}) {
  return (
    <article className="document-card">
      <div>
        <h3>{item.title}</h3>
        <p>
          Template {item.templateVersion} · Version {item.documentVersion}
        </p>
      </div>
      <ClassificationBadge value={item.classification} />
      <StatusBadge status={item.status} />
      {item.expiry ? <p>Expires {formatDate(item.expiry)}</p> : <p>Not released yet</p>}
      {item.requiresStepUp ? (
        <button className="button secondary" type="button">
          {employeeView ? "Reauthenticate" : "Protected copy"}
        </button>
      ) : (
        <button className="button" disabled type="button">
          Download unavailable
        </button>
      )}
    </article>
  );
}

export function ShipmentTimeline({
  events,
  employeeView = false,
}: {
  events: TimelineEvent[];
  employeeView?: boolean;
}) {
  return (
    <ol className="timeline" aria-label={employeeView ? "Delivery progress" : "Shipment timeline"}>
      {events.map((event) => (
        <li key={event.id}>
          <StatusBadge status={event.status} />
          <div>
            <strong>{event.title}</strong>
            {event.isNew ? <span className="new-marker">New</span> : null}
            <p>{event.detail}</p>
            <time dateTime={event.occurredAt}>{formatDate(event.occurredAt)}</time>
          </div>
        </li>
      ))}
    </ol>
  );
}

export function JourneyStepper({ current = 2 }: { current?: number }) {
  const steps = ["Exit confirmed", "Clearances", "Settlement", "Documents", "Delivery", "Closed"];
  return (
    <ol className="journey" aria-label="Closure journey">
      {steps.map((step, index) => {
        const position = index + 1;
        const status =
          position < current ? "Completed" : position === current ? "In progress" : "Pending";
        return (
          <li key={step} aria-current={position === current ? "step" : undefined}>
            <span className={`step step-${statusTone(status)}`}>{position}</span>
            <strong>{step}</strong>
            <StatusBadge status={status} />
          </li>
        );
      })}
    </ol>
  );
}

export function EvidenceUploader() {
  return (
    <form className="uploader">
      <label>
        <span>Upload evidence</span>
        <input type="file" />
      </label>
      <p>Accepted: PDF, PNG or JPG. Files are scanned before review.</p>
      <button className="button secondary" type="button">
        Submit evidence
      </button>
    </form>
  );
}

export function ExceptionCard({ item }: { item: ExceptionItem }) {
  return (
    <article className="exception-card">
      <header>
        <h3>{item.type}</h3>
        <StatusBadge status={item.status} />
      </header>
      <p>{item.requiredResolution}</p>
      <dl className="detail-list">
        <div>
          <dt>Severity</dt>
          <dd>{item.severity}</dd>
        </div>
        <div>
          <dt>Owner</dt>
          <dd>{item.owner}</dd>
        </div>
        <div>
          <dt>Employee visibility</dt>
          <dd>{item.employeeVisible ? "Visible" : "Internal only"}</dd>
        </div>
      </dl>
    </article>
  );
}

export function ActivityTimeline({ events }: { events: TimelineEvent[] }) {
  return (
    <section className="panel">
      <h2>Recent activity</h2>
      <ShipmentTimeline events={events} />
    </section>
  );
}

export function ConfirmationDialog() {
  return (
    <section className="dialog-preview" aria-labelledby="confirm-title">
      <h2 id="confirm-title">Confirmation required</h2>
      <p>Irreversible decisions require a final review before submission.</p>
      <div className="button-row">
        <button className="button" type="button">
          Confirm
        </button>
        <button className="button secondary" type="button">
          Cancel
        </button>
      </div>
    </section>
  );
}

export function CommandSearch() {
  return (
    <form className="command-search" role="search">
      <label>
        <span className="sr-only">Command search</span>
        <input placeholder="Search employees or actions" />
      </label>
    </form>
  );
}

export function SecureDocumentFlow({ documents }: { documents: DocumentItem[] }) {
  return (
    <section className="grid two">
      {documents.map((item) => (
        <DocumentDownload key={item.id} item={item} employeeView />
      ))}
      <div className="notice">
        Password reveal is separated from download. Step-up authentication is required first.
      </div>
    </section>
  );
}

export function SettlementSummary() {
  return (
    <section className="panel">
      <h2>Settlement</h2>
      <dl className="detail-list">
        <div>
          <dt>State</dt>
          <dd>
            <StatusBadge status="In progress" />
          </dd>
        </div>
        <div>
          <dt>Calculation date</dt>
          <dd>05 Jun 2026</dd>
        </div>
        <div>
          <dt>Employee-visible net amount</dt>
          <dd className="tabular">{formatMoney(124850)}</dd>
        </div>
      </dl>
    </section>
  );
}

export function PageHeader({
  title,
  description,
  action,
}: {
  title: string;
  description: string;
  action?: ReactNode;
}) {
  return (
    <header className="page-header">
      <div>
        <h1>{title}</h1>
        <p>{description}</p>
      </div>
      {action}
    </header>
  );
}
