import { mkdir, writeFile } from "node:fs/promises";

await mkdir("storybook-static", { recursive: true });
await writeFile(
  "storybook-static/index.html",
  `<!doctype html><meta charset="utf-8"><title>ClosureOS Stories</title><p>Run the app and open /stories for the static component story harness.</p>`,
);
