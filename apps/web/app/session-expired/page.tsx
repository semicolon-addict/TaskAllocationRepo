import Link from "next/link";

export default function SessionExpiredPage() {
  return (
    <main className="page">
      <section className="state">
        <h1>Session expired</h1>
        <p>Sign in again before viewing protected case information.</p>
        <Link className="button" href="/login">
          Sign in
        </Link>
      </section>
    </main>
  );
}
