::  Fleet links and checks. Pure arms: the agent passes the cards they return.
::
::  Linking: the owner makes a one-use code and runs the printed command on
::  the other ship. Whichever ship sends the code back first is linked.
::  Checking: once a day (or on request) ask the ship's Treaty which desks it
::  publishes. That is silent on the other ship and shows what it distributes.
::  Only if Treaty never answers do we fall back to a |hi.
/-  ft=fleet
|%
+$  card  card:agent:gall
++  limit  16
++  max-codes  4
++  code-life  ~m10
++  check-life  ~s20
++  served-cap  16
++  label-cap  80
++  fresh  ^-  fleet:ft  [~ ~]
++  hi-text  'mimebit fleet availability check'
++  kinds  ^-  (list kind:ft)  ~[%backup %distribution %host %bot %dev %moon %other]
++  day
  |=  now=@da
  ^-  @ud
  (div now ~d1)
++  valid-desk
  |=  d=@tas
  ^-  ?
  &((gth (met 3 d) 0) (lte (met 3 d) 32) =(`d (slaw %tas d)))
++  valid-label
  |=  t=@t
  ^-  ?
  &((lte (met 3 t) label-cap) (levy (trip t) |=(c=@t (gte c 32))))
++  command
  |=  [our=@p secret=@uv]
  ^-  @t
  (rap 3 ~[':' (scot %p our) '/mimebit [%fleet-link ' (scot %uv secret) ']'])
++  live
  |=  [now=@da f=fleet:ft]
  ^-  (list code:ft)
  (skim codes.f |=(c=code:ft (gth until.c now)))
++  put
  |=  [who=@p m=member:ft f=fleet:ft]
  ^-  fleet:ft
  f(members (~(put by members.f) who m))
::
::  Linking
::
++  new-code
  |=  [our=@p now=@da entropy=@ f=fleet:ft]
  ^-  [@uv fleet:ft]
  =/  open  (live now f)
  ?>  (lth (lent open) max-codes)
  ?>  (lth ~(wyt by members.f) limit)
  =/  secret=@uv  (add 1 (end [0 128] (sham [%fleet-code our now entropy])))
  [secret f(codes [[secret (add now code-life)] open])]
++  link
  |=  [our=@p from=@p now=@da secret=@uv f=fleet:ft]
  ^-  (unit fleet:ft)
  ?:  =(our from)  ~
  ?.  (lte (met 3 from) 16)  ~
  =/  open  (live now f)
  ?.  (lien open |=(c=code:ft =(secret secret.c)))  ~
  =/  old  (~(get by members.f) from)
  ?.  |(?=(^ old) (lth ~(wyt by members.f) limit))  ~
  =/  rest  (skip open |=(c=code:ft =(secret secret.c)))
  =/  m=member:ft
    ?^  old  u.old
    [now %other '' | %unconfirmed ~ ~ *@da ~ ~ ~]
  `f(codes rest, members (~(put by members.f) from m))
++  describe
  |=  [who=@p =kind:ft label=@t f=fleet:ft]
  ^-  fleet:ft
  =/  m  (~(got by members.f) who)
  ?>  (valid-label label)
  (put who m(kind kind, label label) f)
++  forget
  |=  [who=@p f=fleet:ft]
  ^-  (quip card fleet:ft)
  =/  m  (~(get by members.f) who)
  ?~  m  [~ f]
  :_  f(members (~(del by members.f) who))
  ?~  check.u.m  ~
  =*  c  u.check.u.m
  =/  rest=(list card)
    ?:(late.c ~ ~[[%pass (timeout-wire who nonce.c) %arvo %b %rest until.c]])
  (snoc rest [%pass (treaty-wire who nonce.c) %agent [who %treaty] %leave ~])
::
::  Checking
::
++  treaty-wire
  |=  [who=@p n=@uv]
  ^-  wire
  /fleet/treaty/(scot %p who)/(scot %uv n)
::  One |hi wire per ship: Gall never closes a poke's flow.
++  hi-wire
  |=  who=@p
  ^-  wire
  /fleet/check/(scot %p who)
++  timeout-wire
  |=  [who=@p n=@uv]
  ^-  wire
  /fleet/timeout/(scot %p who)/(scot %uv n)
++  open-check
  |=  [who=@p n=@uv f=fleet:ft]
  ^-  (unit [m=member:ft c=check:ft])
  =/  m  (~(get by members.f) who)
  ?~  m  ~
  ?~  check.u.m  ~
  ?.  =(n nonce.u.check.u.m)  ~
  `[u.m u.check.u.m]
::  At most one open check per ship, and at most one manual check a minute.
++  check
  |=  [our=@p who=@p now=@da entropy=@ f=fleet:ft]
  ^-  (quip card fleet:ft)
  =/  m  (~(get by members.f) who)
  ?~  m  [~ f]
  ?^  check.u.m  [~ f]
  ?:  (gth next-allowed.u.m now)  [~ f]
  =/  n=@uv  (add 1 (end [0 128] (sham [%fleet-check our who now entropy])))
  =/  until  (add now check-life)
  =/  changed=member:ft
    u.m(status %checking, checked `(day now), next-allowed (add now ~m1), check `[n until %treaty | |])
  :_  (put who changed f)
  :~  [%pass (treaty-wire who n) %agent [who %treaty] %watch /alliance]
      [%pass (timeout-wire who n) %arvo %b %wait until]
  ==
::  Every ship not yet checked today, unless a check is still open.
++  daily
  |=  [our=@p now=@da entropy=@ f=fleet:ft]
  ^-  (quip card fleet:ft)
  =/  ships  ~(tap by members.f)
  =|  cards=(list card)
  |-  ^-  (quip card fleet:ft)
  ?~  ships  [cards f]
  =/  seen  checked.q.i.ships
  ?:  ?~(seen | (gte u.seen (day now)))
    $(ships t.ships)
  =^  more  f  (check our p.i.ships now (sham entropy p.i.ships) f)
  $(ships t.ships, cards (weld cards more))
::  An answer in time counts the ship as up. A late one only closes the check.
++  settle-check
  |=  [who=@p now=@da m=member:ft c=check:ft served=(unit (set @tas)) f=fleet:ft]
  ^-  (quip card fleet:ft)
  ?:  late.c  [~ (put who m(check ~) f)]
  =.  m  m(status %ok, last-ok `now, check ~)
  =?  m  ?=(^ served)  m(served u.served, served-at `now)
  :_  (put who m f)
  ~[[%pass (timeout-wire who nonce.c) %arvo %b %rest until.c]]
++  treaty-ack
  |=  [who=@p n=@uv now=@da ok=? f=fleet:ft]
  ^-  (quip card fleet:ft)
  =/  leave=card  [%pass (treaty-wire who n) %agent [who %treaty] %leave ~]
  =/  o  (open-check who n f)
  ?~  o  [?:(ok ~[leave] ~) f]
  =*  c  c.u.o
  ::  Treaty is there and its list is on the way.
  ?:  &(ok =(%treaty via.c) !late.c)
    [~ (put who m.u.o(status %ok, last-ok `now, check `c(acked &)) f)]
  ::  A refusal still means the ship replied; it publishes nothing we can read.
  =^  cards  f  (settle-check who now m.u.o c ?:(ok ~ `~) f)
  [?:(ok [leave cards] cards) f]
++  treaty-fact
  |=  [who=@p n=@uv now=@da =cage f=fleet:ft]
  ^-  (quip card fleet:ft)
  =/  leave=card  [%pass (treaty-wire who n) %agent [who %treaty] %leave ~]
  =/  o  (open-check who n f)
  ?~  o  [~[leave] f]
  ?.  =(%alliance-update-0 p.cage)  [~ f]
  =/  update  ((soft alliance-update:ft) q.q.cage)
  =/  served=(unit (set @tas))
    ?.  ?=([~ %ini *] update)  ~
    :-  ~
    %-  silt
    %+  scag  served-cap
    %+  murn  ~(tap in init.u.update)
    |=  [s=@p d=@tas]
    ?.  &(=(s who) (valid-desk d))  ~
    `d
  =^  cards  f  (settle-check who now m.u.o c.u.o served f)
  [[leave cards] f]
++  treaty-kick
  |=  [who=@p n=@uv now=@da f=fleet:ft]
  ^-  (quip card fleet:ft)
  =/  o  (open-check who n f)
  ?~  o  [~ f]
  (settle-check who now m.u.o c.u.o ~ f)
++  hi-ack
  |=  [who=@p n=@uv now=@da ok=? f=fleet:ft]
  ^-  (quip card fleet:ft)
  =/  o  (open-check who n f)
  ?~  o  [~ f]
  =*  c  c.u.o
  =/  leave=card  [%pass (treaty-wire who n) %agent [who %treaty] %leave ~]
  ?:  |(ok late.c)
    =^  cards  f  (settle-check who now m.u.o c ~ f)
    [[leave cards] f]
  :_  (put who m.u.o(status %rejected, check ~) f)
  :~  leave
      [%pass (timeout-wire who n) %arvo %b %rest until.c]
  ==
::  An ack on the ship's |hi wire answers its open check, if that check
::  sent the |hi.
++  hi-answer
  |=  [who=@p now=@da ok=? f=fleet:ft]
  ^-  (quip card fleet:ft)
  =/  m  (~(get by members.f) who)
  ?~  m  [~ f]
  ?~  check.u.m  [~ f]
  ?.  =(%hi via.u.check.u.m)  [~ f]
  (hi-ack who nonce.u.check.u.m now ok f)
++  timeout
  |=  [who=@p n=@uv now=@da f=fleet:ft]
  ^-  (quip card fleet:ft)
  =/  o  (open-check who n f)
  ?~  o  [~ f]
  =*  m  m.u.o
  =*  c  c.u.o
  ?:  |(late.c (lth now until.c))  [~ f]
  ::  Treaty answered but sent no list. The ship is up; stop waiting.
  ?:  acked.c
    :_  (put who m(check ~) f)
    ~[[%pass (treaty-wire who n) %agent [who %treaty] %leave ~]]
  ::  No Treaty reply. Try a |hi, which any ship's Hood answers.
  ?:  =(%treaty via.c)
    =/  until  (add now check-life)
    :_  (put who m(check `c(via %hi, until until)) f)
    :~  [%pass (hi-wire who) %agent [who %hood] %poke %helm-hi !>(hi-text)]
        [%pass (timeout-wire who n) %arvo %b %wait until]
    ==
  ::  Nothing in time. Keep the check open so no second request queues up.
  [~ (put who m(status %no-reply, check `c(late &)) f)]
::  After a reload: keep future deadlines, apply the ones that passed.
++  restore
  |=  [now=@da f=fleet:ft]
  ^-  (quip card fleet:ft)
  =/  ships  ~(tap by members.f)
  =|  cards=(list card)
  |-  ^-  (quip card fleet:ft)
  ?~  ships  [cards f]
  =/  c  check.q.i.ships
  ?~  c  $(ships t.ships)
  ?:  late.u.c  $(ships t.ships)
  =/  who  p.i.ships
  =/  rest=card  [%pass (timeout-wire who nonce.u.c) %arvo %b %rest until.u.c]
  ?:  (lth now until.u.c)
    $(ships t.ships, cards (weld cards ~[rest [%pass (timeout-wire who nonce.u.c) %arvo %b %wait until.u.c]]))
  =^  more  f  (timeout who nonce.u.c now f)
  $(ships t.ships, cards :(weld cards ~[rest] more))
::
::  Reading
::
::  For the UTC day .done: ships that answered in time, and distinct desks
::  published by those ships that day. Statuses do not matter here, so a new
::  check sent at midnight cannot erase the day being settled.
++  settle
  |=  [done=@ud f=fleet:ft]
  ^-  [answered=@ud published=@ud]
  =/  alive
    %+  skim  ~(val by members.f)
    |=(m=member:ft ?~(last-ok.m | =(done (day u.last-ok.m))))
  =/  desks
    %+  roll  alive
    |=  [m=member:ft acc=(set @tas)]
    ?~  served-at.m  acc
    ?.  =(done (day u.served-at.m))  acc
    (~(uni in acc) served.m)
  [(lent alive) ~(wyt in desks)]
++  views
  |=  f=fleet:ft
  ^-  (list view:ft)
  %+  sort
    %+  murn  ~(tap by members.f)
    |=  [who=@p m=member:ft]
    ^-  (unit view:ft)
    ?:  hidden.m  ~
    `[who kind.m label.m status.m last-ok.m (sort ~(tap in served.m) aor)]
  |=([a=view:ft b=view:ft] (lth ship.a ship.b))
++  valid-view
  |=  v=view:ft
  ^-  ?
  ?&  (valid-label label.v)
      (lte (lent (scag +(served-cap) served.v)) served-cap)
      (levy served.v valid-desk)
  ==
++  date
  |=  d=(unit @da)
  ^-  json
  ?~(d ~ s+(scot %da u.d))
++  view-json
  |=  v=view:ft
  ^-  json
  %-  pairs:enjs:format
  :~  ['ship' s+(scot %p ship.v)]
      ['kind' s+kind.v]
      ['label' s+label.v]
      ['status' s+status.v]
      ['lastOkay' (date last-ok.v)]
      ['serves' a+(turn served.v |=(d=@tas s+d))]
  ==
++  owner-json
  |=  [our=@p now=@da f=fleet:ft]
  ^-  json
  =/  members=(list json)
    %+  turn  (sort ~(tap by members.f) |=([a=[@p *] b=[@p *]] (lth -.a -.b)))
    |=  [who=@p m=member:ft]
    %-  pairs:enjs:format
    :~  ['ship' s+(scot %p who)]
        ['kind' s+kind.m]
        ['label' s+label.m]
        ['hidden' b+hidden.m]
        ['status' s+status.m]
        ['linkedAt' s+(scot %da linked.m)]
        ['lastOkay' (date last-ok.m)]
        ['canCheck' b+&(?=(~ check.m) (lte next-allowed.m now))]
        ['nextCheck' s+(scot %da next-allowed.m)]
        ['pendingReply' b+?=(^ check.m)]
        ['serves' a+(turn (sort ~(tap in served.m) aor) |=(d=@tas s+d))]
        ['servesSeenAt' (date served-at.m)]
    ==
  =/  codes=(list json)
    %+  turn  (live now f)
    |=  c=code:ft
    (pairs:enjs:format ~[['until' s+(scot %da until.c)] ['command' s+(command our secret.c)]])
  %-  pairs:enjs:format
  :~  ['protocol' (numb:enjs:format version:ft)]
      ['members' a+members]
      ['codes' a+codes]
      ['kinds' a+(turn kinds |=(k=kind:ft s+k))]
      ['maxFleet' (numb:enjs:format limit)]
  ==
--
