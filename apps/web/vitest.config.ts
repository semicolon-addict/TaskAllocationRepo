import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    environment: "jsdom",
    coverage: {
      provider: "v8",
      exclude: [
        "**/*.test.*",
        ".next/**",
        "node_modules/**",
        "app/**/page.tsx",
        "app/layout.tsx",
        "eslint.config.mjs",
        "next-env.d.ts",
        "vitest.config.ts",
        "stories/**",
        "scripts/**",
        "lib/server-session.ts",
        "lib/types.ts",
        "next.config.ts",
      ],
      thresholds: {
        lines: 80,
        functions: 80,
        branches: 75,
        statements: 80,
      },
    },
  },
});
