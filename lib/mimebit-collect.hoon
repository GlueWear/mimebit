::  Read-only providers. All reads are local namespace queries.
::  No full peer records, message contents, agent states, or network requests.
/-  mb=mimebit
|_  [our=@p now=@da]
++  max-distributions  8
++  watched  ^-  (list term)
  ~[%pals %noltbook %rumors %groups %webterm %glurff %verse %chat %channels %id %ur808 %wopr %ursketch]
++  desks-watched  ^-  (list term)
  ~[%pals %noltbook %rumors %groups %webterm %glurff %verse %id %ur808 %wopr %ursketch]
++  local
  |=  [desk=term tail=path]
  ^-  path
  [(scot %p our) desk (scot %da now) tail]
++  read
  |=  [care=@tas target=path]
  ^-  (unit *)
  =/  result  (mule |.(.^(* care target)))
  ?-  -.result
    %|  ~
    %&  `p.result
  ==
::  +served: subscriber counts for the desks we publish through Treaty
::
++  served
  ^-  (list [desk=term subs=@ud])
  ?.  =([~ &] (read %gu (local %treaty /$)))  ~
  =/  raw  (read %gx (local %treaty /alliance/noun))
  =/  alliance=(unit publications:mb)  ?~(raw ~ ((soft publications:mb) u.raw))
  ?~  alliance  ~
  ?.  =(%ini kind.u.alliance)  ~
  %+  scag  16
  %+  murn  (sort ~(tap in entries.u.alliance) aor)
  |=  [ship=@p desk=term]
  ?.  =(ship our)  ~
  =/  raw  (read %cs (local desk /subs))
  =/  subs=(unit (set @p))  ?~(raw ~ ((soft (set @p)) u.raw))
  ?~  subs  ~
  `[desk ~(wyt in u.subs)]
++  collect
  ^-  snapshot:mb
  =/  raw-desks  (read %cd (local %$ ~))
  =/  desks=(unit (set term))
    ?~(raw-desks ~ ((soft (set term)) u.raw-desks))
  =/  raw-tire  (read %cx (local %$ /tire))
  =/  tire=(unit (map term desk-status:mb))
    ?~(raw-tire ~ ((soft (map term desk-status:mb)) u.raw-tire))
  =/  raw-peers  (read %ax (local %$ /chums/all))
  =/  peers=(unit (map @p peer-tag:mb))
    ?~(raw-peers ~ ((soft (map @p peer-tag:mb)) u.raw-peers))
  =/  fallback=(unit (map @p term))
    ?^  peers  ~
    =/  raw  (read %ax (local %$ /peers))
    ?~(raw ~ ((soft (map @p term)) u.raw))
  =/  raw-boot  (read %ax (local %$ /boot))
  =/  boot=(unit (unit keepalive:mb))
    ?~(raw-boot ~ ((soft (unit keepalive:mb)) u.raw-boot))
  =/  keepalive=(unit keepalive:mb)  ?~(boot ~ u.boot)
  ::  %gx on an agent that isn't running fails past +mule: check %gu first.
  =/  treaty-up=?  =([~ &] (read %gu (local %treaty /$)))
  =/  raw-alliance  ?.(treaty-up ~ (read %gx (local %treaty /alliance/noun)))
  =/  alliance=(unit publications:mb)
    ?~(raw-alliance ~ ((soft publications:mb) u.raw-alliance))
  =/  published=(list term)
    ?~  alliance  ~
    ?.  =(%ini kind.u.alliance)  ~
    %+  murn  ~(tap in entries.u.alliance)
    |=  [ship=@p desk=term]
    ?:(=(ship our) `desk ~)
  ::  Sample the local mimebit desk as well, even if it is not published.
  ::  These are Clay subscriptions, never labeled completed installations.
  =/  targets=(list term)
    %+  scag  max-distributions
    (sort ~(tap in (silt `(list term)`[%mimebit published])) aor)
  =/  agents=(list agent-check:mb)
    %+  turn  watched
    |=  name=term
    =/  raw  (read %gu (local name /$))
    =/  active=(unit ?)  ?~(raw ~ ((soft ?) u.raw))
    [name ?=(^ active) ?~(active | u.active)]
  =/  distributions=(list distribution:mb)
    %+  turn  targets
    |=  desk=term
    =/  raw  (read %cs (local desk /subs))
    =/  subs=(unit (set @p))  ?~(raw ~ ((soft (set @p)) u.raw))
    [desk ?=(^ subs) ?~(subs 0 ~(wyt in u.subs))]
  =/  live-desks=@ud
    ?~  tire  0
    %-  lent
    %+  skim  ~(tap by u.tire)
    |=  [desk=term zest=term wic=*]
    =(%live zest)
  =/  peer-count=@ud
    ?~(peers ?~(fallback 0 ~(wyt by u.fallback)) ~(wyt by u.peers))
  =/  complete=@ud
    ?~(keepalive 0 ?:(=(0 current.u.keepalive) 0 (dec current.u.keepalive)))
  =/  pending=@ud
    ?~  keepalive  0
    ?:  (lth next.u.keepalive current.u.keepalive)  0
    (sub next.u.keepalive current.u.keepalive)
  =/  presence=(list reading:mb)
    %+  turn  desks-watched
    |=  d=term
    =/  key=term  (cat 3 'desk-' d)
    [key ?=(^ desks) ?~(desks 0 ?:((~(has in u.desks) d) 1 0))]
  =/  rows=(list reading:mb)
    :~  [%desks ?=(^ desks) ?~(desks 0 ~(wyt in u.desks))]
        [%active-desks ?=(^ tire) live-desks]
        [%peers |(?=(^ peers) ?=(^ fallback)) peer-count]
        [%keepalive-completed ?=(^ keepalive) complete]
        [%keepalive-pending ?=(^ keepalive) pending]
        [%published-desks ?=(^ alliance) (lent published)]
        [%distribution-samples & (lent distributions)]
        [%raw-packets | 0]
    ==
  =/  base-reads  (add (add 5 ?^(peers 0 1)) (add (lent agents) (lent distributions)))
  ::  A mounted desk remains on disk when suspended. Distinguish it from
  ::  the live set at the same observation, including future custom rules.
  =/  live-rows=(list reading:mb)
    %+  turn  desks-watched
    |=  d=term
    =/  z  ?~(tire ~ (~(get by u.tire) d))
    [(cat 3 'live-' d) ?=(^ tire) ?~(z 0 ?:(=(%live zest.u.z) 1 0))]
  [now base-reads (weld rows (weld presence live-rows)) agents distributions keepalive]
::  +card-title: the title on a desk's app card, read as stored. Nothing of
::  the desk is built, so an old desk that no longer compiles is fine.
++  card-title
  |=  desk=term
  ^-  (unit @t)
  =/  raw  (read %cy (local desk /desk/docket-0))
  =/  here=(unit arch)  ?~(raw ~ ((soft arch) u.raw))
  ?~  here  ~
  ?~  fil.u.here  ~
  =/  page  (read %cs (local desk /blob/(scot %uv u.fil.u.here)))
  ?~  page  ~
  ?.  ?=([%docket-0 %1 @ *] u.page)  ~
  `(@t +>-.u.page)
::  +agent-up: one of the desk's own agents is running
++  agent-up
  |=  desk=term
  ^-  ?
  =/  raw  (read %ge (local desk /$))
  ?~  raw  |
  =/  apps  ((soft (set (pair term ?))) u.raw)
  ?~  apps  |
  (lien ~(tap in u.apps) |=([term on=?] on))
++  up
  |=  app=@tas
  =([~ &] (read %gu (local app /$)))
++  json-read
  |=  [app=@tas =path]
  ^-  (unit json)
  ?.  (up app)  ~
  =/  got  (read %gx (local app (snoc path %json)))
  ?~  got  ~
  ((soft json) u.got)
++  live
  ^-  (set @tas)
  =/  got  (read %cx (local %$ /tire))
  ?~  got  ~
  =/  desks  ((soft (map term desk-status:mb)) u.got)
  ?~  desks  ~
  %-  silt
  %+  murn  ~(tap by u.desks)
  |=  [desk=term z=desk-status:mb]
  ?:(=(%live zest.z) `desk ~)
--
