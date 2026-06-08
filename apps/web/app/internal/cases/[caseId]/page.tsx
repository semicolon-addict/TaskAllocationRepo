import Link from "next/link";

import { InternalShell } from "../../../../components/shells";
import {
  ActivityTimeline,
  ApprovalPanel,
  CaseSummaryHeader,
  DocumentDownload,
  EmployeeSummary,
  EmptyState,
  ExceptionCard,
  SLAIndicator,
  TaskRow,
} from "../../../../components/ui";
import { loadCase, loadPortalData } from "../../../../lib/api";

const tabs = [
  "Overview",
  "Tasks",
  "Approvals",
  "Compliance",
  "Documents",
  "Settlement",
  "Delivery",
  "Activity",
  "Audit",
];

export default async function CaseWorkspacePage({
  params,
}: {
  params: Promise<{ caseId: string }>;
}) {
  const [{ caseId }, data] = await Promise.all([params, loadPortalData()]);
  const item = (await loadCase(caseId)) ?? data.currentCase;

  return (
    <InternalShell section="Cases">
      <Link href="/internal/cases">Back to cases</Link>
      <CaseSummaryHeader item={item} />
      <nav className="tabs" aria-label="Case workspace sections">
        {tabs.map((tab) => (
          <Link key={tab} href={tab === "Audit" ? "/internal/audit" : "#"}>
            {tab}
          </Link>
        ))}
      </nav>
      <section className="grid dashboard">
        <div className="grid">
          <section className="panel">
            <h2>Tasks</h2>
            {data.tasks.length ? (
              <ul className="queue-list">
                {data.tasks.map((task) => (
                  <TaskRow key={task.id} item={task} />
                ))}
              </ul>
            ) : (
              <EmptyState
                title="Tasks unavailable"
                detail="Task details require the task queue API contract."
              />
            )}
          </section>
          {data.approvals[0] ? (
            <ApprovalPanel item={data.approvals[0]} />
          ) : (
            <EmptyState
              title="Approvals unavailable"
              detail="Approval detail requires the approval queue API contract."
            />
          )}
          {data.activity.length ? (
            <ActivityTimeline events={data.activity} />
          ) : (
            <EmptyState
              title="Activity unavailable"
              detail="Activity feed requires the case activity API contract."
            />
          )}
        </div>
        <aside className="grid">
          <EmployeeSummary item={item} />
          <SLAIndicator item={item} />
          {data.exceptions.map((exception) => (
            <ExceptionCard key={exception.id} item={exception} />
          ))}
          {data.documents.slice(0, 2).map((document) => (
            <DocumentDownload key={document.id} item={document} />
          ))}
        </aside>
      </section>
    </InternalShell>
  );
}
