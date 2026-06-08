import Link from "next/link";

import { formatDate } from "../lib/status";
import type { ClosureCase, TaskItem, TimelineEvent } from "../lib/types";
import { StatusBadge } from "./ui";

function actionStatusFor(index: number, item: ClosureCase): string {
  if (item.status === "Blocked" && index === 2) {
    return "Blocked";
  }
  if (item.status === "Waiting" && index > 0) {
    return "Waiting";
  }
  return index === 0 ? "Completed" : "In progress";
}

export function CaseStageTabs({ cases }: { cases: ClosureCase[] }) {
  const underReview = cases.filter((item) => item.status === "Waiting").length;
  const inProgress = cases.filter((item) => item.status === "In progress").length;
  const blocked = cases.filter((item) => item.status === "Blocked").length;
  const stages = [
    { label: "Under review", detail: "Resignations and terminations", count: underReview },
    {
      label: "Exits in progress",
      detail: "Employees whose exit request is approved",
      count: inProgress,
    },
    {
      label: "Exited employees",
      detail: "Employees whose last working day has passed",
      count: blocked,
    },
  ];

  return (
    <div className="stage-tabs" role="list" aria-label="Exit case stages">
      {stages.map((stage) => (
        <div key={stage.label} role="listitem">
          <strong>
            {stage.label} ({stage.count})
          </strong>
          <span>{stage.detail}</span>
        </div>
      ))}
    </div>
  );
}

export function ExitActionStrip({ item }: { item: ClosureCase }) {
  const actions = [
    { code: "AD", label: "Address", shortLabel: "Address" },
    { code: "CL", label: "Clearance", shortLabel: "Clearance" },
    { code: "FN", label: "Settlement", shortLabel: "Settlement" },
    { code: "DC", label: "Documents", shortLabel: "Docs" },
  ];
  return (
    <ul className="exit-actions" aria-label={`Exit actions for ${item.caseNumber}`}>
      {actions.map((action, index) => (
        <li
          className={`exit-action-${actionStatusFor(index, item).toLowerCase().replaceAll(" ", "-")}`}
          key={action.code}
        >
          <span aria-hidden="true">{action.code}</span>
          <small>{action.shortLabel}</small>
          <em>{actionStatusFor(index, item)}</em>
        </li>
      ))}
    </ul>
  );
}

function initials(name: string): string {
  return name
    .split(" ")
    .map((part) => part[0])
    .join("")
    .slice(0, 2)
    .toUpperCase();
}

function QueueFilters() {
  return (
    <form className="queue-filters" role="search" aria-label="Exit process filters">
      <label>
        <span>Business Unit</span>
        <select defaultValue="">
          <option value="">All</option>
          <option>Product</option>
        </select>
      </label>
      <label>
        <span>Department</span>
        <select defaultValue="">
          <option value="">All</option>
          <option>People Operations</option>
        </select>
      </label>
      <label>
        <span>Location</span>
        <select defaultValue="">
          <option value="">All</option>
          <option>Pune Headquarters</option>
        </select>
      </label>
      <label>
        <span>Cost Center</span>
        <select defaultValue="">
          <option value="">All</option>
          <option>Demo Company</option>
        </select>
      </label>
      <label>
        <span>Search</span>
        <input placeholder="Employee, case or owner" />
      </label>
    </form>
  );
}

export function DashboardInsightBar({ cases }: { cases: ClosureCase[] }) {
  const active = cases.filter((item) => item.status !== "Completed").length;
  const waiting = cases.filter((item) => item.status === "Waiting").length;
  const blocked = cases.filter((item) => item.status === "Blocked").length;

  return (
    <section className="insight-bar" aria-labelledby="insight-bar-title">
      <div>
        <p className="eyebrow">Demo company command center</p>
        <h2 id="insight-bar-title">Closure work is moving through one controlled cockpit.</h2>
        <p>
          Compliance, finance, documents and delivery stay visible together so every handoff has an
          owner, a status and a recovery path.
        </p>
      </div>
      <dl>
        <div>
          <dt>Active exits</dt>
          <dd>{active}</dd>
        </div>
        <div>
          <dt>Waiting review</dt>
          <dd>{waiting}</dd>
        </div>
        <div>
          <dt>Blocked handoffs</dt>
          <dd>{blocked}</dd>
        </div>
      </dl>
    </section>
  );
}

export function OperationsQueue({ cases }: { cases: ClosureCase[] }) {
  return (
    <section className="ops-board" aria-labelledby="ops-board-title">
      <header>
        <div>
          <p className="eyebrow">Exit Dashboard</p>
          <h2 id="ops-board-title">Exit Process</h2>
        </div>
        <Link className="button secondary" href="/internal/cases">
          View all
        </Link>
      </header>
      <CaseStageTabs cases={cases} />
      <QueueFilters />
      <div className="table-wrap ops-table-wrap">
        <div className="table-meta">
          <span>
            {cases.length} of {cases.length} records
          </span>
          <div aria-label="Table actions" className="table-actions">
            <button type="button">Export</button>
            <button type="button">Columns</button>
          </div>
        </div>
        <table>
          <caption>Demo company exit case queue</caption>
          <thead>
            <tr>
              <th>Employee</th>
              <th>Last working day</th>
              <th>Current stage</th>
              <th>Exit actions</th>
              <th>Other tasks</th>
              <th>Status</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {cases.map((item) => (
              <tr key={item.caseId}>
                <td>
                  <div className="employee-cell">
                    <span className="employee-avatar">{initials(item.employeeName)}</span>
                    <span>
                      <strong>{item.employeeName}</strong>
                      <small>{item.employeeRole}</small>
                      <small>{item.department}</small>
                    </span>
                  </div>
                </td>
                <td>
                  <span>{formatDate(item.dueDate)}</span>
                  <small>{item.sla}</small>
                </td>
                <td>{item.currentStage}</td>
                <td>
                  <ExitActionStrip item={item} />
                </td>
                <td>
                  <span className="task-count">{item.blockers} due</span>
                </td>
                <td>
                  <StatusBadge status={item.status} />
                </td>
                <td>
                  <Link className="button secondary" href={`/internal/cases/${item.caseNumber}`}>
                    Manage
                  </Link>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </section>
  );
}

export function PriorityTaskList({ tasks }: { tasks: TaskItem[] }) {
  return (
    <section className="panel priority-list" aria-labelledby="priority-task-title">
      <header>
        <h2 id="priority-task-title">Priority tasks</h2>
        <Link href="/internal/tasks">View all</Link>
      </header>
      <ul>
        {tasks.map((task) => (
          <li key={task.id}>
            <time dateTime={task.dueDate}>{formatDate(task.dueDate)}</time>
            <div>
              <strong>{task.title}</strong>
              <span>{task.department}</span>
            </div>
            <StatusBadge status={task.status} />
          </li>
        ))}
      </ul>
    </section>
  );
}

export function CompactActivityList({ events }: { events: TimelineEvent[] }) {
  return (
    <section className="panel priority-list" aria-labelledby="activity-title">
      <header>
        <h2 id="activity-title">Recent activity</h2>
        <Link href="/internal/audit">Audit</Link>
      </header>
      <ul>
        {events.map((event) => (
          <li key={event.id}>
            <time dateTime={event.occurredAt}>{formatDate(event.occurredAt)}</time>
            <div>
              <strong>{event.title}</strong>
              <span>{event.detail}</span>
            </div>
            <StatusBadge status={event.status} />
          </li>
        ))}
      </ul>
    </section>
  );
}
