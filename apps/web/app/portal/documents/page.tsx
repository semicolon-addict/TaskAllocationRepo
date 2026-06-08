import { FormerShell } from "../../../components/shells";
import { PageHeader, SecureDocumentFlow } from "../../../components/ui";
import { loadPortalData } from "../../../lib/api";

export default async function PortalDocumentsPage() {
  const data = await loadPortalData();
  return (
    <FormerShell section="Documents">
      <PageHeader
        title="Documents"
        description="Released documents require step-up before protected download."
      />
      <SecureDocumentFlow documents={data.documents} />
    </FormerShell>
  );
}
