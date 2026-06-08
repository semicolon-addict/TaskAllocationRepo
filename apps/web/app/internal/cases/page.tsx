import { InternalShell } from "../../../components/shells";
import {
  DataTable,
  EmptyState,
  FilterBar,
  PageHeader,
  StaleDataNotice,
} from "../../../components/ui";
import { loadPortalData } from "../../../lib/api";

export default async function InternalCasesPage() {
  const data = await loadPortalData();
  return (
    <InternalShell section="Cases">
      <PageHeader
        title="Cases"
        description="Search, filter and sort authorised separation cases."
      />
      <FilterBar />
      <StaleDataNotice />
      {data.cases.length ? (
        <DataTable cases={data.cases} />
      ) : (
        <EmptyState
          title="No cases available"
          detail="No authorised cases matched the current filters."
        />
      )}
    </InternalShell>
  );
}
