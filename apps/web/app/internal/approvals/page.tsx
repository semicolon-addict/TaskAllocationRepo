import { InternalShell } from "../../../components/shells";
import { ApprovalPanel, PageHeader, StaleDataNotice } from "../../../components/ui";
import { loadPortalData } from "../../../lib/api";

export default async function InternalApprovalsPage() {
  const data = await loadPortalData();
  return (
    <InternalShell section="Approvals">
      <PageHeader
        title="Approval queue"
        description="Review evidence and decide assigned approval requests."
      />
      <StaleDataNotice />
      {data.approvals.map((approval) => (
        <ApprovalPanel key={approval.id} item={approval} />
      ))}
    </InternalShell>
  );
}
