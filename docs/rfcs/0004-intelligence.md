# RFC 0004 · Traceability and advisory decisions

## Time-indexed graph

Use [the graph vocabulary](../../contracts/graph.yaml). Index each end of an edge by project, relation and validity range. A correction closes a projected interval and opens another from an explicit fact. A missing end means the interval is open. A rebuild derives the same intervals. Entity identity is immutable and source scoped. Store the Jira ID behind a key, the repository ID behind its name and full commit IDs behind refs. Never rewrite historical edges after a rename.

| Question at one watermark | Deterministic procedure | Incomplete case |
|---|---|---|
| Which tests could a change affect? | Resolve both SHAs, take the union of old and new paths, select affected components, then active revisions covering those components and the requirements they share. Sort stable case IDs and include prior finding fingerprints. | Unmapped path or partial comparison widens to the repository. Report complete=false. |
| Where is verification missing? | Left join visible in-scope requirements to active revisions and their exact-target attempts. Report missing, manual_only, stale, failing, unknown or verified. | An incomplete inventory yields unknown. Never label invisible requirements as uncovered. |
| What broke again? | Compare a failed observation with the previous comparable verified run on the same revision, environment and lineage. Keep both run IDs. Group prior failures by fingerprint, component and defect ID. | Distinguish a repeated failure without a verified baseline from a regression. Do not infer a cause from similarity. |
| Which evidence is outdated? | Resolve the active epoch and show the invalidating event, affected case and causing requirement or base/head pair. Compare two watermarks to explain count changes. | If a link is hidden, expose only authorized status and an incomplete flag. |
| Did a fix hold? | Join tracks edges to normalized resolved and reopened observations of the same remote issue ID. Show intervening builds, attempts and evidence. | Missing lifecycle events cannot prove absence of reopening. |

Order requirements by stable source and issue ID. A verified requirement needs at least one executable revision and all mandatory revisions verified at the target. Prioritize unknown source, missing, manual_only, failing, stale, then verified. Treat executing, untested, blocked and inconclusive as unknown for this reduction. Count a test once per component and active revision. Component verification is verified eligible lanes divided by eligible lanes. Show numerator, denominator, pending, invalidated and completeness separately. Empty or unavailable denominators render unknown. A test with no linked findings can be informative even if it never failed. Team activity describes changes in quality. No productivity scores, author leaderboards or employee monitoring.

## Sentinel

System 0 measures and gates. System 1 proposes typed estimates. System 2 may investigate and draft an action subject to the normal command boundary. Store Decision records separately, with immutable input snapshot digests, exact screened question, function, versioned model, output, calibrated confidence in [0,1], abstention and authorized supporting evidence handles. Retain the corresponding input manifests under the same access policy. A digest without an available input is marked unreproducible. Prompts and external text cannot select credentials or authorize actions.

| Function | Non-abstaining output vocabulary | Evaluation label |
|---|---|---|
| failure_classify | product, infrastructure, test, unknown | Reviewed failure origin |
| regression_relevance | relevant, unrelated | Prior failure applies to this change |
| duplicate_likelihood | duplicate, distinct | Reviewed pair linkage |
| coverage_assess | adequate, gap | Requirement with an untested obligation |
| test_priority | high, normal, low | Reviewer's regression order |
| evidence_quality | sufficient, insufficient | Independent evidence audit |
| flakiness_classify | nondeterministic, consistent, unknown | Controlled repeat outcome |
| assertion_strength | weak, strong | Labeled mutation survival |

Abstention uses output unknown and abstained=true. Reject unrecognized labels and missing provenance. Record classification via finding.classified, other functions via decision.recorded. A provider timeout produces no decision and no changed measurement. The proposed Jev adapter must map a verified vendor response to this boundary before enablement. No unverified vendor endpoint or claim of accuracy is part of the contract.

Run a blinded benchmark split by time and defect family. Deduplicate related examples across splits. Freeze the label guide, authorized input manifests, model revision and threshold before evaluating. Report confusion matrix, accuracy on answered cases, coverage, abstention by class, calibration bins and Brier score versus a fixed baseline. Regression selection remains advisory until recall on held-out historical failures meets an owner-approved threshold. A failed assertion remains failed at any score.
