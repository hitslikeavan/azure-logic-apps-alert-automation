[← Project overview](../README.md) · [Implementation](implementation.md) · [Troubleshooting](troubleshooting.md)

# Security and rollback

**Trust boundary.** Use a constrained connector identity and a test destination. The local replay sends nothing. A request-trigger example can create an endpoint if deployed. Do not expose it publicly or put a callback URL in source control. Require appropriate authentication and access controls.

**Content.** Never route on an untrusted display name alone. Do not copy full messages, attachments or recipient lists into a notification. Keep run-history inputs and outputs protected and limit retention.

**Rollback.** Stop the new trigger, reconcile already accepted notifications and restore only the prior known-good flow. Verify one positive and one negative event with a controlled recipient. Preserve event keys for retries that could arrive after cutover.

## Scope of verification

The bundled test suite uses synthetic inputs and temporary local files. It does not check a live tenant, deploy software or change enterprise settings. The decision table and screenshot were produced for this portfolio. No production export is included.
