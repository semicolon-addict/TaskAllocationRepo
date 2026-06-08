import { InternalShell } from "../../../components/shells";
import { ActivityTimeline, PageHeader } from "../../../components/ui";
import { loadPortalData } from "../../../lib/api";

export default async function InternalAuditPage() {
  const data = await loadPortalData();
  return (
    <InternalShell section="Audit">
      <PageHeader
        title="Audit"
        description="Append-only events with actor, action, resource and correlation context."
      />
      <ActivityTimeline events={data.activity} />
      <section className="notice">
        Secure export appears only when the backend grants the permission.
      </section>
    </InternalShell>
  );
}
