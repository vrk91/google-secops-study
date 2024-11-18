# SOAR Playbook: Failed Login Alert Response
# Study Notes — Manual runbook version (SOAR automates these steps)
#
# Learning: SecOps SOAR (Security Orchestration, Automation and Response)
# can automate these steps using playbooks. I'm studying the manual version
# first to understand what needs to happen, then I'll learn to automate it.
#
# Trigger: brute_force_login_attempt rule fires
# Goal: Determine if it's a real attack and contain it if so

## Step 1 — Enrich the Source IP (automated in SOAR)
- Query VirusTotal / Shodan for the source IP reputation
- Check if IP is in your known safe list (corporate VPN ranges, office IPs)
- Look up geolocation — expected country for this user?

## Step 2 — Check if any logins SUCCEEDED
```
// SecOps search: did any login from this IP succeed after the failures?
metadata.event_type = "USER_LOGIN"
AND principal.ip = "ATTACKER_IP"
AND security_result.action = "ALLOW"
```
If YES → account may be compromised → escalate to P1

## Step 3 — Review target accounts
- Are the targeted accounts real? (Could be username enumeration)
- Are they privileged accounts? (Admin brute force is higher severity)
- Is the same user targeted from multiple IPs? (Distributed brute force)

## Step 4 — Containment options
Based on findings:

| Finding | Action |
|---------|--------|
| IP from known bad list | Block at Cloud Armor WAF immediately |
| No successful logins | Monitor + add IP to watchlist |
| Successful login from attacker IP | Revoke session, force password reset, MFA enroll |
| Admin account targeted | Alert security team, temp lock account |

## Step 5 — Document and close
- Log findings in ticket
- Update IP blocklist if confirmed malicious
- Adjust rule threshold if too many false positives

## SOAR Automation Potential
Steps 1, 2, and 4 (block at Cloud Armor) can be fully automated.
Step 3 and final containment decisions should remain human-reviewed.
