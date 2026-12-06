# SOC-001 : Repeated Authentication Failures Followed by a Successful Lab Login

## Metadata

| Field | Value |
|---|---|
| **Case ID** | SOC-001 |
| **Title** | Repeated authentication failures followed by successful lab login |
| **Date opened (UTC)** | 2026-10-31 |
| **Date closed (UTC)** | |
| **Analyst** | EssoToni |
| **Phase** | Phase 1 : Foundation |
| **Status** | Planned |
| **Severity** | Low (lab simulation) |
| **Verdict** | (pending) |
| **Related cases** | - |

## 1. Alert / Trigger

- **Alert source:** Wazuh (rules for repeated authentication failures exact rule IDs to be recorded at capture time)
- **Alert text / rule description:** Microsoft-Windows-Security-Auditing,4625,Logon,"An account failed to log on.
- **First seen (UTC):** 2026-12-04T10:10:41Z
- **Detection rule or query used:** 60122: Logon Failure - Unknown user or bad password **and** 60204:	Multiple Windows Logon Failures
- **Raw alert artifact:** EV-05


## 2. Hypothesis

- **Hypothesis:** Eight failed SMB authentication attempts from ATTACK-01 (192.168.56.40) against `labvictim` on WIN-ENDPOINT-01 within approximately 30 seconds will produce a visible burst of Event ID 4625 events on the endpoint and will trigger at least one Wazuh authentication-failure rule within 60 seconds of the first attempt.

- **What would confirm it:**
  - 8 x 4625 events visible in the endpoint Security log with the correct source and account.
  - The corresponding events visible in Wazuh Discover within 60 seconds.
  - At least one Wazuh rule fired with a description mentioning repeated or multiple logon failures or wrong credentials.

- **What would refute it:**
  - Fewer than 8 events visible on the endpoint (some attempts lost before logging).
  - Events not visible in Wazuh despite being present on the endpoint (telemetry pipeline issue).
  - No Wazuh rule fired despite the events being present (detection gap, not a telemetry gap).
  - Events arrived in Wazuh but with incorrect source attribution (agent timestamping or parsing issue).

- **Lockout safety:** The Windows lockout threshold was checked before the test and is 10. 8 attempts were issued, which is below the threshold. No lockout is expected.

## 3. Scope and safety

- **Authorization:** [lab-safety.md](../../../docs/policies/lab-safety.md)
- **Target(s):** WIN-ENDPOINT-01, LNX-ENDPOINT-01
- **Source host:** ATTACK-01 
- **Lab segment:** host-only / internal
- **Pre-flight checklist completed:** pending
- **Snapshot name:** pending
- **Account used:** `labvictim` (to be created on both endpoints)

## 4. Environment

| Host | Role | OS | Agent status |
|---|---|---|---|
| SIEM-01 | Wazuh manager | Ubuntu | Active |
| WIN-ENDPOINT-01 | Windows endpoint | Windows 10 | Active |
| LNX-ENDPOINT-01 | Linux endpoint | Ubuntu | Active |
| ATTACK-01 | Simulation source | Ubuntu | Active |

**Telemetry validation reference:** TV-02, TV-03, TV-04, TV-05 (all PASS from
Phase 1).

## 5. Evidence

### 5.1 Evidence summary (planned)

| Evidence ID | Type | Description | Path |
|---|---|---|---|
| EV-01 | screenshot | Wazuh Discover: 4625 events from source | `evidence/screenshots/` |
| EV-02 | screenshot | Event Viewer detail of one 4625 | `evidence/screenshots/` |
| EV-03 | screenshot | Wazuh Discover: 4624 after the failures | `evidence/screenshots/` |
| EV-04 | log | Linux auth.log SSH failure lines | `evidence/logs/` |
| EV-05 | json | Exported Wazuh alert payload | `evidence/exports/` |

### 5.2 Key evidence details

### Successful authentication after failures

- **Query executed:** 4624 in window, filtered to account `labvictim` and source 192.168.56.40, LogonType 3 or 10.
- **Result:** zero row 
- **Interpretation:** No success followed the failures.

### 5.3 Gaps

(To be recorded at capture time.)

## 6. Timeline (UTC)

**Analysis window (UTC):** 2026-12-04T10:10:55Z to 2026-12-04T10:10:55Z plus 10 minutes
**Reason for window:** captures the burst, the 10-minute post-burst period for any follow-on success, and excludes the pre-test baseline.

Attempts are repeated and targeted: single account, single source, uniform scripted rate.

| # | Time (UTC) | Event | Host | User | Source | Evidence |
|---|---|---|---|---|---|---|
| TL-01 | | First failed auth | | labvictim | | EV-XX |
| TL-02 | | Nth failed auth | | labvictim | | EV-XX |
| TL-03 | | Successful auth | | labvictim | | EV-XX |
| TL-04 | | Wazuh alert observed | SIEM-01 | N/A | Wazuh | EV-XX |

## 7. MITRE ATT&CK mapping

| Tactic | Technique ID | Technique name | How it appears in this case | Evidence |
|---|---|---|---|---|
| Credential Access | T1110 | Brute Force | Repeated failed auths from one source | EV-XX |
| Initial Access | T1078 | Valid Accounts | Successful auth after failures | EV-XX |


## 8. Verdict

**Provisional severity:** Medium 

**Rationale (provisional):**

The burst produced 8 x 4625 events for `labvictim` from 192.168.56.40 within approximately 30 seconds, with uniform 3-second intervals. No 4624 success followed the failures, no lockout occurred, and no 4688 process activity is attributable to the session. Wazuh rule 60122 fired at 2026-12-04T10:10:41Z and rule 60204 fired at 2026-12-04T10:10:55Z, confirming the correlation path works. The provisional severity is **Medium**: the pattern is an unambiguous brute-force signature, the detection operated as designed, and there is no evidence of compromise.

**Final verdict:** pending (Day 11). Depends on process-level and session
verification.

**Confidence in provisional severity:** Medium 


**What would raise the severity:**
- A 4624 from 192.168.56.40 for `labvictim` anywhere in the analysis window or later (same source, same account).
- Any 4688 from the `labvictim` session after the burst.
- Any 4740 for `labvictim` on WIN-ENDPOINT-01.

**What would lower the severity:**
- A documented, authorized source for the failures other than ATTACK-01.
- Evidence the failures were generated by a misconfigured service rather than a deliberate attempt.


## 9. Response

- **Immediate actions taken:** pending
- **Containment / remediation steps (lab):** pending
- **What would be different in production:** pending
- **Escalation path:** pending

## 10. Improvements

| Area | Finding | Proposed change |
|---|---|---|
| Detection | pending | |
| Telemetry | pending | |
| Process | pending | |
| Documentation | pending | |

## 11. References

- Lab safety: [lab-safety.md](../../../docs/policies/lab-safety.md)
- Naming convention: [evidence-naming-convention.md](../../../docs/references/evidence-naming-convention.md)
- Windows cheat sheet: [windows-event-cheat-sheet.md](../../../docs/references/windows-event-cheat-sheet.md)
- Linux baseline table: [linux-event-baseline-table.md](../../../docs/references/linux-event-baseline-table.md)
- Evidence register: [evidence-register.csv](evidence-register.csv)