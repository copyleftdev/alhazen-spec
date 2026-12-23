----------------------------- MODULE TimeAdvance -----------------------------
EXTENDS Naturals
CONSTANT Bug
VARIABLES now, finish, change, lifetime, closed, accepted, aged, moved, allowed
vars == <<now, finish, change, lifetime, closed, accepted, aged, moved, allowed>>

Deadline == 2
Gate == 4
Horizon == 5
Init == /\ now = 0 /\ finish \in 1..4 /\ change \in 1..5 /\ lifetime \in 2..4
        /\ closed = FALSE /\ accepted = FALSE /\ aged = FALSE
        /\ moved = FALSE /\ allowed = FALSE

\* Pending work may create an earlier timer. Only an accepted finish starts evidence age.
Later(S) == {t \in S : now < t /\ t <= Horizon}
External == Later({finish, change, Gate, Horizon})
Timers == Later({Deadline} \cup (IF accepted THEN {finish+lifetime} ELSE {}))
MinTime(S) == CHOOSE t \in S : \A u \in S : t <= u
Advance ==
  /\ now < Horizon
  /\ UNCHANGED <<finish, change, lifetime>>
  /\ now' \in {now+1, MinTime(IF Bug = "leap" THEN External ELSE External \cup Timers)}
  /\ closed' = (closed \/ now' = Deadline)
  /\ accepted' = (accepted \/ (now' = finish /\ (~closed' \/ (Bug = "inclusive" /\ now' = Deadline))))
  /\ aged' = (aged \/ (accepted /\ now' = finish+lifetime))
  /\ moved' = (moved \/ now' = change)
  /\ allowed' = (IF now' = Gate THEN accepted' /\ ~aged' /\ (~moved' \/ Bug = "cached") ELSE allowed)
Next == Advance \/ (now = Horizon /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars

\* Closed-form observer, independent of the scheduler's pending-work set.
TimersExact == /\ closed = (now >= Deadline)
               /\ aged = (finish < Deadline /\ now >= finish+lifetime)
StrictExpiry == accepted = (finish <= now /\ finish < Deadline)
SameDecision == allowed = (now >= Gate /\ finish < Deadline /\ Gate < finish+lifetime /\ change > Gate)
AllowWitness == ~(now = Horizon /\ allowed /\ aged)
=============================================================================
