/-  mb=mimebit, gm=mimebit-game, br=mimebit-birth
/+  *test, registry=mimebit-registry, admission=mimebit-admission,
    combat=mimebit-game, transport=mimebit-transport,
    fleet-lib=fleet, score=mimebit-score, rules=mimebit
|%
::  Isolated policy and synthetic entropy. No deployed pin or live ship.
++  host  ~zod
++  a  ~nec
++  b  ~bud
++  at  ~2026.12.14..13.00.00
++  staging  ^-  policy:br  [%test host 1 0x0 (silt ~[a b]) ~]
++  init  ~(. registry staging)
++  office  (enable:init host 101 *book:br)
++  cfg
  =/  p  staging
  p(pin (pub:init secret:(need registry:office)))
++  reg  ~(. registry cfg)
++  first  (issue:reg host a at %test 1 office)
++  second  (issue:reg host b at %test 1 next:first)
++  alice  ~(. admission [cfg a at])
++  bob  ~(. admission [cfg b at])
++  join
  |=  [ship=@p c=certificate:br]
  (receive:reg ship host at c +:(request:reg ship *book:br |))
++  test-no-unpinned-enrollment
  (expect-eq !>([~ *book:br]) !>((request:init a *book:br &)))
++  test-single-registration-request
  =/  one  (request:reg a *book:br |)
  =/  two  (request:reg a +.one |)
  =/  three  (request:reg a (failed:reg +.one) &)
  =/  four  (request:reg a (join a answer:first) &)
  (expect-eq !>([1 0 1 0]) !>([(lent -.one) (lent -.two) (lent -.three) (lent -.four)]))
++  test-registration-idempotent
  =/  again  (issue:reg host a ~2027.1.1 %test 1 next:second)
  =/  got  (join a answer:first)
  =/  repeat  (receive:reg a host ~2027.1.1 answer.again got)
  =/  records  records:(need registry.next.again)
  (expect-eq !>([1 2 2 & & &]) !>([number.data.answer:first number.data.answer:second last.records =(got repeat) =(answer:first answer.again) =(next:second next.again)]))
++  test-registry-local-only
  ;:  weld
    (expect-fail |.((enable:init a 1 *book:br)))
    (expect-fail |.((enable:reg host 1 *book:br)))
    (expect-fail |.((issue:reg host ~sev at %test 1 office)))
    (expect-fail |.((issue:reg host a at %live 1 office)))
    (expect-fail |.((issue:reg host a at %test 2 office)))
    (expect-fail |.((issue:reg a b at %test 1 office)))
    (expect-fail |.((issue:reg host a at %test 1 (freeze:reg host office))))
  ==
++  test-no-forged-birthday
  =/  c  answer:first
  =/  p  cfg
  =/  live  ~(. registry p(net %live))
  %+  expect-eq  !>([& | | | | | | |])
  !>([(valid:reg a at c) (valid:reg b at c) (valid:reg a at c(number.data 2)) (valid:reg a at c(at.data ~2025.1.1)) (valid:reg a at c(signature 0x0)) (valid:live a at c) (valid:init a at c) (valid:reg a ~2026.1.1 c)])
++  test-register-response-source
  =/  waiting  +:(request:reg a *book:br |)
  ;:  weld
    (expect-fail |.((receive:reg a b at answer:first waiting)))
    (expect-fail |.((receive:reg a host at answer:second waiting)))
    (expect-fail |.((receive:reg a host at answer:first *book:br)))
  ==
++  test-frozen-handover
  =/  archived  records:(need registry:(freeze:reg host next:first))
  =/  p  staging
  =/  to  p(issuer ~sev, previous (malt ~[[[host 1] [pin:cfg 1]]]))
  =/  new  ~(. registry to)
  =/  empty  (enable:new ~sev 102 *book:br)
  =.  pin.to  (pub:new secret:(need registry.empty))
  =/  next  ~(. registry to)
  =/  restored  (restore:next ~sev at archived empty)
  =/  duplicate  (issue:next ~sev a at %test 1 restored)
  =/  third  (issue:next ~sev b at %test 1 next.duplicate)
  ;:  weld
    (expect-eq !>([& 2 | &]) !>([=(answer:first answer.duplicate) number.data.answer.third (valid:next b at answer:second) (valid:next b at answer.third)]))
    (expect-fail |.((restore:next ~sev at archived(entries ~) empty)))
    (expect-fail |.((restore:next ~sev at archived next.third)))
  ==
::  Unregistered ships can't duel.
++  test-no-enrollment-no-arena
  =/  n  *book:br
  (expect-eq !>([| | |]) !>([(check-owner:alice [%challenge b] n) (check-owner:alice [%accept 0x1] n) (check-owner:alice [%challenge ~sev] (join a answer:first))]))
++  test-guard-outbound
  =/  t  ~(. transport [a at 2])
  =/  cards=(list card:agent:gall)
    :~  (send:t ~sev [%profile-request 0x1])
        (send:t host [%apps-report 1 ~])
        [%pass /test %agent [~sev %treaty] %watch /alliance]
        [%pass /test %agent [a %treaty] %watch /alliance]
        (send:t b [%profile-request 0x2])
    ==
  =/  result  (protect:alice cards fresh:combat *book:br)
  =/  c  (snag 1 -.result)
  ?>  ?&(?=(%pass -.c) ?=(%agent -.q.c) ?=(%poke -.task.q.c))
  =/  pkt  !<(packet:br q.cage.task.q.c)
  (expect-eq !>([2 %v3 [%profile-request 0x2] ~]) !>([(lent -.result) pkt]))
++  test-public-cert-only
  =/  p=public-profile:gm  [2 0 0 '' ~ ~2025.1.1 0 0 ~]
  =/  out  -:(outgoing:alice [%profile-answer 0x9 p] fresh:combat (join a answer:first))
  ?>  ?=(%profile-answer -.act.out)
  =/  g  fresh:combat
  =.  lookups.g  (malt ~[[a [0x9 (add at ~m1) %waiting]]])
  =/  verified  +:(incoming:bob a out g *book:br)
  (expect-eq !>([at `answer:first]) !>([born.value.act.out (~(get by peers.verified) a)]))
::  Run the real wire codec in both directions. Both sides settle the duel
::  from both certificates and agree. A reveal carries only a salt.
::  Modified reveals must never reach combat.
++  extract
  |=  x=(quip card:agent:gall book:br)
  ^-  packet:br
  =/  c  (snag 0 -.x)
  ?>  ?&(?=(%pass -.c) ?=(%agent -.q.c) ?=(%poke -.task.q.c))
  !<(packet:br q.cage.task.q.c)
++  test-certified-exchange
  =/  one  ~(. transport [a at 111])
  =/  two  ~(. transport [b at 222])
  =/  ca=context:transport  [fresh:fleet-lib at `[[1 1] [2 1]]]
  =/  cb=context:transport  [fresh:fleet-lib at `[[2 1] [1 1]]]
  =/  aa  (join a answer:first)
  =/  bb  (join b answer:second)
  =/  mine  |=(x=book:br `powers:mb`[3 0 0 0 0 0])
  =/  id  (duel-id:combat a b at 111)
  =/  t  (owner:one [%challenge b] (mine aa) fresh:combat ca)
  =/  invite  (extract (protect:alice cards.t g.t aa))
  =/  start  (incoming:bob a invite fresh:combat bb)
  =/  u  (peer:two a act.invite (mine bb) -.start cb)
  =.  u  (owner:two [%accept id] (mine bb) g.u cb)
  =/  ready  (protect:bob cards.u g.u bb)
  =.  bb  +.ready
  =/  accept  (extract ready)
  =/  accepted  (incoming:alice b accept g.t aa)
  =.  t  (peer:one b act.accept (mine aa) -.accepted ca)
  =/  committed  (protect:alice cards.t g.t aa)
  =.  aa  +.committed
  =/  commit  (extract committed)
  =/  seen  (incoming:bob a commit g.u bb)
  =.  u  (peer:two a act.commit (mine bb) -.seen cb)
  =/  reveal  (protect:bob cards.u g.u bb)
  =.  bb  +.reveal
  =/  back  (extract reveal)
  ?>  ?=(%reveal -.act.back)
  =/  captured  g.t
  =/  valid  (incoming:alice b back g.t aa)
  =.  t  (peer:one b act.back (mine aa) -.valid ca)
  =/  final  (protect:alice cards.t g.t +.valid)
  =/  last  (extract final)
  =/  ok  (incoming:bob a last g.u bb)
  =.  u  (peer:two a act.last (mine bb) -.ok cb)
  =/  d  (~(got by duels.g.t) id)
  =/  other  (~(got by duels.g.u) id)
  =/  replay  (incoming:alice b back g.t +.final)
  ;:  weld
    (expect-eq !>([& %completed %completed & & &]) !>([=(result.d result.other) status.d status.other =(~ frozen.+.final) =(~ frozen.bb) =(replay [g.t +.final])]))
    (expect-fail |.((incoming:alice b back(cert ~) captured aa)))
    (expect-fail |.((incoming:alice b back(salt.act 0x1) captured aa)))
    (expect-fail |.((incoming:alice b back(cert `answer:first) captured aa)))
  ==
::  Each certificate carries its overall number and its number within the
::  holder's type. ~marben shares ~nec's type.
++  test-type-numbers
  =/  trio=policy:br  cfg
  =/  r  ~(. registry trio(testers (silt ~[a b ~marben])))
  =/  one  (issue:r host a at %test 1 office)
  =/  two  (issue:r host b at %test 1 next.one)
  =/  three  (issue:r host ~marben at %test 1 next.two)
  ;:  weld
    %+  expect-eq  !>(~[[1 1] [2 1] [3 2]])
    !>((turn ~[answer.one answer.two answer.three] |=(c=certificate:br [number.data.c kind.data.c])))
    (expect-eq !>([& |]) !>([(valid:r ~marben at answer.three) (valid:r ~marben at answer.three(kind.data 1))]))
  ==
--
