::  mimebit-diag: what a ship can tell its owner about itself.
::
::  Read when the owner opens System; nothing here is stored or sent.
::  The agent also reads +away and +moons-live.
::  A scry that fails escapes +mule and fails the whole peek, so each
::  section is its own peek: a gap blanks one card, not the page.
::  Agents are only read after %gu says they're running.
::
=,  enjs:format
=>
|%
::  $seen: one peer, as Ames or Directed Messaging (mesa) knows it
::
+$  seen
  $:  proto=?(%ames %mesa)
      known=?
      qos=@tas
      last=@da
      route=?(%direct %relay %none)
      queued=@ud
      nacks=@ud
      closing=@ud
      corked=@ud
      halted=@ud
  ==
::  $flow: queued messages, by who sends them and where they go
::
+$  flow  [from=@t to=@t n=@ud]
+$  kind  [?(%peer %chum) ?(%alien %known)]
::  kiln's sync record and state, as /sur/hood has them
+$  trio  [desk @p desk]
+$  sync  [nun=@ta kid=(unit desk) let=@ud nit=(unit ?) hav=(unit @ud) yea=?]
--
|_  [our=@p now=@da]
++  ego  (scot %p our)
++  wen  (scot %da now)
++  up
  |=  dap=term
  ^-  ?
  .^(? %gu /[ego]/[dap]/[wen]/$)
++  rank
  |=  who=@p
  ^-  @t
  ?-  (clan:title who)
    %czar  'galaxy'
    %king  'star'
    %duke  'planet'
    %earl  'moon'
    %pawn  'comet'
  ==
++  pal   |=(who=@p `json`s+(scot %p who))
++  when  |=(d=@da `json`s+(scot %da d))
++  num   |=(n=@ud `json`(numb n))
++  desk-json  |=(d=@tas `json`s+d)
::  +wyt: entries in a map, set or queue, counted as a plain tree
::
++  wyt
  |=  a=*
  ^-  @ud
  ?.  ?=([* * *] a)  0
  +((add $(a +<.a) $(a +>.a)))
++  short
  |=  h=@uv
  ^-  @t
  (crip ((v-co:co 5) (end [0 25] h)))
::  +zuse: the lowest %zuse kelvin in a set of wefts
::
++  zuse
  |=  wic=(set weft)
  ^-  (unit @ud)
  %+  roll  ~(tap in wic)
  |=  [w=weft out=(unit @ud)]
  ?.  =(%zuse lal.w)  out
  ?~  out  `num.w
  `(min num.w u.out)
++  host-name
  |=  url=@t
  ^-  @t
  =/  p  (de-purl:html url)
  ?~  p  'custom'
  =*  h  r.p.u.p
  ?:  ?=(%| -.h)  'an IP address'
  (rap 3 (join '.' (flop p.h)))
::
::  Peers
::
++  peer-map
  ^-  (map @p kind)
  %-  ~(del by .^((map @p kind) %ax /[ego]//[wen]/chums/all))
  our
++  look
  |=  [who=@p =kind]
  ^-  seen
  ?:  ?=(%chum -.kind)
    =/  c  .^(chum-state:ames %ax /[ego]//[wen]/chums/(scot %p who))
    ?:  ?=(%alien -.c)  [%mesa | %unborn *@da %none (lent pokes.c) 0 0 0 0]
    =/  flows  ~(val by flows.c)
    :*  %mesa  &  -.qos.c  last-contact.qos.c
        ?~(lane.c %none ?:(=(0 hop.u.lane.c) %direct %relay))
        (roll flows |=([f=flow-state:ames n=@ud] (add n (wyt loads.snd.f))))
        0
        (lent (skim flows |=(f=flow-state:ames closing.f)))
        ~(wyt in corked.c)
        (lent (skim flows |=(f=flow-state:ames halt.f)))
    ==
  =/  p  .^(ship-state:ames %ax /[ego]//[wen]/peers/(scot %p who))
  ?:  ?=(%alien -.p)  [%ames | %unborn *@da %none (lent messages.p) 0 0 0 0]
  :*  %ames  &  -.qos.p  last-contact.qos.p
      ?~(route.p %none ?:(direct.u.route.p %direct %relay))
      %+  roll  ~(val by snd.p)
      |=  [m=message-pump-state:ames n=@ud]
      :(add n (wyt unsent-messages.m) (sub next.m current.m))
      ~(wyt in nax.p)
      ~(wyt in closing.p)
      ~(wyt in corked.p)
      ~(wyt in halt.p)
  ==
::  +queues: which apps a peer's queued messages come from
::
::    A flow's duct names both ends: /gall/sys/way/~ship/<to> over
::    /gall/use/<from>/...  Flows with no duct carry our updates out.
::
++  queues
  |=  [who=@p =kind]
  ^-  (list flow)
  (scag 3 (flows-of who kind))
::  +flows-of: every queue to one peer, merged by app, biggest first
::
++  flows-of
  |=  [who=@p =kind]
  ^-  (list flow)
  =;  all=(list flow)
    =/  m
      %+  roll  all
      |=  [f=flow m=(map [@t @t] @ud)]
      ?:  =(0 n.f)  m
      (~(put by m) [from.f to.f] (add n.f (~(gut by m) [from.f to.f] 0)))
    %+  sort  (turn ~(tap by m) |=([[f=@t t=@t] n=@ud] [f t n]))
    |=([a=flow b=flow] (gth n.a n.b))
  ?:  ?=(%chum -.kind)
    =/  c  .^(chum-state:ames %ax /[ego]//[wen]/chums/(scot %p who))
    ?:  ?=(%alien -.c)  ~
    %+  turn  ~(tap by flows.c)
    |=  [d=side:ames f=flow-state:ames]
    (ends (~(get by by-bone.ossuary.c) bone.d) (wyt loads.snd.f))
  =/  p  .^(ship-state:ames %ax /[ego]//[wen]/peers/(scot %p who))
  ?:  ?=(%alien -.p)  ~
  %+  turn  ~(tap by snd.p)
  |=  [b=@ud m=message-pump-state:ames]
  (ends (~(get by by-bone.ossuary.p) b) (add (wyt unsent-messages.m) (sub next.m current.m)))
++  ends
  |=  [d=(unit duct) n=@ud]
  ^-  flow
  ?~  d  ['updates' '' n]
  ?~  u.d  ['?' '' n]
  =/  top=wire  i.u.d
  ?.  ?=([%gall %sys %way @ @ *] top)
    [?~(top '?' i.top) '' n]
  =/  use=wire  ?~(t.u.d / i.t.u.d)
  [?:(?=([%gall %use @ *] use) i.t.t.use '?') i.t.t.t.t.top n]
++  seen-json
  |=  [who=@p s=seen]
  ^-  json
  %-  pairs
  :~  ship+(pal who)
      rank+s+(rank who)
      proto+s+proto.s
      known+b+known.s
      qos+s+qos.s
      last+?:(=(*@da last.s) ~ (when last.s))
      route+s+route.s
      queued+(num queued.s)
  ==
++  hop
  |=  [who=@p peers=(map @p kind)]
  ^-  json
  =/  k  (~(get by peers) who)
  ?~  k  (pairs ~[ship+(pal who) rank+s+(rank who) known+b+|])
  (seen-json who (look who u.k))
::
::  Identity, keys and where key changes come from
::
++  identity
  ^-  json
  =/  fake  .^(? %j /[ego]/fake/[wen])
  =/  chain  .^((list @p) %j /[ego]/saxo/[wen]/[ego])
  =/  life  .^(@ud %j /[ego]/life/[wen]/[ego])
  =/  here  .^(@ud %ax /[ego]//[wen]/rift)
  =/  check=?  !|(fake ?=(%pawn (clan:title our)))
  =/  rift  ?.(check ~ .^((unit @ud) %j /[ego]/ryft/[wen]/[ego]))
  =/  have  ?.(check ~ .^((unit *) %j /[ego]/puby/[wen]/[ego]/(scot %ud life)))
  =/  next  ?.(check ~ .^((unit *) %j /[ego]/puby/[wen]/[ego]/(scot %ud +(life))))
  =/  peers  peer-map
  =/  az  (azimuth-point our)
  %-  pairs
  :~  ship+(pal our)
      rank+s+(rank our)
      ::  the sponsor Azimuth records, any move still waiting, and the
      ::  parent a ship of this rank has by default
      ['chainSponsor' ?~(az ~ ?.(has.sponsor.u.az ~ (pal who.sponsor.u.az)))]
      escape+?~(az ~ ?~(escape.u.az ~ (pal u.escape.u.az)))
      ['defaultSponsor' (pal (parent our))]
      ['azimuthChain' a+(turn (azimuth-chain our) pal)]
      fake+b+fake
      life+(num life)
      rift+(num here)
      ['chainRift' ?~(rift ~ (num u.rift))]
      ['keysOnChain' ?.(check ~ b+?=(^ have))]
      ['newerKeys' ?.(check ~ b+?=(^ next))]
      sponsors+a+(turn (slag 1 chain) |=(w=@p (hop w peers)))
      pki+pki
  ==
::  +azimuth-point: a ship's networking record, as %azimuth has it
::
++  azimuth-point
  |=  who=@p
  ^-  (unit [rift=@ud sponsor=[has=? who=@p] escape=(unit @p)])
  ?.  (up %azimuth)  ~
  =/  raw  .^(* %gx /[ego]/azimuth/[wen]/point/(scot %p who)/noun)
  =/  got  ((soft (unit ,[* * rift=@ud * sponsor=[has=? who=@p] escape=(unit @p)])) raw)
  ?~  got  ~
  ?~  u.got  ~
  `[rift sponsor escape]:u.u.got
::  +azimuth-chain: sponsors as Azimuth records them, up to the galaxy
::
::    Moons aren't on Azimuth; their planet is their sponsor.
::
++  azimuth-chain
  |=  who=@p
  ^-  (list @p)
  =/  hops  0
  |-  ^-  (list @p)
  ?:  |((gth hops 4) ?=(%czar (clan:title who)))  ~
  ?:  ?=(%earl (clan:title who))
    [(parent who) $(who (parent who), hops +(hops))]
  =/  p  (azimuth-point who)
  ?~  p  ~
  ?.  has.sponsor.u.p  ~
  [who.sponsor.u.p $(who who.sponsor.u.p, hops +(hops))]
++  parent
  |=  who=@p
  ^-  @p
  ?-  (clan:title who)
    %czar  who
    %king  (end 3 who)
    %duke  (end 4 who)
    %earl  (end 5 who)
    %pawn  (end 4 who)
  ==
++  pki
  ^-  json
  ?.  (up %eth-watcher)  (pairs ~[watching+b+|])
  =/  dogs  ~(tap in .^((set wire) %gx /[ego]/eth-watcher/[wen]/dogs/noun))
  ?~  dogs  (pairs ~[watching+b+|])
  =/  mine=wire
    =/  az  (skim `(list wire)`dogs |=(p=wire ?=(^ (find "azimuth" (trip (spat p))))))
    ?^(az i.az i.dogs)
  =/  block  .^(@ud %gx (weld /[ego]/eth-watcher/[wen]/block (snoc mine %atom)))
  =/  raw  .^(* %gx /[ego]/eth-watcher/[wen]/dogs/configs/noun)
  =/  cfg  ((soft (map wire *)) raw)
  =/  one=(unit *)  ?~(cfg ~ (~(get by u.cfg) mine))
  =/  got  ?~(one ~ ((soft ,[url=@t eager=? refresh=@dr *]) u.one))
  %-  pairs
  :~  watching+b+&
      block+(num block)
      node+?~(got ~ s+(host-name url.u.got))
      refresh+?~(got ~ (num (div refresh.u.got ~s1)))
  ==
::
::  Runtime, kernel and over-the-air updates
::
++  sources
  ^-  (map desk [@p desk])
  ?.  (up %hood)  ~
  .^((map desk [@p desk]) %gx /[ego]/hood/[wen]/kiln/sources/noun)
++  syncs
  ^-  (map trio sync)
  ?.  (up %hood)  ~
  =/  raw  .^(* %gx /[ego]/hood/[wen]/kiln/syncs/noun)
  (fall ((soft (map trio sync)) raw) ~)
++  tire  .^(rock:tire:clay %cx /[ego]//[wen]/tire)
::  +base-next: the kelvin a waiting %base update needs, if one is waiting
::
++  base-next
  |=  tyr=rock:tire:clay
  ^-  (unit @ud)
  =/  b  (~(get by tyr) %base)
  ?~(b ~ (zuse wic.u.b))
++  runtime
  ^-  json
  =/  ver  .^([[non=@ta rev=wire] kel=*] [%$ ego %$ wen %zen %ver ~])
  =/  lag  .^(? [%$ ego %$ wen %zen %lag ~])
  =/  kel  (zuse (waft-to-wefts:clay .^(waft:clay %cx /[ego]/base/[wen]/sys/kelvin)))
  =/  cas  .^(cass:clay %cw /[ego]/base/[wen])
  =/  hash  .^(@uv %cz /[ego]/base/[wen])
  =/  src  (~(get by sources) %base)
  =/  syn  ?~(src ~ (~(get by syncs) [%base u.src]))
  =/  tyr  tire
  =/  next=(unit @ud)  (base-next tyr)
  =/  blockers=(list desk)
    ?~  next  ~
    %+  sort
      %+  murn  ~(tap by tyr)
      |=  [d=desk z=zest:clay wic=(set weft)]
      ?.  =(%live z)  ~
      ?:  (~(has in wic) [%zuse u.next])  ~
      `d
    aor
  =/  rev=(list @ta)  (flop rev.ver)
  %-  pairs
  :~  vere+s+?~(rev '' i.rev)
      track+s+?.(?=([@ @ *] rev) '' i.t.rev)
      build+s+non.ver
      lag+b+lag
      kelvin+?~(kel ~ (num u.kel))
      :-  %base
      %-  pairs
      :~  hash+s+(short hash)
          aeon+(num ud.cas)
          changed+(when da.cas)
          source+?~(src ~ s+(rap 3 (scot %p -.u.src) ' %' +.u.src ~))
          contact+?~(src ~ (hop -.u.src peer-map))
          waiting+?~(syn ~ ?~(hav.u.syn ~ (num u.hav.u.syn)))
      ==
      next+?~(next ~ (num u.next))
      blockers+a+(turn blockers desk-json)
  ==
::
::  Desks and what Gall is doing with them
::
++  apps
  ^-  json
  =/  tyr  tire
  =/  src  sources
  =/  peers  peer-map
  =/  next=(unit @ud)  (base-next tyr)
  =/  cone  .^(cone:clay %cx /[ego]//[wen]/domes)
  =/  rows=(list json)
    %+  murn  (sort ~(tap by tyr) |=([a=[d=desk *] b=[d=desk *]] (aor d.a d.b)))
    |=  [d=desk z=zest:clay wic=(set weft)]
    ^-  (unit json)
    =/  dom  (~(get by cone) [our d])
    ?~  dom  ~
    ?:  =(0 let.u.dom)  ~
    =/  cas  .^(cass:clay %cw /[ego]/[d]/[wen])
    =/  dudes  ~(tap in .^((set [dude:gall ?]) %ge /[ego]/[d]/[wen]/$))
    =/  kel-path  /[ego]/[d]/[wen]/sys/kelvin
    =/  kel  ?.(.^(? %cu kel-path) ~ (zuse (waft-to-wefts:clay .^(waft:clay %cx kel-path))))
    =/  pub-path  /[ego]/[d]/[wen]/desk/ship
    =/  pub=(unit @p)  ?.(.^(? %cu pub-path) ~ `.^(@p %cx pub-path))
    =/  from  (~(get by src) d)
    :-  ~
    %-  pairs
    :~  desk+s+d
        status+s+z
        aeon+(num ud.cas)
        changed+(when da.cas)
        hash+s+(short .^(@uv %cz /[ego]/[d]/[wen]))
        agents+(num (lent dudes))
        running+(num (lent (skim dudes |=([* l=?] l))))
        kelvin+?~(kel ~ (num u.kel))
        essential+b+.^(? %cx /[ego]//[wen]/esse/[d])
        publisher+?~(pub ~ (pal u.pub))
        source+?~(from ~ s+(rap 3 (scot %p -.u.from) ' %' +.u.from ~))
        ['sourceQos' ?~(from ~ ?:(=(our -.u.from) s+'self' (qos-of -.u.from peers)))]
        blocks+b+&(?=(^ next) =(%live z) !(~(has in wic) [%zuse (need next)]))
    ==
  =/  blocked  (fall ((soft (map term *)) .^(* %gb /[ego]//[wen]/$)) ~)
  %-  pairs
  :~  desks+a+rows
      :-  %blocked
      :-  %a
      %+  turn  ~(tap by blocked)
      |=  [a=term q=*]
      (pairs ~[agent+s+a count+(num (wyt q))])
      halts+(num (wyt .^(* %gh /[ego]//[wen]/$)))
      flubs+(num (wyt .^(* %gg /[ego]//[wen]/$)))
      threads+?.((up %spider) ~ (num (lent (fall ((soft (list *)) .^(* %gx /[ego]/spider/[wen]/tree/noun)) ~))))
      charges+charges
  ==
++  qos-of
  |=  [who=@p peers=(map @p kind)]
  ^-  json
  =/  k  (~(get by peers) who)
  ?~  k  s+'unknown'
  s+qos:(look who u.k)
::  +charges: docket's install state per desk, without reading globs
::
++  charges
  ^-  json
  ?.  (up %docket)  ~
  =/  raw  .^(* %gx /[ego]/docket/[wen]/charges/charge-update)
  =/  got  ((soft ,[%initial (map desk [* *])]) raw)
  ?~  got  ~
  :-  %a
  %+  murn  ~(tap by +.u.got)
  |=  [d=desk v=[* *]]
  ^-  (unit json)
  =/  tag  ((soft @tas) -.+.v)
  ?~  tag  ~
  ?.  ?=(?(%install %suspend %hung) u.tag)  ~
  =/  err  ?.(?=(%hung u.tag) ~ ((soft @t) +.+.v))
  `(pairs ~[desk+s+d state+s+u.tag error+?~(err ~ s+u.err)])
::
::  Agents: subscriptions in and out, and how busy each one is
::
++  agents
  ^-  json
  =/  live=(list [desk dude:gall])
    %-  zing
    %+  turn  ~(tap by tire)
    |=  [d=desk z=zest:clay *]
    ?.  =(%live z)  ~
    %+  murn  ~(tap in .^((set [dude:gall ?]) %ge /[ego]/[d]/[wen]/$))
    |=  [a=dude:gall l=?]
    ?.(l ~ `[d a])
  =/  rows=(list [d=desk a=term in=@ud out=@ud wait=@ud moves=@ud at=@da])
    %+  murn  live
    |=  [d=desk a=dude:gall]
    ?.  (up a)  ~
    =/  e  .^(egg-any:gall %gv /[ego]/[a]/[wen]/$)
    ?.  ?=([%20 %live *] e)  ~
    =/  boat  ~(val by boat.+.e)
    :-  ~
    :*  d  a
        ~(wyt by bitt.+.e)
        (lent boat)
        (lent (skip boat |=([k=? *] k)))
        change.stats.+.e
        time.stats.+.e
    ==
  =/  out
    |=  r=[d=desk a=term in=@ud out=@ud wait=@ud moves=@ud at=@da]
    %-  pairs
    :~  desk+s+d.r  agent+s+a.r  in+(num in.r)  out+(num out.r)
        waiting+(num wait.r)  moves+(num moves.r)  last+(when at.r)
    ==
  %-  pairs
  :~  running+(num (lent rows))
      in+(num (roll rows |=([r=[@ @ in=@ud *] n=@ud] (add n in.r))))
      out+(num (roll rows |=([r=[@ @ @ out=@ud *] n=@ud] (add n out.r))))
      waiting+(num (roll rows |=([r=[@ @ @ @ wait=@ud *] n=@ud] (add n wait.r))))
      list+a+(turn rows out)
  ==
::
::  Network
::
++  network
  ^-  json
  =/  peers  peer-map
  =/  rows=(list [who=@p s=seen])
    (turn ~(tap by peers) |=([w=@p k=kind] [w (look w k)]))
  =/  count
    |=  f=$-(seen ?)
    (lent (skim rows |=([* s=seen] (f s))))
  =/  sum
    |=  f=$-(seen @ud)
    (roll rows |=([[* s=seen] n=@ud] (add n (f s))))
  =/  stuck
    %+  scag  8
    %+  sort  (skim rows |=([* s=seen] (gth queued.s 0)))
    |=([[* a=seen] [* b=seen]] (gth queued.a queued.b))
  =/  snub  .^([?(%allow %deny) (list @p)] %ax /[ego]//[wen]/snubbed)
  ::  every stuck queue, totalled by the app that sent it
  =/  by-app=(list [from=@t to=@t n=@ud ships=@ud])
    =/  m
      %+  roll  (skim rows |=([* s=seen] (gth queued.s 0)))
      |=  [[w=@p s=seen] m=(map [@t @t] [n=@ud k=@ud])]
      %+  roll  (flows-of w (~(got by peers) w))
      |=  [f=flow m=_m]
      =/  o=[n=@ud k=@ud]  (~(gut by m) [from.f to.f] [0 0])
      (~(put by m) [from.f to.f] [(add n.f n.o) +(k.o)])
    %+  scag  12
    %+  sort  (turn ~(tap by m) |=([[f=@t t=@t] n=@ud k=@ud] [f t n k]))
    |=([a=[@t @t n=@ud @ud] b=[@t @t n=@ud @ud]] (gth n.a n.b))
  %-  pairs
  :~  peers+(num (lent rows))
      mesa+(num (count |=(s=seen =(%mesa proto.s))))
      known+(num (count |=(s=seen known.s)))
      live+(num (count |=(s=seen &(known.s =(%live qos.s)))))
      dead+(num (count |=(s=seen &(known.s =(%dead qos.s)))))
      direct+(num (count |=(s=seen =(%direct route.s))))
      relay+(num (count |=(s=seen =(%relay route.s))))
      queued+(num (sum |=(s=seen queued.s)))
      ['queuedShips' (num (count |=(s=seen (gth queued.s 0))))]
      ['waitingKeys' (num (count |=(s=seen &(!known.s (gth queued.s 0)))))]
      nacks+(num (sum |=(s=seen nacks.s)))
      closing+(num (sum |=(s=seen closing.s)))
      corked+(num (sum |=(s=seen corked.s)))
      halted+(num (sum |=(s=seen halted.s)))
      :-  'byApp'
      :-  %a
      %+  turn  by-app
      |=  [f=@t t=@t n=@ud k=@ud]
      (pairs ~[from+s+f to+s+t count+(num n) ships+(num k)])
      :-  %stuck
      :-  %a
      %+  turn  stuck
      |=  [w=@p s=seen]
      =/  j  (seen-json w s)
      ?>  ?=([%o *] j)
      =/  q  (queues w (~(got by peers) w))
      :-  %o
      %+  ~(put by p.j)  'apps'
      :-  %a
      (turn q |=(f=flow (pairs ~[from+s+from.f to+s+to.f count+(num n.f)])))
      snub+(pairs ~[mode+s+-.snub count+(num (lent +.snub))])
  ==
::
::  Moons: ours, as Ames knows them
::
++  mine
  |=  w=@p
  ^-  ?
  &(=(%earl (clan:title w)) =(our (end 5 w)))
++  moons
  ^-  json
  =/  rows=(list [w=@p k=kind])
    %+  sort  (skim ~(tap by peer-map) |=([w=@p *] (mine w)))
    |=([a=[w=@p *] b=[w=@p *]] (lth w.a w.b))
  %-  pairs
  :~  ['canHave' b+?=(?(%czar %king %duke) (clan:title our))]
      :-  %list
      :-  %a
      %+  turn  rows
      |=  [w=@p k=kind]
      =/  j  (seen-json w (look w k))
      ?>  ?=([%o *] j)
      =/  rift  .^((unit @ud) %j /[ego]/ryft/[wen]/(scot %p w))
      =/  life  .^((unit @ud) %j /[ego]/lyfe/[wen]/(scot %p w))
      :-  %o
      %-  ~(gas by p.j)
      :~  apps+a+(turn (queues w k) |=(f=flow (pairs ~[from+s+from.f to+s+to.f count+(num n.f)])))
          rift+?~(rift ~ (num u.rift))
          life+?~(life ~ (num u.life))
      ==
  ==
::  +away: ships Mimebit should not write to now, since what it sends
::  would only wait in Ames. Their Gall said it runs no %mimebit (a %flub;
::  cleared when it starts one), or Ames has had no reply from them for
::  longer than .grace and still holds a message for them. .unheard: also
::  ships we have never heard from.
::
++  away
  |=  [ships=(list @p) grace=@dr unheard=?]
  ^-  (set @p)
  =/  flubs  .^((jug @p term) %gg /[ego]/mimebit/[wen]/$)
  =/  peers  peer-map
  %-  silt
  %+  skim  ships
  |=  who=@p
  ?:  (~(has ju flubs) who %mimebit)  &
  =/  k  (~(get by peers) who)
  ?~  k  unheard
  =/  s  (look who u.k)
  ?:  |(!known.s =(%unborn qos.s))  unheard
  &(=(%dead qos.s) (lth last.s (sub now grace)))
::  +moons-live: our moons heard from in the last day
::
++  moons-live
  ^-  @ud
  %+  roll  ~(tap by peer-map)
  |=  [[w=@p k=kind] n=@ud]
  ?.  (mine w)  n
  =/  s  (look w k)
  ?.  &(known.s (gte last.s (sub now ~d1)))  n
  +(n)
::
::  The web server
::
++  web
  ^-  json
  =/  ports  ;;([insecure=@ud secure=(unit @ud)] .^(* %e /[ego]/ports/[wen]))
  =/  hart  .^(hart:eyre %e /[ego]/host/[wen])
  =/  chans  ~(val by session:.^(channel-state:eyre %e /[ego]/channel-state/[wen]))
  =/  auth  .^(authentication-state:eyre %e /[ego]/authentication-state/[wen])
  =/  cors  .^(cors-registry:eyre %ex /[ego]//[wen]/cors)
  =/  queues  (turn chans |=(c=channel:eyre (wyt events.c)))
  =/  sessions  ~(val by sessions.auth)
  %-  pairs
  :~  https+b+?=(^ secure.ports)
      port+(num insecure.ports)
      ['securePort' ?~(secure.ports ~ (num u.secure.ports))]
      host+s+?:(?=(%| -.r.hart) 'an IP address' (rap 3 (join '.' (flop p.r.hart))))
      domains+(num (wyt .^(* %e /[ego]/domains/[wen])))
      bindings+(num (lent ;;((list *) .^(* %e /[ego]/bindings/[wen]))))
      requests+(num (wyt .^(* %e /[ego]/connections/[wen])))
      channels+(num (lent chans))
      connected+(num (lent (skim chans |=(c=channel:eyre ?=(%| -.state.c)))))
      queued+(num (roll queues add))
      ['maxQueue' (num (roll queues max))]
      unacked+(num (roll chans |=([c=channel:eyre n=@ud] (add n (roll ~(val by unacked.c) add)))))
      sessions+(num (lent sessions))
      guests+(num (lent (skip sessions |=(s=session:eyre ?=(%ours -.identity.s)))))
      ['corsWaiting' (num ~(wyt in requests.cors))]
      ['corsOrigins' a+(turn (scag 40 (sort ~(tap in requests.cors) aor)) |=(o=@t s+o))]
      ['corsApproved' (num ~(wyt in approved.cors))]
  ==
::
::  Timers and awake hours
::
++  timers
  |=  [today=@ud bits=@ud days=(list [day=@ud hours=@ud])]
  ^-  json
  =/  all  .^((list [@da duct]) %bx /[ego]//[wen]/debug/timers)
  =/  late  (lent (skim all |=([d=@da *] (lth (add d ~m5) now))))
  =/  ahead  (sort (turn (skim all |=([d=@da *] (gte d now))) head) lth)
  =/  owners=(map @t @ud)
    %+  roll  all
    |=  [[@da =duct] m=(map @t @ud)]
    =/  who=@t
      ?~  duct  'unknown'
      =*  w  i.duct
      ?:  ?=([%gall %use @ *] w)  (cat 3 '%' i.t.t.w)
      ?:  ?=([%ames %pump *] w)  'ames resends'
      ?~(w 'unknown' (cat 3 '%' i.w))
    (~(put by m) who +((~(gut by m) who 0)))
  =/  top
    %+  scag  6
    (sort ~(tap by owners) |=([[@ a=@ud] [@ b=@ud]] (gth a b)))
  %-  pairs
  :~  now+(when now)
      timers+(num (lent all))
      late+(num late)
      next+?~(ahead ~ (when i.ahead))
      owners+a+(turn top |=([w=@t n=@ud] (pairs ~[who+s+w count+(num n)])))
      :-  %awake
      %-  pairs
      :~  today+(when (mul today ~d1))
          hours+a+(turn (gulf 0 23) |=(h=@ud b+=(1 (cut 0 [h 1] bits))))
          :-  %days
          :-  %a
          %+  turn  days
          |=  [d=@ud h=@ud]
          (pairs ~[day+(when (mul d ~d1)) hours+(num h)])
      ==
  ==
--
