import os
import sys

from app.job_catalog import JOB_CATALOG


def main() -> int:
    adapter = os.environ.get("CLOSUREOS_JOB_REPOSITORY_ADAPTER")
    if not adapter:
        print(
            "CLOSUREOS_JOB_REPOSITORY_ADAPTER is not configured. "
            "The reference worker refuses to run without a durable repository adapter.",
            file=sys.stderr,
        )
        return 2
    print(f"ClosureOS worker starting with {len(JOB_CATALOG)} registered job types.")
    # Phase 1 imports the configured repository and enters the bounded claim/heartbeat loop.
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
