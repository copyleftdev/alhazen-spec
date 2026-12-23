---------------------------- MODULE Verification ----------------------------
EXTENDS Naturals, Sequences, TLC, FiniteSets
CONSTANT Bug
VARIABLES approved, epoch, runs, advice, failures
vars == <<approved, epoch, runs, advice, failures>>

RunStates == {"queued","running","completed","cancelled","expired"}
QualityStates == {"verified","falsified","stale","inconclusive","untested","executing","blocked"}
Outcomes == {"passed","failed","inconclusive","blocked"}
Attempt == [phase: RunStates, generation: 0..1, authorized: BOOLEAN,
            evidence: BOOLEAN, obs: {"none","pass","fail"}, verdict: Outcomes \cup {"pending"}]
N == Len(runs)
Last == runs[N]
Live == N > 0 /\ Last.phase \in {"queued","running"}
Fresh == N > 0 /\ Last.generation = epoch
View == IF N = 0 THEN "untested"
        ELSE IF ~Fresh /\ Bug # "stale" THEN "stale"
        ELSE IF Live THEN "executing"
        ELSE CASE Last.verdict = "passed" -> "verified"
               [] Last.verdict = "failed" -> "falsified"
               [] Last.verdict = "blocked" -> "blocked"
               [] OTHER -> "inconclusive"
Init == /\ approved = FALSE /\ epoch = 0 /\ runs = <<>> /\ advice = FALSE /\ failures = 0
Approve == /\ ~approved /\ approved' = TRUE /\ UNCHANGED <<epoch,runs,advice,failures>>
Invalidate == /\ epoch = 0 /\ epoch' = 1 /\ UNCHANGED <<approved,runs,advice,failures>>
Advise == /\ ~advice /\ advice' = TRUE /\ UNCHANGED <<approved,epoch,runs,failures>>
Queue == /\ approved \/ Bug = "approval"
         /\ ~Live /\ N < 2
         /\ runs' = Append(runs, [phase |-> "queued", generation |-> epoch,
               authorized |-> approved, evidence |-> FALSE, obs |-> "none", verdict |-> "pending"])
         /\ UNCHANGED <<approved,epoch,advice,failures>>
Edit(next) == /\ runs' = [runs EXCEPT ![N] = next]
              /\ UNCHANGED <<approved,epoch,advice,failures>>
Start == /\ Live /\ Last.phase = "queued" /\ Edit([Last EXCEPT !.phase = "running"])
Running == Live /\ Last.phase = "running"
Observe == /\ Running /\ Last.obs = "none"
           /\ \E x \in {"pass","fail"}: Edit([Last EXCEPT !.obs = x])
Record == /\ Running /\ ~Last.evidence /\ Edit([Last EXCEPT !.evidence = TRUE])
Stop == /\ Live /\ \E x \in {"cancelled","expired"}:
          /\ x = "cancelled" \/ Running
          /\ Edit([Last EXCEPT !.phase = x, !.verdict = "inconclusive"])
Finish == /\ Running \/ (Bug = "lease" /\ N > 0 /\ Last.phase = "expired")
          /\ LET v == IF Bug = "advice" /\ advice /\ Last.obs = "fail"
                      THEN "passed"
                      ELSE CASE Last.obs = "fail" -> "failed"
                             [] Last.obs = "pass" /\ (Last.evidence \/ Bug = "evidence") -> "passed"
                             [] Last.obs = "none" /\ ~Last.evidence -> "blocked"
                             [] OTHER -> "inconclusive"
              IN /\ runs' = [runs EXCEPT ![N].phase = "completed", ![N].verdict = v]
                 /\ failures' = failures + (IF v = "failed" THEN 1 ELSE 0)
          /\ UNCHANGED <<approved,epoch,advice>>
Next == Approve \/ Invalidate \/ Advise \/ Queue \/ Start \/ Observe \/ Record \/ Stop \/ Finish \/ UNCHANGED vars
Spec == Init /\ [][Next]_vars
TypeOK == /\ runs \in Seq(Attempt) /\ N <= 2 /\ View \in QualityStates
ApprovalBeforeRun == \A i \in 1..N: runs[i].authorized
EvidenceBeforePass == \A i \in 1..N: runs[i].verdict = "passed" => runs[i].evidence
AdviceCannotOverride == \A i \in 1..N: runs[i].phase = "completed" /\ runs[i].obs = "fail" => runs[i].verdict = "failed"
NoStaleGreen == View = "verified" => Fresh
PreserveFailures == failures = Cardinality({i \in 1..N: runs[i].verdict = "failed"})
TerminalStable == [][\A i \in 1..N: runs[i].phase \in {"completed","cancelled","expired"} => runs'[i] = runs[i]]_vars
RetryWitness == ~(N = 2 /\ failures = 1 /\ View = "verified")
=============================================================================
