# DE-001: Successful Brute Force (Auth Success After Multiple Failures)

## Detection objective

Detect a successful Windows authentication that follows multiple failed authentication attempts for the same account from the same source within a defined window, indicating a probable brute-force that succeeded.

## Origin

Derived from SOC-001 (see `investigations/SOC-001-ssh-auth-failure-sim/case.md`). SOC-001 tested the failure side and confirmed Wazuh rules 60122 and 60204 fire correctly on bursts. It did not test the success-after-failure case, which is the scenario that matters most: a brute-force that fails is Medium. A brute-force that succeeds is High, because the attacker now has an account.

## Scope

| Field | Value |
|---|---|
| Platform | Windows Server 2019 (and later) |
| Data source | Windows Security Event Log, via Wazuh agent |
| Event IDs | 4625 (failure) and 4624 (success) |
| Correlation window | 30 minutes |
| Minimum failures | governed by the parent rule 60122 threshold |
| MITRE ATT&CK | T1110, T1110.001 (attack), T1078 (outcome) |


## Design decisions

Three choices in the final rule differ from the initial draft and are worth explaining:

1. **`if_group` `authentication_success`, not `if_sid` 60106.** Rule 60106 (Windows logon success) is present on Wazuh 4.14.9 but does not fire on its own, because its children (60118, 92651, ...) resolve the 4624 event first. Matching on the shared group covers every 4624 success rule without listing each child id and without depending on a shadowed parent.

2. **Explicit `<same_field>` instead of `<same_user>` / `<same_source_ip>`.** The shorthand fields do not populate on Windows EventChannel data, so correlation would fail silently. Explicit JSON paths work.

3. **Negate filter on `win.eventdata.ipAddress`.** Console logons and loopback auth have source IPs of `-`, `127.0.0.1`, `::1` or `::ffff:127.0.0.1`. Without the filter, a legitimate console logon following any prior 60122 would fire a false positive.


## What this detection does not cover

- Linux SSH brute force. Planned as DE-002 (see `../README.md` once it exists).
- Password spraying across multiple accounts. Different correlation shape, different parent rule.
- Kerberos-specific brute force. Different event IDs.
- Success from a different source IP than the failures. Deliberately excluded: that pattern is much more often benign (an attacker usually uses the same source until success, then pivots).

## Files in this folder

| File | Purpose |
|---|---|
| `rule/100010-brute-force-then-success.xml` | The Wazuh rule |
| `test/test-plan.md` | What is tested and why |
| `test/test-script.sh` | Automated test against the lab |
| `test/evidence/screenshots/` | Proof the rule fires and does not fire |
| `test/evidence/exports/` | Alert JSON samples |
| `notes.md` | Known false positives, tuning history |