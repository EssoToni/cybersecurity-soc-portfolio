# LinkedIn Post 02 (draft)

Status: draft
Target: Publication of Investigation #1 (SOC-001) and DE-001

---

Eight failed SMB logons against a Windows Server in 14 seconds.

Wazuh caught every one. Rules 60122 and 60204 fired as designed. The detection worked.

But after triaging the alert, I found the gap:

Neither rule would have caught what comes next.

A patient attacker who fails 8 times, waits an hour, then succeeds has just bypassed the entire rule set. The failures are loud. The success is silent.
The pattern that actually matters - multiple failures followed by a success from the same source - is invisible to per-event and threshold rules.

So I built DE-001: a Wazuh correlation rule that fires at level 12 when a Windows 4624 success follows multiple 4625 failures for the same account from the same source within 30 minutes. Maps to T1110.001 and T1078.

The rule itself is under 20 lines of XML. The hard part wasn't writing it.

The hard part was proving it does NOT fire on:

- Failures only (no success)
- Success only (no prior failures)
- Success from a different source IP
- Success for a different account

Four negative tests, four screenshots, plus one positive. A rule that passes only the positive test is worse than no rule: it produces alerts analysts learn to ignore.

Full case file, rule, test plan and evidence in the repo. Link in comments.

#SOC #DetectionEngineering #Wazuh #BruteForce #BlueTeam #MITREATTACK
