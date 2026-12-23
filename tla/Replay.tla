------------------------------- MODULE Replay -------------------------------
EXTENDS Naturals, Sequences, FiniteSets
CONSTANT Bug
VARIABLES log, inbox, cursor, projection
vars == <<log, inbox, cursor, projection>>
Facts == {"pass","fail","invalidate","advice"}
Empty == [state |-> "untested", failed |-> 0]
Apply(p,e) == CASE e = "fail" -> [state |-> "falsified", failed |-> p.failed + 1]
                [] e = "pass" -> [p EXCEPT !.state = "verified"]
                [] e = "invalidate" /\ p.state # "untested" -> [p EXCEPT !.state = "stale"]
                [] OTHER -> p
RECURSIVE Rebuild(_)
Rebuild(s) == IF Len(s) = 0 THEN Empty ELSE Apply(Rebuild(SubSeq(s,1,Len(s)-1)),s[Len(s)])
Init == /\ log = <<>> /\ inbox = {} /\ cursor = 0 /\ projection = Empty
AppendFact == /\ Len(log) < 4 /\ \E e \in Facts: log' = Append(log,e)
              /\ UNCHANGED <<inbox,cursor,projection>>
Deliver(i) == /\ i \in 1..Len(log)
              /\ IF i <= cursor THEN
                   /\ projection' = IF Bug = "duplicate" THEN Apply(projection,log[i]) ELSE projection
                   /\ UNCHANGED inbox
                 ELSE /\ inbox' = inbox \cup {i} /\ UNCHANGED projection
              /\ UNCHANGED <<cursor,log>>
Drain == /\ \E i \in inbox:
              /\ i = cursor + 1 \/ Bug = "gap"
              /\ projection' = Apply(projection,log[i])
              /\ cursor' = i /\ inbox' = inbox \ {i}
         /\ UNCHANGED log
CatchUp == /\ cursor < Len(log) /\ Deliver(cursor+1)
Next == AppendFact \/ (\E i \in 1..Len(log): Deliver(i)) \/ Drain \/ UNCHANGED vars
Spec == Init /\ [][Next]_vars /\ WF_vars(CatchUp) /\ WF_vars(Drain)
PrefixEquivalent == projection = Rebuild(SubSeq(log,1,cursor))
NoSkip == /\ cursor \in 0..Len(log) /\ inbox \subseteq (cursor+1)..Len(log)
EventualCatchUp == <>[](cursor = Len(log))
GapWitness == ~(cursor = 0 /\ 2 \in inbox /\ 1 \notin inbox)
=============================================================================
