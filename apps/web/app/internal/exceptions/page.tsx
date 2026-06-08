import { InternalShell } from "../../../components/shells";
import { ExceptionCard, PageHeader } from "../../../components/ui";
import { loadPortalData } from "../../../lib/api";

export default async function InternalExceptionsPage() {
  const data = await loadPortalData();
  return (
    <InternalShell section="Exceptions">
      <PageHeader
        title="Exceptions"
        description="Resolve blockers, waivers and escalations without hiding risk."
      />
      <section className="grid two">
        {data.exceptions.map((item) => (
          <ExceptionCard key={item.id} item={item} />
        ))}
      </section>
    </InternalShell>
  );
}
