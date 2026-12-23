---------------------------- MODULE Workspace ----------------------------
EXTENDS Naturals, Sequences
CONSTANT Bug
VARIABLES log, grant, pending, ack, flight, lost, staged, cursor, image, conflict
vars == <<log,grant,pending,ack,flight,lost,staged,cursor,image,conflict>>
Position == Len(log)
HasReceipt == "local" \in {log[i] : i \in 1..Position}
Init == /\ log = <<>> /\ grant = TRUE /\ pending = TRUE
        /\ ack = FALSE /\ flight = FALSE /\ lost = FALSE
        /\ staged = 0 /\ cursor = 0 /\ image = 0 /\ conflict = FALSE

\* Both authors propose against aggregate version zero. Only the service appends.
Other == /\ Position = 0 /\ log' = <<"peer">>
         /\ UNCHANGED <<grant,pending,ack,flight,lost,staged,cursor,image,conflict>>
Submit == /\ grant /\ pending /\ ~flight /\ ~conflict
          /\ IF HasReceipt
             THEN /\ flight' = TRUE
                  /\ log' = IF Bug = "duplicate" /\ Position < 2 THEN Append(log,"local") ELSE log
                  /\ UNCHANGED conflict
             ELSE IF Position = 0 \/ Bug = "overwrite"
                  THEN /\ log' = Append(log,"local") /\ flight' = TRUE /\ UNCHANGED conflict
                  ELSE /\ conflict' = TRUE /\ UNCHANGED <<log,flight>>
          /\ UNCHANGED <<grant,pending,ack,lost,staged,cursor,image>>
Acknowledge == /\ grant /\ flight /\ flight' = FALSE /\ ack' = TRUE /\ pending' = FALSE
               /\ UNCHANGED <<log,grant,lost,staged,cursor,image,conflict>>
Crash == /\ flight \/ staged > 0
         /\ lost' = (lost \/ flight) /\ flight' = FALSE /\ staged' = 0
         /\ pending' = IF Bug = "forget" THEN FALSE ELSE pending
         /\ UNCHANGED <<log,grant,ack,cursor,image,conflict>>
Fetch == /\ grant /\ Position > cursor /\ staged = 0 /\ staged' = Position
         /\ cursor' = IF Bug = "partial" THEN Position ELSE cursor
         /\ UNCHANGED <<log,grant,pending,ack,flight,lost,image,conflict>>
Install == /\ grant /\ staged > 0 /\ cursor' = staged /\ image' = staged /\ staged' = 0
           /\ UNCHANGED <<log,grant,pending,ack,flight,lost,conflict>>
Revoke == /\ grant /\ grant' = FALSE /\ staged' = 0
          /\ image' = (IF Bug = "scope" THEN image ELSE 0) /\ cursor' = image'
          /\ UNCHANGED <<log,pending,ack,flight,lost,conflict>>
Evict == /\ ~pending /\ image > 0 /\ staged = 0 /\ image' = 0 /\ cursor' = 0
         /\ UNCHANGED <<log,grant,pending,ack,flight,lost,staged,conflict>>
Next == Other \/ Submit \/ Acknowledge \/ Crash \/ Fetch \/ Install \/ Revoke \/ Evict \/ UNCHANGED vars
Spec == Init /\ [][Next]_vars
AtomicInstall == cursor = image /\ cursor <= Position
NoLostDraft == pending \/ (ack /\ HasReceipt)
NoDoubleCommit == Position < 2 \/ log[1] # log[2]
NoOverwrite == Position < 2 \/ log[1] # "peer"
ScopeIsolated == ~grant => (image = 0 /\ staged = 0)
RecoveryWitness == ~(lost /\ ack /\ image = 1 /\ Position = 1)
==========================================================================
