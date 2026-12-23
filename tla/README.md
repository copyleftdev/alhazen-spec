# What the models check

Each TLA+ module isolates a question from the [requirements](../requirements/alhazen.yaml). A module and its matching `.cfg` file form a self-contained, bounded problem for TLC.

| Module | Question | Model boundary |
| --- | --- | --- |
| [Verification](Verification.tla) | Can an unapproved revision run, a retry hide a failure or advice change a verdict? | One revision, two attempts and a single comparison. Evidence and invalidation are flags. |
| [Replay](Replay.tla) | Can a duplicate or out-of-order delivery change the reconstructed state? | Four facts, buffered gaps and a cursor. Eventual catch-up assumes fair repair and drain after writes stop. |
| [Egress](Egress.tla) | Can a revoked, unreviewed or private proposal cross a provider boundary? | One proposal, two audiences and one dispatch attempt. Remote readback is an abstract match. |
| [Release](Release.tla) | Can an empty, partial or stale proof set authorize a release? | Two candidate cases, two input revisions and a flag for source completeness. |
| [Workspace](Workspace.tla) | Can a crash, lost reply or revocation lose a draft or expose another scope? | One local draft, a competing edit and a staged image. |
| [TimeAdvance](TimeAdvance.tla) | Does jumping to the next event preserve lease expiry and release decisions? | One attempt with expiry at tick 2, a gate at tick 4 and a horizon of 5. |
| [ReleaseUse](ReleaseUse.tla) | Can approval survive a branch change during review? | One request for commit 1. The branch can move to commit 2 before use. The comparison at use is atomic. |

## Check a release decision

With Java installed and `TLA_JAR` set to the absolute path of `tla2tools.jar`, run this from the repository root.

```sh
cd tla
java -cp "$TLA_JAR" tlc2.TLC -config ReleaseUse.cfg ReleaseUse
```

The [configuration](ReleaseUse.cfg) selects the guarded behavior. TLC should finish without a violation. Read [the release rule](../docs/rfcs/0008-shadow.md) alongside `ExactHead` in the model.

To see what the guard prevents, use a **separate** configuration with these three lines.

```text
SPECIFICATION Spec
CONSTANT Bug = "preflight"
INVARIANT ExactHead
```

Run the same module with the alternate configuration. TLC should find a trace where preflight succeeds, the branch moves during review and the old decision is used anyway. A parser error or an interrupted run establishes nothing about the property.

## Reading counterexamples

[models.yaml](models.yaml) lists the invariants, temporal properties, controlled faults and witnesses. For a fault, select its `Bug` value and check the named property. For a witness, set `Bug = "witness"` and check the named witness as an invariant. A witness deliberately negates a state that should be reachable. A counterexample shows the path to that state.

The results apply only to these finite abstractions. Storage durability, actual provider permissions and behavior under real network failures require [separate experiments](../docs/rfcs/0006-dst.md).
