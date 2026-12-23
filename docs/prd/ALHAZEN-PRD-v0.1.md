# ALHAZEN · The Quality Intelligence Engine

**Product requirements · v0.1 draft**

*Evidence over assumption. Measurement is deterministic. Reasoning is probabilistic.*

A release owner needs to know which claims hold on a specific build, which observations support them and which changes may have invalidated those observations. A developer wants to trace a failing assertion back to a requirement and prior defects. An agent needs the same facts and bounded permissions to propose a focused regression. ALHAZEN connects these questions through one project ledger.

## First acceptance story

A reviewer approves the expired-token case. CI sees HTTP 200 where the case requires 401. A classifier suspects infrastructure. The evidence view must still say falsified and show the stored observation. A new attempt verifies the behavior, while the original failure stays available. A subsequent implementation change invalidates proof during a third run. Even if that run finishes successfully the release owner must see stale evidence, a reason and a path back to the change.

Compare positions 11, 13, 21 and 31 in the [example history](../../examples/histories/verification.jsonl) with the [expected states](../../examples/histories/expected.yaml). The history starts at revision 1 in a new project. The [standalone case](../../examples/expired-token.yaml) shows revision 3.

## Scope

An organization-hosted service owns shared persistence. Local environments hydrate the allowed working set, retain unsent changes and dehydrate safely across shutdown and migration. A full synthetic universe must support deterministic checkpoint and recovery. Portable specifications, runner adapters, traceability, policy, historical replay, advisory intelligence and human and agent interfaces are in scope. Existing frameworks run the tests. Jira controls issue workflow and GitHub controls code. Building a replacement issue tracker, general-purpose execution framework or workforce productivity system is outside this product.

## Normative requirements

The [trace map](../../requirements/alhazen.yaml) assigns a responsible subsystem, independent verifier role, milestone, RFC, method and optional formal property. A model covers only the abstraction in the TLA+ notes. Each row describes a requirement and a way to check it.

### Canonical history

- **ALH-LED-01** The same canonical prefix must reconstruct the same deterministic quality state.
- **ALH-LED-02** Duplicate deliveries must have no additional effect and a gap must stop projection.
- **ALH-LED-03** An authorized consumer must catch up after writes quiesce under fair repair and drain.
- **ALH-LED-04** Each event must carry the typed identity, producer, actor, correlation, entity and sequence envelope.
- **ALH-LED-05** A command receipt, state guards and outbox must commit atomically with the ledger.

### Specifications

- **ALH-CAS-01** Every revision must be immutable, hashable and portable as an alhazen/v1 document.
- **ALH-CAS-02** All supported adapter families must preserve the common measurement and evidence contract.
- **ALH-CAS-03** Human and agent drafts must pass the same validation and independent human review.

### Execution and evidence

- **ALH-RUN-01** Scheduling must require an approved revision and pin the build, commit, environment, policy and epoch.
- **ALH-RUN-02** Terminal attempts must stay sealed after cancellation, expiry, completion or retry.
- **ALH-RUN-03** A pass must require all declared comparisons and required evidence.
- **ALH-RUN-04** An authorized retry must preserve earlier failures and their evidence.
- **ALH-RUN-05** Artifact handles must bind verified bytes, classification and one fenced attempt.

### Human and agent interfaces

- **ALH-API-01** Every project mutation must require an idempotency key and existing aggregate mutations must check the version.
- **ALH-API-02** MCP tools must validate against the pinned protocol and route through the same permission checks as HTTP.
- **ALH-API-03** Approvals, runner-only actions and gate evaluation must stay outside the agent tool catalog.
- **ALH-API-04** Project isolation and current ACLs must apply to every historical read, cursor and subscription.
- **ALH-API-05** CLI replay must read the recorded prefix without invoking runners or integrations.

### External authority

- **ALH-SRC-01** Jira must own issue lifecycle and GitHub must own repository and change identity.
- **ALH-SRC-02** The four provider profiles must distinguish resource visibility, app distribution and deployment.
- **ALH-SRC-03** Authenticate deliveries before durable acknowledgement and reconcile missed, stale or partial notifications.
- **ALH-SRC-04** Dispatch must recheck human review, access and target preconditions.
- **ALH-SRC-05** An approved action must never publish restricted evidence to a public destination.
- **ALH-SRC-06** Uncertain writes must await exact readback and must never retry blindly.

### Quality state and the graph

- **ALH-OBS-01** Present seven evidence states and never treat an invalidated pass as current verification.
- **ALH-OBS-02** Release evaluation must deny an empty scope, incomplete sources or missing required proof.
- **ALH-OBS-03** Historical graph queries must preserve provenance and report incomplete traversal.
- **ALH-OBS-04** Live refresh must resume from an authorized watermark and preserve pinned history.
- **ALH-OBS-05** Activity must explain quality changes without employee productivity rankings.

### Advisory intelligence

- **ALH-INT-01** A probabilistic classification must never change a measured failure.
- **ALH-INT-02** Decisions must retain input, question, output, model, evidence, confidence and abstention.
- **ALH-INT-03** Benchmark calibration, coverage and abstention on frozen labeled examples before enabling recommendations.

### Verification

- **ALH-VFY-01** The verification campaign must detect named planted defects and preserve replay seeds.

### Persistence and recovery

- **ALH-SYN-01** The organization service alone must allocate shared positions and commit authoritative results.
- **ALH-SYN-02** Hydration must atomically install an authorized complete image and its cursor.
- **ALH-SYN-03** Dehydration must preserve unacknowledged edits and unresolved conflicts across a restart.
- **ALH-SYN-04** An identical retried intent must return its first receipt with no second effect.
- **ALH-SYN-05** A known grant loss must hide the local view and isolate pending work.
- **ALH-SYN-06** A disconnected workspace must never issue approvals, publish to a provider or authorize release.
- **ALH-SYN-07** Migration must fence the old writer, verify the recovered prefix and retain unresolved receipts.

### Deterministic simulation testing

- **ALH-DST-01** The complete modeled universe must resume from a checkpoint with the same final digest as uninterrupted execution.
- **ALH-DST-02** Each seed must reach the declared fault conditions with synthetic providers and no live credentials.
- **ALH-DST-03** Storage and HTTP assumptions must be challenged separately with disposable infrastructure and the same fixtures.
- **ALH-DST-04** Production adapters must be compared against the reference universe before certification.
- **ALH-DST-05** Advancing through idle time must preserve lease boundaries, evidence age and release decisions.
- **ALH-DST-06** Generated workloads must overlap incidents and reach all required conditions per seed.
- **ALH-DST-07** A campaign must restore pending timers, actor state and random streams with identical outcomes.
- **ALH-DST-08** The oracle must expose a moving release target that disagrees with cached verification.
- **ALH-DST-09** Reduce each planted failure to facts retaining the original action and invariant.
- **ALH-DST-10** Inspection and simulation must call one deterministic Rust evaluator with explicit time and source inputs.
- **ALH-DST-11** Policy comparisons must preserve the original world and use identical observations and wait intervals.
- **ALH-DST-12** A failed preflight must stay denied and a moving reference must match the verified commit at use.
- **ALH-DST-13** Experiment receipts must survive restart and reject conflicting inputs or outputs for an existing identity.
