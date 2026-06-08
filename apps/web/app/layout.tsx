import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "ClosureOS",
  description: "Post-employment compliance and delivery workflow",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
