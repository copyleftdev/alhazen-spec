# RFC 0009 · What must survive a restore

**Proposal for review.** This refines the [ledger](0001-ledger.md) and [workspace](0005-persistence.md) rules. The [logical schema](../../contracts/persistence.yaml) names the information an implementation must preserve. Each implementation owns its tables, indexes, partitions, file formats and migrations. This proposal adds no client API or event type.

## The lost reply

At position 4 in the [example history](../../examples/histories/verification.jsonl), the service queues run R1. Imagine the client loses the reply. We restore the service and the client retries. Both copies of the ledger show R1 as executing. Only a copy that also retained the original command identity and reply can safely answer that retry.

There are two independent checks. **Replay** asks whether the same prefix yields the same quality state. **Recovery** asks whether the next authorized request has the same effect after a restart. A store can pass the first check and fail the second.

### How to check the example

1. Read the first four events and the [selected recovery records](../../examples/histories/recovery.yaml). The client sent `POST /v1/projects/DEMO/runs` with the target from E4 and key `request-004`. The example fingerprints a JSON object with fields `method`, `route`, `query`, `precondition` and `body`. Both query and precondition are empty strings. Apply [RFC 0001](0001-ledger.md) to that object. The response bytes in this example are the canonical JSON of E4's data.
2. Restore at position 4 under writer W2. Reject writes from W1 even though it knows the right head. After checking current access, retry the original request. Expect HTTP 200, run R1 and ETag `"4"`. Change only the environment under the same key and expect 409. The head stays at 4 in both cases.
3. Repeat with the receipt missing, the ETag altered or positions 3 and 4 merged into one append. Each copy still projects R1 as executing. Reject all three restores. In the merged copy, a previously valid read at position 3 would return 409 with preceding boundary 2.

## How to read the schema

Prepend the section's scope to every record key, alternate key and reference. An empty key means one record per scope. For example, a service receipt belongs to one organization, project, principal, operation and idempotency key. A workspace row additionally depends on the registered device, generation and effective grant. A digest alone grants no access.

The lists describe logical fields. A field may come from a referenced immutable record. Named payloads use [domain definitions](../../schemas/domain.json). Event bytes must reproduce the original canonical envelope. A command receipt holds the successful HTTP status, exact response bytes and ETag when present. The public two-field `Receipt` is just one possible response body. The workspace acknowledgement is absent until a matching reply is saved. An open barrier has no closing position.

An event's `through` points to its append. Each append spans `first_seq` through `through`, inclusive, and has one origin, either `command` or `trusted`. Exactly one corresponding receipt or trusted token points back to that end. `head` is the last end, initially zero. Every object link resolves within its project. A local lease or journal entry carries its original workspace binding even if a later installation replaces every visible row.

| Information | Recovery rule |
| --- | --- |
| Project head, append boundaries and events | Keep the original ordering, identities and group boundaries. An event ID is unique within a project even after a generation change. |
| Receipts and trusted appends | Keep the first outcome for the ledger lifetime. A new writer inherits retry identities. |
| Pinned inputs and barriers | Retain immutable versions of policy, build-to-repository commits and source bindings used by a decision. Link them to the consuming append. Include any freshness inputs the decision used. Missing context prevents certification. Never reconstruct it from today's provider state. |
| Assignments and evidence | Retain the assignment, lease association and staged object until consumed or safely expired. A committed artifact links its event to verified bytes or a recorded loss of availability. A missing object cannot satisfy a current gate. Preserve the historical measurement. |
| Workspace registration | Retain device ownership and grant references. Check current permission before rehydration. A restored registration cannot reverse a revocation. |
| Inbox, outbox and dispatch | Keep accepted deliveries, reconciliation progress, pending work and unresolved external effects. Use [provider-specific delivery identities](0003-providers.md) and [binding references](../../contracts/integrations/binding.schema.json). Secrets stay in the secret manager. |
| Guards and projections | Guards must match the head before admitting a write. Rebuild derived values from the retained facts. Discard a projection together with its cursor. Search, graph and dashboard rows can be recreated. |
| Device journal and staged work | Preserve original commands, order, preconditions, conflicts, acknowledgements, unsubmitted bytes and lease state independently of the installed view. A service backup cannot recover an unsent local edit. |

## Atomic boundaries

1. **Append.** Check both the active writer fence and expected project head in the committing transaction. Allocate a contiguous range starting at head + 1. Commit the range, server commit time, events, changed guards, head, relay obligations and exactly one origin record together. Include any affected context, assignment, object link, barrier or dispatch state in that commit. A rollback leaves no consumed positions. Stage bytes before publishing their verified reference.
2. **Retry.** For a command, reauthorize before looking up the receipt. Compare the [request fingerprint](0001-ledger.md) before checking the original version precondition. An exact retry returns the stored reply. Changed intent conflicts. For a trusted producer, this draft proposes the same rule with a stable producer token and a digest of the original input before allocation of positions or timestamps. Return the original range. Never use a shared correlation ID for deduplication.
3. **Read.** Zero and append ends are readable. Inside a range, return 409 with the preceding boundary. Commit projection updates with their cursor only at complete boundaries. Persist an open barrier with a change that needs later invalidations. Keep the affected scope incomplete until all obligations close. The example history records E29 and E30 separately and has no explicit barrier event. Under this proposal the service must preserve or deterministically derive the interval [29, 30) from the original affected scope. A historical read at 29 must still see it after recovery.
4. **Deliver.** Relay may repeat. An external write has a separate rule. A committed dispatch without confirmation requires readback, even if the worker may have crashed before sending. Replay never contacts a provider.
5. **Install.** Swap authorized rows, binding, position and digest together. Save a matching acknowledgement and intent state together without advancing the installed position. Apply the [detach rules](../../contracts/workspace/sync.yaml) before eviction. A changed grant isolates unresolved work.

## Proving a migration

Fence the source and freeze dispatch. From the same consistent cut, retain an independently protected inventory of each project's head, append ranges, canonical events, receipts, trusted tokens, pinned inputs, unresolved work and referenced objects. Compare identities and contents against that inventory. Counts and the latest sequence alone cannot detect a substituted reply. A backup that predates acknowledged work needs the missing tail or explicit loss reconciliation under [RFC 0005](0005-persistence.md).

Version the storage layout independently of event versions, workspace formats and the authority generation. Reject an unsupported layout before writing. Rebuild projections and compare boundary reads, then issue a fresh generation and writer fence before admitting one writer. Never reuse a previous fence even when the head coincides. Recheck current grants before serving any data. Keep dispatch closed for unresolved effects.

Adapter certification should also interrupt each atomic group immediately before and after commit, restart with the old writer still attempting writes, and compare the next request with uninterrupted execution. Include an unacknowledged edit and an uncertain provider send. A deterministic simulation checkpoint is never a source for organization recovery.
