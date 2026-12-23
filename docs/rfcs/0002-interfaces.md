# RFC 0002 · One authority for HTTP, MCP, CLI and streams

## HTTP

[OpenAPI 3.1.1](../../openapi/openapi.yaml) describes bearer-authenticated project commands, reads and provider callbacks. Its source is the [operation table](../../contracts/operations.yaml). The core enforces the exact x-permission plus tenant, object, environment and human-role checks. Default deny. Clients never submit actor or project authority in a body. A source binding maps to exactly one project and one remote installation or site. Prevent cross-project joins even when two remote identifiers happen to match.

All project POSTs return 200 for committed commands, including a schedule receipt for a queued run. Supply Idempotency-Key. For mutations of existing cases, runs and proposals also supply If-Match with the quoted decimal sequence of the last event on that aggregate, obtainable from its GET ETag. Case tags span all its revisions. A historical tag can be stale. Compare it after deduplication. Reject mismatched path/body IDs. A terminal run cannot be patched. Persist the exact policy hash at scheduling. Object staging is a private runner/storage interface. The attachment request only consumes a pre-authorized stage ID under the current lease. A stage ID is neither a file path nor a fetch URL.

| HTTP | Meaning |
|---|---|
| 400, 422 | Malformed request or invalid spec, assertion or evidence. No partial acceptance. |
| 401, 403, 404 | Missing credentials, denied action, or missing or concealed resource. |
| 409, 412, 428 | Identity conflict or illegal transition, outdated version, or missing precondition. Read before changing intent. |
| 410 | Cursor or stream replay range expired. Reload the authorized snapshot. |
| 429, 503 | Bounded retry respecting Retry-After and the original key. A lost reply may follow a commit. |

Return the Problem schema with safe message and correlation handle. Order paged rows by stable identity then sequence, history by ascending sequence. Page size at most 100. Opaque cursors bind caller, project, permissions, filter, sort and as_of. A changed binding invalidates the cursor. Completeness reports source coverage independently of next_cursor. The newest consistent read returns the committed watermark or 503. Refuse unsupported historical positions. No cross-page mixing.

## Workspace synchronization

See [RFC 0005](0005-persistence.md) for the registered workspace status and paged hydration endpoints. Local dehydration reuses ordinary idempotent commands. It cannot supply ledger positions or history. Scope all HTTP, MCP and stream operations to the authenticated organization. Refresh and reset hints may prompt reconciliation, but only a verified snapshot or delta advances the local replica boundary.

## Agora

Pin [MCP 2026-07-28](https://modelcontextprotocol.io/specification/2026-07-28) and its [published schema](https://github.com/modelcontextprotocol/modelcontextprotocol/blob/main/schema/2026-07-28/schema.json). [Discovery](../../mcp/discover.json), [tools](../../mcp/tools.json), [resources](../../mcp/resources.json) and [templates](../../mcp/templates.json) are JSON-RPC **result** objects for server/discover, tools/list, resources/list and resources/templates/list. The catalog is the maximum authorized surface. Filter by principal. Each tool has independent, local JSON Schema 2020-12 input and output definitions. Annotations cannot confer permission.

- Use [per-request metadata](https://modelcontextprotocol.io/specification/2026-07-28/basic/versioning) and JSON-RPC 2.0. Include protocolVersion and clientCapabilities under the io.modelcontextprotocol prefix in params._meta. Supply clientInfo when available. Accept direct requests without a handshake, support discovery, and return -32022 with requested and supported versions for unsupported modern revisions. Legacy initialize negotiation is outside this profile.
- Local [stdio](https://modelcontextprotocol.io/specification/2026-07-28/basic/transports/stdio) uses UTF-8, one JSON message per line on stdin/stdout, diagnostics on stderr, credentials from the host. Remote [Streamable HTTP](https://modelcontextprotocol.io/specification/2026-07-28/basic/transports/streamable-http) uses /mcp, TLS, Origin validation and [MCP authorization](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization) with audience checks. Validate MCP-Protocol-Version, Mcp-Method and applicable Mcp-Name against the body. Never forward bearer tokens to Jira or GitHub.
- Map named path and query arguments verbatim. Map idempotency_key and if_match to their HTTP headers and body to the entity. Return successful [tool calls](https://modelcontextprotocol.io/specification/2026-07-28/server/tools) as resultType complete, structuredContent matching outputSchema and equivalent serialized text. If the corresponding HTTP response has an ETag, mirror it in result._meta["alhazen.example.org/etag"]. Malformed RPC and unknown tools use protocol errors. Domain rejection uses isError true, a screened text explanation and optional Problem metadata. No sensitive fields in diagnostics.
- The [example requests and two alternative responses](../../examples/mcp/quality.jsonl) show sequence 13. For requests 1 and 2, use the [discovery result](../../mcp/discover.json) and [tool list](../../mcp/tools.json), respectively. Read the static Case schema or authorized run and history templates via resources/read with private cache scope and zero TTL. Validate template parameters with the corresponding GET contract. A cancelled RPC stops delivery of the response. Only cancel_run terminates an execution.
- Disallow raw workspace hydration, revision and proposal approvals, release gate evaluation, runner claim, measurement, renew and completion on this MCP surface. Scheduling can invoke code, so scope the build and environment, verify runner isolation, and require an additional policy grant for destructive tests. Treat all imported text, artifact metadata and model output as untrusted data. No embedded instructions change policy.

## Event streams

[Chronos](../../asyncapi/domain-events.yaml) is the private append/outbox interface. [Observatory](../../asyncapi/ui-sse.yaml) emits only authorized refresh hints. Connect to GET /v1/projects/{project}/events using bearer authentication and Last-Event-ID equal to the snapshot watermark. Use an authenticated streaming client. UTF-8 SSE frames end with a blank line.

~~~text
id: 31
event: quality.refresh
data: {"seq":31,"reason":"refresh"}

~~~

Resume strictly after the cursor. Authorized IDs can be sparse, so clients must never infer missing work from jumps. Ignore repeated hints. Recheck authorization before each frame and close on revocation. On refresh, requery live pages at a common snapshot and resume from that new boundary. On reset or 410 discard live caches, reload and reconnect. Keep historical views pinned. The canonical ledger has no SSE retention limit. No public access to raw ledger payloads.

## CLI mapping

| Command family | Contract |
|---|---|
| alhazen init, case new --template api | Local project binding and version 1 Case template. No provider writes. |
| case validate ./tests/ | Offline schema and semantic checks followed by validate_case for a stored draft. Report the distinction. |
| coverage gaps --project PLAT, impact --base main --head HEAD | Resolve a project, target and immutable refs before identify_coverage_gaps or get_change_impact. |
| run --suite regression --env staging | Page search_cases at one snapshot, then schedule each approved case with a separate key. Report partial acceptance per ID. |
| findings patterns --since 30d | Resolve UTC cutoff once, group find_regressions by fingerprint and inspect stored decisions. |
| run replay RUN-004291 | Reconstruct the recorded prefix without side effects. A new execution always needs a new run ID. |
| mcp serve, observatory | Local stdio adapter and authenticated live or historical viewer. |

Use JSON on machine output and diagnostics on stderr. Exit 0 on success, 1 on negative verification, 2 on invalid input and 3 on unavailable or incomplete results. These examples define the command contract.
