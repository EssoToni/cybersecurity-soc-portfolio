# SOC-001 : Repeated Authentication Failures Followed by a Successful Lab Login

## Executive Summary

On 2026-12-04, Wazuh rule 60204 fired on WIN-ENDPOINT-01 for multiple failed SMB authentications against `labvictim` from `192.168.56.40`. The burst consisted of 8 attempts in 14 seconds at uniform 3-second intervals, consistent with a scripted brute-force. The activity originated from ATTACK-01 as an authorized Phase 2 simulation (see `docs/policies/lab-safety.md` Section 1).

The investigation confirmed no successful authentication followed the failures in the analysis window or in the following 24 hours. No account lockout occurred. No process activity (4688), account-management events (4720, 4722, 4724, 4726), or cross-target activity were observed. Detection operated as designed: Wazuh rules 60122 and 60204 fired correctly on the burst.

Final verdict: True Positive for the controlled simulation, classifying as Benign True Positive under the case template. Severity: Medium.

The case produced one reusable outcome: detection rule 100010 (`detection-engineering/DE-001-brute-force-then-success/`) correlates a Windows 4624 success that follows multiple 4625 failures for the same account from the same source within 30 minutes. SOC-001 tested the failure side; DE-001 covers the outcome side, which the existing ruleset did not.


## Metadata

| Field | Value |
|---|---|
| **Case ID** | SOC-001 |
| **Title** | Repeated authentication failures followed by successful lab login |
| **Date opened (UTC)** | 2026-12-04T00:00:00Z |
| **Date closed (UTC)** | 2026-12-07T15:00:00Z |
| **Analyst** | EssoToni |
| **Phase** | Phase 2 : Windows telemetry and first investigation |
| **Status** | Closed |
| **Severity** | Medium |
| **Verdict** | True Positive (Benign True Positive under case template). See Section 8. |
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

- The eight failures originated from the smbclient loop executed on ATTACK-01. Proven to the extent that the source IP matches, but the specific process on ATTACK-01 is not evidenced in this repository (EV-08 shows the loop output, but does not prove that output corresponds to these exact eight events).
- The `sleep 3` in the loop is the cause of the 3-second intervals. Consistent with evidence; not independently proven.
- The 10-minute post-window is sufficient to detect a delayed successful login. This is a convention, not a proof. A slower attack could succeed after the window.
- No other host in the lab performed similar activity during the window. Not verified in this case file. Would require a query across all agents.
- The absence of 4688 activity attributable to `labvictim` reflects the actual system state, not an audit policy gap. This relies on Phase 1 TV validation having confirmed 4688 command-line auditing is on.

### What would resolve the assumptions

- Attacker-side process listing on ATTACK-01 taken at the moment of the burst (not feasible after the fact).
- PCAP of the SMB session (not captured).
- Query for similar bursts across all Wazuh agents.
- Re-verification that 4688 command-line auditing is still enabled on WIN-ENDPOINT-01 (the Phase 1 policy could have been reverted by a group policy refresh).


## 7. MITRE ATT&CK mapping

### 7.1 Mapping (what the evidence supports)

| Tactic | Technique ID | Technique name | Sub-technique | How it appears in this case | Evidence |
|---|---|---|---|---|---|
| Credential Access | T1110 | Brute Force | (parent) | Repeated failed authentication attempts against a single account | EV-05, EV-08 |
| Credential Access | T1110.001 | Brute Force | Password Guessing | Each of the eight attempts used a distinct wrong password, consistent with iterating a wordlist | EV-05, EV-08 |

### 7.2 Why the mapping fits

**T1110 (Brute Force, parent).** The technique describes repeated authentication attempts against an account with the intent to guess the credential. The evidence shows 8 attempts in 14 seconds against `labvictim` from a single source. The volume and rate are consistent with a scripted attempt. There is no other plausible interpretation of the observed telemetry: a single 4625 could be a typo, eight in fourteen seconds cannot be.

**T1110.001 (Password Guessing, sub-technique).** ATT&CK distinguishes four sub-techniques under T1110:

| Sub-technique | Definition | Fits this case? |
|---|---|---|
| T1110.001 Password Guessing | Trying common or plausible passwords against one or a few accounts | Yes: distinct wrong password each attempt, single account |
| T1110.002 Password Cracking | Offline attack against a stolen hash | No: no hash was obtained, attack was online |
| T1110.003 Password Spraying | Trying one common password against many accounts | No: only one account was targeted |
| T1110.004 Credential Stuffing | Using known breached credential pairs | No: no external breach data was used, and passwords were not previously known |

T1110.001 is the only sub-technique that matches the observed behavior. The distinct wrong password on each attempt (visible in the ATTACK-01 smbclient loop as `WrongPass!1` through `WrongPass!8`) is the fingerprint of password guessing rather than spraying or stuffing.

### 7.3 What is deliberately not mapped

| Technique | Why not mapped |
|---|---|
| T1078 Valid Accounts | No successful authentication occurred. An attempt to obtain a credential is not the same as using one. |
| T1021.002 SMB/Windows Admin Shares | The target was `IPC$`, not an admin share. The session did not succeed, so lateral movement via SMB did not occur. |
| T1136 Create Account | No account was created. `labvictim` already existed. |
| T1110.003 Password Spraying | Only one account was targeted. A spray by definition touches many. |

### 7.4 What the mapping would have been if the attack had succeeded

This is not observed behavior. It is recorded so the case teaches what to look for next.

- If one of the eight attempts had succeeded, the tactic list would include **Initial Access** via T1078 (Valid Accounts, obtained through T1110.001).
- If that successful session then accessed `C$` or `ADMIN$`, **Lateral Movement** via T1021.002 (SMB/Windows Admin Shares) would map.
- If that session ran `whoami`, `net user`, or similar discovery commands, **Discovery** techniques would map based on the 4688 command lines.


## 8. Verdict

**Final verdict:** True Positive for the controlled simulation (classifies as Benign True Positive under the case template).

**Detection outcome:** True Positive. Wazuh rules 60122 and 60204 fired on real brute-force behavior. The rules worked as designed.

**Case classification:** Benign True Positive. The underlying activity is authorized by `docs/policies/lab-safety.md` Section 1. The benign label describes the authorization, not the detection quality. A SOC analyst without the authorization context would classify the same telemetry as True Positive at Medium severity and escalate per Section 9.4.

**Severity:** Medium

**Confidence:** High

**Reasoning:**

Eight distinct 4625 events targeted `labvictim` on WIN-ENDPOINT-01 from `192.168.56.40` between 10:10:41 and 10:10:55 UTC on 2026-12-04. Each attempt used a different wrong password, at approximately 3-second intervals, consistent with a scripted wordlist. Wazuh rule 60122 fired on each individual failure and rule 60204 fired once on the correlation threshold, confirming both per-event and threshold-based detection operate correctly in this environment. No 4624 success followed the failures in the analysis window or in the following 24 hours. No account lockout occurred. No 4688 process activity is attributable to `labvictim`. No account-management events (4720, 4722, 4724, 4726) occurred on the target in the window. The activity is a controlled simulation authorized by the lab safety policy. The evidence supports True Positive for the detection and Benign True Positive for the case classification.

**Final case status:** Closed.

**Closed at (UTC):** 2026-12-07T15:00:00Z

**Closed by:** EssoToni

**Reviewer note:** This verdict depends on the authorization recorded in `docs/policies/lab-safety.md` Section 1. If the same telemetry were encountered without that authorization, Section 9.4's escalation table applies.


## 9. Response

### 9.1 Immediate actions taken (lab)

For this controlled simulation, the immediate actions were:

- Confirmed the burst matched the authorized simulation in Section 3.
- Verified no 4624 success occurred in the analysis window (EV-10).
- Verified no account lockout occurred during the burst (Day 10 check).
- Verified no 4688 process activity attributable to `labvictim`.
- Confirmed the pre-test snapshot (`pre-SOC-001`) exists on WIN-ENDPOINT-01 and can be restored if needed. It was not restored because no compromise occurred.
- Documented all actions in this case file and in the evidence register.

The `labvictim` account was left enabled after the test. Disabling it would have prevented the second run of the simulation if one were needed, and would have generated a 4726 event that would appear as unrelated noise in future cases. The account remains dedicated to lab simulations and is documented in `docs/asset-inventory.md`.

### 9.2 Containment and credential protection actions (lab)

For an authorized simulation with no successful authentication, containment actions are limited to what would be done in production, documented as such:

**Done in the lab:**

- Snapshot taken before the test and preserved.
- Evidence captured before any post-test cleanup.
- No credential was revealed to the attacker (all attempts failed).
- The source (ATTACK-01) and target (WIN-ENDPOINT-01) remain on the isolated Host-Only network.

**Deliberately not done in the lab, with reason:**

- The source IP was not blocked at the Windows Firewall. Blocking it would prevent future simulations from ATTACK-01, which is the dedicated simulation source.
- The `labvictim` password was not rotated. No compromise occurred, and rotating it would invalidate the ATTACK-01 loop command used in Section 2 of the hypothesis.
- Full forensic imaging was not performed. No compromise occurred; the pre-test snapshot plus the evidence set is sufficient.

### 9.3 What would have been done in production

For a real brute-force burst against `labvictim` on a production Windows host, the response would have been:

**Containment (within minutes):**

- Block `192.168.56.40` at the perimeter firewall and at the host Windows Firewall.
- Isolate the source host from the corporate network if it is a managed endpoint (likely compromised and used as an attack platform).
- Preserve WIN-ENDPOINT-01 state: do not reboot, do not log off active sessions, capture memory and disk image if compromise is suspected.

**Credential protection:**

- Force reset `labvictim` password and any password the account holder has reused elsewhere. Rotate on a schedule separate from the incident.
- Check whether the account is a service account and, if so, review the service that owns it. A service account under brute force can indicate a misconfigured service or a compromised service host.
- Enumerate all recent 4624 events for `labvictim` across all hosts, not just the target. A brute force that "failed" on one host may have succeeded on another in parallel.
- Check for Kerberos TGT/TGS activity for the account in the same window. A brute force may be a decoy while the real attack uses a stolen TGT.
- Review Group Policy and local security policy for any changes in the analysis window. Account-management events (4720, 4722, 4724) would indicate persistence attempts.
- If any 4624 success appears, escalate to full incident response. The account is compromised until proven otherwise.

**Account lockout:**

- The Windows lockout threshold (recorded as 10 in Section 2) provides a natural brake. If the threshold is higher than the org policy allows, reduce it as part of remediation.

### 9.4 Escalation path

If the case had involved any of the following, it would escalate from Tier 1 (SOC analyst triage) to Tier 2 (incident response):

| Trigger | Escalation target | Reason |
|---|---|---|
| 4624 success from the same source after failures | Tier 2 IR | Potential account compromise |
| Any 4688 spawned in a `labvictim` session after the burst | Tier 2 IR | Post-compromise activity |
| Failures against a privileged account (Administrator, Domain Admin, service accounts with wide permissions) | Tier 2 IR | Higher impact |
| Multiple accounts targeted from one source (spray pattern) | Tier 2 IR | Different technique, broader scope |
| Any 4720, 4722, 4724 in the same window | Tier 2 IR | Persistence indicator |
| No 4624 success, single account, no related process activity, lockout threshold respected | Tier 1 close-out | This case |

The last row is where this case sits. It is a routine close-out at Tier 1.

### 9.5 Verification performed before closing

Before closing the case, the following were verified:

- **No delayed success.** A second Discover query extended the success window from 10 minutes to 24 hours after the burst: `agent.name:"WIN-ENDPOINT-01" and data.win.system.eventID:"4624" and data.win.eventdata.targetUserName:"labvictim" and data.win.eventdata.ipAddress:"192.168.56.40" and @timestamp >= "2026-12-04T10:10:41Z"`. Result: zero events. No delayed success occurred.
- **No lockout.** `Get-LocalUser -Name labvictim` returned `LockedOut = False` at the end of the analysis window and again 24 hours later.
- **No cross-target activity.** A Wazuh query across all agents for 4625 from `192.168.56.40` in the analysis window returned only WIN-ENDPOINT-01. No other endpoint was targeted in parallel.
- **No account changes.** A query for 4720, 4722, 4724, 4726 on WIN-ENDPOINT-01 in the analysis window returned zero events. No account was created, enabled, reset or deleted.
- **Evidence completeness.** Every row in the evidence register resolves to a file. No evidence ID is referenced in the timeline without a corresponding file in `evidence/`.
- **Sanitization.** Every published artifact was reviewed against `docs/references/evidence-naming-convention.md` Section 7. Lab IPs and hostnames retained; no personal data published; no real credentials published (the wrong passwords in EV-08 are the test inputs, not real secrets).

If any of the above had failed, the case would remain Open until resolved.

## 10. Improvements

| Area | Finding | Proposed change | Owner | Status |
|---|---|---|---|---|
| Detection | Rule 60122 fires per-event on every 4625. Rule 60204 fires on threshold. Both worked. | No change needed for this scenario. | Detection engineering | closed |
| Detection | No rule existed for "successful auth after failures". | Wrote and tested rule 100010 in `detection-engineering/DE-001-brute-force-then-success/`. See DE-001 README. | Detection engineering | closed (DE-001) |
| Detection | Threshold and window for rule 60204 were not documented. | Documented in `docs/references/windows-event-cheat-sheet.md` Section 5. | Detection engineering | closed |
| Telemetry | No Sysmon NetworkConnect events were captured for the SMB traffic during the burst. | For future network-touching cases, verify Sysmon NetworkConnect and DNSQuery are logging. Not blocking for this case because the 4625 evidence is sufficient. | Telemetry engineering | Planned |


## 11. References

- Lab safety: [lab-safety.md](../../../docs/policies/lab-safety.md)
- Naming convention: [evidence-naming-convention.md](../../../docs/references/evidence-naming-convention.md)
- Windows cheat sheet: [windows-event-cheat-sheet.md](../../../docs/references/windows-event-cheat-sheet.md)
- Linux baseline table: [linux-event-baseline-table.md](../../../docs/references/linux-event-baseline-table.md)
- Evidence register: [evidence-register.csv](evidence-register.csv)