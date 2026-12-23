----------------------------- MODULE Release -----------------------------
EXTENDS Naturals
CONSTANT Bug
VARIABLES required, verified, complete, revision, receipt, approved
vars == <<required, verified, complete, revision, receipt, approved>>
Cases == {"A", "B"}
Init == /\ required \in SUBSET Cases /\ verified \in SUBSET Cases
        /\ complete \in BOOLEAN /\ revision = 1 /\ receipt = 0 /\ approved = FALSE
Evaluate ==
  /\ receipt # revision
  /\ receipt' = revision
  /\ approved' = ((required # {} \/ Bug = "empty")
                  /\ (complete \/ Bug = "partial")
                  /\ (required \subseteq verified \/ Bug = "missing"))
  /\ UNCHANGED <<required, verified, complete, revision>>
Change ==
  /\ revision = 1
  /\ revision' = 2
  /\ required' \in SUBSET Cases /\ verified' \in SUBSET Cases /\ complete' \in BOOLEAN
  /\ UNCHANGED <<receipt, approved>>
Next == Evaluate \/ Change \/ UNCHANGED vars
Spec == Init /\ [][Next]_vars
Usable == approved /\ (receipt = revision \/ Bug = "reuse")
CurrentReceipt == Usable => receipt = revision
NonEmptyScope == Usable => required # {}
CompleteInputs == Usable => complete
AllRequired == Usable => \A c \in required: c \in verified
AllowWitness == ~(Usable /\ required = Cases /\ revision = 2)
=============================================================================
