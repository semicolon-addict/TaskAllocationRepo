# Storybook Structure

```text
packages/ui/src/
  primitives/
    Button/
      Button.tsx
      Button.stories.tsx
      Button.test.tsx
  domain/
    StatusBadge/
      StatusBadge.tsx
      StatusBadge.stories.tsx
      StatusBadge.test.tsx
    CaseCard/
    TaskRow/
    ApprovalPanel/
    DocumentDownload/
    ShipmentTimeline/
    JourneyStepper/
  states/
    EmptyState/
    ErrorState/
    PermissionDenied/
```

## Required stories per component

- `Default`
- `Loading`
- `Empty` where applicable
- `Error`
- `PermissionDenied`
- `LongContent`
- `KeyboardFocus`
- `HighContrast`
- `ReducedMotion`
- `Mobile`
- domain-specific state matrix

Each story supplies synthetic data and declares accessibility expectations. Storybook runs axe checks
and visual snapshots at 375 px, 768 px and 1280 px. Sensitive components include a story proving
personal fields are masked.
