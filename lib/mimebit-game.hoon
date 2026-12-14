/-  mb=mimebit, gm=mimebit-game, ft=fleet
/+  rules=mimebit
|%
::  2: no draws. A tie left after the tie-break goes to the shared roll.
++  version  2
++  invite-life  ~d1
++  exchange-life  ~m15
++  max-pending  16
++  max-history  32
++  fresh  ^-  game:gm
  [~ ~ ~ ~ ~ ~ ~ ~ ~ ~ 0 0 ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ 0 0]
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
::  +rekey: rebuild the collection from duels still on record.
::
::    Before 0.7.0 it was keyed by each rival's own galaxy.
::
++  rekey
  |=  [our=@p g=game:gm]
  ^-  game:gm
  =/  done=(list duel:gm)
    %+  sort  (skim ~(val by duels.g) |=(d=duel:gm ?=(^ result.d)))
    |=([a=duel:gm b=duel:gm] (lth created.a created.b))
  =|  out=(map @ud milestone:gm)
  |-  ^-  game:gm
  ?~  done  g(collection out)
  =*  d  i.done
  =/  key  (galaxy peer.d)
  =/  won=?  =(`our winner:(need result.d))
  =/  m=milestone:gm  (~(gut by out) key [created.d ~])
  =?  m  &(won ?=(~ win.m))  m(win `created.d)
  $(done t.done, out (~(put by out) key m))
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
++  phase
  |=  p=powers:mb
  ^-  @ud
  (min 24 +(p:(sqt (div (total p) 4))))
++  hash
  |=  noun=*
  ^-  @ux
  (shax (jam noun))
++  duel-id
  |=  [who=@p peer=@p now=@da eny=@]
  (hash [%mimebit-duel-id version who peer now eny])
++  secret
  |=  [who=@p id=@ux now=@da eny=@ stats=powers:mb]
  ^-  input:gm
  [stats (hash [%mimebit-duel-secret version who id now eny])]
++  commit
  |=  [who=@p id=@ux value=input:gm]
  (hash [%mimebit-duel-commit version who id value])
++  valid-input
  |=  x=input:gm
  ^-  ?
  &((lte (met 3 salt.x) 32) (levy traits:rules |=(t=trait:mb (lte (met 3 (value:rules stats.x t)) 32))))
++  lane
  |=  [a=@ud b=@ud]
  ^-  @tas
  ?:  =(a b)  %tie
  ?:((gth a b) %challenger %defender)
++  force
  |=  xp=@ud
  ^-  @ud
  p:(sqt (mul 100 xp))
++  matchup
  |=  [a=powers:mb b=powers:mb]
  ^-  (list @tas)
  ::  Strength counters Guard, Guard counters Speed, Speed counters Strength.
  =/  as  (force strength.a)
  =/  ag  (force guard.a)
  =/  av  (force speed.a)
  =/  bs  (force strength.b)
  =/  bg  (force guard.b)
  =/  bv  (force speed.b)
  :~  (lane (add (mul 3 as) (add av (force cunning.a))) (add (mul 3 bg) (add bs (force wisdom.b))))
      (lane (add (mul 3 ag) (add as (force endurance.a))) (add (mul 3 bv) (add bg (force cunning.b))))
      (lane (add (mul 3 av) (add ag (force wisdom.a))) (add (mul 3 bs) (add bv (force endurance.b))))
  ==
++  scores
  |=  [a=powers:mb b=powers:mb]
  ^-  [ahead=@ud behind=@ud lanes=(list @tas)]
  ::  Score both orientations so challenging has no mechanical advantage.
  =/  forward  (matchup a b)
  =/  backward  (matchup b a)
  =/  flipped=(list @tas)
    (turn backward |=(r=@tas ^-(@tas ?:(=(r %tie) %tie ?:(=(r %challenger) %defender %challenger)))))
  =/  all  (weld forward flipped)
  [(lent (skim all |=(r=@tas =(r %challenger)))) (lent (skim all |=(r=@tas =(r %defender)))) all]
++  edge
  |=  p=powers:mb
  ^-  @ud
  %+  roll  traits:rules
  |=  [t=trait:mb n=@ud]
  =/  value  (force (value:rules p t))
  (add n (mul value ?:(?=(?(%strength %speed %guard) t) 5 1)))
++  resolve
  |=  [id=@ux challenger=@p defender=@p a=input:gm b=input:gm]
  ^-  battle:gm
  =/  result  (scores stats.a stats.b)
  ::  Low six bits, one chance in 64.
  =/  roll=@ud  (mod (hash [%mimebit-upset version id challenger defender salt.a salt.b]) 64)
  =/  replay  (hash [%mimebit-replay version id salt.a salt.b])
  =/  outcome=[first=@ud second=@ud]
    ?:  =(ahead.result behind.result)  [(edge stats.a) (edge stats.b)]
    [ahead.result behind.result]
  ::  No draws: a dead even duel goes to the roll's low bit, and counts as luck.
  ?:  =(first.outcome second.outcome)
    [`?:(=(0 (mod roll 2)) challenger defender) & roll lanes.result replay]
  =/  upset=?  =(roll 0)
  =/  win=?  !=(upset (gth first.outcome second.outcome))
  [`?:(win challenger defender) upset roll lanes.result replay]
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
++  awards-for
  |=  [our=@p now=@da d=duel:gm g=game:gm]
  ^-  [(list award:gm) game:gm]
  =/  result  (need result.d)
  =/  today  (day:rules now)
  =.  g  ?:(=(today rated-day.g) g g(rated-day today, rated ~, rated-count 0))
  =/  type  (galaxy peer.d)
  =/  old  (~(get by collection.g) type)
  =/  won=?  =(`our winner.result)
  =/  new-fight=?  ?=(~ old)
  =/  record=milestone:gm  (fall old [now ~])
  =/  new-win=?  &(won ?=(~ win.record))
  =/  reward=?  &((lth rated-count.g 8) !(~(has by rated.g) peer.d))
  =/  participation=(list award:gm)
    ?.  reward  ~
    :~  ?:  =(challenger.d our)
          [%duel-challenge %strength 3]
        [%duel-accept %guard 3]
    ==
  =/  win-reward=(list award:gm)  ?:(&(reward won) ~[[%duel-win %cunning 1]] ~)
  =/  encounter=(list award:gm)  ?:(new-fight ~[[%first-encounter %wisdom 5]] ~)
  =/  victory=(list award:gm)  ?:(new-win ~[[%first-victory %strength 8]] ~)
  =.  g  ?.(reward g g(rated (~(put by rated.g) peer.d today), rated-count +(rated-count.g)))
  :_  g(collection (~(put by collection.g) type ?:(new-win record(win `now) record)))
  :(weld participation win-reward encounter victory)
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
::  Regroup weeks once kept by day/7 (Saturday to Friday). Days still held
::  move exactly; older points stay with the week their Saturday falls in.
++  monday-weeks
  |=  g=game:gm
  ^-  game:gm
  =/  out=(map @ud @ud)
    %+  roll  ~(tap by earned.g)
    |=  [[d=@ud n=@ud] acc=(map @ud @ud)]
    (~(put by acc) (week-of d) (add n (~(gut by acc) (week-of d) 0)))
  =.  out
    %+  roll  ~(tap by weeks.g)
    |=  [[w=@ud n=@ud] acc=_out]
    =/  first  (mul w 7)
    =/  held
      %+  roll  ~(tap by earned.g)
      |=  [[d=@ud m=@ud] sum=@ud]
      ?:(&((gte d first) (lth d (add first 7))) (add sum m) sum)
    ?:  (lte n held)  acc
    (~(put by acc) (week-of first) (add (sub n held) (~(gut by acc) (week-of first) 0)))
  g(weeks out)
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
  |=  [our=@p now=@da d=duel:gm other=input:gm theirs=? g=game:gm f=fleet:ft]
  ^-  [duel:gm game:gm]
  ?>  =(%committing (status now d))
  ?>  (valid-input other)
  ?>  =((need lock.d) (commit peer.d id.d other))
  =/  mine  (need own.d)
  =/  result
    ?:  =(challenger.d our)
      (resolve id.d our peer.d mine other)
    (resolve id.d peer.d our other mine)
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
