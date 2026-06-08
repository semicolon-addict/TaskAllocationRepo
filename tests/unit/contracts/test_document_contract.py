from closureos_contracts.domain import DocumentStatus


def test_released_document_has_supersede_and_revoke_paths() -> None:
    values = {item.value for item in DocumentStatus}
    assert {"RELEASED", "SUPERSEDED", "REVOKED"}.issubset(values)
