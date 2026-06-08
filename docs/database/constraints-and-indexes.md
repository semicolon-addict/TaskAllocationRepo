# Constraints and Indexes

Key constraints: unique case number per organisation; one workflow instance per case; valid class and
status; non-negative attempts; grant expiry after start; no self-delegation; provider shipment
reference unique per account; released-version uniqueness where policy requires.

Key indexes: active case queue; task assignment/status/due; employee number; workflow by case;
document version; audit by case/time; outbox by status/available time; webhook provider/external/hash;
shipment AWB/status.

Every index must serve a query or invariant. Use partial indexes for active queues, inspect write cost,
validate plans with representative data and partition only after append-heavy volume justifies it.
