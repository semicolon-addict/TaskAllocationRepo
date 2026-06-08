import Link from "next/link";

import { FormerShell } from "../../components/shells";
import {
  DocumentDownload,
  JourneyStepper,
  PageHeader,
  SettlementSummary,
  ShipmentTimeline,
  StatusBadge,
  TaskRow,
} from "../../components/ui";
import { loadPortalData } from "../../lib/api";

export default async function FormerHomePage() {
  const data = await loadPortalData();
  const item = data.currentCase;
  return (
    <FormerShell>
      <PageHeader
        title={`Welcome back, ${item.employeeName}`}
        description="Here is what needs your attention and what happens next."
        action={<StatusBadge status={item.status} />}
      />
      <JourneyStepper />
      <section className="grid three">
        <section className="panel">
          <h2>Next action</h2>
          <p>Verify your delivery address so released documents can be dispatched.</p>
          <Link className="button" href="/portal/tasks">
            Review task
          </Link>
        </section>
        <SettlementSummary />
        <section className="panel">
          <h2>Active blocker</h2>
          <p>Finance is reviewing one employee-visible settlement exception.</p>
          <StatusBadge status="Blocked" />
        </section>
      </section>
      <section className="grid two">
        <section className="panel">
          <h2>Required actions</h2>
          <ul className="queue-list">
            {data.tasks.slice(0, 2).map((task) => (
              <TaskRow key={task.id} item={task} />
            ))}
          </ul>
        </section>
        <section className="panel">
          <h2>Delivery</h2>
          <ShipmentTimeline events={data.deliveryEvents} employeeView />
        </section>
      </section>
      <section className="grid two">
        {data.documents.slice(0, 2).map((document) => (
          <DocumentDownload key={document.id} item={document} employeeView />
        ))}
      </section>
    </FormerShell>
  );
}
