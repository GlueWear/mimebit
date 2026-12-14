/-  mb=mimebit, gm=mimebit-game, dk=docket, ft=fleet
/+  combat=mimebit-game, score=mimebit-score, rules=mimebit, world=mimebit-world,
    view=mimebit-json, fleet-lib=fleet
|_  [our=@p now=@da]
++  local  ~(. world [our now])
++  num  number:view
++  obj  pairs:enjs:format
++  ship
  |=  who=@p
  ^-  json
  s+(scot %p who)
++  tag
  |=  t=@tas
  ^-  json
  s+(scot %tas t)
++  hex
  |=  d=@ux
  ^-  json
  s+(scot %ux d)
++  day-json
  |=  d=@ud
  ^-  json
  s+(scot %da (mul d ~d1))
++  creature
  |=  [who=@p phase=@ud]
  ^-  json
  =/  n  (galaxy:combat who)
  %-  obj
  :~  ['galaxy' (num n)]
      ['serial' s+(serial:combat n)]
      ['name' s+(type-name:combat n)]
      ['phase' (num phase)]
  ==
++  award
  |=  a=award:gm
  ^-  json
  (obj ~[['rule' (tag rule.a)] ['trait' (tag trait.a)] ['points' (num points.a)]])
++  week-json
  |=  points=(list @ud)
  ^-  json
  =/  today  (day:rules now)
  =/  first  (sub today (dec (lent points)))
  :-  %a
  %+  turn  (gulf 0 (dec (lent points)))
  |=  i=@ud
  (obj ~[['day' (day-json (add first i))] ['points' (num (snag i points))]])
++  profile
  |=  [who=@p p=public-profile:gm]
  ^-  json
  %-  obj
  :~  ['protocol' (num version:combat)]
      ['ship' (ship who)]
      ['displayName' ?:(=('' display-name.p) ~ s+display-name.p)]
      ['creature' (creature who phase.p)]
      ['encountered' (num met.p)]
      ['defeated' (num won.p)]
      ['fleet' a+(turn fleet.p view-json:fleet-lib)]
      ['hatchedAt' (date:view `born.p)]
      ['duelsPlayed' (num played.p)]
      ['duelsWon' (num victories.p)]
      ['pointsWeek' ?~(week.p a+~ (week-json week.p))]
      ['totalPoints' ?~(total.p ~ (num u.total.p))]
  ==
++  lookup
  |=  [who=@p g=game:gm]
  ^-  json
  =/  ask  (~(get by lookups.g) who)
  =/  cached  (~(get by profiles.g) who)
  =/  status=@tas
    ?~  ask  ?~(cached %unknown %ready)
    ?:  &((gte now until.u.ask) =(%waiting status.u.ask))  %unavailable
    status.u.ask
  %-  obj
  :~  ['ship' (ship who)]
      ['status' (tag status)]
      ['cachedAt' ?~(cached ~ (date:view `at.u.cached))]
      ['profile' ?~(cached ~ (profile who value.u.cached))]
  ==
++  battle
  |=  [d=duel:gm b=battle:gm]
  ^-  json
  =/  seed  (mod replay.b 4)
  =/  intro
    (snag seed `(list @t)`~['The two Mimebits square up.' 'Both Mimebits settle into stance.' 'The Mimebits size each other up.' 'A quick shuffle, then the duel begins.'])
  =/  middle
    (snag (mod (div replay.b 4) 4) `(list @t)`~['They trade quick moves.' 'One feint meets another.' 'They bounce back and close the gap.' 'Both hold their ground for a beat.'])
  =/  finish=@t
    ?~  winner.b  'Both Mimebits hold their ground. A draw.'
    =/  name  (type-name:combat (galaxy:combat u.winner.b))
    =/  who  (rap 3 ~[name ' (' (scot %p u.winner.b) ')'])
    ?:  upset.b  (rap 3 ~['One lucky last move gives ' who ' the win.'])
    (rap 3 ~[who ' takes the duel.'])
  %-  obj
  :~  ['winner' ?~(winner.b ~ (ship u.winner.b))]
      ['upset' b+upset.b]
      ['roll' (num roll.b)]
      ['lanes' a+(turn lanes.b tag)]
      ['replaySeed' (hex replay.b)]
      ['narration' a+~[s+intro s+middle s+finish]]
  ==
++  duel
  |=  d=duel:gm
  ^-  json
  =/  state  (status:combat now d)
  %-  obj
  :~  ['id' (hex id.d)]
      ['peer' (ship peer.d)]
      ['peerGalaxy' (num (galaxy:combat peer.d))]
      ['challenger' (ship challenger.d)]
      ['createdAt' (date:view `created.d)]
      ['expiresAt' (date:view `until.d)]
      ['status' (tag state)]
      ['canAccept' b+&(=(%pending state) !=(our challenger.d))]
      ['canDecline' b+&(=(%pending state) !=(our challenger.d))]
      ['canWithdraw' b+&(=(%pending state) =(our challenger.d))]
      ['result' ?~(result.d ~ (battle d u.result.d))]
      ['awards' a+(turn awards.d award)]
  ==
++  collection
  |=  g=game:gm
  ^-  json
  =/  entries
    %+  turn  (sort ~(tap by collection.g) |=([[a=@ud *] [b=@ud *]] (lth a b)))
    |=  [n=@ud m=milestone:gm]
    (obj ~[['galaxy' (num n)] ['serial' s+(serial:combat n)] ['name' s+(type-name:combat n)] ['encounteredAt' (date:view `met.m)] ['defeatedAt' (date:view win.m)]])
  (obj ~[['size' (num 256)] ['encountered' (num (lent entries))] ['defeated' (num (won-count:local g))] ['entries' a+entries]])
++  ledger
  |=  l=ledger:gm
  ^-  json
  %-  obj
  :~  ['day' (day-json day.l)]
      ['hoursObserved' (num hours.l)]
      ['totals' (totals totals.l)]
      ['awards' a+(turn awards.l award)]
  ==
++  totals
  |=  all=(map @tas @ud)
  ^-  json
  (obj (turn ~(tap by all) |=([key=@tas value=@ud] [key s+(digits:view value)])))
++  rule
  |=  r=rule:gm
  ^-  json
  %-  obj
  :~  ['id' (tag id.r)]
      ['app' (tag app.r)]
      ['trait' (tag trait.r)]
      ['mode' (tag mode.r)]
      ['weight' (num weight.r)]
      :-  'pointsByCount'
      ?.  =(%activity mode.r)  ~
      a+(turn (gulf 0 (limit:score id.r)) |=(n=@ud (num (curve:score weight.r n))))
      ['hint' s+(tip-text:score r)]
  ==
++  app
  |=  [a=app-ref:gm g=game:gm]
  ^-  json
  %-  obj
  :~  ['desk' (tag desk.a)]
      ['provider' ?~(provider.a ~ (ship u.provider.a))]
      ['sourceDesk' (tag remote.a)]
      ['powerRule' b+(lien (all:score g) |=(r=rule:gm =(app.r desk.a)))]
  ==
++  app-detail
  |=  [desk=@tas from=(unit @p) g=game:gm]
  ^-  json
  =/  ref  (fall (offered:local desk from g) `app-ref:gm`[desk ~ desk])
  ::  Some desks (%base) have no docket; reading a missing file crashes.
  =/  spot  (local:local:local desk /desk/docket-0)
  =/  dock
    ?.  =([~ &] (read:local:local %cu spot))  ~
    (read:local:local %cx spot)
  =/  typed=(unit docket:dk)  ?~(dock ~ ((soft docket:dk) u.dock))
  =/  here=?  (~(has in desks:local) desk)
  =/  cache  (~(get by dockets.g) desk)
  =/  verified=(unit app-docket:gm)
    ?~  cache  ~
    ?.  &((gte at.u.cache (sub now ~d1)) =([~ ship.data.u.cache] provider.ref) =(desk.data.u.cache remote.ref))  ~
    `data.u.cache
  =/  meta=json
    ?^  typed  (docket-json u.typed)
    ?~(verified ~ (docket-json value.u.verified))
  %-  obj
  :~  ['app' (app ref g)]
      ['installed' b+here]
      ['metadata' meta]
      ['canInstall' b+&(!here ?=(^ verified))]
      ['verifiedAt' ?~(verified ~ (date:view ?~(cache ~ `at.u.cache)))]
  ==
++  docket-json
  |=  d=docket:dk
  ^-  json
  =/  parts=(list json)  ~[(num major.version.d) (num minor.version.d) (num patch.version.d)]
  =/  site=json  ?:(?=([%site *] href.d) s+(crip (spud path.href.d)) ~)
  (obj ~[['title' s+title.d] ['description' s+info.d] ['website' s+website.d] ['version' a+parts] ['site' site]])
++  opening
  |=  [nonce=@ux g=game:gm verse=? have=(set @tas) up=(set @tas)]
  ^-  json
  =/  live  ?~(notice.g ~ ?:((gth until.u.notice.g now) notice.g ~))
  ?^  live
    (obj ~[['kind' s+'notice'] ['id' (tag id.u.live)] ['text' s+text.u.live]])
  =/  new  ?~(announced.g ~ (get-rule:score u.announced.g g))
  ?:  &(?=(^ new) !=('' (tip-text:score u.new)))
    (obj ~[['kind' s+'new-rule'] ['id' (tag id.u.new)] ['text' s+hint.u.new]])
  =/  seed  (hash:combat [%mimebit-opening our (day:rules now) nonce])
  ?:  &(verse =(0 (mod seed 24)))
    (obj ~[['kind' s+'verse'] ['source' s+'/verse/verse.svg']])
  ::  Offer a way to discover Verse even before the desk is live.
  =/  hints
    %+  skim  (all:score g)
    |=  r=rule:gm
    ?:  |(=(0 weight.r) =('' (tip-text:score r)))  |
    ?-  mode.r
      %heritage  |
      %present   |(=(%desk-verse id.r) !(~(has in held.g) id.r))
      ?(%activity %system)  &
    ==
  ::  Heritage desks take at most one opening in four, so 155 of them
  ::  don't crowd out everything else.
  =/  old  (heritage-tips g have up)
  ?:  &(?=(^ old) |(?=(~ hints) =(0 (mod (div seed 24) 4))))
    =/  one  (snag (mod (div seed 96) (lent old)) `(list [rule:gm ?])`old)
    =/  text  (heritage-tip:score app.-.one +.one (div seed 9.216))
    (obj ~[['kind' s+'rule'] ['id' (tag id.-.one)] ['text' s+text]])
  ?~  hints  (obj ~[['kind' s+'none']])
  =/  chosen  (snag (mod seed (lent hints)) `(list rule:gm)`hints)
  (obj ~[['kind' s+'rule'] ['id' (tag id.chosen)] ['text' s+hint.chosen]])
::  Heritage desks worth a tip: not here and never paid (asleep |), or
::  here, switched off, and never brought back (asleep &).
++  heritage-tips
  |=  [g=game:gm have=(set @tas) up=(set @tas)]
  ^-  (list [rule:gm asleep=?])
  %+  murn  (all:score g)
  |=  r=rule:gm
  ^-  (unit [rule:gm ?])
  ?.  &(=(%heritage mode.r) !=(0 weight.r))  ~
  ?.  (~(has in have) app.r)
    ?:((~(has in heritage.g) id.r) ~ `[r |])
  ?:  (~(has in up) app.r)  ~
  ?:  (~(has in heritage.g) (revived:score id.r))  ~
  `[r &]
++  owner
  |=  [stats=powers:mb g=game:gm]
  ^-  json
  =/  today  (day:rules now)
  =/  current  (day-view:score today g)
  =/  pending  (sort ~(val by duels.g) newest:combat)
  %-  obj
  :~  ['protocol' (num version:combat)]
      ['creature' (creature our (phase:combat stats))]
      ['arena' a+(turn pending duel)]
      ['collection' (collection g)]
      ['daily' (obj ~[['day' (day-json today)] ['totals' (totals totals.current)] ['hoursObserved' (num (bits:score hours.current))]])]
      ['ledger' a+(turn ledger.g ledger)]
      ['pals' (num ~(wyt in pals.g))]
      ::  Only pals known to run Mimebit: a cached profile, or %mimebit in
      ::  their last app report. .phase comes from the cached profile.
      :-  'palList'
      :-  %a
      %+  turn
        %+  scag  64
        %+  skim  (sort ~(tap in pals.g) lth)
        |=  p=@p
        ?:  (~(has by profiles.g) p)  &
        =/  r  (~(get by reports.g) p)
        ?~(r | (lien ~(tap by apps.u.r) |=([a=app-ref:gm @da] =(%mimebit desk.a))))
      |=  p=@p
      =/  c  (~(get by profiles.g) p)
      %-  obj
      :~  ['ship' (ship p)]
          ['galaxy' (num (galaxy:combat p))]
          ['phase' ?~(c ~ (num phase.value.u.c))]
          ['cachedAt' ?~(c ~ (date:view `at.u.c))]
      ==
      ['duelsPlayed' (num played.g)]
      ['duelsWon' (num victories.g)]
      :-  'pointsDaily'
      :-  %a
      %+  turn  (sort ~(tap by earned.g) |=([a=[@ud @ud] b=[@ud @ud]] (lth -.a -.b)))
      |=([d=@ud n=@ud] (obj ~[['day' (day-json d)] ['points' (num n)]]))
      :-  'pointsWeekly'
      :-  %a
      %+  turn  (sort ~(tap by weeks.g) |=([a=[@ud @ud] b=[@ud @ud]] (lth -.a -.b)))
      |=([w=@ud n=@ud] (obj ~[['weekStart' (day-json w)] ['points' (num n)]]))
  ==
--
