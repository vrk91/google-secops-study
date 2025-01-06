# Google SecOps (Chronicle) Study

> ⚠️ **Learning Project** — Personal study of Google SecOps SIEM — detection
> rules (YARA-L), log ingestion, parsers, and SOAR playbooks.
> Uses sample/synthetic data only. Not production code.

## What This Covers

| Directory | What I Studied |
|-----------|---------------|
| `detection-rules/yara-l/` | YARA-L 2.0 rules — brute force, impossible travel, GCP SA key creation |
| `feeds/terraform/` | GCS and Pub/Sub log ingestion feed setup with IAM grants |
| `parsers/` | Custom parser to normalize app logs to UDM schema |
| `playbooks/` | SOAR playbook runbooks — manual version to understand automation targets |

## Key Things I Learned

**YARA-L vs traditional SIEM rules:**
YARA-L rules operate on normalized UDM events — the same rule works
whether logs came from Okta, Azure AD, or a custom app. Traditional SIEM
queries are source-specific (different Splunk query for each log format).

**UDM is the key abstraction:**
Once raw logs are parsed into UDM, you query `metadata.event_type = "USER_LOGIN"`
and it works for Google Workspace, Okta, Ping, Okta, CrowdStrike, all at once.
This is the main advantage of Chronicle vs raw Elasticsearch.

**Multi-event correlation in YARA-L:**
The impossible travel rule joins two separate events using `$variable = $variable`.
This is declarative — you describe WHAT you're looking for, not HOW to join.
The engine handles the temporal correlation across the time window.

**SOAR playbooks start manual:**
Before automating a response, document the manual steps. You'll find that
~50% of steps can be fully automated, ~30% benefit from human confirmation,
and ~20% must remain human decisions. Starting manual prevents automating
the wrong thing.

## Resources
- [Google SecOps YARA-L 2.0 reference](https://cloud.google.com/chronicle/docs/detection/yara-l-2-0-syntax)
- [UDM field list](https://cloud.google.com/chronicle/docs/reference/udm-field-list)
- [SecOps detection rules GitHub](https://github.com/chronicle/detection-rules)
- [SecOps ingestion guides](https://cloud.google.com/chronicle/docs/ingestion)
