from dataclasses import dataclass
from datetime import datetime
from enum import StrEnum
from typing import Mapping, Protocol, Sequence


class CanonicalStatus(StrEnum):
    DRAFT = "DRAFT"
    ADDRESS_VERIFICATION_PENDING = "ADDRESS_VERIFICATION_PENDING"
    SERVICEABILITY_CHECK_PENDING = "SERVICEABILITY_CHECK_PENDING"
    SERVICEABLE = "SERVICEABLE"
    NOT_SERVICEABLE = "NOT_SERVICEABLE"
    ORDER_CREATION_PENDING = "ORDER_CREATION_PENDING"
    ORDER_CREATED = "ORDER_CREATED"
    LABEL_GENERATED = "LABEL_GENERATED"
    MANIFEST_GENERATED = "MANIFEST_GENERATED"
    PICKUP_SCHEDULED = "PICKUP_SCHEDULED"
    PICKUP_FAILED = "PICKUP_FAILED"
    PICKED_UP = "PICKED_UP"
    IN_TRANSIT = "IN_TRANSIT"
    ARRIVED_AT_ORIGIN_HUB = "ARRIVED_AT_ORIGIN_HUB"
    DEPARTED_ORIGIN_HUB = "DEPARTED_ORIGIN_HUB"
    ARRIVED_AT_DESTINATION_HUB = "ARRIVED_AT_DESTINATION_HUB"
    OUT_FOR_DELIVERY = "OUT_FOR_DELIVERY"
    DELIVERY_ATTEMPTED = "DELIVERY_ATTEMPTED"
    RECIPIENT_UNAVAILABLE = "RECIPIENT_UNAVAILABLE"
    ADDRESS_ISSUE = "ADDRESS_ISSUE"
    DELIVERY_RESCHEDULED = "DELIVERY_RESCHEDULED"
    DELIVERED = "DELIVERED"
    PROOF_OF_DELIVERY_PENDING = "PROOF_OF_DELIVERY_PENDING"
    PROOF_OF_DELIVERY_AVAILABLE = "PROOF_OF_DELIVERY_AVAILABLE"
    CANCELLATION_PENDING = "CANCELLATION_PENDING"
    CANCELLED = "CANCELLED"
    RETURN_TO_ORIGIN_INITIATED = "RETURN_TO_ORIGIN_INITIATED"
    RETURN_IN_TRANSIT = "RETURN_IN_TRANSIT"
    RETURNED_TO_ORIGIN = "RETURNED_TO_ORIGIN"
    LOST = "LOST"
    DAMAGED = "DAMAGED"
    HELD = "HELD"
    UNKNOWN = "UNKNOWN"


class CourierErrorCode(StrEnum):
    TIMEOUT = "TIMEOUT"
    NETWORK = "NETWORK"
    RATE_LIMITED = "RATE_LIMITED"
    AUTHENTICATION = "AUTHENTICATION"
    VALIDATION = "VALIDATION"
    NOT_SERVICEABLE = "NOT_SERVICEABLE"
    DUPLICATE_REFERENCE = "DUPLICATE_REFERENCE"
    PROVIDER_CONFLICT = "PROVIDER_CONFLICT"
    PROVIDER_UNAVAILABLE = "PROVIDER_UNAVAILABLE"
    NOT_FOUND = "NOT_FOUND"
    WEBHOOK_UNVERIFIED = "WEBHOOK_UNVERIFIED"
    UNKNOWN_STATUS = "UNKNOWN_STATUS"
    PERMANENT_REJECTION = "PERMANENT_REJECTION"


@dataclass(frozen=True)
class CourierError(Exception):
    code: CourierErrorCode
    message: str
    retryable: bool
    provider_request_id: str | None = None
    retry_after_seconds: int | None = None
    sanitized_details: Mapping[str, str] | None = None


@dataclass(frozen=True)
class Address:
    recipient_name: str
    phone: str
    line1: str
    line2: str | None
    city: str
    state: str
    postal_code: str
    country_code: str = "IN"


@dataclass(frozen=True)
class Package:
    weight_grams: int
    length_cm: int
    width_cm: int
    height_cm: int
    neutral_description: str
    declared_value_minor: int
    currency: str = "INR"


@dataclass(frozen=True)
class OrderRequest:
    merchant_reference: str
    address: Address
    packages: Sequence[Package]
    pickup_location_code: str
    require_otp_or_signature: bool
    metadata: Mapping[str, str]


@dataclass(frozen=True)
class OrderResponse:
    provider_order_id: str
    provider_shipment_id: str
    awb: str | None
    status: CanonicalStatus
    provider_status: str
    provider_request_id: str | None


@dataclass(frozen=True)
class CancelResponse:
    provider_order_id: str
    accepted: bool
    status: CanonicalStatus
    provider_status: str
    provider_request_id: str | None


@dataclass(frozen=True)
class ShipmentEvent:
    provider_event_id: str | None
    status: CanonicalStatus
    provider_status: str
    event_time: datetime
    location: str | None
    description: str | None


@dataclass(frozen=True)
class ShipmentStatus:
    provider_order_id: str
    provider_shipment_id: str | None
    awb: str | None
    status: CanonicalStatus
    provider_status: str
    events: Sequence[ShipmentEvent]
    estimated_delivery_at: datetime | None


@dataclass(frozen=True)
class WebhookVerification:
    accepted: bool
    level: str
    reason: str | None
    provider_event_id: str | None


class CourierAdapter(Protocol):
    provider_code: str

    def create_order(self, payload: OrderRequest) -> OrderResponse: ...
    def cancel_order(self, order_id: str) -> CancelResponse: ...
    def get_status(self, order_id: str) -> ShipmentStatus: ...
    def verify_webhook(
        self,
        headers: Mapping[str, str],
        body: bytes,
        *,
        path_secret: str | None = None,
        source_ip: str | None = None,
    ) -> WebhookVerification: ...
    def normalise_status(self, raw: str) -> CanonicalStatus: ...
