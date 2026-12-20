# Detection Specification Template

> Copy this template to `detection-engineering/DE-NNN-<slug>/spec.md`.
> Fill in every field. Do not leave fields as "TBD" when the rule is
> written. If a field is genuinely not applicable, write "N/A" and a
> one-line reason.

## Identification

| Field | Value |
|---|---|
| **Detection ID** | DE-NNN |
| **Name** | (short, descriptive, unique) |
| **Author** | (your name or handle) |
| **Date proposed** | YYYY-MM-DD |
| **Origin case** | SOC-NNN (or "none, hypothesis") |
| **Status** | Proposed / In spec / In development / In testing / Deployed / Retired |

## Objective

One sentence. What does this detection fire on, and why is that worth an alert?

Example: "Detect a Windows 4624 success that follows multiple 4625
failures for the same account from the same source within 30 minutes,
indicating a probable brute-force that succeeded."

If you cannot write this in one sentence, the detection is doing too much. Split it.

## Data source

| Field | Value |
|---|---|
| **Log source** | (Windows Security Event Log / Sysmon / Linux auditd / Wazuh alerts / ...) |
| **Event IDs** | (4624, 4625, ...) |
| **Agent type** | (Windows Wazuh agent, Linux Wazuh agent, network sensor) |
| **Fields required** | (win.eventdata.targetUserName, win.eventdata.ipAddress, ...) |
| **Preconditions** | (audit policy, Sysmon config, any configuration that must be in place) |

If a required field can be empty in some events, note it here. An empty field is a source of silent correlation failures.

## Condition

The logic. Written so a human can implement it in any SIEM.

- **Parent event(s):** what must have happened
- **Child event(s):** what must happen after
- **Correlation:** how parent and child are linked (same user, same source, same host, within N seconds)
- **Exclusions:** what should be filtered out and why

Example:
When:
Windows 4624 success (any child rule of authentication_success)
AND same user (targetUserName) as a prior 60122 alert
AND same source IP (ipAddress) as that prior alert
AND the 60122 alert occurred within the last 1800 seconds
AND the 4624 is not from loopback or empty source
Then:
Fire at level 12


## Severity

| Field | Value |
|---|---|
| **Level** | (Wazuh level, or equivalent severity) |
| **Rationale** | (why this level, not higher or lower) |
| **Escalation** | (what happens when this fires: which tier, which action) |

## References

- **MITRE ATT&CK:** (technique and sub-technique if applicable)
- **SOC case:** link to `investigations/SOC-NNN/case.md` and the improvement row
- **External:** (blog, vendor doc, MITRE page, Sigma rule)
- **Related detections:** any DE-NNN that overlaps or complements this one

## Tuning notes

Expected noise. Written before deployment, updated after.

| Known false positive | Why it fires | How an analyst distinguishes it |
|---|---|---|
| | | |

## Acceptance criteria

A copy of the checklist from `acceptance-criteria-template.md`, filled in at build time. The rule is not "done" until every box is checked.

## Revision history

| Date | Change | Reason |
|---|---|---|
| YYYY-MM-DD | Initial spec | Derived from SOC-NNN |
