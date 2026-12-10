# DE-001 Notes

## Deployment verification

- Rule 60106 exists on SIEM-01? yes but not fired recently we focused on "authentication_success" grou instead, date checked: 2026-12-09
- Rule groupe "authentication_success" exists on SIEM-01? yes, date checked: 2026-12-09
- Rule 100010 loads without error? yes, date checked: 2026-12-09
- Correlation fields match the decoder output? yes, field names: win.eventdata.targetUserName and win.eventdata.ipAddress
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
| 2026-12-07 | Initial version, level 12, frequence 2 timeframe 1800 | Derived from SOC-001 improvements row 2 |

## Known limitations

- Does not cover SSH brute force. Planned as DE-002.
- Does not cover password spraying (one password, many accounts). Different correlation shape.
- Requires both a rule from "authentication_success" group and 60122 to be present. If a Wazuh upgrade removes or renumbers either, this rule must be updated. Tracked in `notes.md` for re-verification after each Wazuh upgrade.
- `same_source_ip` and `same_user` rely on the Windows decoder populating the expected field paths. Verify after each Wazuh upgrade.

## Correlation with SOC-001

The improvements row in SOC-001 (Section 10, row 2) proposed exactly this
rule. See `investigations/SOC-001-ssh-auth-failure-sim/case.md`.

