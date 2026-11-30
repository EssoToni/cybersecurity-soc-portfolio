# Windows Authentication Analysis Guide

## 1. Event Comparison Table

| Event ID | Meaning | Key Logon Types | Analyst Question it Answers | Benign Baseline | Suspicious Indicator |
|---|---|---|---|---|---|
| **4624** | Successful Logon | 2 (Console), 3 (Network), 10 (RDP) | *Was this logon expected for this user, at this time, from this source?* | User logging in at their desk (Type 2); service account accessing a share (Type 3) | Type 10 from an unusual IP or at an unusual hour; Type 3 with a privileged account to a workstation |
| **4625** | Failed Logon | 2, 3, 10 | *Is this a simple user error, or the early sign of brute force / password spraying?* | A user mistyping their password once, then succeeding | A high volume of failures in a short window, failures across multiple accounts from one source, failures on a privileged account |
| **4740** | Account Lockout | N/A | *Is this the result of an automated attack, or a user error (e.g., stale cached credentials)?* | Rarely benign; usually follows a user error or a service with outdated credentials | Follows a spike in 4625 events; often the loudest signal that an automated attack is in progress | 


## 2. Correlation Framework: The Four Ws

| Question | Fields to Correlate | Why it Matters |
|---|---|---|
| **WHO** | `TargetUserName` (the account), `SubjectUserName` (if different) | Identifies the identity under attack or in use. Focus on privileged accounts. |
| **WHERE** | `IpAddress`, `WorkstationName` | Reveals the source. A logon from a workstation that should not initiate it is a strong lateral movement signal. |
| **WHEN** | `TimeCreated` (UTC) | Establishes the timeline. Off-hours activity is a common red flag. |
| **WHAT** | `LogonType`, `FailureReason` | Defines the *nature* of the event (console vs. RDP vs. network) and the *cause* of a failure. | 


## 3. Priority & Escalation Matrix

| Priority | Scenario | Rationale |
|---|---|---|
| **Low** | A single 4625 for a standard user from a known workstation. | Almost certainly a user typo. No correlation with other suspicious activity. |
| **Medium** | A burst of 4625s (>10) for a single account from one source in a short window. | Possible brute force. Correlate with a subsequent 4624 from the same source. This is a common "successful brute force" indicator. |
| **High** | A 4740 (lockout) following a spike in 4625s, *or* a Type 10 (RDP) logon from an unusual source IP. | The lockout confirms the attack worked. An unusual RDP logon is a prime lateral movement signal. |
| **High** | A 4624 (Type 3 or 10) from a workstation to a server, using a privileged account, at an unusual time. | This pattern frequently indicates lateral movement and credential misuse. |


## 4. Baseline Generation Commands

| Action | Command | Generates |
|---|---|---|
| Network logon from Linux | `smbclient -U labvictim%'<password>' //<WIN_IP>/IPC$ -c 'exit'` | 4624 Type 3 on the Windows target, source = attacker IP |
| Network logon from Windows | `net use \\<WIN_IP>\C$ /user:labvictim` | Same as above |

The `smbclient` variant is preferred because it originates from ATTACK-01,
which matches the eventual SOC-001 simulation source. 