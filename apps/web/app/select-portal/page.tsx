import Link from "next/link";

export default function SelectPortalPage() {
  return (
    <main className="page">
      <header className="page-header">
        <div>
          <h1>Role-based workspace routing</h1>
          <p>
            ClosureOS uses one sign-in entry point and routes each registered identity to the
            workspace they are allowed to use.
          </p>
        </div>
        <Link className="button" href="/login">
          Back to sign in
        </Link>
      </header>
      <section className="grid two">
        <article className="panel">
          <h2>Internal ERP portal</h2>
          <p>
            HR, managers, finance, administrators and auditors share the same ERP shell. Navigation
            and actions change by role and backend permissions.
          </p>
        </article>
        <article className="panel">
          <h2>Former employee portal</h2>
          <p>
            Former employees see only their own closure journey, tasks, released documents,
            settlement visibility and delivery progress.
          </p>
        </article>
      </section>
    </main>
  );
}
