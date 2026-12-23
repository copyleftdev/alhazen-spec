# Architecture · One ledger, several views

A manager reviewing build B1 should be able to move from a red quality cell to the failed assertion, the exact run, the approved specification and the requirement. The reverse path starts at a changed pull request and ends at the evidence that now needs verification. Both views are reconstructed at a named ledger position.

```mermaid
flowchart LR
  H[Humans and CI] --> API[HTTP and CLI]
  A[Authorized agents] --> M[Agora MCP]
  M --> P[Axiom policy]
  API --> P
  P --> C[Codex revisions]
  P --> R[Praxis schedules]
  R --> W[Isolated adapters]
  W --> V[Veritas evidence]
  V --> O[(Private artifact store)]
  C --> L[(Chronos ledger)]
  R --> L
  V --> L
  J[Jira and GitHub] --> N[Nexus inbox and reconciliation]
  N --> L
  P -->|reviewed dispatch| N
  N -->|approved writes| J
  L --> G[Temporal graph and quality projections]
  G --> D[Observatory and SSE]
  G --> S[Sentinel advisory decisions]
  S -->|separate decision events| L
  G -->|measurements only| P
  P -->|gate evaluations| L
```

## Ownership

| Module | Owns | Cannot do |
|---|---|---|
| Codex | Portable templates, immutable drafts, validation and publication | Rewrite an old revision |
| Praxis | Scheduling, assignments, lease checks and deterministic evaluation | Accept a runner's claimed pass |
| Veritas | Artifact verification, evidence manifests and finding fingerprints | Turn an unverified blob into evidence |
| Chronos | Per-project order, replay and transaction boundary | Infer facts from the current clock during replay |
| Nexus | Source bindings, relationships, reconciliation and dispatch receipts | Decide remote state by webhook arrival order |
| Axiom | Authorization, human review and versioned release policy | Use a prediction to waive a failure |
| Agora | Protocol adaptation and permission-filtered discovery | Maintain independent quality state |
| Observatory | Authorized snapshots, comparisons and refresh hints | Expose a private event stream or employee score |
| Sentinel | Reproducible decision records and advisory analysis | Write deterministic assertion or release facts |

## Organization service and environments

The organization operates the persistence service. Each laptop, agent sandbox and CI environment keeps a local working copy. An offline author can retain a draft. Only the service can turn that draft into shared history. The service remains the single writer even during client partitions and migrations.

~~~mermaid
flowchart LR
  subgraph Local["Per environment"]
    User["CLI, agent or CI"]
    Journal[("Durable draft journal")]
    View[("SQLite WAL projection")]
    Staging["Private staged files"]
    User --> Journal
    View --> User
  end
  subgraph Org["Organization-hosted service"]
    Core["HTTP, Agora and Axiom"]
    Chronos[("Ledger, receipts and outbox")]
    Proj["Scoped snapshots and deltas"]
    Veritas["Veritas"]
    Bytes[("Private object store")]
    Core --> Chronos --> Proj
    Veritas --> Bytes
    Veritas --> Chronos
  end
  Journal -->|Idempotent commands| Core
  Core -->|Durable receipts| Journal
  Proj -->|Verified atomic hydration| View
  Staging -->|Live lease only| Veritas
~~~

[Persistence RFC](rfcs/0005-persistence.md) defines bootstrap, resumed synchronization, eviction and migration. [Testing RFC](rfcs/0006-dst.md) defines a separate checkpoint for an entire synthetic universe. That privileged test format cannot be used for client synchronization.

## Commit and replay

A successful command advances an organization’s project ledger. The service must persist the events, receipt and pending work together. It returns the position that bounds the new snapshot. Concurrent readers may observe the previous snapshot or the new one. A partially applied change must never authorize release.

Keep raw traces, screenshots and recordings outside the ledger. Screen observations before admission, restrict identifying material to revocable handles and apply retention policy to stored bytes. If proof becomes unavailable, append the invalidation. A reviewer must be able to tell that the original attempt passed and that its supporting evidence has since expired.

## Shared decision logic

Axiom evaluates the same policy during inspection, simulation and replay. Its caller supplies the project view, time and source observations. During replay, those inputs come from the recorded history. The evaluator must never consult the current clock or the live provider to fill a gap.

For a release that depends on the tip of a branch, a green preflight can expire during review. [RFC 0008](rfcs/0008-shadow.md) defines the additional check at the instant of use.

## An expired token across three attempts

```mermaid
sequenceDiagram
  participant Author
  participant Reviewer
  participant Core as Codex and Axiom
  participant Runner as Praxis and Veritas
  participant Log as Chronos
  participant View as Observatory
  Author->>Core: Submit canonical case
  Core->>Log: Draft and validation
  Reviewer->>Core: Approve exact digest
  Core->>Log: Approval
  Runner->>Log: Queue immutable target and start lease
  Runner->>Log: Record measured 200 against expected 401
  Runner->>Log: Verified manifests and failed completion
  Log-->>View: Falsified at 11
  Log-->>View: Advisory classification at 13, still falsified
  Runner->>Log: New attempt passes
  Log-->>View: Verified at 21, one historical failure
  Runner->>Log: Third attempt starts
  Core->>Log: Change and invalidation
  Runner->>Log: Third attempt passes under old epoch
  Log-->>View: Stale at 31, gate denied
```

The diagram groups modules for readability. Sequence numbers refer to the [example history](../examples/histories/verification.jsonl). The first review comes from a different principal than the author. The graph and release decision can be rebuilt without contacting a provider.
