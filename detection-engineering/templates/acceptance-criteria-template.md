# Detection Acceptance Criteria

> Copy this checklist into the detection's `spec.md` at build time.
> Every box must be checked before the rule is marked "Deployed" in
> `CATALOG.md`. Unchecked boxes mean the rule is not done.

## Specification

- [ ] Detection ID assigned (DE-NNN) and added to `CATALOG.md` under "Proposed"
- [ ] Spec written using `detection-spec-template.md`
- [ ] Objective stated in one sentence
- [ ] Data source and event IDs documented
- [ ] Condition described in SIEM-agnostic language
- [ ] Severity assigned with rationale
- [ ] MITRE technique and sub-technique mapped
- [ ] Origin case linked (SOC-NNN)
- [ ] Known false positives documented

## Build

- [ ] Rule XML written and follows the lab's rule ID convention
- [ ] Rule ID range verified free (`wazuh-control check-rules`)
- [ ] Rule loads without error on SIEM-01
- [ ] Wazuh manager restarts cleanly after deploy
- [ ] Rule description is actionable (contains the fields an analyst needs to pivot on)

## Test

- [ ] Test plan written with at least 5 test cases
- [ ] Test script exists and is runnable
- [ ] Test script does not contain credentials (uses env vars)
- [ ] Positive test (TC-01) executed, rule fires
- [ ] Negative test 1: parent only, no child (rule does not fire)
- [ ] Negative test 2: child only, no parent (rule does not fire)
- [ ] Negative test 3: different entity (rule does not fire)
- [ ] Negative test 4: different source (rule does not fire)
- [ ] Every test case has an evidence artifact captured

## Evidence

- [ ] Evidence register updated (`test/evidence-register.csv`)
- [ ] Every row resolves to an actual file in `test/evidence/`
- [ ] Screenshots show the query text, not just the result
- [ ] At least one alert JSON export (positive test)
- [ ] No credentials visible in any published artifact
- [ ] No personal identifiers visible in any published artifact

## Review

- [ ] `review.md` written with self-review
- [ ] Section "What is good" has at least 5 items
- [ ] Section "What is noisy / potential weaknesses" has at least 5 items
- [ ] Follow-up items for each weakness are recorded (or explicitly declined with reason)

## Deployment

- [ ] Rule deployed to `/var/ossec/etc/rules/local_rules.xml` on SIEM-01
- [ ] Rule tested on production-equivalent lab (not just in isolation)
- [ ] `notes.md` deployment verification section filled in
- [ ] `notes.md` tuning history updated
- [ ] `CATALOG.md` status changed from "In testing" to "Deployed"

## Post-deployment monitoring

Not a gate, but recorded:

- [ ] How long will the rule run before the first tuning review? (7 days recommended)
- [ ] What metric indicates the rule is too noisy? (e.g. >10 alerts/day in the lab)
- [ ] What triggers retirement? (e.g. superseded by a better rule, MITRE deprecation, Wazuh renumbering)

## Sign-off

| Field | Value |
|---|---|
| Reviewer | (self-review for portfolio; peer review for production) |
| Date | YYYY-MM-DD |
| Outcome | Accepted / Accepted with follow-ups / Rejected |
| Notes | (any residual concern) |
