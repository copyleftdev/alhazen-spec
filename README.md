# ALHAZEN

**The Quality Intelligence Engine** · Specification v0.1.0-draft.3

[alhazen.dev](https://alhazen.dev/) · [Explore the spec](https://alhazen.dev/#specifications) · [Run a simulation](https://alhazen.dev/#simulation)

I’ve spent 25 years in software engineering, and I still have a question when someone tells me a test passed.

**Which build did we test, and is that the one we’re about to ship?**

A lot can happen between a green check and a release. Someone pushes a commit. A runner retries a failure. The evidence you need to investigate disappears. By the time you ask what happened, the dashboard has moved on.

I started ALHAZEN to make that question answerable. This specification describes how people, CI runners and software agents can work from the same history of requirements, test runs and evidence.

## One test, three attempts

An expired API token should get an HTTP `401`. The first time we try it, the service returns `200`.

Here’s what happens next in the [example history](examples/histories/verification.jsonl).

| Event | What happened | What we know |
| --- | --- | --- |
| [11](examples/histories/verification.jsonl#L11) | The first attempt failed. | The response violated the status-code assertion. |
| [13](examples/histories/verification.jsonl#L13) | A classifier suspects an infrastructure problem. | We have a theory about the cause. The failure still stands. |
| [21](examples/histories/verification.jsonl#L21) | A retry returned `401` and satisfied both assertions. | The retry passed. We can still investigate the first failure. |
| [31](examples/histories/verification.jsonl#L31) | A third attempt passed after the authentication code changed. | The run verified the earlier build. The new build still needs evidence. |

The interesting part is [events 29 and 30](examples/histories/verification.jsonl#L29-L30). They explain why the last run can say **passed** while the [quality state](examples/histories/expected.yaml) says **stale**.

You can [replay a similar decision in the browser](https://alhazen.dev/deterministic-simulation-testing/). Watch what happens when the branch moves during a release review. The lab uses synthetic data.

## What if the client never got the reply?

At [event 4](examples/histories/verification.jsonl#L4), the service queued run R1. Imagine the connection dropped before the client heard back. We restore the database. The dashboard still shows R1. When the client retries, do we give it the original run ID or accidentally start another run?

[RFC 0009](docs/rfcs/0009-storage.md) walks through that failure. The [recovery example](examples/histories/recovery.yaml) shows three ways a restore can look right on the dashboard and still be wrong.

## Reading the specification

Start with the [requirements](docs/prd/ALHAZEN-PRD-v0.1.md) or the [architecture diagrams](docs/architecture.md). The [trace map](requirements/alhazen.yaml) connects each of the 53 requirements to its owner, acceptance check and, where applicable, a formal property.

| If you’re asking… | Start here |
| --- | --- |
| What does a test look like? | [Expired-token example](examples/expired-token.yaml), [case schema](schemas/case.schema.json), [result schema](schemas/result.schema.json) |
| What counts as evidence? | [Ledger and replay](docs/rfcs/0001-ledger.md), [release policy](contracts/policy.yaml) |
| What can an agent do? | [Interface rules](docs/rfcs/0002-interfaces.md), [MCP profile](mcp/profile.yaml), [tool definitions](mcp/tools.json) |
| How do systems exchange facts? | [OpenAPI](openapi/openapi.yaml), [AsyncAPI events](asyncapi/domain-events.yaml), [dashboard stream](asyncapi/ui-sse.yaml) |
| How do we follow a change? | [Jira and GitHub](docs/rfcs/0003-providers.md), [traceability and advisory decisions](docs/rfcs/0004-intelligence.md) |
| What happens when a workspace goes offline? | [Organization service and local persistence](docs/rfcs/0005-persistence.md) |
| What has to survive a restore? | [Logical storage schema](contracts/persistence.yaml), [recovery walkthrough](https://alhazen.dev/specifications/storage-recovery/) |
| How do we reproduce a failure? | [Deterministic simulation](docs/rfcs/0006-dst.md), [virtual time and faults](docs/rfcs/0007-time.md) |
| What if the target moves during review? | [Release decisions](docs/rfcs/0008-shadow.md), [TLA+ models](tla/README.md) |

## Where I’d like your help

This is a draft. If you can think of a sequence of events where these rules would let the wrong build ship, [open an issue](https://github.com/copyleftdev/alhazen-spec/issues/new). Tell me what the team saw, what changed and what you think the release decision should have been. A small, fictional example is enough.

*Evidence over assumption.*

Don Johnson · [@copyleftdev](https://github.com/copyleftdev)

## License

The ALHAZEN specification, schemas, interface contracts, examples and TLA+ models in this repository are licensed under the [Apache License, Version 2.0](LICENSE). You can use and adapt them in commercial and open source projects under those terms.
