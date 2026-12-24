# RFC 0005 · Organization service and local persistence

Each organization hosts a service responsible for durable shared state. Environments persist working state locally, hydrate from that service and dehydrate back to it. Recurring synchronization and one-time migration are distinct operations. The same access rules apply to both operations.

The [proposed logical storage schema](0009-storage.md) identifies the records needed to recover a project and the state each device must preserve.

## Authority and failure boundaries

| Data | Durable owner | Environment copy | During disconnection |
|---|---|---|---|
| Project ledger, positions, command receipts, review decisions, policy and epochs | Organization Chronos and Axiom | Authorized projection and last applied boundary | Display an explicit as-of view. Never decide a release. |
| Run assignment, lease, assertion, completion | Hosted Praxis | Assigned work and staged observations | Stop at the local conservative deadline. A late result cannot acquire a new lease. |
| Verified artifacts | Organization Veritas and private object store | Optional authorized cache and unacknowledged staged bytes | Preserve staged work. It cannot satisfy a gate until verified online. |
| Working edits | Device journal until a matching server response is durable locally | SQLite WAL | Create a case draft, propose a revision or draft a provider proposal. No external effects. |
| Jira and GitHub bindings, inbox, provider cursors and secrets | Hosted Nexus and secret manager | Screened authorized metadata only | Show incomplete source status. Never contact a provider with cached service credentials. |
| Synthetic simulation universe | Isolated test harness | Versioned, digest-bound world checkpoint | Resume without a live provider. Never import this checkpoint as project history. |

Start with one organization-operated service boundary. The Rust modules can share a deployment. Use PostgreSQL as the proposed shared transaction store and a private object store for bytes. Expose only the authenticated service. Clients never open the shared database. SQLite WAL stays on the same host as each environment, consistent with [SQLite's WAL constraints](https://sqlite.org/wal.html). Do not sync a live .db, WAL or shared filesystem. A test can run an isolated organization authority on a developer machine. A disconnected working copy never becomes another project leader.

Use organization plus project in every database key, object namespace, cache, grant, deduplication domain and audit record. Resolve the organization from a trusted service origin and verified principal. An untrusted project path, binding field or tool argument cannot select another tenant. Serialize writes by project, fence a replaced writer, and store the ledger append, receipt, resulting work and projection boundary atomically. A nontransactional object upload is staged first. Verify durability and digest before publishing a reference. Sweep orphan objects only after a reachability check.

## Hydration

The [sync policy](../../contracts/workspace/sync.yaml) and [page schema](../../schemas/WorkspacePage.schema.json) define the exchange. The workspace is registered under an organization project and authenticated principal. The service chooses its unique ID and allowed projection. Registration and device trust are provisioning operations.

1. GET /v1/projects/{project}/workspaces/{workspace_id}/status. Capture organization, project, principal, workspace ID, ledger generation and effective scope digest. Scope includes grants, allowed data classes, row filters and projection version. Bind all pages and local keys to that tuple. Status reports the server head, format and cache deadline. It cannot attest that a local copy is current.
2. GET the sibling /pages with no query for a fresh image. To request a delta supply all of after, base_digest, generation and scope from the installed image. Follow subsequent pages with cursor alone. Reject mixed or partial parameter sets with 400. A 409 base conflict, expired 410 cursor, new generation, incompatible version or changed scope requires a fresh authorized image. An unavailable or forbidden grant never falls back to a broader scope.
3. Pin through to one committed project boundary. Serialize an authorized view under a consistent [database snapshot](https://www.postgresql.org/docs/17/transaction-iso.html). Materialize the export or hold a stable snapshot for its lifetime. A new append cannot change a later page. Cursors bind the exact request, scope, position and expiry. Check authorization per page and before activation. Deny cached reads of sensitive classes that require online authorization.
4. A null base starts empty. A delta starts at the installed image whose position and digest equal the base. Changes are final row values, ordered strictly by ASCII (kind, key), once per key across the entire batch. A put replaces a row. A remove deletes an existing row. Put etag is the last source aggregate version for editable rows or projection revision for derived rows. Use opaque stable IDs within each kind. At most 100 changes per page. An unchanged delta can advance through with an empty changes array. Sparse authorized views never infer a ledger gap from absent rows.
5. Verify format, current binding, expiry, contiguous page numbers starting at one, stable header, expected cursor chain, final page without next_cursor, nondecreasing position and valid row schemas. Compute image_digest as BLAKE3 of RFC 8785 JSON of {binding, through, rows}. Rows are the complete surviving put records sorted by kind and key, independent of pagination. A digest checks integrity. Authenticated transport and current grants establish origin and access.
6. Swap the staged image, digest and through together in one SQLite transaction. Keep pending work in an independent journal. A crash before commit leaves the previous complete generation visible. Discard or restart an interrupted batch. A failed digest check never advances the cursor. Readers see exactly one complete image. Restart from status on process launch, network recovery, scope changes and SSE reset. Subscribe from through and refresh on later hints. A quiet stream alone cannot prove freshness.

For restricted objects use online-only access by default. An organization may explicitly permit a bounded, encrypted offline view of selected screened rows. At cache_until or an unreliable clock lock the view until online reauthorization. A remote revocation cannot instantly erase an offline device. On learning of revocation immediately invalidate the affected image, pages and decrypted keys, quarantine unsent work under restricted access and stop all submissions. A regrant requires a fresh binding. Never reveal stale data via MCP, search indexes, temporary exports or historical cursors.

## Dehydration

A normal checkpoint flushes work while retaining the local cache. A clean detach additionally evicts rehydratable data. Both use ordinary command authorization and the [local intent envelope](../../schemas/WorkspaceIntent.schema.json). There is deliberately no bulk upload of client-supplied events.

| Step | Durable rule |
|---|---|
| Before an offline edit is reported saved | Persist pending intent, principal, exact binding, immutable body, key and original case tag in one transaction. Show a draft overlay separately from the committed image. |
| Reconnect | Recheck status and current permissions. If the binding changed, quarantine until reviewed. Rehydrate under the new grant, keeping original intents isolated. Do not rewrite original preconditions. |
| Submit | Mark sending durably. Use create_case, propose_revision or propose_defect with the original Idempotency-Key. Convert the revision's integer if_match to the quoted HTTP tag and require path/body case identity. Respect causal order per aggregate. |
| Crash or lost reply | Recover sending as retryable with the same identity, command bytes and tag. The hosted receipt lookup precedes the version check. A repeated command returns the first outcome. A changed payload using the key is a conflict. |
| Success | Atomically save the matching service output and version, mark acknowledged and remove its overlay only when the installed image includes the effect. A service reply cannot advance the projection cursor. A draft proposal has no dispatch authority. |
| Competing author | 409 or 412 preserves the exact conflicting edit and its base. Fetch current state and require explicit resolution as a new intent and key. No automatic last-writer-wins. A denial quarantines work. |
| Detach | Verify all acknowledgments, no local-only artifacts or unresolved edits, and no active lease. Remove disposable projections and bytes. Never silently delete an unresolved journal, even when a CI workspace is shutting down. |

Only the local workspace manager reads the journal and obtains pages. An MCP client can inspect the hosted status subject to permission, never submit a raw journal or replace the service ledger. Offline help with a draft has no service receipt. The CLI proposal is to use **alhazen workspace hydrate**, **workspace status**, **workspace dehydrate** and **workspace dehydrate --evict**. Expose local applied position, service head if known, grant deadline, pending count and conflict count separately. CI exit is incomplete if durability cannot be confirmed. An ephemeral environment must flush before teardown or transfer its encrypted pending journal to an authorized recovery volume. Do not promise recovery after losing the sole local disk.

## Migration and recovery

| Situation | Cutover and verification | Safe rollback |
|---|---|---|
| Existing standalone authoring data | Freeze local edits. Inventory revisions and evidence with digests and a migration ID. Import dependency-ordered drafts through normal commands, map old IDs to new receipts and reapprove. Preserve historical results in an access-controlled archive with provenance. Untrusted local evidence never promotes a build. | Stop and resume from the mapping. Keep the original read-only archive until count, digest and access checks pass. No deletion of committed history. |
| Local replica schema change | Freeze the journal, create a new cache, copy and verify every pending entry and staged object reference, rebuild projections from hosted pages, compare counts, switch one pointer. | Return to the last complete cache and journal generation. Failed transforms stay quarantined with their source bytes. |
| Organization service migration or disaster recovery | Fence old writer, drain or freeze dispatch, capture a consistent boundary, restore ledger, receipt index, inbox, outbox, policies, bindings and referenced objects. Rebuild projections. Verify tenant isolation, digests, last sequences and outstanding effects. Increment generation and release exactly one writer. | Before new writes, revert to the fenced source after disabling the candidate. After new writes, forward-repair or retransfer the authoritative tail. Never activate competing writers. |

If a backup lacks acknowledged commands, keep writes, dispatch and gates closed until the missing suffix and receipts are recovered or an explicit loss incident is reconciled. Reconcile any uncertain external effects through provider readback before dispatch resumes. Restoration must not resend historical actions. An organization restore is privileged recovery. User workspace hydration cannot bootstrap a new authoritative ledger.
