# Detection Catalog

Every detection in this portfolio, with current status. This is the authoritative index. Individual folders contain the full artifacts; this file contains only the summary.

## Status legend

| Status | Meaning |
|---|---|
| **Proposed** | Named, MITRE mapped, no spec yet |
| **In spec** | Spec written, no rule yet |
| **In development** | Rule XML being written |
| **In testing** | Rule deployed to lab, tests running |
| **In review** | Tests complete, self-review in progress |
| **Deployed** | All acceptance criteria satisfied, running on SIEM-01 |
| **Tuning** | Deployed but under active tuning (noise investigation) |
| **Retired** | Replaced or withdrawn. Kept for history. |

## Active detections

| ID | Name | Data source | ATT&CK | Level | Origin | Status | Deployed |
|---|---|---|---|---|---|---|---|
| [DE-001](DE-001-brute-force-then-success/README.md) | Successful brute force (auth success after failures) | Windows Security 4624 / 4625 | T1110, T1110.001, T1078 | 12 | [SOC-001](../investigations/SOC-001-ssh-auth-failure-sim/case.md) | Deployed | 2026-12-09 |

## Proposed (next in queue)

Named but not yet specified. These come from case-improvement rows or from identified coverage gaps.

| ID | Name | Data source | ATT&CK | Origin | Status |
|---|---|---|---|---|---|
| DE-002 | Linux SSH brute force with success after failures | Linux auth.log (sshd) | T1110, T1110.001, T1078 | Gap identified in DE-001 limitations | Proposed |
| DE-003 | Suspicious PowerShell execution (encoded command or from non-shell parent) | Windows Sysmon 1 (ProcessCreate) | T1059.001 | Pending Investigation #2 | Proposed |

## Retired

| ID | Name | Retired date | Reason | Replacement |
|---|---|---|---|---|
| (none) | | | | |

## Coverage map

What ATT&CK techniques are currently detected, regardless of detection count.

| Tactic | Techniques detected | Techniques not detected |
|---|---|---|
| Credential Access | T1110, T1110.001 | T1110.002, T1110.003, T1110.004, T1003 |
| Initial Access | T1078 | T1566, T1190 |
| Execution | (none) | T1059, T1059.001 |
| Persistence | (none) | T1136, T1547 |
| Lateral Movement | (none) | T1021.002 |

The "not detected" column is the roadmap. Every future detection should fill exactly one cell in this table, or expand the table with a new tactic when a case justifies it.

## Conventions

- IDs are sequential (`DE-NNN`). Never reused. Never renumbered.
- A retired detection keeps its ID. The row stays in the "Retired" table with a link to the reason.
- A detection with `Status: Deployed` has passed all acceptance criteria. A detection with any other status is not "live" regardless of whether the rule XML is deployed in the lab.
- Rules deployed to SIEM-01 that are not in this catalog are not part of the portfolio. They are lab experiments until catalogued.
