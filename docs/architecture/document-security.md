# Document Security Architecture

Classifications: Public, Internal, Confidential and Restricted.

A released master is immutable and encrypted at rest. A distributed copy derives from the master and
contains recipient identity, case/copy ID, timestamp, classification, repeated watermark, strong
random PDF password and optional verification QR.

Recommended pipeline: controlled template merge → HTML/CSS → WeasyPrint → qpdf-compatible validation
and AES-256 encryption → SHA-256 hash → encrypted object storage.

Passwords are random and delivered through a separate authenticated channel. Birth dates, phone
numbers, employee IDs and tax identifiers are prohibited. Short-lived access, reauthentication,
rate limits and audit are the true controls; viewer copy/print restrictions are not security.
