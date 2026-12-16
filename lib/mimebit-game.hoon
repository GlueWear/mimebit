/-  mb=mimebit, gm=mimebit-game, ft=fleet
/+  rules=mimebit
|%
::  The peer protocol. Duels only run between ships on the same version.
++  version  5
++  invite-life  ~d1
++  exchange-life  ~m15
++  max-pending  16
++  max-history  32
++  fresh  *game:gm
::  +galaxy: the type a ship hatches as, rolled from its @p.
::
::    Anyone can work it out from the name alone, and it never rerolls.
::    It is not the ship's own galaxy: that would give every ship under
::    one galaxy the same type.
::
++  galaxy
  |=  who=@p
  ^-  @ud
  (end 3 (shax (jam [%mimebit-egg who])))
++  serial
  |=  n=@ud
  ^-  @t
  =/  hex  "0123456789ABCDEF"
  (crip ~[(snag (div n 16) hex) (snag (mod n 16) hex)])
++  type-name
  |=  n=@ud
  ^-  @t
  =/  syllable  (slag 1 (scow %p n))
  ?~  syllable  'Bit'
  (crip (weld (cuss ~[i.syllable]) (weld t.syllable "abit")))
++  total
  |=  p=powers:mb
  (roll (turn traits:rules |=(t=trait:mb (value:rules p t))) add)
::  +phase: the stage points alone would reach. Mark m needs
::  mark-xp * (m-1)^2 XP. Raise .mark-xp to slow everyone down.
++  mark-xp  4
++  phase
  |=  p=powers:mb
  ^-  @ud
  (min 24 +(p:(sqt (div (total p) mark-xp))))
::  +ripe: the stage age allows. Stage m unlocks after full-age * (m-1)^2
::  / 23^2, so early stages come quickly and the last at four months.
++  full-age  ~d120
++  ripe
  |=  age=@dr
  ^-  @ud
  (min 24 +(p:(sqt (div (mul age 529) full-age))))
::  +stage: the Mark a Mimebit shows. It needs the points and the age.
++  stage
  |=  [p=powers:mb born=@da now=@da]
  ^-  @ud
  (min (phase p) (ripe (sub now (min born now))))
++  hash
  |=  noun=*
  ^-  @ux
  (shax (jam noun))
++  duel-id
  |=  [who=@p peer=@p now=@da eny=@]
  (hash [%mimebit-duel-id version who peer now eny])
::  +secret: this side's salt for one duel. The roll needs both.
++  secret
  |=  [who=@p id=@ux now=@da eny=@]
  ^-  @ux
  (hash [%mimebit-duel-secret version who id now eny])
++  commit
  |=  [who=@p id=@ux salt=@ux]
  (hash [%mimebit-duel-commit version who id salt])
++  valid-salt
  |=  salt=@ux
  (lte (met 3 salt) 32)
::  +step: one point for each doubling of .theirs over .mine, up to five.
++  step
  |=  [mine=@ud theirs=@ud]
  ^-  @ud
  =/  n  0
  |-
  ?:  |(=(5 n) (gth (mul mine (bex +(n))) theirs))  n
  $(n +(n))
::  +odds: the challenger's chance in thousandths. Even at 500; each point
::  of edge, from the overall number and the type number, is worth 10.
::  Never past 600 or under 400.
++  odds
  |=  [a=rank:gm b=rank:gm]
  ^-  @ud
  =/  up  (add (step number.a number.b) (step kind.a kind.b))
  =/  down  (add (step number.b number.a) (step kind.b kind.a))
  (sub (add 500 (mul 10 up)) (mul 10 down))
::  +moves: six exchanges for the replay. Only for show: the winner always
::  takes at least as many as the loser.
++  moves
  |=  [win=? seed=@]
  ^-  (list @tas)
  =/  raw=(list @tas)
    %+  turn  (gulf 0 5)
    |=(i=@ud (snag (mod (cut 1 [i 1] seed) 3) `(list @tas)`~[%challenger %defender %tie]))
  =/  c  (lent (skim raw |=(l=@tas =(l %challenger))))
  =/  d  (lent (skim raw |=(l=@tas =(l %defender))))
  ?:  ?:(win (gte c d) (gte d c))  raw
  (turn raw |=(l=@tas ?:(=(l %tie) %tie ?:(=(l %challenger) %defender %challenger))))
::  +resolve: a roll from both sides' secrets against the odds. An upset is
::  a win at 45% or less.
++  resolve
  |=  [id=@ux challenger=@p defender=@p a=@ux b=@ux ra=rank:gm rb=rank:gm]
  ^-  battle:gm
  =/  chance  (odds ra rb)
  =/  roll=@ud  (mod (hash [%mimebit-roll version id challenger defender a b]) 1.000)
  =/  replay  (hash [%mimebit-replay version id a b])
  =/  win=?  (lth roll chance)
  =/  upset=?  ?:(win (lte chance 450) (gte chance 550))
  [`?:(win challenger defender) upset roll (moves win replay) replay]
++  status
  |=  [now=@da d=duel:gm]
  ^-  duel-status:gm
  ?.  (gte now until.d)  status.d
  ?:  =(%pending status.d)  %expired
  ?:  =(%committing status.d)  %interrupted
  status.d
++  active
  |=  [now=@da d=duel:gm]
  ?=(?(%pending %committing) (status now d))
++  admit
  |=  [now=@da peer=@p g=game:gm]
  ^-  ?
  =/  open
    (skim ~(val by duels.g) |=(d=duel:gm (active now d)))
  &((lth (lent open) max-pending) !(lien open |=(d=duel:gm =(peer peer.d))))
++  newest
  |=  [a=duel:gm b=duel:gm]
  (gth created.a created.b)
++  keep
  |=  [now=@da d=duel:gm g=game:gm]
  ^-  game:gm
  =/  all  ~(val by (~(put by duels.g) id.d d))
  =/  live  (skim all |=(x=duel:gm (active now x)))
  =/  closed  (skim all |=(x=duel:gm !(active now x)))
  %=  g
    duels
    %-  malt
    %+  turn  (weld live (scag max-history (sort closed newest)))
    |=(x=duel:gm [id.x x])
  ==
++  put
  |=  [d=duel:gm g=game:gm]
  g(duels (~(put by duels.g) id.d d))
++  invited
  |=  [id=@ux peer=@p challenger=@p sent=@da]
  ^-  duel:gm
  [id peer challenger sent (add sent invite-life) %pending ~ ~ ~ ~ ~]
::  +pay: combat XP. Every completed fight that isn't practice pays, rematches
::  too. Each ship pays only itself, so these can change without +version.
::
++  pay
  |%
  ++  challenge  1                                    ::  strength
  ++  accept  1                                       ::  guard
  ++  win  1                                          ::  cunning
  ++  meet  1                                         ::  wisdom, once a type
  ++  first-win  2                                    ::  strength, once a type
  --
::  +awards-for: what a completed duel that isn't practice gives. MET and
::  WON go in the collection, and each pays the first time.
::
++  awards-for
  |=  [our=@p now=@da d=duel:gm g=game:gm]
  ^-  [(list award:gm) game:gm]
  =/  result  (need result.d)
  =/  type  (galaxy peer.d)
  =/  old  (~(get by collection.g) type)
  =/  won=?  =(`our winner.result)
  =/  record=milestone:gm  (fall old [now ~])
  =/  new-win=?  &(won ?=(~ win.record))
  =/  fight=award:gm
    ?:  =(challenger.d our)
      [%duel-challenge %strength challenge:pay]
    [%duel-accept %guard accept:pay]
  =/  rows=(list award:gm)
    %+  murn
      ^-  (list (unit award:gm))
      :~  `fight
          ?.(won ~ `[%duel-win %cunning win:pay])
          ?^(old ~ `[%first-encounter %wisdom meet:pay])
          ?.(new-win ~ `[%first-victory %strength first-win:pay])
      ==
    same
  :_  g(collection (~(put by collection.g) type ?:(new-win record(win `now) record)))
  rows
++  apply-awards
  |=  [stats=powers:mb awards=(list award:gm)]
  ^-  powers:mb
  ::  Start from the current stats; a plain powers accumulator would bunt to zero.
  |-  ^-  powers:mb
  ?~  awards  stats
  $(awards t.awards, stats (gain:rules stats trait.i.awards points.i.awards))
++  award-total
  |=  awards=(list award:gm)
  ^-  @ud
  (roll awards |=([a=award:gm n=@ud] (add n points.a)))
::  Weeks run Monday to Sunday (UTC) and are keyed by the Monday's day number.
::  Day numbers count from a Saturday, so Monday is 2 mod 7.
++  week-of
  |=  day=@ud
  ^-  @ud
  (sub day (mod (add day 5) 7))
::  Record XP earned on a UTC day: per day for a month, per week forever.
++  credit
  |=  [day=@ud points=@ud g=game:gm]
  ^-  game:gm
  ?:  =(0 points)  g
  =/  recent
    (malt (skim ~(tap by earned.g) |=([d=@ud @ud] (gte (add d 31) day))))
  =/  week  (week-of day)
  %=  g
    earned  (~(put by recent) day (add points (~(gut by recent) day 0)))
    weeks   (~(put by weeks.g) week (add points (~(gut by weeks.g) week 0)))
  ==
::  +kin: one ship is the other's own moon
++  kin
  |=  [a=@p b=@p]
  ^-  ?
  ?|  &(=(%earl (clan:title b)) =(a (end 5 b)))
      &(=(%earl (clan:title a)) =(b (end 5 a)))
  ==
++  after-reveal
  |=  [our=@p now=@da d=duel:gm other=@ux theirs=? g=game:gm f=fleet:ft ranks=[mine=rank:gm peer=rank:gm]]
  ^-  [duel:gm game:gm]
  ?>  =(%committing (status now d))
  ?>  (valid-salt other)
  ?>  =((need lock.d) (commit peer.d id.d other))
  =/  mine  (need own.d)
  =/  result
    ?:  =(challenger.d our)
      (resolve id.d our peer.d mine other mine.ranks peer.ranks)
    (resolve id.d peer.d our other mine peer.ranks mine.ranks)
  =.  d  d(status %completed, revealed `other, result `result)
  ::  A duel between an owner and one of its fleet ships, or a planet and
  ::  its own moon, is practice on both sides: no XP, no collection, no
  ::  record. Either side can say so.
  ?:  |(theirs (~(has by members.f) peer.d) (kin our peer.d))  [d g]
  =/  earned  (awards-for our now d g)
  =/  next  (credit (day:rules now) (award-total -.earned) +.earned)
  =.  next  next(played +(played.next))
  =?  next  =(`our winner.result)  next(victories +(victories.next))
  [d(awards -.earned) next]
--
