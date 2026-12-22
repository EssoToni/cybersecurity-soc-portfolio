# DE-001 Sigma Translation Test Result

Date: 2026-12-20
Tool: sigma-cli
Rule: de-001-brute-force-then-success.yml

## Validation

Command:
```sigma check de-001-brute-force-then-success.yml```


Result: passed. 0 errors, 0 condition errors.


## Not performed in this session

Per session scope, the following were deliberately not done:

- **No conversion to a SIEM query.** sigma-cli supports `sigma convert -t`
  for several backends. Not executed today. The Wazuh XML implementation
  of the same logic (rule 100010) exists at `../rule/100010-...xml`.
  Converting the Sigma rule to another SIEM would be an exercise, not a
  verification of DE-001, which is already verified in Wazuh.
- **No end-to-end test against live endpoints.** The Sigma rule was not
  deployed to a live SIEM and tested against the SOC-001 evidence set.
  Testing this rule end-to-end requires a SIEM that supports Sigma
  correlation natively (Splunk SPL2, Elastic, Sentinel) and is out of
  scope for this portfolio (single Wazuh instance).
- **No re-validation of the Wazuh rule.** Rule 100010 is already deployed
  and tested per DE-001's test plan (TC-01 through TC-05). The Sigma
  rule is a parallel expression of the same intent, not a modification of
  the Wazuh rule.

## Known limitations

- Sigma correlation syntax support varies by backend. A converter that
  does not support `correlation:` will ignore the top-level rule and the
  `many_failed_logons` rule, emitting only the two base event rules.
  Those alone match any 4624 or 4625 from a non-local source, not the
  brute-force pattern. Correlation must be re-implemented in the target
  SIEM's native query language if the backend lacks Sigma correlation
  support. See `mapping-notes.md` for the full discussion.
- The rule does not exclude machine accounts (TargetUserName ending in
  `$`). Same behavior as the Wazuh rule 100010, documented in DE-001
  review.md as a future tuning item.
- Field mapping notes (Sigma -> Wazuh -> Windows Security) were prepared
  during Day 16 planning but not saved as a separate file. The mapping is
  visible in the DE-001 README's "Design decisions" section and in
  Wazuh rule 100010's inline comments. A dedicated `mapping-notes.md` may
  be added later if the Sigma rule is ever converted to a non-Wazuh SIEM.