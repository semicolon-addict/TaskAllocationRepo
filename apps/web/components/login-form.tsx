"use client";

import { useState } from "react";

import {
  DEMO_FIXTURE_PASSWORD,
  FIXTURE_IDENTITY_COOKIE,
  fixtureIdentities,
  type LoginResolution,
} from "../lib/identity";
import { dataMode, resolveLoginDestination } from "../lib/api";

function persistFixtureIdentity(resolution: LoginResolution) {
  if (dataMode() !== "fixtures") {
    return;
  }

  document.cookie = `${FIXTURE_IDENTITY_COOKIE}=${resolution.identity.key}; Path=/; Max-Age=28800; SameSite=Lax`;
}

export function LoginForm() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [pending, setPending] = useState(false);

  async function submitLogin(nextEmail = email, nextPassword = password) {
    setPending(true);
    setError("");

    try {
      const resolution = await resolveLoginDestination(nextEmail, nextPassword);
      persistFixtureIdentity(resolution);
      window.location.assign(resolution.redirectTo);
    } catch (caught) {
      const message =
        caught instanceof Error
          ? caught.message
          : "ClosureOS could not resolve a workspace for that email.";
      setError(message);
      setPending(false);
    }
  }

  return (
    <section className="login-card" aria-labelledby="login-form-title">
      <div>
        <p className="eyebrow">Single ERP sign-in</p>
        <h2 id="login-form-title">Continue with your registered email</h2>
        <p>
          ClosureOS resolves the identity context first, then sends you to the correct protected
          workspace.
        </p>
      </div>

      <form
        className="login-form"
        onSubmit={(event) => {
          event.preventDefault();
          void submitLogin();
        }}
      >
        <label>
          <span>Email registered with ClosureOS</span>
          <input
            autoComplete="email"
            inputMode="email"
            name="email"
            onChange={(event) => setEmail(event.target.value)}
            placeholder="demo.admin@demo-company.test"
            required
            type="email"
            value={email}
          />
        </label>
        <label>
          <span>Password</span>
          <input
            autoComplete="current-password"
            name="password"
            onChange={(event) => setPassword(event.target.value)}
            placeholder="Enter your password"
            required
            type="password"
            value={password}
          />
        </label>
        {error ? (
          <p className="form-error" role="alert">
            {error}
          </p>
        ) : null}
        <button className="button login-primary" disabled={pending} type="submit">
          {pending ? "Resolving workspace..." : "Continue securely"}
        </button>
      </form>

      {dataMode() === "fixtures" ? (
        <div className="fixture-identities" aria-label="Development fixture identities">
          <p>
            Demo password: <strong>{DEMO_FIXTURE_PASSWORD}</strong>
          </p>
          <div>
            {fixtureIdentities.map((identity) => (
              <button
                className="identity-chip"
                key={identity.key}
                onClick={() => {
                  setEmail(identity.email);
                  setPassword(identity.demoPassword);
                  void submitLogin(identity.email, identity.demoPassword);
                }}
                type="button"
              >
                <strong>{identity.roleLabel}</strong>
                <span>{identity.email}</span>
              </button>
            ))}
          </div>
        </div>
      ) : null}
    </section>
  );
}
