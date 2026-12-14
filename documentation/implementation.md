[← Project overview](../README.md) · [Troubleshooting](troubleshooting.md) · [Security and rollback](security-considerations.md)

# Routing application alerts without forwarding the whole message

**Implementation guide** · Workflow development

I created an Outlook automation in Power Automate, investigated a 404 lookup error and worked on Azure Logic Apps routing conditions. I checked how two subject conditions combined with OR. The lab combines these lessons into one fictional rule.

![Trusted source · Approved subject · Both match? · Ignore event · Suppress repeats](../diagrams/decision.svg)

**On this page**  
Reproduce the routing decision · Translate the rule into a workflow · Proposed connected pilot · Technical references

## Reproduce the routing decision

The original workflows had different triggers. This recreation uses one trusted source label and two exact normalized subjects. The sample is local and has no mailbox connection.

1. Open the [routing rules](../configurations/rules.json). The expression is **source AND (subject A OR subject B)**. Keeping parentheses around the subjects prevents an unrelated sender from matching the second subject.
2. Feed the [six messages](../examples/messages.json) into the replay. A missing event key is held. Matching keys are compared case-sensitively and deduplicated within the batch. No message body enters the output.
3. Check the denied cases before trusting the two positive ones.

```powershell
$events = @(./scripts/Get-AlertRoute.ps1)
$events | Format-Table
$events | Group-Object Decision | Select-Object Name,Count
```

## Translate the rule into a workflow

The [workflow definition](../configurations/routing.definition.json) is a connector-free Workflow Definition Language example. It takes one test request and returns a candidate decision. It does not send email, persist state or implement the batch deduplication in PowerShell. It is not a tenant export or a complete infrastructure deployment template.

```json
{"Id":"T01","Source":"jobs","Subject":"Import failed"}
```

For an isolated design review, trace `Sample_event` through `Match_alert` to `Matched`. Expect a candidate for Application support. Change the source while retaining the subject to exercise `No_match`.

## Proposed connected pilot

4. Use an authorized test mailbox and the corresponding Outlook connector trigger. Derive the trusted source from approved connector and transport evidence, not a display name or arbitrary HTTP field. Apply the conditions to the trigger's Subject value.
5. When the original item must be forwarded, use its connector message ID in the correct mailbox context. When only a notification is required, compose an allow-listed summary instead. Keep routing destinations fixed outside the incoming message.
6. Observe one test in run history and verify receipt in a controlled destination. Account for retries, concurrent triggers and in-flight messages before switching off a previous flow. A durable record needs an atomic claim and reconciliation for ambiguous send outcomes.

## Technical references

[Outlook connector](https://learn.microsoft.com/en-us/connectors/office365/) · [Workflow language](https://learn.microsoft.com/en-us/azure/logic-apps/logic-apps-workflow-actions-triggers) · [Secure workflows](https://learn.microsoft.com/en-us/azure/logic-apps/logic-apps-securing-a-logic-app)
