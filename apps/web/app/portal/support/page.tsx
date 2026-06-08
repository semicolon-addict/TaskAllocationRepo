import { FormerShell } from "../../../components/shells";
import { PageHeader } from "../../../components/ui";

export default function PortalSupportPage() {
  return (
    <FormerShell section="Support">
      <PageHeader
        title="Support"
        description="Get help with tasks, documents, settlement questions or delivery issues."
      />
      <section className="panel">
        <h2>Support request</h2>
        <p>Support actions are fixture-backed until the messaging contract exists.</p>
        <button className="button" type="button">
          Request help
        </button>
      </section>
    </FormerShell>
  );
}
