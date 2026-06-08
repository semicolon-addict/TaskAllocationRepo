import { FormerShell } from "../../../components/shells";
import { EvidenceUploader, PageHeader, TaskRow } from "../../../components/ui";
import { loadPortalData } from "../../../lib/api";

export default async function PortalTasksPage() {
  const data = await loadPortalData();
  return (
    <FormerShell section="Tasks">
      <PageHeader
        title="My tasks"
        description="Complete forms, upload evidence and respond to returned items."
      />
      <ul className="queue-list">
        {data.tasks.map((task) => (
          <TaskRow key={task.id} item={task} />
        ))}
      </ul>
      <EvidenceUploader />
    </FormerShell>
  );
}
