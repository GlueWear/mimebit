/-  mb=mimebit, gm=mimebit-game, ft=fleet
/+  *test, combat=mimebit-game, score=mimebit-score, transport=mimebit-transport, fleet-lib=fleet,
    world=mimebit-world, game-view=mimebit-game-json
|%
++  at  ~2026.12.10..12.00.00
++  own  ~nec
++  foe  ~bud
++  natal  ^-  powers:mb  [0 0 0 0 0 0]
++  social  ^-  context:transport  [fresh:fleet-lib ~2026.1.1]
++  fast  ^-  powers:mb  [0 100 0 0 0 0]
++  strong  ^-  powers:mb  [100 0 0 0 0 0]
++  guard  ^-  powers:mb  [0 0 100 0 0 0]
++  ahead
  |=  [a=powers:mb b=powers:mb]
  =/  s  (scores:combat a b)
  (gth ahead.s behind.s)
++  test-strength-speed-guard-cycle
  (expect-eq !>([& & &]) !>([(ahead strong guard) (ahead guard fast) (ahead fast strong)]))
++  test-matchup-symmetric
  =/  a  (scores:combat strong guard)
  =/  b  (scores:combat guard strong)
  (expect-eq !>([ahead.a behind.a]) !>([behind.b ahead.b]))
++  test-upset-uses-exactly-one-code
  =/  trials
    %+  turn  (gulf 1 384)
    |=  i=@ud
    =/  out  (resolve:combat 0xa own foe [strong 0x1] [guard `@ux`i])
    =(upset.out =(0 roll.out))
  (expect-eq !>(&) !>((levy trials |=(x=? x))))
++  test-tie-goes-to-the-roll
  =/  out  (resolve:combat 0xa own foe [natal 0x1] [natal 0x2])
  =/  side  ?:(=(0 (mod roll.out 2)) own foe)
  (expect-eq !>([`side &]) !>([winner.out upset.out]))
++  test-no-draws
  =/  outs
    %+  turn  (gulf 1 64)
    |=(i=@ud (resolve:combat `@ux`i own foe [natal `@ux`i] [natal 0x2]))
  (expect-eq !>(&) !>((levy outs |=(b=battle:gm ?=(^ winner.b)))))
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
++  test-rekey-collection
  =/  won=battle:gm  [`own | 0 ~ 0x0]
  =/  lost=battle:gm  [`foe | 0 ~ 0x0]
  =/  a=duel:gm  [0x1 foe own ~2026.1.1 ~2026.1.2 %completed ~ ~ ~ `lost ~]
  =/  b=duel:gm  [0x2 foe own ~2026.1.5 ~2026.1.6 %completed ~ ~ ~ `won ~]
  =/  c=duel:gm  [0x3 ~zod own ~2026.1.7 ~2026.1.8 %pending ~ ~ ~ ~ ~]
  =/  g  fresh:combat
  =.  g  g(duels (malt ~[[0x1 a] [0x2 b] [0x3 c]]), collection (malt ~[[1 [~2026.1.1 ~]]]))
  %+  expect-eq
    !>(~[[(galaxy:combat foe) [~2026.1.1 `~2026.1.5]]])
  !>(~(tap by collection:(rekey:combat own g)))
++  test-settle-day-once
  =/  observed=snapshot:mb  [at 0 ~ ~ ~ ~]
  =/  j=journal:mb  [0 %init ~ ~ %daily]
  =/  day  (div at ~d1)
  =/  g  (count:score (dec day) %noltbook-dm 16 fresh:combat)
  =/  result  (complete:score at observed natal j [0 0 0] g ~ [~ ~])
  =/  repeat  (complete:score at observed -.result j [0 0 0] +.result ~ [~ ~])
  (expect-eq !>([4 &]) !>([guard.-.result =(result repeat)]))
++  test-commit-binds-both-identity-and-stats
  =/  a  (commit:combat own 0x1 [strong 0x2])
  (expect-eq !>([& & &]) !>([!=(a (commit:combat foe 0x1 [strong 0x2])) !=(a (commit:combat own 0x3 [strong 0x2])) !=(a (commit:combat own 0x1 [fast 0x2]))]))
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
  =/  finished  (peer:one foe [%reveal id stats.acceptor salt.acceptor |] strong g.accepted social)
  =/  other  (peer:two own [%reveal id stats.initiator salt.initiator |] guard g.committed social)
  =/  fd  (~(got by duels.g.finished) id)
  =/  sd  (~(got by duels.g.other) id)
  =/  replay  (peer:two own [%reveal id stats.initiator salt.initiator |] stats.other g.other social)
  =/  bad  (mole |.((peer:two own [%reveal id stats.initiator 0xf |] guard g.committed social)))
  (expect-eq !>([%completed %completed & & & 1 1]) !>([status.fd status.sd =(result.fd result.sd) =(g.other g.replay) =(bad ~) ~(wyt by collection.g.finished) ~(wyt by collection.g.other)]))
++  test-fleet-counts-pay-guard-and-strength
  =/  observed=snapshot:mb  [at 0 ~ ~ ~ ~]
  =/  j=journal:mb  [0 %init ~ ~ %daily]
  =/  result  (complete:score at observed natal j [4 3 0] fresh:combat ~ [~ ~])
  =/  ledger  (snag 0 ledger.+.result)
  =/  paid  (malt (turn awards.ledger |=(a=award:gm [rule.a points.a])))
  (expect-eq !>([2 3]) !>([(~(gut by paid) %fleet-available 0) (~(gut by paid) %fleet-distribution 0)]))
++  test-fleet-counts-are-capped
  =/  observed=snapshot:mb  [at 0 ~ ~ ~ ~]
  =/  j=journal:mb  [0 %init ~ ~ %daily]
  =/  small  (complete:score at observed natal j [4 3 0] fresh:combat ~ [~ ~])
  =/  big  (complete:score at observed natal j [16 40 0] fresh:combat ~ [~ ~])
  (expect-eq !>(-.small) !>(-.big))
++  test-settlement-credits-the-settled-day
  =/  observed=snapshot:mb  [at 0 ~ ~ ~ ~]
  =/  j=journal:mb  [0 %init ~ ~ %daily]
  =/  day  (div at ~d1)
  =/  g  (count:score (dec day) %noltbook-dm 16 fresh:combat)
  =/  result  (complete:score at observed natal j [0 0 0] g ~ [~ ~])
  (expect-eq !>([`4 ~]) !>([(~(get by earned.+.result) (dec day)) (~(get by earned.+.result) day)]))
::  Earlier builds folded awards from zero, so each duel or settlement wiped XP.
++  test-awards-add-to-existing-stats
  =/  before=powers:mb  [10 20 30 40 50 60]
  =/  after  (apply-awards:combat before ~[[%duel-win %strength 3] [%feed %endurance 1] [%duel-win %strength 2]])
  (expect-eq !>(`powers:mb`[15 20 30 40 50 61]) !>(after))
++  test-no-awards-keeps-stats
  (expect-eq !>(`powers:mb`[10 20 30 40 50 60]) !>((apply-awards:combat [10 20 30 40 50 60] ~)))
++  test-settlement-keeps-earlier-xp
  =/  observed=snapshot:mb  [at 0 ~ ~ ~ ~]
  =/  j=journal:mb  [0 %init ~ ~ %daily]
  =/  day  (div at ~d1)
  =/  g  (count:score (dec day) %noltbook-dm 16 fresh:combat)
  =/  result  (complete:score at observed [7 0 0 0 0 0] j [0 0 0] g ~ [~ ~])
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
++  test-saturday-weeks-move-to-monday
  =/  sat  (sub monday 2)
  =/  g  fresh:combat
  =.  earned.g  (malt ~[[sat 4] [monday 3]])
  =.  weeks.g  (malt ~[[(div sat 7) 7] [(dec (div sat 7)) 5]])
  %+  expect-eq
    !>((malt ~[[(sub monday 7) 4] [monday 3] [(sub monday 14) 5]]))
  !>(weeks:(monday-weeks:combat g))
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
  =/  finished  (peer:one foe [%reveal id stats.acceptor salt.acceptor |] strong g.accepted social)
  =/  won  =(`own winner:(need result:(~(got by duels.g.finished) id)))
  =/  crew=fleet:ft  [(malt ~[[foe *member:ft]]) ~]
  =/  practice  (peer:one foe [%reveal id stats.acceptor salt.acceptor |] strong g.accepted [crew ~2026.1.1])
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
  =/  flagged  (peer:one foe [%reveal id stats.acceptor salt.acceptor &] strong g.accepted social)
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
  =/  done  (peer:one moon [%reveal id stats.acceptor salt.acceptor |] strong g.accepted social)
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
  =/  owner  (peer:two own [%commit id lock] guard g.ready [crew ~2026.1.1])
  (expect-eq !>([| &]) !>([(reveal-flag cards.plain) (reveal-flag cards.owner)]))
::  A pal's fleet ship offers a desk only when their Dossier lists it as served.
++  test-fleet-ship-offers-what-it-serves
  =/  w  ~(. world [own at])
  =/  v=view:ft  [~dalnel-dalnel %distribution 'distro' %ok ~ ~[%pong]]
  =/  p=public-profile:gm  [1 0 0 '' ~[v] at 0 0 ~ ~]
  =/  g=game:gm  fresh:combat
  =.  profiles.g  (~(put by profiles.g) foe [at p])
  =/  none  ^-  (unit app-ref:gm)  ~
  ;:  weld
    (expect-eq !>(`(unit app-ref:gm)``[%pong `~dalnel-dalnel %pong]) !>((offered:w %pong `~dalnel-dalnel g)))
    (expect-eq !>(none) !>((offered:w %other `~dalnel-dalnel g)))
    (expect-eq !>(none) !>((offered:w %pong `~sampel-palnet g)))
    (expect-eq !>(none) !>((offered:w %pong ~ g)))
  ==
::  A Dossier carries the total; one saved before 0.12.0 shows none.
++  test-dossier-total
  =/  j  ~(. game-view [own at])
  =/  p=public-profile:gm  [4 0 0 '' ~ at 0 0 ~ `46]
  =/  total  |=(x=json ?>(?=([%o *] x) (~(got by p.x) 'totalPoints')))
  ;:  weld
    (expect-eq !>(`json`n+'46') !>((total (profile:j foe p))))
    (expect-eq !>(`json`~) !>((total (profile:j foe p(total ~)))))
  ==
::  Pals' app lists: no system desks, only apps from a publisher (and
::  %mimebit), and no install date in the future.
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
--
