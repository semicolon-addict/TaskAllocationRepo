# Frontend Decisions

Use Next.js server components by default. shadcn/Radix provide editable accessible components aligned
to tokens. TanStack Query manages client server-state only where useful. TanStack Table supports
internal queue sorting/filtering/selection. React Hook Form and Zod handle complex form interaction;
server validation remains authoritative. Prefer URL, server and local state; Zustand only for small
genuine global client concerns.
