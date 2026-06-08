import { InternalShell } from "../../../components/shells";
import { PageHeader, PermissionDenied, StatusBadge } from "../../../components/ui";
import { canManageRoles, roleAssignmentScope } from "../../../lib/identity";
import { currentWorkspaceIdentity } from "../../../lib/server-session";

export default async function InternalSettingsPage() {
  const identity = await currentWorkspaceIdentity("internal");

  return (
    <InternalShell section="Settings">
      <PageHeader
        title="Settings and access"
        description="Role-aware administration for the shared ClosureOS ERP portal."
      />
      {canManageRoles(identity) ? (
        <section className="grid two">
          <section className="panel access-panel">
            <div>
              <p className="eyebrow">Access scope</p>
              <h2>{roleAssignmentScope(identity)}</h2>
              <p>
                {identity.role === "manager"
                  ? "Managers can assign team clearance ownership only. Global role changes remain admin and API gated."
                  : "Administrators can prepare organisation role changes after backend policy confirmation."}
              </p>
            </div>
            <dl className="detail-list">
              <div>
                <dt>Current role</dt>
                <dd>{identity.roleLabel}</dd>
              </div>
              <div>
                <dt>Permission state</dt>
                <dd>
                  <StatusBadge status="Waiting" label="Backend contract required" />
                </dd>
              </div>
            </dl>
          </section>
          <form className="panel role-assignment-form">
            <h2>Assign role or owner</h2>
            <label>
              <span>Person</span>
              <input defaultValue="Aisha Khan" />
            </label>
            <label>
              <span>Scope</span>
              <select defaultValue={identity.role === "manager" ? "team-clearance" : "org-role"}>
                <option value="team-clearance">Team clearance owner</option>
                <option value="org-role">Organisation role</option>
              </select>
            </label>
            <label>
              <span>Requested role</span>
              <select defaultValue="manager-clearance">
                <option value="manager-clearance">Manager clearance approver</option>
                <option value="hr-case-officer">HR case officer</option>
                <option value="auditor">Auditor</option>
              </select>
            </label>
            <button className="button" disabled type="button">
              Awaiting role-assignment API
            </button>
            <p className="form-note">
              The frontend will not persist role changes until the backend policy and audit contract
              exists.
            </p>
          </form>
        </section>
      ) : (
        <PermissionDenied />
      )}
      <section className="panel">
        <h2>Configuration access</h2>
        <p>Technical administration does not imply unrestricted HR-content access.</p>
      </section>
    </InternalShell>
  );
}
