/-  mb=mimebit, gm=mimebit-game, ft=fleet
/+  *test, combat=mimebit-game, score=mimebit-score, transport=mimebit-transport, fleet-lib=fleet,
    world=mimebit-world, game-view=mimebit-game-json
|%
++  at  ~2026.12.10..12.00.00
++  own  ~nec
++  foe  ~bud
++  natal  ^-  powers:mb  [0 0 0 0 0 0]
::  Equal certificate numbers: an even fight, the same seen from both sides.
++  even  ^-  (unit [mine=rank:gm peer=rank:gm])  `[[1 1] [1 1]]
++  social  ^-  context:transport  [fresh:fleet-lib ~2026.1.1 even]
++  fast  ^-  powers:mb  [0 100 0 0 0 0]
++  strong  ^-  powers:mb  [100 0 0 0 0 0]
++  guard  ^-  powers:mb  [0 0 100 0 0 0]
::  The table from the design: one point per doubling, five at most per
::  number, so 60/40 at the extremes.
++  test-odds
  %+  expect-eq  !>(~[510 540 580 500 420 600])
  !>  %+  turn
        `(list [rank:gm rank:gm])`~[[[1 1] [2 1]] [[3 1] [40 2]] [[1 1] [500 9]] [[50 4] [60 4]] [[500 9] [1 1]] [[1 1] [1.000.000 1.000.000]]]
      |=([a=rank:gm b=rank:gm] (odds:combat a b))
::  Over many duels the favorite wins about as often as the odds say, an
::  upset is exactly an underdog's win, the replay never favors the loser,
::  and there are no draws.
++  test-roll-follows-odds
  =/  outs
    %+  turn  (gulf 1 1.000)
    |=(i=@ud (resolve:combat `@ux`i own foe `@ux`i 0x2 [1 1] [1.000 1.000]))
  =/  wins  (lent (skim outs |=(b=battle:gm =(`own winner.b))))
  =/  fair
    %+  levy  outs
    |=  b=battle:gm
    =/  c  (lent (skim lanes.b |=(l=@tas =(l %challenger))))
    =/  d  (lent (skim lanes.b |=(l=@tas =(l %defender))))
    ?&  ?=(^ winner.b)
        =(upset.b =(`foe winner.b))
        =(6 (lent lanes.b))
        ?:(=(`own winner.b) (gte c d) (gte d c))
    ==
  (expect-eq !>([& & &]) !>([(gth wins 550) (lth wins 650) fair]))
++  test-even-odds-no-upsets
  =/  outs
    %+  turn  (gulf 1 64)
    |=(i=@ud (resolve:combat `@ux`i own foe `@ux`i 0x2 [7 2] [7 2]))
  (expect-eq !>(&) !>((levy outs |=(b=battle:gm &(?=(^ winner.b) !upset.b)))))
++  test-phase-advances-and-stops
  =/  early=powers:mb  [4 0 0 0 0 0]
  =/  late=powers:mb  [900.000 0 0 0 0 0]
  (expect-eq !>([1 2 24]) !>([(phase:combat natal) (phase:combat early) (phase:combat late)]))
++  test-galaxy-roster
  ;:  weld
    (expect-eq !>(['DF' 'Ludabit']) !>([(serial:combat 223) (type-name:combat 223)]))
    (expect !>((lth (galaxy:combat ~mignes-magtel) 256)))
    ::  Two planets under ~ten hatch as different types.
    (expect !>(!=((galaxy:combat ~mignes-magtel) (galaxy:combat ~dolten-dilpun))))
  ==
++  test-settle-day-once
  =/  observed=snapshot:mb  [at 0 ~ ~ ~ ~]
  =/  j=journal:mb  [0 %init ~]
  =/  day  (div at ~d1)
  =/  g  (count:score (dec day) %noltbook-dm 16 fresh:combat)
  =/  result  (complete:score at observed natal j [0 0 0] g ~ [~ ~] 0)
  =/  repeat  (complete:score at observed -.result j [0 0 0] +.result ~ [~ ~] 0)
  (expect-eq !>([16 &]) !>([guard.-.result =(result repeat)]))
++  test-commit-binds-identity-and-salt
  =/  a  (commit:combat own 0x1 0x2)
  (expect-eq !>([& & &]) !>([!=(a (commit:combat foe 0x1 0x2)) !=(a (commit:combat own 0x3 0x2)) !=(a (commit:combat own 0x1 0x4))]))
::  One wire per kind and ship: Gall never closes a poke's flow.
++  test-peer-wire-is-per-kind-and-ship
  =/  t  ~(. transport [own at 1])
  =/  wires
    %+  turn
      :~  (send:t foe [%profile-request 0x1])
          (send:t foe [%profile-request 0x2])
          (send:t foe [%apps-report 9 ~])
      ==
    |=(c=card:agent:gall ?>(?=(%pass -.c) p.c))
  (expect-eq !>(~[/game/peer/profile-request/~bud /game/peer/profile-request/~bud /game/peer/apps-report/~bud]) !>(wires))
::  A refused invite marks our open challenge to that ship.
++  test-failure-finds-the-duel
  =/  one  ~(. transport [own at 111])
  =/  open  (owner:one [%challenge foe] strong fresh:combat social)
  =/  id  (duel-id:combat own foe at 111)
  =/  wrong  (failure:one %invite ~zod g.open)
  =/  late  (failure:one %reveal foe g.open)
  =/  done  (failure:one %invite foe g.open)
  =/  status  |=(g=game:gm status:(~(got by duels.g) id))
  (expect-eq !>([%pending %pending %unavailable]) !>([(status wrong) (status late) (status done)]))
++  test-failure-marks-the-lookup
  =/  one  ~(. transport [own at 111])
  =/  asked  (owner:one [%lookup foe] strong fresh:combat social)
  =/  done  (failure:one %profile-request foe g.asked)
  (expect-eq !>([%waiting %unavailable]) !>([status:(~(got by lookups.g.asked) foe) status:(~(got by lookups.done) foe)]))
::  An ask not sent shows as unavailable at once.
++  test-missed-lookup
  =/  g  (missed:~(. world [own at]) foe fresh:combat)
  =/  j  (lookup:~(. game-view [own at]) foe g)
  ?>  ?=([%o *] j)
  (expect-eq !>([%s 'unavailable']) !>((~(got by p.j) 'status')))
++  test-full-duel-exchange
  =/  one  ~(. transport [own at 111])
  =/  two  ~(. transport [foe at 222])
  =/  id  (duel-id:combat own foe at 111)
  =/  open  (owner:one [%challenge foe] strong fresh:combat social)
  =/  incoming  (peer:two own [%invite id version:combat at] guard fresh:combat social)
  =/  ready  (owner:two [%accept id] guard g.incoming social)
  =/  pd  (~(got by duels.g.ready) id)
  =/  acceptor  (need own.pd)
  =/  accepted  (peer:one foe [%accept id version:combat (commit:combat foe id acceptor)] strong g.open social)
  =/  od  (~(got by duels.g.accepted) id)
  =/  initiator  (need own.od)
  =/  committed  (peer:two own [%commit id (commit:combat own id initiator)] guard g.ready social)
  =/  finished  (peer:one foe [%reveal id acceptor |] strong g.accepted social)
  =/  other  (peer:two own [%reveal id initiator |] guard g.committed social)
  =/  fd  (~(got by duels.g.finished) id)
  =/  sd  (~(got by duels.g.other) id)
  =/  replay  (peer:two own [%reveal id initiator |] stats.other g.other social)
  =/  bad  (mole |.((peer:two own [%reveal id 0xf |] guard g.committed social)))
  (expect-eq !>([%completed %completed & & & 1 1]) !>([status.fd status.sd =(result.fd result.sd) =(g.other g.replay) =(bad ~) ~(wyt by collection.g.finished) ~(wyt by collection.g.other)]))
++  test-fleet-counts-pay-guard-and-strength
  =/  observed=snapshot:mb  [at 0 ~ ~ ~ ~]
  =/  j=journal:mb  [0 %init ~]
  =/  result  (complete:score at observed natal j [4 3 0] fresh:combat ~ [~ ~] 0)
  =/  ledger  (snag 0 ledger.+.result)
  =/  paid  (malt (turn awards.ledger |=(a=award:gm [rule.a points.a])))
  (expect-eq !>([2 3]) !>([(~(gut by paid) %fleet-available 0) (~(gut by paid) %fleet-distribution 0)]))
++  test-fleet-counts-have-no-cap
  =/  observed=snapshot:mb  [at 0 ~ ~ ~ ~]
  =/  j=journal:mb  [0 %init ~]
  =/  big  (complete:score at observed natal j [16 40 6] fresh:combat ~ [~ ~] 0)
  =/  paid  (malt (turn awards:(snag 0 ledger.+.big) |=(a=award:gm [rule.a points.a])))
  (expect-eq !>([8 40 3]) !>([(~(gut by paid) %fleet-available 0) (~(gut by paid) %fleet-distribution 0) (~(gut by paid) %moons-live 0)]))
::  Uptime pays a point per eight hours, in a trait that turns daily from
::  the Mimebit's type.
++  test-uptime-rotates
  =/  observed=snapshot:mb  [at 0 ~ ~ ~ ~]
  =/  j=journal:mb  [0 %init ~]
  =/  day  (div at ~d1)
  =/  g  fresh:combat
  =.  g  (put-day:score (dec day) [~ (dec (bex 24)) ~] g)
  =/  one  (complete:score at observed natal j [0 0 0] g ~ [~ ~] 0)
  =/  two  (complete:score at observed natal j [0 0 0] g ~ [~ ~] 1)
  =/  row  |=(x=_one (snag 0 awards:(snag 0 ledger.+.x)))
  %+  expect-eq
    !>([[%hours (uptime-trait:score (dec day) 0) 3] [%hours (uptime-trait:score (dec day) 1) 3] |])
  !>([(row one) (row two) =(trait:(row one) trait:(row two))])
++  test-settlement-credits-the-settled-day
  =/  observed=snapshot:mb  [at 0 ~ ~ ~ ~]
  =/  j=journal:mb  [0 %init ~]
  =/  day  (div at ~d1)
  =/  g  (count:score (dec day) %noltbook-dm 16 fresh:combat)
  =/  result  (complete:score at observed natal j [0 0 0] g ~ [~ ~] 0)
  (expect-eq !>([`16 ~]) !>([(~(get by earned.+.result) (dec day)) (~(get by earned.+.result) day)]))
::  Earlier builds folded awards from zero, so each duel or settlement wiped XP.
++  test-awards-add-to-existing-stats
  =/  before=powers:mb  [10 20 30 40 50 60]
  =/  after  (apply-awards:combat before ~[[%duel-win %strength 3] [%feed %endurance 1] [%duel-win %strength 2]])
  (expect-eq !>(`powers:mb`[15 20 30 40 50 61]) !>(after))
++  test-no-awards-keeps-stats
  (expect-eq !>(`powers:mb`[10 20 30 40 50 60]) !>((apply-awards:combat [10 20 30 40 50 60] ~)))
++  test-settlement-keeps-earlier-xp
  =/  observed=snapshot:mb  [at 0 ~ ~ ~ ~]
  =/  j=journal:mb  [0 %init ~]
  =/  day  (div at ~d1)
  =/  g  (count:score (dec day) %noltbook-dm 16 fresh:combat)
  =/  result  (complete:score at observed [7 0 0 0 0 0] j [0 0 0] g ~ [~ ~] 0)
  (expect-eq !>(7) !>(strength.-.result))
::  Day numbers: 106751991824739 is Monday 2026-12-07.
++  monday  106.751.991.824.739
++  test-weeks-start-on-monday
  %+  expect-eq
    !>(~[(sub monday 7) monday monday monday (add monday 7)])
  !>((turn ~[(sub monday 1) monday (add monday 4) (add monday 6) (add monday 7)] week-of:combat))
++  test-credit-uses-monday-weeks
  =/  g  (credit:combat (add monday 6) 5 (credit:combat (add monday 1) 3 fresh:combat))
  (expect-eq !>((malt ~[[monday 8]])) !>(weeks.g))
++  test-duel-counts-and-practice
  =/  one  ~(. transport [own at 111])
  =/  two  ~(. transport [foe at 222])
  =/  id  (duel-id:combat own foe at 111)
  =/  open  (owner:one [%challenge foe] strong fresh:combat social)
  =/  incoming  (peer:two own [%invite id version:combat at] guard fresh:combat social)
  =/  ready  (owner:two [%accept id] guard g.incoming social)
  =/  pd  (~(got by duels.g.ready) id)
  =/  acceptor  (need own.pd)
  =/  accepted  (peer:one foe [%accept id version:combat (commit:combat foe id acceptor)] strong g.open social)
  =/  od  (~(got by duels.g.accepted) id)
  =/  initiator  (need own.od)
  =/  finished  (peer:one foe [%reveal id acceptor |] strong g.accepted social)
  =/  won  =(`own winner:(need result:(~(got by duels.g.finished) id)))
  =/  crew=fleet:ft  [(malt ~[[foe *member:ft]]) ~]
  =/  practice  (peer:one foe [%reveal id acceptor |] strong g.accepted [crew ~2026.1.1 even])
  =/  pduel  (~(got by duels.g.practice) id)
  =/  today  (div at ~d1)
  :(weld (expect-eq !>([1 ?:(won 1 0)]) !>([played.g.finished victories.g.finished])) (expect-eq !>(&) !>((gth (~(gut by earned.g.finished) today 0) 0))) (expect-eq !>([~ 0 0 0]) !>([awards.pduel (~(gut by earned.g.practice) today 0) played.g.practice ~(wyt by collection.g.practice)])))
++  test-peer-can-call-practice
  =/  one  ~(. transport [own at 111])
  =/  two  ~(. transport [foe at 222])
  =/  id  (duel-id:combat own foe at 111)
  =/  open  (owner:one [%challenge foe] strong fresh:combat social)
  =/  incoming  (peer:two own [%invite id version:combat at] guard fresh:combat social)
  =/  ready  (owner:two [%accept id] guard g.incoming social)
  =/  acceptor  (need own:(~(got by duels.g.ready) id))
  =/  accepted  (peer:one foe [%accept id version:combat (commit:combat foe id acceptor)] strong g.open social)
  =/  flagged  (peer:one foe [%reveal id acceptor &] strong g.accepted social)
  =/  fd  (~(got by duels.g.flagged) id)
  (expect-eq !>([%completed ~ 0 0 0]) !>([status.fd awards.fd played.g.flagged victories.g.flagged ~(wyt by collection.g.flagged)]))
++  reveal-flag
  |=  cards=(list card:agent:gall)
  ^-  ?
  =/  c  (snag 0 cards)
  ?>  ?=(%pass -.c)
  ?>  ?=(%agent -.q.c)
  ?>  ?=(%poke -.task.q.c)
  =/  act  !<(peer-action:gm q.cage.task.q.c)
  ?>  ?=(%reveal -.act)
  practice.act
++  planet  ~sampel-palnet
++  moon  `@p`(con (lsh 5 1) ~sampel-palnet)
++  test-planet-and-own-moon-is-practice
  =/  one  ~(. transport [planet at 111])
  =/  two  ~(. transport [moon at 222])
  =/  id  (duel-id:combat planet moon at 111)
  =/  open  (owner:one [%challenge moon] strong fresh:combat social)
  =/  incoming  (peer:two planet [%invite id version:combat at] guard fresh:combat social)
  =/  ready  (owner:two [%accept id] guard g.incoming social)
  =/  acceptor  (need own:(~(got by duels.g.ready) id))
  =/  accepted  (peer:one moon [%accept id version:combat (commit:combat moon id acceptor)] strong g.open social)
  =/  initiator  (need own:(~(got by duels.g.accepted) id))
  =/  told  (peer:two planet [%commit id (commit:combat planet id initiator)] guard g.ready social)
  =/  done  (peer:one moon [%reveal id acceptor |] strong g.accepted social)
  =/  fd  (~(got by duels.g.done) id)
  %+  expect-eq
    !>([%completed ~ 0 0 & & & |])
  !>([status.fd awards.fd played.g.done ~(wyt by collection.g.done) (reveal-flag cards.told) (kin:combat planet moon) (kin:combat moon planet) (kin:combat ~zod ~nec)])
++  test-reveal-tells-fleet-ships-it-is-practice
  =/  one  ~(. transport [own at 111])
  =/  two  ~(. transport [foe at 222])
  =/  id  (duel-id:combat own foe at 111)
  =/  open  (owner:one [%challenge foe] strong fresh:combat social)
  =/  incoming  (peer:two own [%invite id version:combat at] guard fresh:combat social)
  =/  ready  (owner:two [%accept id] guard g.incoming social)
  =/  acceptor  (need own:(~(got by duels.g.ready) id))
  =/  accepted  (peer:one foe [%accept id version:combat (commit:combat foe id acceptor)] strong g.open social)
  =/  initiator  (need own:(~(got by duels.g.accepted) id))
  =/  lock  (commit:combat own id initiator)
  =/  crew=fleet:ft  [(malt ~[[own *member:ft]]) ~]
  =/  plain  (peer:two own [%commit id lock] guard g.ready social)
  =/  owner  (peer:two own [%commit id lock] guard g.ready [crew ~2026.1.1 even])
  (expect-eq !>([| &]) !>([(reveal-flag cards.plain) (reveal-flag cards.owner)]))
::  A pal's fleet ship offers a desk only when their Dossier lists it as served.
++  test-fleet-ship-offers-what-it-serves
  =/  w  ~(. world [own at])
  =/  v=view:ft  [~dalnel-dalnel %distribution 'distro' %ok ~ ~[%pong]]
  =/  p=public-profile:gm  [1 0 0 '' ~[v] at 0 0 ~]
  =/  g=game:gm  fresh:combat
  =.  profiles.g  (~(put by profiles.g) foe [at p])
  =/  none  ^-  (unit app-ref:gm)  ~
  ;:  weld
    (expect-eq !>(`(unit app-ref:gm)``[%pong `~dalnel-dalnel %pong]) !>((offered:w %pong `~dalnel-dalnel g)))
    (expect-eq !>(none) !>((offered:w %other `~dalnel-dalnel g)))
    (expect-eq !>(none) !>((offered:w %pong `~sampel-palnet g)))
    (expect-eq !>(none) !>((offered:w %pong ~ g)))
  ==
++  test-app-report-filters
  =/  w  ~(. world [own at])
  =/  g=game:gm  fresh:combat
  =.  pals.g  (silt ~[foe])
  =/  sent=(list [app-ref:gm @da])
    :~  [[%base `~zod %base] at]
        [[%landscape `~lander-dister-dozzod-dozzod %landscape] at]
        [[%homemade ~ %homemade] at]
        [[%mimebit ~ %mimebit] (sub at ~d5)]
        [[%pong `~dev %pong] (add at ~d3)]
    ==
  =/  kept  apps:(~(got by reports:(accept-report:w foe (div at ~d1) sent g)) foe)
  %+  expect-eq
    !>((malt `(list [app-ref:gm @da])`~[[[%mimebit ~ %mimebit] (sub at ~d5)] [[%pong `~dev %pong] at]]))
  !>(kept)
::  %hits: a fresh install by a few pals beats an old one many pals share;
::  each app points at the source most pals used.
++  test-hits-heat
  =/  w  ~(. world [own at])
  =/  day  (div at ~d1)
  =/  g=game:gm  fresh:combat
  =.  reports.g
    %-  malt
    ^-  (list [@p app-report:gm])
    :~  [~bud [day (malt `(list [app-ref:gm @da])`~[[[%pong `~dev %pong] (sub at ~d60)] [[%groups `~sun %groups] (sub at ~d1)]])]]
        [~wes [day (malt `(list [app-ref:gm @da])`~[[[%pong `~dev %pong] (sub at ~d90)] [[%groups `~sun %groups] (sub at ~d2)]])]]
        [~sev [day (malt `(list [app-ref:gm @da])`~[[[%pong `~dev %pong] (sub at ~d30)] [[%mimebit ~ %mimebit] (sub at ~d400)]])]]
        [~per [day (malt `(list [app-ref:gm @da])`~[[[%pong `~lyt %pong] (sub at ~d900)]])]]
    ==
  =/  out  (ranks:w g)
  ;:  weld
    (expect-eq !>(~[%mimebit %groups %pong]) !>((turn out |=(a=app-ref:gm desk.a))))
    (expect-eq !>(`~dev) !>(provider:(snag 2 out)))
    (expect-eq !>([1.000 500 189]) !>([(heat:w at) (heat:w (sub at ~d7)) (heat:w (sub at ~d30))]))
  ==
::  Combat XP from +awards-for. Each fight is a completed duel we started.
++  rival
  |=  [when=@da who=@p won=?]
  ^-  [@da duel:gm]
  [when [(hash:combat who) who own when (add when ~m15) %completed ~ ~ ~ `[`?:(won own who) | 0 ~ 0x0] ~]]
++  run
  |=  fights=(list [@da duel:gm])
  ^-  [(list (list award:gm)) game:gm]
  =|  out=(list (list award:gm))
  =/  g  fresh:combat
  |-  ^-  [(list (list award:gm)) game:gm]
  ?~  fights  [(flop out) g]
  =/  r  (awards-for:combat own -.i.fights +.i.fights g)
  $(fights t.fights, out [-.r out], g +.r)
::  The first n ships from ~marzod up whose types all differ.
++  spread
  |=  n=@ud
  ^-  (list @p)
  =|  [out=(list @p) seen=(set @ud)]
  =/  next=@p  ~marzod
  |-  ^-  (list @p)
  ?:  =(n (lent out))  (flop out)
  =/  t  (galaxy:combat next)
  ?:  (~(has in seen) t)  $(next +(next))
  $(next +(next), out [next out], seen (~(put in seen) t))
::  Another ship hatching as the same type.
++  twin
  |=  who=@p
  ^-  @p
  =/  next=@p  +(who)
  |-  ^-  @p
  ?:  =((galaxy:combat next) (galaxy:combat who))  next
  $(next +(next))
++  test-every-fight-pays
  =/  ships  (spread 12)
  =/  done  (run (turn ships |=(s=@p (rival at s &))))
  =/  paid  (roll -.done |=([a=(list award:gm) n=@ud] (add n (award-total:combat a))))
  =/  won  (lent (skim ~(val by collection.+.done) |=(m=milestone:gm ?=(^ win.m))))
  (expect-eq !>([60 12]) !>([paid won]))
++  test-loss-rematch-twin-and-next-day
  =/  other  (twin foe)
  =/  done  (run ~[(rival at foe |) (rival at foe &) (rival at other &) (rival (add at ~d1) foe &)])
  %+  expect-eq
    !>  :~  ~[[%duel-challenge %strength 1] [%first-encounter %wisdom 1]]
            ~[[%duel-challenge %strength 1] [%duel-win %cunning 1] [%first-victory %strength 2]]
            ~[[%duel-challenge %strength 1] [%duel-win %cunning 1]]
            ~[[%duel-challenge %strength 1] [%duel-win %cunning 1]]
        ==
  !>(-.done)
++  test-accepting-pays-guard
  =/  d=duel:gm  +:(rival at foe |)
  =/  r  (awards-for:combat own at d(challenger foe) fresh:combat)
  (expect-eq !>(~[[%duel-accept %guard 1] [%first-encounter %wisdom 1]]) !>(-.r))
::  Stages need age as well as points: full growth takes four months.
++  test-stages-unlock-with-age
  =/  lots=powers:mb  [99.999 0 0 0 0 0]
  =/  few=powers:mb  [2.115 0 0 0 0 0]
  =/  at-age  |=(d=@dr (stage:combat lots at (add at d)))
  ;:  weld
    (expect-eq !>(~[1 3 3 4 12 23 24]) !>((turn ~[~s0 ~d1 ~d2 ~d3 ~d30 ~d119 ~d120] at-age)))
    (expect-eq !>(23) !>((stage:combat few at (add at ~d200))))
  ==
++  test-mark-24-starts-at-2116
  %+  expect-eq  !>(~[23 24 24])
  !>((turn ~[2.115 2.116 2.216] |=(n=@ud (phase:combat [n 0 0 0 0 0]))))
--
