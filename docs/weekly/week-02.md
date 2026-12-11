# Week 02 Review

Week: 2026-11-24 to 2026-12-09 (finalized 2026-12-10)
Phase: 2 - Windows telemetry and first investigation

## Completed

- Windows authentication analysis guide (Day 08): comparison table for success / failure / lockout, correlation framework, priority matrix, baseline captures for Type 2, 3 and 7 logons.
- SOC-001 simulation (Day 09): 8 failed SMB authentications from ATTACK-01 against `labvictim` on WIN-ENDPOINT-01, raw evidence preserved before interpretation.
- SOC-001 triage (Day 10): analysis window established, per-event and correlation rules confirmed, no post-failure success observed, provisional severity Medium.
- SOC-001 timeline (Day 11): all 8 events individually timed, facts and assumptions separated, indicators extracted, six evidence gaps documented, preliminary verdict Benign True Positive.
- SOC-001 closure (Day 12): ATT&CK mapping with sub-technique reasoning, response section with production-vs-lab distinction, 24-hour delayed-success verification, final verdict, twelve improvements recorded.
- DE-001 detection (Day 13): Wazuh rule 100010 written, deployed and tested against 5 test cases (positive + 4 negatives), 8 evidence items captured.
- Investigation #1 published (Day 14): Executive Summary added to case.md, README updated with Investigations and Detections sections, Week 2 closed.

## Hours

- Day 08 (authentication analysis): approximately 3 hours.
- Day 09 (simulation execution): approximately 3 hours.
- Day 10 (triage): approximately 2 hours.
- Day 11 (timeline and facts): approximately 3 hours.
- Day 12 (ATT&CK, response, verdict): approximately 2 hours.
- Day 13 (DE-001 build and test): approximately 4 hours.
- Day 14 (publication and week close): approximately 2 hours.
- Week 02 total: approximately 19 hours.

## Blockers

None open. Two adjustments made during the week:

- DE-001 deployed rule ID is 100010, not 100001 (100001 was taken).
- DE-001 uses `if_sid` on the `authentication_success` rule group instead of the hardcoded 60106 ID, which is more resilient to Wazuh renumbering.

## Notable outcomes

- First detection rule in the portfolio (DE-001) derived directly from a case finding. The chain is: baseline -> simulation -> triage -> verdict -> detection, which is the loop the portfolio is meant to demonstrate.
- Rule 100010 was tested with 4 negative cases (failures only, success only, different source, different user). A rule that passes only the positive test is worse than no rule at all: it produces false positives that analysts learn to ignore.
- SOC-001 improvements table closed rows 2 and 3 with artifacts. Row 4 (Sysmon NetworkConnect verification) remains planned until that check is run explicitly.

## Next week

- Begin Investigation #02 (Suspicious PowerShell execution) if the Windows Sysmon telemetry supports it, or DE-002 (Linux SSH brute force) to mirror SOC-001 on the Linux side.
- If Investigation #02 goes first, the Windows baseline work from Phase 2 already covers 4688 with command line, which is the prerequisite.
- Plan the detection that emerges from #02 during its case closure, following the SOC-001 -> DE-001 pattern.

## Notes

The week's most useful insight was not that the detection worked. It was that
the detection as written would not have caught the next phase of the same
attack. Failures are loud. Success after failures is silent. DE-001 closes
that gap and is the first detection in this portfolio that maps to Initial
Access (T1078) rather than only to attack initiation.