# Runbook: Workflow SLA Breach

## Trigger

Task or case exceeds configured due time, escalation notification fails, or breach rate exceeds the
department threshold.

## Response

1. Identify breached task, case, owner, dependency and waiting reason.
2. Confirm the timer used organisation timezone and correct workflow version.
3. Distinguish:
   - waiting on employee;
   - waiting on department;
   - scheduled future dependency;
   - external provider;
   - unresolved exception;
   - automation failure.
4. Reassign only through an audited command; preserve original ownership.
5. Trigger the configured escalation level and notify HR case owner.
6. If automation failed, create/retry the relevant job rather than manually marking the task complete.
7. Provide the former employee a truthful employee-visible update where policy allows.
8. For systemic breaches, open SEV-2 and assess worker, scheduler, staffing or policy failure.

## Closure

Record breach reason, time to mitigation, final owner and whether SLA policy, staffing or automation
requires correction. Report trends by department without exposing unnecessary personal data.
