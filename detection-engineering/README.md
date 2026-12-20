# Detection Engineering

Reusable detection rules derived from lab work.

## Purpose

Every detection in this folder was derived from a completed investigation, not from a detection wishlist. The pattern is: 
investigation → finding → detection → test → deployed rule 


DE-001 came from SOC-001. The next detection (DE-002) will come from the next case that exposes a gap. Detections without a case origin are not entered in the catalog.

## Why this exists

A SOC analyst's job is not to write rules. It is to catch threats. A detection is only useful if it fires on the threat and does not fire on everything else. Two failure modes:

- **Under-sensitive:** misses the threat entirely.
- **Over-sensitive:** fires on benign activity, so analysts learn to ignore alerts. Alert fatigue is a real failure mode, not a discipline problem.

The methodology in this folder exists to make sure new detections avoid both. It is deliberately lightweight: five phases, four artifacts, one gate.

## Detection lifecycle

| Phase | Output | Gate |
|---|---|---|
| 1. Proposal | Entry in `CATALOG.md` under "Proposed" | Named, has MITRE mapping |
| 2. Spec | `templates/detection-spec-template.md` filled in | Objective, data source, condition, severity documented |
| 3. Build | Rule XML, test plan, test script | Loads without error on SIEM-01 |
| 4. Test | Evidence set (positive + ≥3 negatives) | Acceptance criteria satisfied |
| 5. Review | `review.md` in the detection folder | Self-review completed before deploy |

Only after all five phases is a rule marked "Deployed" in the catalog.

## Testing philosophy

The single most important principle: **a rule that passes only the positive test is worse than no rule.**

A positive test proves the rule can fire. It does not prove the rule is correct. A rule with `level="12"` that fires on every 4624 logon would pass the positive test in one second and produce thousands of useless alerts.

Negative tests prove the rule does not fire on things that should not trigger it. The negatives are the rule's contract with the analyst. Every detection in this folder must include at minimum:

| Negative test | What it proves |
|---|---|
| Just the parent condition (failures only) | Does not fire without the child condition |
| Just the child condition (success only) | Does not fire without the parent condition |
| Parent + child for a different entity (different user) | `same_field` correlation works |
| Parent + child from a different source (different IP) | `same_field` source correlation works |

Additional negatives (different protocol, different logon type, out-of-hours activity) are encouraged but not required. The four above are the floor.

## Evidence philosophy

Every test produces evidence. Evidence is captured **before** interpretation, in the same commit as the test script. Evidence types:

| Type | Purpose |
|---|---|
| Screenshot of Discover query | Proves the rule fired (or did not) |
| Alert JSON export | Proves the rule payload contains expected fields |
| Endpoint log screenshot | Proves the raw event structure |
| Timing note | Proves the correlation window behaves as designed |

Evidence without the query text is not evidence. A screenshot of an alert proves the rule fired once, not that it fired for the right reason. The query string is part of the evidence.

## Structure
```
detection-engineering/
├── README.md ← this file
├── CATALOG.md ← registry of all detections and status
├── templates/
│ ├── detection-spec-template.md ← what every detection must document
│ └── acceptance-criteria-template.md ← what "done" means
└── DE-NNN-<slug>/
├── README.md ← objective, scope, design decisions
├── notes.md ← deployment verification, FPs, tuning history
├── review.md ← post-build self-review (good + noisy)
├── rule/
│ └── <rule-id>-<slug>.xml ← Wazuh rule
└── test/
├── test-plan.md ← test cases and expected results
├── test-script.sh ← automated execution (runs on ATTACK-01)
├── evidence-register.csv ← index of all test artifacts
└── evidence/
├── screenshots/
└── exports/
```

## What goes in each file

| File | Question it answers |
|---|---|
| `README.md` | What does this detection do and why? |
| `notes.md` | What is known about false positives and tuning? |
| `review.md` | What did we get right and what is noisy? |
| `rule/*.xml` | The rule itself |
| `test/test-plan.md` | What is tested and why? |
| `test/test-script.sh` | How the test is executed |
| `test/evidence-register.csv` | Where the proof is |

## Rules that are not allowed here

- **Rule without a case origin.** If no investigation produced the finding, the rule is a guess. Guesses belong in a scratchpad, not the catalog.
- **Rule without negative tests.** A rule that only passes the positive test is not tested.
- **Rule with a password in the test script.** The lab password and the wrong-password inputs are different things. Test inputs are fine to publish. Credentials never are.
- **Rule without a MITRE mapping.** Even if the mapping is "unmapped / behavior-based", it must be stated. Blank mapping means no ATT&CK thought.
- **Retroactive specs.** If a rule was built without a spec, either backfill the spec with a clear "written after rule" note, or mark the rule as "legacy" in the catalog. Silent retroactive specs are misleading.

## Detections that were reconsidered

If a rule is later found to be noisy, or superseded by a better rule, the catalog row is marked "Retired" with a link to the reason. Rules are not deleted. The history of a detection is part of the detection.

## References

- `CATALOG.md`: current status of every detection
- `docs/policies/lab-safety.md`: rules of engagement for lab testing
- `docs/references/evidence-naming-convention.md`: how evidence is named
- `investigations/`: case files that produced these detections

