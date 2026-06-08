import Link from "next/link";

import { LoginForm } from "../../components/login-form";
import { FixtureModeNotice } from "../../components/ui";

export default function LoginPage() {
  return (
    <main className="login-page">
      <FixtureModeNotice />
      <section className="login-shell" aria-labelledby="login-title">
        <div className="login-hero">
          <div className="brand">
            <span className="brand-mark">C</span>
            <span>
              <strong>ClosureOS</strong>
              <small>Post-employment ERP</small>
            </span>
          </div>
          <h1 id="login-title">One secure entry point for every closure workflow</h1>
          <p>
            Sign in with the email registered with ClosureOS. Internal employees enter the shared
            ERP portal with role-based access; former employees go to their guided closure portal.
          </p>
          <div className="login-preview" aria-label="ClosureOS workflow preview">
            <div>
              <span className="preview-label">Today</span>
              <strong>31 approvals</strong>
              <small>9 require evidence review</small>
            </div>
            <div>
              <span className="preview-label">Case CSE-2026-001</span>
              <strong>Clearance review</strong>
              <small>Manager decision pending</small>
            </div>
            <div>
              <span className="preview-label">Delivery</span>
              <strong>In transit</strong>
              <small>Employee-safe tracking enabled</small>
            </div>
          </div>
          <div className="login-trust-strip" aria-label="Security controls">
            <span>OIDC-ready</span>
            <span>Role scoped</span>
            <span>Audit first</span>
          </div>
        </div>
        <LoginForm />
      </section>
      <footer className="login-footer">
        <Link href="/select-portal">How role-based routing works</Link>
        <Link href="/maintenance">System status</Link>
      </footer>
    </main>
  );
}
