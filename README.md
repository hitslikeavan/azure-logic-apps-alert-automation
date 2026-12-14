# Routing application alerts without forwarding the whole message

![Azure Logic Apps · Power Automate · Exchange Online · PowerShell](diagrams/technologies.svg)

**Workflow development** · Cloud integration · [Implementation](documentation/implementation.md) · [Troubleshooting](documentation/troubleshooting.md) · [Security](documentation/security-considerations.md)

## Project overview

I worked on automated email notifications for application errors. I needed to recognize the right messages, send a useful notification to support and avoid including unnecessary information from the source message.

### Business problem

A broad forwarding rule could send routine messages or expose internal details. A connector looking up a message in the wrong mailbox could fail even when a human could see the email.

### What I did

I created an Outlook automation in Power Automate, investigated a 404 lookup error and worked on Azure Logic Apps routing conditions. I checked how two subject conditions combined with OR. The lab combines these lessons into one fictional rule.

## Results and business impact

I confirmed the matching logic during workflow development. The synthetic replay selects two distinct events, suppresses one repeat and holds a record with no ID. Those are example results. I have no measured production time savings or end-to-end delivery rate.

> **Evidence note** — The demonstration uses synthetic inputs. Its results are separate from my historical observations above.

## Architecture and workflow

```mermaid
flowchart TD
  A["Mailbox trigger"] --> B["Normalize trusted source and subject"]
  B --> C{"Event ID available?"}
  C -->|No| D["Hold for review"]
  C -->|Yes| E{"Source and either subject match?"}
  E -->|No| F["Ignore"]
  E -->|Yes| G{"Already handled?"}
  G -->|Yes| H["Suppress repeat"]
  G -->|No| I["Compose minimal notification"]
  I --> J["Check delivery and record outcome"]
```

The replay tracks event IDs in memory for one batch. Persistent tracking would require a separate store.

## Implementation

Check the source, group the two possible subjects and reject repeat events before composing the notification.

[Read the step-by-step guide](documentation/implementation.md) · [Workflow SVG](diagrams/workflow.svg) · [Decision diagram](diagrams/decision.svg)

### Run the demonstration

From the repository root, use Windows PowerShell 5.1 or PowerShell 7 on Windows. This command reads local examples and requires no tenant credentials.

```powershell
./scripts/Get-AlertRoute.ps1 | Format-Table -AutoSize
```

![Synthetic PowerShell results for Cloud integration](screenshots/lab-results.png)

**How to read the result.** The retry has the same event ID as the first alert. It receives no second route. A different source with the same subject also receives no route.

[Captured JSON](examples/observed.json) · [Standalone HTML report](examples/report.html) · [Test cases](tests/Project.Tests.ps1)

## Scripts and source code

| File | Purpose |
|---|---|
| [Get-AlertRoute.ps1](scripts/Get-AlertRoute.ps1) | Runs a local case-sensitive filter and suppresses repeated IDs within one input batch. |
| [rules.json](configurations/rules.json) | Contains the fictional source, two subject choices and a logical support queue. |
| [routing.definition.json](configurations/routing.definition.json) | Shows the stateless request and condition in Logic Apps workflow definition syntax. |

<details>
<summary>Verify the example and inspect the workflow</summary>

Run `./tests/Verify.ps1` from the project root with Pester installed. It parses the PowerShell files, compares the demonstration with the captured output and runs the [project tests](tests/Project.Tests.ps1). The [Windows workflow](.github/workflows/checks.yml) supports manual runs and relevant pull requests. It checks both PowerShell hosts and runs PSScriptAnalyzer when available.

Treat any optional connected step in the implementation guide as a separate lab exercise.

</details>

## Challenges and troubleshooting

**ErrorItemNotFound or 404.** Check the original message ID, mailbox owning the item and whether a rule moved it. Distinguish a connector ID from a conversation ID. Replay with a fresh item in the correct mailbox and inspect the action response.

[Review the other failure cases and validation steps](documentation/troubleshooting.md)

## Security considerations

**Trust boundary.** Use a constrained connector identity and a test destination. The local replay sends nothing. A request-trigger example can create an endpoint if deployed. Do not expose it publicly or put a callback URL in source control. Require appropriate authentication and access controls.

[Deployment boundaries and rollback](documentation/security-considerations.md)

## What I learned

I learned to decide first whether a task needs the original message. If support only needs a short incident summary, composing one limits what leaves the mailbox and removes a dependency on looking up the original item.

### Skills demonstrated

Event filtering, connector troubleshooting, workflow design, permission scoping, duplicate handling and content minimization.

### Future improvements

I would persist idempotency keys across runs, use an approved queue for failed deliveries and test a controlled cutover with one sender before disabling the old route.

---

[Change log](CHANGELOG.md) · [Portfolio](https://github.com/hitslikeavan/hitslikeavan)
