/-  mb=mimebit, gm=mimebit-game, ft=fleet
/+  combat=mimebit-game, rules=mimebit, native=mimebit-collect,
    score=mimebit-score, fleet-lib=fleet
|_  [our=@p now=@da]
+$  origins-map  (map @tas [provider=@p remote=@tas])
++  local
  ~(. native [our now])
++  valid-ship
  |=  who=@p
  &(!=(who our) (lte (met 3 who) 16))
++  max-pals  64
++  max-apps  128
++  max-lookups  16
++  valid-desk
  |=  desk=@tas
  ^-  ?
  &((gth (met 3 desk) 0) (lte (met 3 desk) 32) =(`desk (slaw %tas desk)))
+$  peer-list  [peers=(list @p) outgoing=(list @p)]
++  direct-pals
  ^-  (set @p)
  =/  raw  ?.((up:local %pals) ~ (read:local %gx (local:local %pals /targets/noun)))
  =/  classic  ?~(raw ~ ((soft (set @p)) u.raw))
  =/  nb  ?.((up:local %noltbook) ~ (read:local %gx (local:local %noltbook /peers/noun)))
  =/  rows  ?~(nb ~ ((soft peer-list) u.nb))
  =/  notebook=(set @p)  ?~(rows ~ (silt outgoing.u.rows))
  =/  combined  (~(uni in (fall classic ~)) notebook)
  (silt (scag max-pals (sort (skim ~(tap in combined) valid-ship) lth)))
++  local-name
  ^-  @t
  ?.  (up:local %noltbook)  ''
  =/  raw  (read:local %gx (local:local %noltbook /api/profile/(scot %p our)/json))
  ?~  raw  ''
  =/  j  ((soft json) u.raw)
  ?~  j  ''
  ?.  ?=([%o *] u.j)  ''
  =/  n  (~(get by p.u.j) 'displayName')
  ?~  n  ''
  ::  displayName may be null: test the whole shape, not its head
  ?.  ?=([%s *] u.n)  ''
  ?:((lte (met 3 p.u.n) 96) p.u.n '')
::  +heritage-found: heritage desks here whose app card names the app,
::  and those of them with one of their own agents running
++  heritage-found
  ^-  found:score
  =/  have  desks
  =/  on  live:local
  %+  roll  heritage-list:score
  |=  [[desk=@tas trait=trait:mb title=@t] acc=found:score]
  ?.  (~(has in have) desk)  acc
  =/  card  (card-title:local desk)
  ?~  card  acc
  ?.  (named u.card title desk)  acc
  =.  titled.acc  (~(put in titled.acc) desk)
  ?.  &((~(has in on) desk) (agent-up:local desk))  acc
  acc(running (~(put in running.acc) desk))
::  The card's title matches the app's title or the desk's name, ignoring
::  case, spaces, punctuation and a trailing (beta) or [alpha].
++  named
  |=  [card=@t title=@t desk=@tas]
  ^-  ?
  =/  c  (squeeze card)
  ?:  =(~ c)  |
  |((close c (squeeze title)) (close c (squeeze desk)))
++  squeeze
  |=  t=@t
  ^-  tape
  =/  s  (cass (trip (end 3^64 t)))
  =/  stop  (min (fall (find "(" s) (lent s)) (fall (find "[" s) (lent s)))
  %+  skim  (scag stop s)
  |=(c=@tD |(&((gte c 'a') (lte c 'z')) &((gte c '0') (lte c '9'))))
++  close
  |=  [a=tape b=tape]
  ^-  ?
  ?:  |(=(~ a) =(~ b))  |
  ?:  =(a b)  &
  ?&  (gte (min (lent a) (lent b)) 3)
      |(=(a (scag (lent a) b)) =(b (scag (lent b) a)))
  ==
++  desks
  ^-  (set @tas)
  =/  native-desks  (read:local %cd (local:local %$ ~))
  ?~(native-desks ~ (fall ((soft (set @tas)) u.native-desks) ~))
::  +skip-desk: desks every ship has, or that are not apps. Legacy %hits
::  never counted these either.
++  skip-desk
  |=  d=@tas
  ^-  ?
  ?=(?(%base %kids %landscape %garden %talk %hits) d)
::  +arrived: when desk .d first landed on this ship (its first revision)
++  arrived
  |=  d=@tas
  ^-  (unit @da)
  =/  raw  (read:local %cw /(scot %p our)/[d]/(scot %ud 1))
  ?~  raw  ~
  =/  c  ((soft cass:clay) u.raw)
  ?~(c ~ `da.u.c)
::  +hit-ok: an app worth counting. Only apps installed from a publisher;
::  %mimebit always, so pals can tell we run it.
++  hit-ok
  |=  a=app-ref:gm
  ^-  ?
  ?&  (valid-desk desk.a)
      (valid-desk remote.a)
      !(skip-desk desk.a)
      |(=(%mimebit desk.a) ?=(^ provider.a))
  ==
::  +hits: the apps we tell pals about, each with when it arrived
++  hits
  ^-  (list [app-ref:gm @da])
  %+  murn  inventory
  |=  a=app-ref:gm
  ?.  (hit-ok a)  ~
  `[a (fall (arrived desk.a) *@da)]
++  inventory
  ^-  (list app-ref:gm)
  =/  live  (read:local %cx (local:local %$ /tire))
  ?~  live  ~
  =/  running  ((soft (map term desk-status:mb)) u.live)
  ?~  running  ~
  =/  src  (read:local %gx (local:local %hood /kiln/sources/noun))
  =/  decoded=(unit origins-map)  ?~(src ~ ((soft origins-map) u.src))
  =/  origins=origins-map  (fall decoded *origins-map)
  %+  scag  max-apps
  %+  murn  ~(tap by u.running)
  |=  [d=term zest=term wic=*]
  ^-  (unit app-ref:gm)
  ?.  &(=(zest %live) (valid-desk d))  ~
  =/  src  (~(get by origins) d)
  `[d ?~(src ~ `provider.u.src) ?~(src d remote.u.src)]
++  make-profile
  |=  [stats=powers:mb g=game:gm f=fleet:ft born=@da]
  ^-  public-profile:gm
  =/  today  (day:rules now)
  =/  week=(list @ud)
    (turn (gulf 0 6) |=(i=@ud (~(gut by earned.g) (sub today (sub 6 i)) 0)))
  :*  (stage:combat stats born now)
      ~(wyt by collection.g)
      (won-count g)
      local-name
      (views:fleet-lib f)
      born
      played.g
      victories.g
      week
  ==
++  won-count
  |=  g=game:gm
  %-  lent
  (skim ~(val by collection.g) |=(m=milestone:gm ?=(^ win.m)))
++  valid-profile
  |=  p=public-profile:gm
  ^-  ?
  ?&  (gte phase.p 1)
      (lte phase.p 24)
      (lte met.p 256)
      (lte won.p met.p)
      (lte (met 3 display-name.p) 96)
      (lte (lent (scag 17 fleet.p)) 16)
      (levy fleet.p valid-view:fleet-lib)
      (lte victories.p played.p)
      (lte (lent (scag 8 week.p)) 7)
  ==
++  ask
  |=  [who=@p nonce=@ux g=game:gm]
  ^-  game:gm
  ?>  (valid-ship who)
  =/  prior  (~(get by lookups.g) who)
  ?>  ?~(prior & (gte now until.u.prior))
  =/  recent
    %-  malt
    (skim ~(tap by lookups.g) |=([@p l=lookup:gm] (gth until.l now)))
  ?>  (lth ~(wyt by recent) max-lookups)
  g(lookups (~(put by recent) who [nonce (add now ~m1) %waiting]))
::  +missed: an ask not sent, as the ship is out of reach.
++  missed
  |=  [who=@p g=game:gm]
  ^-  game:gm
  =/  recent
    %-  malt
    (skim ~(tap by lookups.g) |=([@p l=lookup:gm] (gth until.l now)))
  g(lookups (~(put by recent) who [0x0 now %unavailable]))
++  accept-profile
  |=  [who=@p nonce=@ux value=public-profile:gm g=game:gm]
  ^-  game:gm
  =/  pending  (~(get by lookups.g) who)
  ?~  pending  g
  ?.  &((gth until.u.pending now) =(request.u.pending nonce) =(%waiting status.u.pending))  g
  ?>  (valid-profile value)
  ::  No Mimebit shows a stage its age hasn't unlocked.
  =.  phase.value  (min phase.value (ripe:combat (sub now (min born.value now))))
  =/  latest  (~(put by profiles.g) who [now value])
  =/  ordered
    %+  sort  ~(tap by latest)
    |=  [a=[@p remote-profile:gm] b=[@p remote-profile:gm]]
    (gth at.+.a at.+.b)
  g(profiles (malt (scag 64 ordered)), lookups (~(put by lookups.g) who u.pending(status %ready)))
++  accept-report
  |=  [who=@p day=@ud apps=(list [app-ref:gm @da]) g=game:gm]
  ^-  game:gm
  =/  today  (day:rules now)
  ?.  ?&  (~(has in pals.g) who)
          (lte day today)
          (gte day (dec today))
          (lte (lent (scag +(max-apps) apps)) max-apps)
      ==  g
  =/  prior  (~(get by reports.g) who)
  ?.  ?~(prior & (gth day day.u.prior))  g
  =/  clean
    %-  malt
    %+  murn  apps
    |=  [a=app-ref:gm s=@da]
    ?.  (hit-ok a)  ~
    `[a (min s now)]
  g(reports (~(put by reports.g) who [day clean]))
++  refresh-pals
  |=  g=game:gm
  ^-  game:gm
  =/  current  direct-pals
  g(pals current, reports (~(gas by *(map @p app-report:gm)) (skim ~(tap by reports.g) |=([who=@p app-report:gm] (~(has in current) who)))))
::  +heat: what one pal's install is worth. Full today, half after a
::  week, a fifth after a month; an app installed long ago still counts
::  a little.
++  heat
  |=  since=@da
  ^-  @ud
  =/  days  ?:((gte since now) 0 (div (sub now since) ~d1))
  (div 7.000 (add 7 days))
::  +ranks: %hits. Apps pals installed lately and widely come first: the
::  heat of every pal's install, then how many pals run it. Each app
::  points at the source most of those pals installed it from.
++  ranks
  |=  g=game:gm
  ^-  (list app-ref:gm)
  =/  day  (day:rules now)
  =/  reports
    (skim ~(val by reports.g) |=(a=app-report:gm (gte day.a (sub day 2))))
  =/  rows=(map @tas [hot=@ud n=@ud refs=(map app-ref:gm @ud)])  ~
  =.  rows
    %+  roll  reports
    |=  [r=app-report:gm rows=_rows]
    ::  one install per desk per pal
    =/  per=(map @tas [app-ref:gm @da])
      (malt (turn ~(tap by apps.r) |=([a=app-ref:gm s=@da] [desk.a a s])))
    %+  roll  ~(tap by per)
    |=  [[d=@tas a=app-ref:gm s=@da] acc=_rows]
    =/  old  (~(gut by acc) d [hot=0 n=0 refs=*(map app-ref:gm @ud)])
    %+  ~(put by acc)  d
    :+  (add hot.old (heat s))
      +(n.old)
    (~(put by refs.old) a +((~(gut by refs.old) a 0)))
  =/  sorted
    %+  sort  ~(tap by rows)
    |=  [a=[d=@tas hot=@ud n=@ud *] b=[d=@tas hot=@ud n=@ud *]]
    ?:  =(%mimebit d.a)  &
    ?:  =(%mimebit d.b)  |
    ?.  =(hot.a hot.b)  (gth hot.a hot.b)
    ?.  =(n.a n.b)  (gth n.a n.b)
    (aor d.a d.b)
  %+  turn  (scag max-apps sorted)
  |=  [d=@tas hot=@ud n=@ud refs=(map app-ref:gm @ud)]
  ^-  app-ref:gm
  =/  most
    %+  sort  ~(tap by refs)
    |=([a=[app-ref:gm n=@ud] b=[app-ref:gm n=@ud]] (gth n.a n.b))
  ?~(most [d ~ d] -.i.most)
++  ranked
  |=  [d=@tas g=game:gm]
  ^-  (unit app-ref:gm)
  =/  rows  (skim (ranks g) |=(a=app-ref:gm =(desk.a d)))
  ?~(rows ~ `i.rows)
::  +offered: where to get .d. With no .from, the %hits rankings. With
::  .from, that ship, if it is the ranked distributor or a pal's Dossier
::  lists it in their fleet as serving .d.
++  offered
  |=  [d=@tas from=(unit @p) g=game:gm]
  ^-  (unit app-ref:gm)
  =/  r  (ranked d g)
  ?~  from  r
  ?:  &(?=(^ r) =(from provider.u.r))  r
  ?.  (serves-claimed u.from d g)  ~
  `[d from d]
++  serves-claimed
  |=  [who=@p d=@tas g=game:gm]
  ^-  ?
  %+  lien  ~(val by profiles.g)
  |=  r=remote-profile:gm
  %+  lien  fleet.value.r
  |=(v=view:ft &(=(ship.v who) ?=(^ (find ~[d] served.v))))
++  cache-docket
  |=  [name=@tas data=app-docket:gm g=game:gm]
  ^-  game:gm
  =/  a  (need (offered name `ship.data g))
  ?>  =(remote.a desk.data)
  ?>  &((lte (met 3 title.value.data) 256) (lte (met 3 info.value.data) 4.096))
  =/  cache  (~(put by dockets.g) name [now data])
  =/  ordered
    %+  sort  ~(tap by cache)
    |=  [a=[@tas docket-cache:gm] b=[@tas docket-cache:gm]]
    (gth at.+.a at.+.b)
  g(dockets (malt (scag 32 ordered)))
--
