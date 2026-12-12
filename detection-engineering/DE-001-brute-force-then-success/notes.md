# DE-001 Notes

## Deployment verification

- Rule 60106 exists on SIEM-01? yes, date checked: 2026-12-09. Does not fire on its own because child rules (60118, 92651) match 4624 events first.
- Group "authentication_success" covers every 4624 success rule? yes, date checked: 2026-12-09. Used instead of if_sid 60106 so the rule catches all Windows success rules without listing each child id and without depending on the shadowed parent.
- Rule 100010 loads without error? yes, date checked: 2026-12-09
- Correlation fields match the decoder output? yes, field names: win.eventdata.targetUserName and win.eventdata.ipAddress
- Negate filter excludes local and loopback sources? yes, regex covers `-`, `127.0.0.1`, `::1`, `::ffff:127.0.0.1`, and empty string
- Custom rule ID range: verified 100010 free


## Expected false positives

| Scenario | Why it fires | How to distinguish |
|---|---|---|
| User mistypes password 8 times, then succeeds | 60122 fires on the failures, then 100010 fires on the success | Look at the account context: is it a standard user at their desk, from their usual workstation IP? Check if the account owner confirms a typo. |
| Service account with an outdated cached credential retries and eventually succeeds | 60122 fires repeatedly, 100010 fires on eventual success | Is the source IP the service host's own IP? Is the account a documented service account (name ends in `svc_`, `$`, or listed in CMDB)? |
| Automated vulnerability scanner probing SMB with bad creds, then authenticating | 60122 fires on scanner probes, 100010 fires on the authenticated scan | Is the source a documented scanner IP? Correlate with scan schedule. |

## Tuning history

| Date | Change | Reason |
|---|---|---|
| 2026-12-07 | Initial version, level 12, frequency 2 timeframe 1800 | Derived from SOC-001 improvements row 2 |
| 2026-12-09 | Replaced if_sid 60106 with if_group authentication_success | 60106 is shadowed by its children (60118, 92651). The group covers every 4624 success rule without listing each child id. |
| 2026-12-09 | Replaced <same_user> / <same_source_ip> with explicit <same_field> blocks | Shorthand fields do not populate on EventChannel data. Explicit JSON paths are required for correlation to work. |
| 2026-12-09 | Added negate filter excluding local and loopback source addresses | Prevents false positives from console logons and loopback auth. Real brute force always has a remote source IP. |
| 2026-12-09 | Validated `frequency=2` threshold against TC-01 through TC-05 | All five test cases produced expected results (TC-01 fires, TC-02 through TC-05 do not). No boundary test required. |

## Known limitations

- Does not cover SSH brute force. Planned as DE-002.
- Does not cover password spraying (one password, many accounts). Different correlation shape.
- Requires both a rule from "authentication_success" group and 60122 to be present. If a Wazuh upgrade removes or renumbers either, this rule must be updated. Tracked in `notes.md` for re-verification after each Wazuh upgrade.
- Correlation uses explicit `<same_field>` paths (`win.eventdata.targetUserName`, `win.eventdata.ipAddress`). If a Wazuh upgrade changes the Windows decoder's JSON field names, the correlation will silently stop working. Verify both paths against the raw alert JSON after each Wazuh upgrade.
- The negate filter excludes source addresses matching `-`, `127.0.0.1`, `::1`, `::ffff:127.0.0.1`, or empty. Any future loopback or link-local variant not covered by this regex would be a gap.

## Correlation with SOC-001

The improvements row in SOC-001 (Section 10, row 2) proposed exactly this
rule. See `investigations/SOC-001-ssh-auth-failure-sim/case.md`.

