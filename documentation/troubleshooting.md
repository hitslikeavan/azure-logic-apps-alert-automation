[← Project overview](../README.md) · [Implementation](implementation.md) · [Security and rollback](security-considerations.md)

# Troubleshooting guide

A broad forwarding rule could send routine messages or expose internal details. A connector looking up a message in the wrong mailbox could fail even when a human could see the email.

| Symptom | How I would isolate it | Validation |
|---|---|---|
| ErrorItemNotFound or 404 | Check the original message ID, mailbox owning the item and whether a rule moved it. Distinguish a connector ID from a conversation ID. | Replay with a fresh item in the correct mailbox and inspect the action response. |
| Rule matches unrelated mail | Group the two subject comparisons together under the sender check. | Replay the wrong sender with a valid subject. |
| Two runs send the same alert | Look for connector retries, overlapping workflows or concurrent execution. | Reconcile the event key before retrying. The sample covers one batch only. |
| Unexpected From address | Check the connection identity and delegated send permissions independently of mailbox access. | Confirm sender, destination and sanitized content in a test mailbox. |

## Reproduce the decision

![Annotated synthetic output](../screenshots/lab-results.png)

The retry has the same event ID as the first alert. It receives no second route. A different source with the same subject also receives no route.

[Inspect the captured rows](../examples/observed.json) · [Open the test cases](../tests/Project.Tests.ps1)

## Historical boundary

I confirmed the matching logic during workflow development. The synthetic replay selects two distinct events, suppresses one repeat and holds a record with no ID. Those are example results. I have no measured production time savings or end-to-end delivery rate.
