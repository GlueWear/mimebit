/-  br=mimebit-birth, gm=mimebit-game, mb=mimebit
/+  registry=mimebit-registry, combat=mimebit-game, rules=mimebit
|_  [cfg=policy:br our=@p now=@da]
++  reg  ~(. registry cfg)
+$  card  card:agent:gall
::  A commitment is bound to the certificate it was made under.
++  seal
  |=  [digest=@ux cert=certificate:br]
  (hash:combat [%mimebit-arena-v4 digest cert])
++  local
  |=  b=book:br
  ^-  certificate:br
  =/  c  (need (registered:reg b))
  ?>  (valid:reg our now c)
  c
++  check-owner
  |=  [action=owner-action:gm b=book:br]
  ^-  ?
  ?+  -.action  &
    %lookup  (player:reg ship.action)
    %challenge  &((player:reg ship.action) ?=(^ (registered:reg b)))
    %accept  ?=(^ (registered:reg b))
  ==
::  Freeze the certificate at the moment a duel is committed.
++  outgoing
  |=  [a=peer-action:gm g=game:gm b=book:br]
  ^-  [packet:br book:br]
  ?+  -.a  [[%v3 a ~] b]
      %profile-answer
    =/  c  (registered:reg b)
    =?  born.value.a  ?=(^ c)  at.data.u.c
    [[%v3 a c] b]
      %invite
    [[%v3 a `(local b)] b]
      ?(%accept %commit)
    =/  cert  (local b)
    =/  keep
      %-  malt
      %+  skim  ~(tap by frozen.b)
      |=  [id=@ux *]
      =/  d  (~(get by duels.g) id)
      ?~(d | =(%committing (status:combat now u.d)))
    ::  Two branches so each narrows .a to one shape.
    =.  a
      ?:  ?=(%accept -.a)  a(digest (seal digest.a cert))
      a(digest (seal digest.a cert))
    [[%v3 a `cert] b(frozen (~(put by keep) id.a cert))]
      %reveal
    =/  cert  (~(got by frozen.b) id.a)
    [[%v3 a `cert] b(frozen (~(del by frozen.b) id.a))]
  ==
::  Last outbound boundary. Local effects and other marks are unchanged.
::  No direct test pokes, watches, or reports to a nonparticipant.
++  protect
  |=  [cards=(list card) g=game:gm b=book:br]
  ^-  (quip card book:br)
  =|  out=(list card)
  |-  ^-  (quip card book:br)
  ?~  cards  [(flop out) b]
  =/  c  i.cards
  ?.  ?&(?=(%pass -.c) ?=(%agent -.q.c))  $(cards t.cards, out [c out])
  ?.  ?|  =(ship.q.c our)
          (player:reg ship.q.c)
          &(=(ship.q.c issuer.cfg) =(/birth/request p.c))
      ==
    $(cards t.cards)
  ?.  &(?=(%poke -.task.q.c) =(%mimebit-peer p.cage.task.q.c))
    $(cards t.cards, out [c out])
  =/  act  !<(peer-action:gm q.cage.task.q.c)
  =^  packet  b  (outgoing act g b)
  =.  q.cage.task.q.c  !>(packet)
  $(cards t.cards, out [c out])
::  Check the authenticated sender before letting the old duel state
::  machine see the packet. The raw lock is restored only after verification.
++  incoming
  |=  [who=@p p=packet:br g=game:gm b=book:br]
  ^-  [game:gm book:br]
  ?>  (player:reg who)
  =*  a  act.p
  ?:  ?=(%profile-answer -.a)
    =/  pending  (~(get by lookups.g) who)
    ?~  pending  [g b]
    ?.  &(=(%waiting status.u.pending) =(request.u.pending request.a) (gth until.u.pending now))  [g b]
    ?~  cert.p  [g b(peers (~(del by peers.b) who))]
    ?>  &((valid:reg who now u.cert.p) =(born.value.a at.data.u.cert.p))
    =/  recent
      %-  malt
      (skim ~(tap by peers.b) |=([x=@p *] (~(has by profiles.g) x)))
    [g b(peers (~(put by recent) who u.cert.p))]
  ?.  ?=(?(%invite %accept %commit %reveal) -.a)
    ?>  ?=(~ cert.p)
    [g b]
  =/  c  (need cert.p)
  ?>  &(?=(^ (registered:reg b)) (valid:reg who now c))
  ?.  ?=(%reveal -.a)  [g b]
  =/  d  (~(got by duels.g) id.a)
  ?>  =(who peer.d)
  ?.  =(%committing (status:combat now d))  [g b]
  ?>  (valid-salt:combat salt.a)
  =/  raw  (commit:combat who id.a salt.a)
  ?>  =((need lock.d) (seal raw c))
  [(put:combat d(lock `raw) g) b]
--
