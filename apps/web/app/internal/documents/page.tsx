import { InternalShell } from "../../../components/shells";
import { DocumentDownload, PageHeader } from "../../../components/ui";
import { loadPortalData } from "../../../lib/api";

export default async function InternalDocumentsPage() {
  const data = await loadPortalData();
  return (
    <InternalShell section="Documents">
      <PageHeader
        title="Documents"
        description="Generation, approval, signing, release and protected-copy status."
      />
      <section className="grid three">
        {data.documents.map((document) => (
          <DocumentDownload key={document.id} item={document} />
        ))}
      </section>
    </InternalShell>
  );
}
