# DE-001 Review

Post-deployment self-review. Written 2026-12-14, one week after deployment. This review feeds directly into DE-002 (Linux SSH equivalent) and into future Windows detections.

## What is good

Preserve these choices in future detections.

### 1. `if_group` instead of `if_sid`

Matching on `authentication_success` (the group) rather than 60106 (the specific rule) is more resilient to Wazuh renumbering. If Wazuh later splits or merges child rules, the group name is more likely to remain than the specific parent ID. Preserve this pattern: prefer groups over specific rule IDs unless a specific rule ID is the only correct match.

### 2. Explicit `<same_field>` paths

The shorthand `<same_user>` and `<same_source_ip>` do not populate on Windows EventChannel data. The explicit paths (`win.eventdata.targetUserName`, `win.eventdata.ipAddress`) work. This was discovered during build and fixed. Preserve: always use explicit JSON paths on Windows data sources.

### 3. Negate filter for local and loopback sources

The regex `^(?:-|127\.0\.0\.1|::1|::ffff:127\.0\.0\.1)?$` excludes console logons and loopback auth from correlation. Without it, a console logon following a 60122 fires a false positive. Preserve: every correlation rule that includes source IP must exclude local sources.

### 4. Four negative tests, not just a positive test

TC-02 through TC-05 cover:
- Parent only (no child)
- Child only (no parent)
- Different source IP
- Different target user

The four negatives prove the rule is not over-broad. Preserve: the minimum for any new detection is four negatives matching these four shapes.

### 5. MITRE mapping uses sub-technique

T1110.001 (Password Guessing) was mapped, not just T1110 (Brute Force). The sub-technique is more defensible because the evidence (distinct wrong password per attempt) rules out the other sub-techniques (spraying, stuffing, cracking). Preserve: if a sub-technique exists, map it. The parent alone is a placeholder.

### 6. Actionable description

The description includes `$(win.eventdata.targetUserName)` and `$(win.eventdata.ipAddress)`. An analyst reading the alert text sees the account under attack and the source IP without needing to pivot into the raw event. Preserve: descriptions include the two or three fields an analyst would otherwise need to extract manually.

### 7. Level 12 escalation

Level 12 is higher than the parent rule 60122 (level 10) because a successful authentication is more severe than a failed one. If a similar rule fires and is not filtered, escalation is warranted. Preserve: severity reflects outcome, not just pattern.

### 8. Design decisions documented

The three deviations from initial draft (if_group, explicit same_field, negate filter) are all explained in the README's "Design decisions" section. Preserve: any design choice that differs from the obvious implementation is documented with a reason.

### 9. Tuning history recorded

Four rows in `notes.md` describe what changed and why. A future analyst who reads this rule in eight months can reconstruct the reasoning. Preserve: tuning history is not optional.

## What is noisy / potential weaknesses

These are honest limitations. None of them invalidate the rule. Each is either an accepted trade-off or a future improvement to be captured in `CATALOG.md` or as a new DE-NNN.

### 1. `frequency="2"` with `timeframe="1800"` can false positive on service accounts

A service account that rotates credentials, fails twice due to a misconfigured service, and then succeeds on the third attempt fires this rule. The pattern is indistinguishable from a small brute-force at the 4624/4625 level. Mitigation exists in `notes.md` (documented as a known false positive), but there is no automatic exclusion.

**Impact:** Medium. Service account false positives are a common noise source in production. In this lab the `labvictim` account has no service role, so the rule fires cleanly. A future production deployment needs a service account exclusion list.

**Follow-up:** Add a future detection or a tuning option for a list of service accounts (by convention, `svc_` prefix or `$` suffix for machine accounts). Not urgent in the lab.

### 2. Machine accounts ($ suffix) are not excluded

Windows machine accounts (e.g. `WIN-ENDPOINT-01$`) have a `$` suffix. Machine account authentication can produce 4625s followed by 4624s in domain environments. The rule will fire on these.

**Impact:** Low in this lab (no domain, no machine-to-machine SMB).
**Impact:** Medium in a production domain environment.

**Follow-up:** Add a negate filter on `win.eventdata.targetUserName` excluding values ending in `$`. This is a one-line change to the current rule, not a new rule. Capture in `CATALOG.md` as a tuning item.

### 3. Cross-account pattern is not detected

If an attacker fails 8 times on `labvictim`, then succeeds with `Administrator` from the same source, this rule does not fire. The `same_field` on `targetUserName` prevents cross-account false positives (a typical FP is "alice fails, bob succeeds"). It also prevents detecting a real cross-account attack.

**Impact:** Low for a single-account brute-force scenario. High for a general purpose "the attacker got in somehow" scenario.

**Follow-up:** DE-003 or later: correlation rule for "successful 4624 from source X after ANY 60122 from source X in last 30 min, regardless of user." This is a different detection with a higher FP rate and different tuning.

### 4. Cross-source pattern is not detected

If the attacker fails 8 times from 192.168.56.40, then succeeds from 192.168.56.10 (a different host), this rule does not fire. The `same_field` on `ipAddress` prevents that false positive (a normal user who fails once from their workstation and succeeds once from a jump host should not trigger the rule). It also prevents catching an attacker who pivoted.

**Impact:** Low for a scripted single-source attack. Medium for a sophisticated attacker.

**Follow-up:** This is a bigger design question. A cross-source rule would need to accept higher false positives. Not a candidate for a near-term detection.

### 5. No time-of-day context

A brute force at 14:00 UTC is different from a brute force at 03:00 UTC. The rule treats them identically. In production, the same rule firing at night (relative to the account owner's location) is more suspicious than the same rule firing during business hours.

**Impact:** Low. The alert content (username, source IP) gives the analyst enough context to assess this manually. Adding time-of-day logic in the rule would complicate it without a clear benefit in a lab that has no business-hours baseline.

**Follow-up:** Not planned. This is analyst-side context, not detection-side logic.

### 6. `targetUserName` can be empty in some 4624 events

In Windows, some 4624 events have empty or `-` `targetUserName` (e.g. `SYSTEM` logons with special logon types, or some service logons). If a prior 60122 correlated by `targetUserName` is also empty, the rule could fire on an unrelated pair of empty-field events.

**Impact:** Low. In this lab the `labvictim` account is the only one being attacked, and its `targetUserName` is populated in 4625 events. In production, an empty `targetUserName` on 4624 is rare but possible.

**Follow-up:** The negate filter currently excludes loopback sources. An analogous negate filter could exclude empty `targetUserName`. Not implemented because it would also exclude legitimate cases where the user is set by a different field.

### 7. Level 12 is constant regardless of attack intensity

Eight failures and eight hundred failures both produce a level 12 alert. The severity does not scale with the attack. A more sophisticated rule could look at the 60122 count within the window and set the level accordingly (e.g. 12 for two failures, 14 for ten, 15 for one hundred).

**Impact:** Low. The correlation of "success after failure" is the signal, not the volume. In this case the volume is captured by the parent rule 60122 (which fires once per failure).

**Follow-up:** Not planned. Rule-level scaling is uncommon and harder to tune than per-event level.

### 8. The `frequency="2"` threshold is arbitrary in a production context

Two failures in 30 minutes could be a typo followed by a typo and then success. The threshold was chosen because `frequency="1"` (a single failure then success) would fire on every single typo, and `frequency="3"` would be too high for a test that uses only 8 failures. Two is the practical middle ground.

**Impact:** Low. Documented in `notes.md` as a known false positive.

**Follow-up:** A production deployment should set this based on the organization's baseline of normal typos per account per day. Two is too low for accounts with known high-typo rates, three might be correct. This is tuning, not redesign.

### 9. Correlation uses same user AND same source, but not same target host

The rule matches `same_user` and `same_source_ip`, but not `same_target_host`. If `labvictim` failed eight times on WIN-ENDPOINT-01 and then succeeded on WIN-ENDPOINT-02 from the same source, the rule would fire even though it was a different target.

**Impact:** Very low. Same-source, same-account across two hosts in 30 minutes is rare and often suspicious. In a lab with one Windows endpoint this case cannot occur.

**Follow-up:** Add `same_field` on `agent.name` or on the event's `computer` field. Small change, worth considering if DE-001 is ever deployed to a multi-host environment. Not urgent in the lab.

## Review conclusion

The rule is correctly built for its stated objective. The weaknesses are either accepted trade-offs (cross-source, cross-account, time-of-day) or tuning items (service accounts, machine accounts, `frequency="2"`). None of the weaknesses change the deployment status.

Three items are captured as follow-ups to be picked up by future detections or by the catalog's "Tuning" section:

1. Machine account exclusion (`$` suffix) in the current rule
2. Service account exclusion list for production deployment
3. Same-host correlation for multi-host deployment

The other weaknesses are not planned. They are documented here so a future analyst knows they were considered and not forgotten.

## Reflection on the process

DE-001 took about four hours to build (spec, rule, tests, evidence, review) plus two hours of tuning fixes after first deployment. The time breakdown was roughly:

- 30 min: spec and initial rule draft
- 60 min: discovering that `same_user` shorthand does not work on Windows EventChannel data, then switching to `same_field`
- 60 min: discovering that 60106 is shadowed by its children, then switching to `if_group`
- 60 min: running four negative tests and capturing evidence
- 30 min: writing README, notes, and design decisions

The two design discoveries (same_user shorthand and 60106 shadowing) both cost an hour each. They would have been avoided with a "detection design checklist" ; but that checklist is what this Day 15 process creates. DE-002 should spend less time on discovery because the "Design decisions" section of DE-001 documents the pitfalls.

That is the value of writing this review: the next detection does not repeat the same mistakes.
