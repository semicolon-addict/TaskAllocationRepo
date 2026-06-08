FROM node:22-bookworm-slim AS dependencies
WORKDIR /workspace
RUN corepack enable
COPY package.json pnpm-workspace.yaml turbo.json .prettierrc.json ./
COPY apps/web/package.json apps/web/package.json
COPY packages/ui/package.json packages/ui/package.json
COPY packages/design-tokens/package.json packages/design-tokens/package.json
RUN pnpm install --no-frozen-lockfile

FROM dependencies AS build
COPY apps/web apps/web
COPY packages/ui packages/ui
COPY packages/design-tokens packages/design-tokens
RUN pnpm --filter @closureos/web build

FROM node:22-bookworm-slim AS runtime
ENV NODE_ENV=production
WORKDIR /app
RUN useradd --system --uid 10001 closureos
COPY --from=build --chown=closureos:closureos /workspace/apps/web/.next/standalone ./
COPY --from=build --chown=closureos:closureos /workspace/apps/web/.next/static ./apps/web/.next/static
USER closureos
EXPOSE 3000
CMD ["node", "apps/web/server.js"]
