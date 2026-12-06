# SOC-001 : Repeated Authentication Failures Followed by a Successful Lab Login

## Metadata

| Field | Value |
|---|---|
| **Case ID** | SOC-001 |
| **Title** | Repeated authentication failures followed by successful lab login |
| **Date opened (UTC)** | 2026-10-31 |
| **Date closed (UTC)** | |
| **Analyst** | EssoToni |
| **Phase** | Phase 2 : Windows telemetry and first investigation |
| **Status** | In progress |
| **Severity** | Medium (provisional) |
| **Verdict** | (pending) |
| **Related cases** | - |

## 1. Alert / Trigger

- **Alert source:** Wazuh (rules for repeated authentication failures exact rule IDs to be recorded at capture time)
- **Alert text / rule description:** Microsoft-Windows-Security-Auditing,4625,Logon,"An account failed to log on.
- **First seen (UTC):** 2026-12-04T10:10:41Z
- **Detection rule or query used:** 60122: Logon Failure - Unknown user or bad password **and** 60204:	Multiple Windows Logon Failures
- **Raw alert artifact:** EV-07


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
| SIEM-01 | Wazuh manager | Linux | Active |
| WIN-ENDPOINT-01 | Windows endpoint | Windows Server 2019 | Active |
| LNX-ENDPOINT-01 | Linux endpoint | Ubuntu Server 24.04 | Active |
| ATTACK-01 | Simulation source | Linux | N/A (not monitored) |

**Telemetry validation reference:** TV-02, TV-03, TV-04, TV-05 (all PASS from Phase 1).

## 5. Evidence

## 5a. Indicators observed

These are the identifiers that appeared in this case. They are lab-internal and not "threat intelligence". In a production case, the same table would be handed to a threat intelligence team for enrichment, blocking or hunting.

| Indicator | Type | Value | Role | Confidence |
|---|---|---|---|---|
| Source IPv4 | network | 192.168.56.40 | origin of the burst | confirmed (EV-05) |
| Source hostname (NetBIOS, as reported) | host | ATTACK-01 | attacker-side identity as seen by target | confirmed (EV-05) |
| Target hostname | host | WIN-ENDPOINT-01 | target | confirmed (EV-05) |
| Target IPv4 | network | 192.168.56.30 | target | confirmed |
| Target account | identity | `labvictim` | account under attack | confirmed (EV-05) |
| Protocol | network | SMB (445/tcp) | transport | inferred from smbclient, not from the 4625 event itself |
| Authentication | network | NTLM | auth package | confirm from 4625 NTLM field |
| Logon type | behavior | 3 (Network) | how the attempt was made | confirmed (EV-05) |
| Failure signature | behavior | Status=0xC000006D, SubStatus=0xC000006A | bad-password pattern | confirm from B.1 output |
| Attempt rate | behavior | ~3 second intervals | pacing | observed (EV-05) |
| Attempt volume | behavior | 8 in ~14 seconds | burst signature | observed (EV-05) |

The indicators above are lab-internal. They describe what the case observed, not what a detection engineer would block. In a production investigation, the source IP and NetBIOS name would be blocked or investigated; the account would be checked for other activity; the target would be reviewed for post-authentication actions.


### 5.2 Key evidence details

### Successful authentication after failures

- **Query executed:** 4624 in window, filtered to account `labvictim` and source 192.168.56.40, LogonType 3 or 10.
- **Result:** zero rows 
- **Interpretation:** No success followed the failures.


### 5.3 Gaps

| # | Gap | Impact on confidence | How it would be closed |
|---|---|---|---|
| G-01 | No PCAP of the SMB session | Medium. Cannot independently verify the exact packet-level behavior or confirm NTLM was the only auth method attempted. | Capture with tcpdump on ATTACK-01 during a future run. |
| G-02 | No process listing on ATTACK-01 at the time of the burst | Low. The smbclient loop output (EV-08) is sufficient evidence that the loop ran. But the exact PID, user and command line running it are not captured. | Save `ps -ef` snapshot alongside the loop output in future runs. |
| G-03 | No cross-agent search for similar bursts during the window | Medium. Only WIN-ENDPOINT-01 was checked. Another endpoint could have been targeted simultaneously. | One Wazuh query across all agents for the window. |
| G-04 | 4688 audit-policy re-verification not performed during the case | Low. Phase 1 TV-04 confirmed 4688 with command line was enabled. But a group-policy refresh could have reverted it. | Re-run `auditpol /get /subcategory:"Process Creation"` and capture the output. |
| G-05 | Post-window success check covered only 10 minutes | Low. A patient attacker could succeed later. | Extend the check window in future cases or check on a rolling basis. |

### Impact of gaps on the verdict

G-01 and G-03 are the two gaps that could change the verdict. G-01 would matter if there were any question about what protocol or auth method was attempted. G-03 would matter if the current "single target" claim turns out to be wrong. Neither is likely given the controlled nature of the test, but neither is proven by the current evidence set.

G-02, G-04 and G-05 do not affect the verdict. They affect confidence in the "no post-failure activity" claim, which is a supporting conclusion, not the primary verdict.


## 6. Timeline (UTC)

**Analysis window:** 2026-12-04T10:10:41Z to 2026-12-04T10:20:55Z (burst + 10 min)
**Reason for window:** captures the burst, the 10-minute post-burst period for any follow-on success, and excludes the pre-test baseline.

| # | Time (UTC) | Event | Host | User | Source | Evidence |
|---|---|---|---|---|---|---|
| TL-00 | 2026-12-04T10:10:00Z | Baseline confirmed: 4625 count on endpoint and in Wazuh within normal range for WIN-ENDPOINT-01 | WIN-ENDPOINT-01 / SIEM-01 | n/a | n/a | EV-01, EV-02 |
| TL-01 | 2026-12-04T10:10:41.549Z | Failed SMB logon, Type 3, Status=0xC000006D, SubStatus=0xC000006A | WIN-ENDPOINT-01 | labvictim | 192.168.56.40 | EV-05 |
| TL-02 | 2026-12-04T10:10:43.715Z | Failed SMB logon, Type 3 | WIN-ENDPOINT-01 | labvictim | 192.168.56.40 | EV-05 |
| TL-03 | 2026-12-04T10:10:45.892Z | Failed SMB logon, Type 3 | WIN-ENDPOINT-01 | labvictim | 192.168.56.40 | EV-05 |
| TL-04 | 2026-12-04T10:10:48.038Z | Failed SMB logon, Type 3 | WIN-ENDPOINT-01 | labvictim | 192.168.56.40 | EV-05 |
| TL-05 | 2026-12-04T10:10:49.977Z | Failed SMB logon, Type 3 | WIN-ENDPOINT-01 | labvictim | 192.168.56.40 | EV-05 |
| TL-06 | 2026-12-04T10:10:51.928Z | Failed SMB logon, Type 3 | WIN-ENDPOINT-01 | labvictim | 192.168.56.40 | EV-05 |
| TL-07 | 2026-12-04T10:10:53.903Z | Failed SMB logon, Type 3 | WIN-ENDPOINT-01 | labvictim | 192.168.56.40 | EV-05 |
| TL-08 | 2026-12-04T10:10:55.724Z | Failed SMB logon, Type 3 (last of burst) | WIN-ENDPOINT-01 | labvictim | 192.168.56.40 | EV-05 |
| TL-09 | 2026-12-04T10:10:41Z | Wazuh rule 60122 fired on first 7 4625 (per-event detection) | SIEM-01 | n/a | Wazuh | EV-07 |
| TL-10 | 2026-12-04T10:10:55Z | Wazuh rule 60204 fired (correlation threshold met) on 8th 4625 | SIEM-01 | n/a | Wazuh | EV-07 |
| TL-11 | 2026-12-04T10:20:55Z | Analysis window closed. No 4624 for labvictim from 192.168.56.40 in the window. | SIEM-01 | n/a | Wazuh | EV-10 |
| TL-12 | 2026-12-04T10:25:00Z | Post-window endpoint check: no 4688 attributable to labvictim, no 4740 for labvictim | WIN-ENDPOINT-01 | n/a | n/a | Day 10 triage note |

**Interval analysis:** mean interval between consecutive 4625 events is approximately 3.0 seconds (consistent with the `sleep 3` in the Day 09 smbclient loop plus authentication round-trip). No jitter or rate change across the burst.

## 6a. Facts and assumptions

### Facts (observable in evidence)

- Eight 4625 events occurred on WIN-ENDPOINT-01 between 2026-12-04T10:10:41Z and 2026-12-04T10:20:55Z (EV-05).
- All eight targeted `labvictim` (EV-05).
- All eight had `IpAddress = 192.168.56.40` (EV-05).
- All eight had `LogonType = 3` (EV-05).
- All eight had Status/SubStatus codes consistent with bad password (EV-05).
- Wazuh received the burst; rules 60122 and 60204 fired as recorded (EV-04, EV-07).
- No 4624 for `labvictim` from 192.168.56.40 occurred in the analysis window (EV-10).
- No 4740 for `labvictim` occurred in the analysis window.
- No 4688 attributable to `labvictim` occurred in the window.

### Assumptions (believed but not directly proven by evidence in this file)

- The eight failures originated from the smbclient loop executed on ATTACK-01.
  Proven to the extent that the source IP matches, but the specific process on
  ATTACK-01 is not evidenced in this repository (EV-08 shows the loop output,
  but does not prove that output corresponds to these exact eight events).
- The `sleep 3` in the loop is the cause of the 3-second intervals. Consistent
  with evidence; not independently proven.
- The 10-minute post-window is sufficient to detect a delayed successful login.
  This is a convention, not a proof. A slower attack could succeed after the
  window.
- No other host in the lab performed similar activity during the window.
  Not verified in this case file. Would require a query across all agents.
- The absence of 4688 activity attributable to `labvictim` reflects the
  actual system state, not an audit policy gap. This relies on Phase 1 TV
  validation having confirmed 4688 command-line auditing is on.

### What would resolve the assumptions

- Attacker-side process listing on ATTACK-01 taken at the moment of the burst
  (not feasible after the fact).
- PCAP of the SMB session (not captured).
- Query for similar bursts across all Wazuh agents.
- Re-verification that 4688 command-line auditing is still enabled on
  WIN-ENDPOINT-01 (the Phase 1 policy could have been reverted by a group
  policy refresh).


## 7. MITRE ATT&CK mapping

| Tactic | Technique ID | Technique name | How it appears in this case | Evidence |
|---|---|---|---|---|
| Credential Access | T1110 | Brute Force | Repeated failed auths from one source | EV-05,EV-08 |
| Credential Access | T1110.001 | Password Guessing | Each attempt used a distinct wrong password, consistent with a wordlist | EV-05, EV-08 |

T1078 (Valid Accounts) is not mapped. No successful authentication occurred, so no valid credential was used. An attempt to obtain one is not the same as using one.


## 8. Verdict

**Provisional severity:** Medium 

**Rationale (provisional):**

The burst produced 8 x 4625 events for `labvictim` from 192.168.56.40 within approximately 30 seconds, with uniform 3-second intervals. No 4624 success followed the failures, no lockout occurred, and no 4688 process activity is attributable to the session. Wazuh rule 60122 fired at 2026-12-04T10:10:41Z and rule 60204 fired at 2026-12-04T10:10:55Z, confirming the correlation path works. The provisional severity is **Medium**: the pattern is an unambiguous brute-force signature, the detection operated as designed, and there is no evidence of compromise.

**Preliminary verdict:** Benign True Positive

**Reasoning:**

The alert described repeated failed authentications against a single account from a single source in a short window. That description matches what occured in the telemetry. The detection operated as designed: both the per-event rule(60122) and the correlation rule (60204) fired. The activity was an authorized test executed from ATTACK-01 as part of the lab's phase 2 exercise, which is why the verdict is Benign under the case template's definitions.

An analyst without knowledge of the test would reach True positive at the same Medium severity. The benign classification on external context (The test authorization in `docs/policies/labsafety.md`), not on any field in the telemetry. this is an honest difference between a lab and a production case: the analyst in production would not have the authorization context, and would escalate.


**Confidence** High (for the benign TP verdict, because the test context is documented and the telemetry matches). 


**What would raise the severity:**
- A 4624 from 192.168.56.40 for `labvictim` anywhere in the analysis window or later (same source, same account).
- Any 4688 from the `labvictim` session after the burst.
- Any 4740 for `labvictim` on WIN-ENDPOINT-01.

**What would lower the severity:**
- Evidence the failures were generated by a misconfigured service rather than a deliberate attempt. Not applicable here: the source and mechanism are known.

**Final verdict:** pending until Day 12 closes the response and improvement sections. The preliminary verdict above is what Day 12 starts from.

**Confidence in preliminary verdict:** High.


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