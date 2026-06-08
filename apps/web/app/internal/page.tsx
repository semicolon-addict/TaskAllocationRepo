import Link from "next/link";

import { InternalShell } from "../../components/shells";
import {
  CompactActivityList,
  DashboardInsightBar,
  OperationsQueue,
  PriorityTaskList,
} from "../../components/dashboard-widgets";
import { DeliveryTrackingPanel } from "../../components/delivery-widgets";
import {
  AutomationFailureNotice,
  MetricCard,
  PageHeader,
  StaleDataNotice,
} from "../../components/ui";
import { loadPortalData } from "../../lib/api";

export default async function InternalDashboardPage() {
  const data = await loadPortalData();
  return (
    <InternalShell>
      <PageHeader
        title="Internal operations dashboard"
        description="Monitor open separation cases, blockers, approvals, documents and delivery risk."
        action={
          <Link className="button" href="/internal/cases">
            Create case
          </Link>
        }
      />
      <StaleDataNotice />
      <DashboardInsightBar cases={data.cases} />
      <section className="metric-grid" aria-label="Operational metrics">
        {data.metrics.map((metric) => (
          <MetricCard key={metric.label} metric={metric} />
        ))}
      </section>
      <section className="dashboard-layout">
        <OperationsQueue cases={data.cases} />
        <aside className="dashboard-rail" aria-label="Operational side rail">
          <AutomationFailureNotice />
          <PriorityTaskList tasks={data.tasks} />
          <CompactActivityList events={data.activity} />
          <DeliveryTrackingPanel compact events={data.deliveryEvents} order={data.deliveryOrder} />
        </aside>
      </section>
    </InternalShell>
  );
}
