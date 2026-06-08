import { FormerShell } from "../../../components/shells";
import { JourneyStepper, PageHeader, ShipmentTimeline } from "../../../components/ui";
import { loadPortalData } from "../../../lib/api";

export default async function JourneyPage() {
  const data = await loadPortalData();
  return (
    <FormerShell section="Journey">
      <PageHeader
        title="My closure journey"
        description="A high-level view of your case without internal-only details."
      />
      <JourneyStepper />
      <section className="panel">
        <h2>What happens next</h2>
        <ShipmentTimeline events={data.activity} employeeView />
      </section>
    </FormerShell>
  );
}
