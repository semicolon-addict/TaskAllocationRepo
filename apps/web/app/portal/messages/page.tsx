import { FormerShell } from "../../../components/shells";
import { EmptyState, PageHeader } from "../../../components/ui";

export default function PortalMessagesPage() {
  return (
    <FormerShell>
      <PageHeader
        title="Messages"
        description="Secure support messages related to your closure case."
      />
      <EmptyState
        title="No messages"
        detail="Support conversations will appear here when backend messaging is available."
      />
    </FormerShell>
  );
}
