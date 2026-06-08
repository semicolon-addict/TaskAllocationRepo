from pathlib import Path


def test_document_policy_forbids_personal_data_passwords() -> None:
    root = Path(__file__).resolve().parents[2]
    policy = (root / "docs/architecture/document-pipeline.md").read_text(encoding="utf-8")
    assert "24 cryptographically random bytes" in policy
    assert "Never derive the password from personal data" in policy
