--------------------------- MODULE ReleaseUse ---------------------------
EXTENDS Naturals
CONSTANT Bug
VARIABLES phase, head, fresh, eligible, proofLive, bound, available, passed
vars == <<phase, head, fresh, eligible, proofLive, bound, available, passed>>

\* Requested commit is 1. A missing preflight can never be repaired in place.
Init == /\ phase = "gate" /\ head \in {1,2}
        /\ fresh = FALSE /\ eligible = FALSE /\ passed = FALSE
        /\ proofLive = TRUE /\ bound = TRUE /\ available = TRUE

Screen ==
    /\ phase = "gate" /\ phase' = "wait"
    /\ eligible' \in BOOLEAN
    /\ fresh' \in (IF head = 1 THEN BOOLEAN ELSE {FALSE})
    /\ UNCHANGED <<head, proofLive, bound, available, passed>>

Wait ==
    /\ phase = "wait"
    /\ \/ /\ head = 1 /\ head' = 2
          /\ UNCHANGED <<proofLive, bound, available>>
       \/ /\ proofLive /\ proofLive' = FALSE
          /\ UNCHANGED <<head, bound, available>>
       \/ /\ bound /\ bound' = FALSE
          /\ UNCHANGED <<head, proofLive, available>>
       \/ /\ available /\ available' = FALSE
          /\ UNCHANGED <<head, proofLive, bound>>
    /\ UNCHANGED <<phase, fresh, eligible, passed>>

\* Abstract compare at use. No intervening change is possible inside this step.
Use ==
    /\ phase = "wait" /\ phase' = "done"
    /\ passed' = (((eligible /\ fresh) \/ Bug = "revive")
                   /\ (proofLive \/ Bug = "expired") /\ (bound \/ Bug = "retarget")
                   /\ (available \/ Bug = "unknown") /\ (head = 1 \/ Bug = "preflight"))
    /\ UNCHANGED <<head, fresh, eligible, proofLive, bound, available>>

Next == Screen \/ Wait \/ Use \/ (phase = "done" /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
InitialPass == passed => eligible /\ fresh
StillValid == passed => proofLive
SameBinding == passed => bound
ConditionKnown == passed => available
ExactHead == passed => head = 1
UseWitness == ~(phase = "done" /\ passed)
=============================================================================
