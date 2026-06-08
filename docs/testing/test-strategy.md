# Risk-Based Test Strategy

Testing prioritises access, state integrity, protected documents, money-adjacent workflow and provider
reliability.

Layers: unit policy/state/mapping; component UI/a11y; integration with real PostgreSQL and object
storage; provider/API contract; Playwright E2E; security; PDF; resilience; performance; migration and
recovery. Test observable behaviour rather than implementation trivia.
