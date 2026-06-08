import Link from "next/link";
import type { ReactNode } from "react";

import { canAccessSection } from "../lib/identity";
import { currentWorkspaceIdentity } from "../lib/server-session";
import { CommandSearch, FixtureModeNotice } from "./ui";

const internalNav = [
  { icon: "DB", label: "Dashboard", href: "/internal" },
  { icon: "CS", label: "Cases", href: "/internal/cases" },
  { icon: "TK", label: "Tasks", href: "/internal/tasks" },
  { icon: "AP", label: "Approvals", href: "/internal/approvals" },
  { icon: "EX", label: "Exceptions", href: "/internal/exceptions" },
  { icon: "DC", label: "Documents", href: "/internal/documents" },
  { icon: "DL", label: "Deliveries", href: "/internal/deliveries" },
  { icon: "AU", label: "Audit", href: "/internal/audit" },
  { icon: "ST", label: "Settings", href: "/internal/settings" },
] as const;

const moduleNav = [
  "DASHBOARD",
  "EMPLOYEES",
  "ORG STRUCTURE",
  "ONBOARDING",
  "EXITS",
  "PLANNING",
  "EXPENSES & TRAVEL",
  "DOCUMENTS",
  "ASSETS",
  "HELPDESK",
] as const;

const exitSubnav = [
  "Exit Dashboard",
  "Exit Process",
  "Reverted Exits",
  "Tasks",
  "Exit Survey",
  "Settings",
  "Bulk Actions",
] as const;

const portalNav = [
  { label: "Home", href: "/portal" },
  { label: "Journey", href: "/portal/journey" },
  { label: "Tasks", href: "/portal/tasks" },
  { label: "Documents", href: "/portal/documents" },
  { label: "Settlement", href: "/portal/settlement" },
  { label: "Delivery", href: "/portal/delivery" },
  { label: "Support", href: "/portal/support" },
] as const;

export async function InternalShell({
  children,
  section = "Dashboard",
}: {
  children: ReactNode;
  section?: string;
}) {
  const identity = await currentWorkspaceIdentity("internal");
  const visibleNav = internalNav.filter((item) => canAccessSection(identity, item.label));

  return (
    <div className="app-shell internal-shell">
      <a className="skip-link" href="#main">
        Skip to content
      </a>
      <aside className="sidebar" aria-label="Internal operations">
        <Link className="brand" href="/internal">
          <span className="brand-mark">C</span>
          <span>
            <strong>ClosureOS</strong>
            <small>CoreHR</small>
          </span>
        </Link>
        <nav className="sidebar-nav" aria-label="Internal ERP navigation">
          {visibleNav.map(({ icon, label, href }) => (
            <Link key={href} href={href} aria-current={label === section ? "page" : undefined}>
              <span aria-hidden="true">{icon}</span>
              <small>{label}</small>
            </Link>
          ))}
        </nav>
        <div className="role-card" aria-label="Current workspace role">
          <span>{identity.roleLabel}</span>
          <strong>{identity.displayName}</strong>
        </div>
      </aside>
      <div className="workspace">
        <FixtureModeNotice />
        <header className="topbar">
          <div className="topbar-brand">
            <strong>CoreHR</strong>
            <span>Demo Company</span>
          </div>
          <CommandSearch />
          <div className="topbar-context">
            <span>{identity.organisationName}</span>
            <strong>{identity.displayName}</strong>
          </div>
        </header>
        <nav className="module-nav" aria-label="ERP modules">
          {moduleNav.map((item) => (
            <span key={item} aria-current={item === "EXITS" ? "page" : undefined}>
              {item}
            </span>
          ))}
        </nav>
        <nav className="exit-subnav" aria-label="Exit workspace navigation">
          {exitSubnav.map((item) => (
            <span key={item} aria-current={item === "Exit Process" ? "page" : undefined}>
              {item}
            </span>
          ))}
        </nav>
        <main id="main" className="page">
          {children}
        </main>
      </div>
    </div>
  );
}

export async function FormerShell({
  children,
  section = "Home",
}: {
  children: ReactNode;
  section?: string;
}) {
  const identity = await currentWorkspaceIdentity("former");

  return (
    <div className="portal-shell">
      <a className="skip-link" href="#main">
        Skip to content
      </a>
      <FixtureModeNotice />
      <header className="portal-header">
        <Link className="brand compact" href="/portal">
          <span className="brand-mark">C</span>
          <strong>ClosureOS</strong>
        </Link>
        <div>
          <span>Case CSE-2026-001</span>
          <span>{identity.displayName}</span>
          <Link href="/portal/support">Support</Link>
          <Link href="/login">Sign out</Link>
        </div>
      </header>
      <nav className="portal-nav" aria-label="Former employee portal">
        {portalNav.map(({ label, href }) => (
          <Link key={href} href={href} aria-current={label === section ? "page" : undefined}>
            {label}
          </Link>
        ))}
      </nav>
      <main id="main" className="page portal-page">
        {children}
      </main>
    </div>
  );
}
