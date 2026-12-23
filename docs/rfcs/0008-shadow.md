# RFC 0008 · The gap between verification and use

Can a release owner rely on a green check after waiting for review? For a moving reference, test the exact same target twice, once at the initial decision and again at the instant someone would rely on it. No test in this experiment can deploy software.

## Decision contract

Use one Rust Axiom evaluator for ordinary inspection and simulation. Its inputs are an organization-service projection, an explicit clock and a scoped source observation. Keep clocks, random draws, timers, storage, transport and simulator truth outside the deterministic evaluator. The only baseline policy is [strict-v1](../../contracts/policy.yaml). Report all matching denial reasons in order. A hosted view must have current policy and projection, complete source data, executable coverage and a nonempty list of required, approved lanes with unexpired verification for their exact epochs. Source and proof deadlines are exclusive.

Compare three strategies on identical inputs. The cache strategy accepts only the baseline. The preflight strategy also needs a fresh read of the moving reference matching the pinned commit. The third strategy requires that preflight, checks the current state and binding again at use, and requires an atomic match on the original commit at that boundary. A later successful read can never revive a denied preflight. A release that targets an immutable historical build has different semantics and is outside this experiment.

Apply the same delay to all strategies and schedule even the denied probes. At equal times observe all world events before the delayed check. Count probes that have insufficient remaining observation time separately. Use the upstream truth only for independent scoring. An absent response and a mismatched response are different observations. A positive result indicates eligibility for human review, never permission to deploy. A live system would need current authorization, a serialized project check and a deployment primitive enforcing the expected immutable revision. If it cannot guarantee the condition, fail closed.

## Acceptance

1. Replay the same input history twice. Compare each initial decision with the [policy examples](../../examples/gates.yaml) and an independent evaluation of the rules.
2. Apply the [review delay profile](../../contracts/dst/shadow.yaml) to the [virtual workload](../../contracts/dst/campaign.yaml). Scheduling a review must leave the original workload, random draws and event order unchanged.
3. Preserve a receipt for each experiment identity. After a restart, an identical request must return the same outcome without a second write. Reject a conflicting input or output for that identity.
4. Report how often a branch moved during review, how often a check held a release with an unchanged tip and how many reviews were still pending at the end of the observation window. Multiple probes of one build must remain distinguishable.

## Worked example

Assume that a release must use the current tip of a branch. All five required lanes have verified revision 1.

| Time | Observation | Decision |
|---|---|---|
| 05:00 | Preflight reads revision 1. | The reviewer may begin. |
| 05:04 | The branch moves to revision 2. The service has yet to receive the event. | The recorded results still describe revision 1. |
| 05:09 | The conditional operation expects revision 1 and observes revision 2. | Hold the release with `head_moved`. |
| 06:00 | The service reconciles with the provider. | Verify revision 2 before reconsidering release. |

Repeat with the conditional operation unavailable. The outcome must still be a hold, with a reason that distinguishes unavailable information from a known mismatch. Also try a denied preflight followed by a successful read. That read cannot revive the denied request.

## Limits

The [bounded model](../../tla/ReleaseUse.tla) assumes an atomic comparison at use. A separate read followed by a write leaves a race. Verify the provider and deployment mechanism before enabling this workflow. A policy that deploys an immutable artifact needs to establish the identity of that artifact. A later branch change alone does not disprove the artifact’s test results.
