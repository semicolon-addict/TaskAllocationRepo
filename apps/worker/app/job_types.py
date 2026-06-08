from enum import StrEnum


class JobType(StrEnum):
    GENERATE_DOCUMENT = "generate_document"
    ENCRYPT_PDF = "encrypt_pdf"
    SEND_NOTIFICATION = "send_notification"
    CREATE_COURIER_ORDER = "create_courier_order"
    RECONCILE_WEBHOOK = "reconcile_webhook"
    CLOSE_CASE = "close_case"
    CLEAN_ORPHAN_OBJECT = "clean_orphan_object"
    FETCH_PROOF_OF_DELIVERY = "fetch_proof_of_delivery"
    EVALUATE_DUE_TASKS = "evaluate_due_tasks"
    ESCALATE_OVERDUE_TASKS = "escalate_overdue_tasks"
    ARCHIVE_RETENTION_RECORDS = "archive_retention_records"
    RECONCILE_INTEGRATION = "reconcile_integration"
