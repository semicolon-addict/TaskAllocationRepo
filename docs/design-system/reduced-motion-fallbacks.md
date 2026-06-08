# Reduced-Motion Fallback Matrix

The application reads `prefers-reduced-motion` and exposes a central `useMotionPreference` hook. No
component decides independently.

| Component | Normal motion | Reduced-motion fallback |
|---|---|---|
| CaseCard | 2 px hover translate + shadow | border/focus colour only |
| TaskRow | status icon cross-fade | immediate replacement + live announcement |
| StatusBadge | brief emphasis on change | no animation |
| ApprovalPanel | height/opacity expansion | immediate open/close; focus moved explicitly |
| DocumentDownload | progress fade/shimmer | static text and determinate percentage only |
| ShipmentTimeline | new-event fade/highlight | static `New` marker |
| JourneyStepper | connector fill | immediate state with live announcement |
| Dialog/Drawer | opacity + 8 px transform | opacity 0 ms; no transform |
| Toast | slide and fade | immediate appearance/disappearance after same readable timeout |
| Skeleton | subtle pulse | static neutral blocks |
| Route content | 8 px enter/fade | immediate content swap; preserve focus and scroll |
| Charts | line/bar reveal | render final chart immediately |

Reduced motion never removes state feedback, readable wait time or keyboard focus.
