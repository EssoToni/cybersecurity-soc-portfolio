# DE-001 Test Plan

## Purpose

Verify that rule 100010 fires when a successful authentication follows
multiple failures from the same source and account, and does not fire on
either component alone.

## Prerequisites

- SIEM-01 healthy (Wazuh manager, indexer, dashboard running).
- WIN-ENDPOINT-01 agent Active.
- ATTACK-01 reachable on 192.168.56.40.
- - `labvictim` account exists on WIN-ENDPOINT-01 with the lab password
  (stored outside the repository).
- Windows lockout threshold at 10 or higher (`net accounts`).
- Rule 100010 deployed to `/var/ossec/etc/rules/local_rules.xml` on SIEM-01.
- Wazuh manager restarted after deploy.

## Test cases

| ID | Scenario | Expected result | Purpose |
|---|---|---|---|
| TC-01 | 8 failed logons, then 1 successful logon, same account, same source, within 30 min | Rule 100010 fires at level 12 | Positive test - rule fires when it should |
| TC-02 | 8 failed logons, then stop. No successful logon. | Rule 100010 does NOT fire. Rule 60122 fires as in SOC-001. | Negative test - failures alone do not trigger success rule |
| TC-03 | Successful logon only. No prior failures. | Rule 100010 does NOT fire. 60106 fires normally. | Negative test - successes alone do not trigger |
| TC-04 | 8 failed logons from 192.168.56.40, then successful logon from 192.168.56.10 (different source) | Rule 100010 does NOT fire | Negative test - source IP must match |
| TC-05 | 8 failed logons for `labvictim`, then successful logon for `Administrator` | Rule 100010 does NOT fire | Negative test - user must match |

TC-01 is the primary. TC-02 through TC-05 exist to prove the rule is not
overly broad. A rule that only passes TC-01 but fails the negatives is worse
than no rule at all: it produces false positives that erode analyst trust.

## Execution order

1. Deploy rule.
2. Run TC-02 first. Confirm no rule 100010 alert appears in 5 minutes.
3. Run TC-01. Confirm rule 100010 fires within 60 seconds.
4. Run TC-03. Confirm no rule 100010 alert.
5. Run TC-04 and TC-05 as time permits.

Running TC-02 before TC-01 catches accidental over-broadness before you
celebrate a passing positive test.

## Evidence to capture per test case

| Evidence | For which tests | Purpose |
|---|---|---|
| Wazuh Discover filtered to rule.id:100010 | All | Confirms fire / no fire |
| Alert JSON export (rule 100010) | TC-01 | Proves the rule payload contains the expected fields |
| Windows Event Viewer screenshot | TC-01, TC-04, TC-05 | Confirms the raw event structure |
| Timing note (delta between last failure and success) | TC-01 | Confirms correlation window |

## Evidence register

`test/evidence-register.csv` tracks artifacts. Header-only until the tests
run.