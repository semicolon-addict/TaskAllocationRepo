import { describe, expect, it } from "vitest";

import nextConfig from "./next.config";

describe("nextConfig", () => {
  it("uses the production-oriented app defaults", () => {
    expect(nextConfig).toMatchObject({
      allowedDevOrigins: ["127.0.0.1"],
      reactStrictMode: true,
      poweredByHeader: false,
      output: "standalone",
    });
  });
});
