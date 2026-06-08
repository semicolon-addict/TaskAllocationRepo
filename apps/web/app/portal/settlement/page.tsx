import { FormerShell } from "../../../components/shells";
import { PageHeader, SettlementSummary } from "../../../components/ui";

export default function PortalSettlementPage() {
  return (
    <FormerShell section="Settlement">
      <PageHeader
        title="Settlement"
        description="Employee-visible settlement state only. Calculations stay server-side."
      />
      <SettlementSummary />
      <section className="panel">
        <h2>Visible line items</h2>
        <p>
          Earned salary, leave encashment and approved recoveries appear when payroll import is
          released.
        </p>
      </section>
    </FormerShell>
  );
}
