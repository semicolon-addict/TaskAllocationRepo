# State Model

Case: Draft → Scheduled → Active → In Clearance → Final Review → Documents Pending → Ready for
Closure → Closed → Archived. Side states: Waiting on Employee, Exception Raised, Settlement Pending,
Cancelled.

Task: Not Started → Ready → In Progress → Submitted → Approved. Side: Returned, Rejected, Waiting,
Waived, Cancelled, Expired.

Document: Draft → Generated → Under Review → Approved → Signed → Released. Side: Superseded, Revoked,
Dispatched, Delivered.

Shipment: Draft → Created → Pickup Scheduled → Picked Up → In Transit → Out for Delivery → Delivered.
Side: Failed, Address Issue, Return, Cancelled, Lost, Damaged.

Every transition records actor, reason, time and expected previous state.
