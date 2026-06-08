from dataclasses import dataclass
from datetime import datetime
from enum import StrEnum
from typing import Mapping, Protocol, Sequence


class SignatureStatus(StrEnum):
    DRAFT = "DRAFT"
    CREATED = "CREATED"
    SENT = "SENT"
    VIEWED = "VIEWED"
    PARTIALLY_SIGNED = "PARTIALLY_SIGNED"
    SIGNED = "SIGNED"
    DECLINED = "DECLINED"
    EXPIRED = "EXPIRED"
    CANCELLED = "CANCELLED"
    FAILED = "FAILED"
    UNKNOWN = "UNKNOWN"


@dataclass(frozen=True)
class Signer:
    signer_reference: str
    display_name: str
    email: str
    order: int
    authentication_method: str


@dataclass(frozen=True)
class SignatureRequest:
    merchant_reference: str
    document_sha256: str
    document_object_key: str
    signers: Sequence[Signer]
    callback_reference: str
    metadata: Mapping[str, str]


@dataclass(frozen=True)
class SignatureEnvelope:
    provider_envelope_id: str
    status: SignatureStatus
    signing_urls: Mapping[str, str]
    provider_request_id: str | None


@dataclass(frozen=True)
class SignedArtifact:
    provider_envelope_id: str
    status: SignatureStatus
    signed_object_bytes: bytes
    completion_certificate_bytes: bytes | None
    completed_at: datetime


class SignatureAdapter(Protocol):
    provider_code: str

    def create_envelope(self, request: SignatureRequest) -> SignatureEnvelope: ...
    def get_status(self, provider_envelope_id: str) -> SignatureStatus: ...
    def cancel_envelope(self, provider_envelope_id: str) -> SignatureStatus: ...
    def download_signed_artifact(self, provider_envelope_id: str) -> SignedArtifact: ...
    def verify_webhook(self, headers: Mapping[str, str], body: bytes) -> bool: ...
