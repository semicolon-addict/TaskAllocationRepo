import { InternalShell } from "../../../components/shells";
import { PageHeader, TaskRow } from "../../../components/ui";
import { loadPortalData } from "../../../lib/api";

export default async function InternalTasksPage() {
  const data = await loadPortalData();
  return (
    <InternalShell section="Tasks">
      <PageHeader
        title="Task queue"
        description="Personal, team, overdue, waiting, returned and completed work."
      />
      <ul className="queue-list">
        {data.tasks.map((task) => (
          <TaskRow key={task.id} item={task} />
        ))}
      </ul>
    </InternalShell>
  );
}
