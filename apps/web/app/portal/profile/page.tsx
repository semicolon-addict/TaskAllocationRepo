import { FormerShell } from "../../../components/shells";
import { PageHeader } from "../../../components/ui";

export default function PortalProfilePage() {
  return (
    <FormerShell>
      <PageHeader
        title="Profile"
        description="Verified contact details used for secure case communication."
      />
      <section className="panel">
        <h2>Contact verification</h2>
        <p>
          Email and phone changes require backend verification before secure downloads are allowed.
        </p>
      </section>
    </FormerShell>
  );
}
