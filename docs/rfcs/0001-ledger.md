# RFC 0001 · What counts as evidence

Proposed v0.1. Read with [the machines](../../contracts/states/machines.yaml), [event producers](../../contracts/events.yaml) and [typed data](../../contracts/types.yaml). A command requests an action. Only a committed event supplies a fact. Wall clocks, current source APIs and classifier calls are forbidden inputs to historical replay.

## Write order and recovery

1. Authenticate, bind project and actor, check current capability on the object and environment, then look up the command receipt by (organization, project, principal, operation, idempotency key). Bind a BLAKE3 fingerprint to the RFC 8785 JSON of the canonical method, route with arguments, query, precondition and parsed body. A matching retry returns its original status, representation and tag subject to current read access. Different intent under that key gives 409. Retain receipts for the lifetime of the ledger. Never re-run an accepted command on expiry of a cache.
2. The organization service serializes each project append. Every occurrence of project identity is scoped to its owning organization. Compare the expected aggregate version, verify guards against the committed prefix, allocate contiguous positive safe integer positions, insert immutable events, update the receipt, durable work queue and write-side guards in one transaction. A rollback consumes no position. Record the authenticated actor, effective role, project, server UTC time, correlation, entity IDs, unique event ID and schema version. Source time is data. A project starts at watermark 0. Stop before integer overflow. Only trusted modules append.
3. Relay the committed outbox at least once. Persist (project, seq) and (project, event_id) uniqueness with canonical bytes. Identical retries do nothing. A conflicting identity or position quarantines the delivery and stops progression. Buffer future positions, repair a gap from Chronos and atomically advance a consumer cursor with projection writes. A crash before commit must replay. A crash after commit must deduplicate. No broker ordering assumption.
4. Read at a committed snapshot boundary. Return the actual watermark. Multi-event appends expose only the final position as a readable snapshot. Reject intermediate positions with 409 and the preceding boundary. Keep each approval or provider change and all its invalidations in one append, or first persist a partial-source barrier that denies gates until fanout completes. The sample uses the barrier convention for change E29. Intermediate reducer states are useful test inputs. Consumers must never publish a transient allow. Unknown versions pause projection. Versioned pure upcasters must preserve old fixtures. Snapshots accelerate replay and can be discarded.

## Executable case

Parse the YAML JSON subset with unique string keys, no aliases, tags, nonfinite numbers or implicit dates. Validate [case.schema.json](../../schemas/case.schema.json), require unique assertion IDs and resolvable repository, requirement and component bindings. Hash RFC 8785 bytes of the parsed spec using BLAKE3, lowercase hex with prefix `blake3:`. Resolve script entrypoints within the exact checked-out commit, disallow symlink escape and shell interpolation. Resolve API paths against an allowlisted environment origin after normalization, rejecting authority, traversal, redirects outside scope and embedded credentials. No inline secrets. Bind variables to approved environment handles.

A runner adapter wraps existing test frameworks. A script or browser adapter emits scalar samples at named selectors. API adapters take a method, route and optional fixture. Manual or exploratory runs have an accountable operator and ordered steps. They require explicit observations and cannot satisfy executable-only coverage. For property and simulation runs, require a seed at validation and preserve it in the revision. Chaos, mutation, performance, sensitive data and production access require explicit isolated environment grants. Generated cases retain agent, model and input digest, then follow identical validation and approval. An approved spec cannot change, even to correct a typo.

## Guard dictionary

| Guard | Required condition at commit |
|---|---|
| first_version | New ID, version 1, canonical digest and author match. |
| next_version | Path ID matches the body. Version is exactly the prior maximum plus one. |
| valid_digest | Stored digest and selector types, adapter constraints, links and policy all validate. |
| independent_human | Named human reviewer differs from the author and approves the exact validated digest. Never roll the active version backward. |
| approved_target | Active approved revision and current policy digest, target build resolves uniquely to the exact commit, matching environment grant, current epoch and no active attempt in this lane. |
| assigned | A server assignment binds the requesting runner and queued attempt. Mint a fresh lease and absolute UTC expiry. Never share a runner credential with a script. |
| current_lease | Match run, authenticated assignment, fence and active phase. Server commit time must be strictly before expiry. Renew only within the timeout fixed at start. |
| unique_assertion | Current lease and one known assertion ID with no prior observation. Reject conflicting observations. Server measures the typed scalar. |
| digest_verified | Under the current lease, Veritas rehashes exact staged bytes and checks size, assignment, classification, ownership and redaction before committing a handle. |
| computed_verdict | Current lease, exact set of observations and artifacts, evaluator recomputes the rule below. |
| may_cancel | Caller has cancellation rights for that target. Fence the attempt immediately. |
| lease_elapsed | Scheduler observes time at or past expiry and records an explicit terminal fact. Never expire implicitly during replay. |
| scoped_target | Author may see source, finding and destination. Proposal freezes screened payload and remote precondition. |
| approved_digest / rejected_digest | Independent human reviewer, exact proposal and digest, corresponding decision. |
| changed_precondition | Review payload, target, authorization, source state or grant changed. Do not send. |
| authorized_egress | Verified approval and checks in RFC 0003, durable dispatch intent before I/O. |
| exact_readback | Match provider identity, expected revision and intended effect unambiguously. |

Each revision has its own machine, each execution a new run ID. Cancellation, timeout and completion race on one aggregate version. The first legal commit wins. Late observations cannot attach to a new run. Orphaned staged bytes are collected only after checking for committed references. A content digest checks bytes, it cannot establish the honesty of a runner.

## Deterministic evaluator

Resolve dotted selectors as exact object member paths. A missing path is an absent observation, distinct from an explicit JSON null. Compare scalars by canonical JSON equality with no string or boolean coercion. Ordering requires finite numeric operands. An adapter error cannot synthesize evidence. Failed comparisons take precedence even when artifacts are missing. An exit of blocked with no failed comparison yields blocked. Otherwise only normal exit, every declared comparison true and at least one verified artifact of each required kind yield passed. All remaining completions are inconclusive. A cancellation or expired lease has no completed Result and projects inconclusive. Persist findings for failed comparisons with a stable fingerprint over component, selector, operator and error class. Link defect identities to findings, never overwrite a failure after a retry.

## The quality question

At prefix S, select the active approved revision for each case in (project, build, environment). The build registry binds one immutable commit per repository. Select the most recently queued run for that exact target by project sequence. Prior executions on other builds, environments or revisions remain searchable, with no automatic transfer of proof. A monotone per-case epoch begins at 0. An explicit invalidation increments it once per distinct cause and case, including requirement, revision, implementation, policy, artifact integrity, access loss or age expiry. Capture the epoch at queue time. A run finishing after an invalidation cannot refresh itself.

| First matching condition | Quality | Example from the DEMO ledger |
|---|---|---|
| No matching attempt | untested | 3 |
| Queue epoch differs from current epoch | stale | 30, 31 |
| Queued or running | executing | 4 |
| Passed | verified | 21 |
| Failed | falsified | 11 and 13 |
| Blocked | blocked | 39 |
| Other terminal state | inconclusive | 33 and 36 |

Show run ID, epoch, invalidating cause, last failure and completeness alongside the state. A new attempt can be executing while a prior failure remains visible. A past build can still be inspected as it was at an earlier position. Compare releases at explicit pairs of build and position, keeping environment fixed. Resolve a time cutoff to the last boundary committed by that instant using a nondecreasing recorded time and sequence tie-break. Always reapply **current** access rights, even for historical snapshots.

The proposed strict policy takes an explicit, nonempty required set of active revisions, a policy digest and a single snapshot. Allow only if every required lane is verified, required sources and projections are complete and current, and all policy-required requirements have executable coverage. Missing scope, empty denominator, missing source, expired evidence and unresolved dependencies deny. Return ordered reason IDs and contributing run IDs. The evaluator must hold project serialization or reject if the requested head moved. A historical allow is only a record. Any later relevant change invalidates its use for release. Human release authorization is separate. Sentinel decisions never enter this function.

Only the authenticated organization service can issue a current evaluation. A disconnected client is denied even when it has a locally cached verified result. The [strict policy](../../contracts/policy.yaml) defines denial priority. Compute every applicable reason in that order. An empty reason list means allow. Bind each evaluation to its policy and relevant input snapshot. Reject use of a historical receipt after a relevant change. Recording an evaluation or receiving unrelated advisory data alone does not change that input revision.
