import Link from "next/link";

export default function AuthCallbackPage({
  searchParams,
}: {
  searchParams: { portal?: string; error?: string };
}) {
  const portal = searchParams.portal === "former" ? "/portal" : "/internal";
  if (searchParams.error) {
    return (
      <main className="page">
        <section className="state state-error" role="alert">
          <h1>Identity provider could not complete sign-in</h1>
          <p>
            Retry sign-in or contact support with the correlation ID shown by your identity
            provider.
          </p>
          <Link className="button" href="/login">
            Back to sign in
          </Link>
        </section>
      </main>
    );
  }
  return (
    <main className="page">
      <section className="panel" aria-live="polite">
        <h1>Completing secure sign-in</h1>
        <p>In production this route exchanges the identity-provider response server-side.</p>
        <Link className="button" href={portal}>
          Continue to portal
        </Link>
      </section>
    </main>
  );
}
