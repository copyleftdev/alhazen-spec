---------------------------- MODULE Egress ----------------------------
EXTENDS Naturals
CONSTANT Bug
VARIABLES phase, scope, publicTarget, restricted, reviewed, dispatched, allowed, attempts
vars == <<phase,scope,publicTarget,restricted,reviewed,dispatched,allowed,attempts>>
Init == /\ phase = "draft" /\ scope = TRUE /\ publicTarget \in BOOLEAN /\ restricted \in BOOLEAN
        /\ reviewed = FALSE /\ dispatched = FALSE /\ allowed = FALSE /\ attempts = 0
Review == /\ phase = "draft" /\ scope /\ phase' = "approved" /\ reviewed' = TRUE
          /\ UNCHANGED <<scope,publicTarget,restricted,dispatched,allowed,attempts>>
Revoke == /\ scope /\ scope' = FALSE
          /\ UNCHANGED <<phase,publicTarget,restricted,reviewed,dispatched,allowed,attempts>>
Send == /\ phase = "approved" \/ (Bug = "retry" /\ phase = "uncertain")
        /\ scope \/ Bug = "revocation"
        /\ ~(restricted /\ publicTarget) \/ Bug = "disclosure"
        /\ phase' = "uncertain" /\ dispatched' = TRUE /\ allowed' = scope /\ attempts' = attempts + 1
        /\ UNCHANGED <<scope,publicTarget,restricted,reviewed>>
ReadBack == /\ phase = "uncertain" /\ scope /\ phase' = "confirmed"
            /\ UNCHANGED <<scope,publicTarget,restricted,reviewed,dispatched,allowed,attempts>>
Next == Review \/ Revoke \/ Send \/ ReadBack \/ UNCHANGED vars
Spec == Init /\ [][Next]_vars
AuthorizedAtDispatch == dispatched => (allowed /\ reviewed)
NoPrivateToPublic == dispatched => ~(publicTarget /\ restricted)
NoBlindRetry == attempts <= 1
ConfirmationWitness == ~(publicTarget /\ phase = "confirmed")
=======================================================================
