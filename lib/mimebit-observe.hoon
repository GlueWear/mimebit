::  Mimebit's local integrations. These paths are published by the apps.
::  The target of each watch is always [our app]. No agent-state reads.
/-  gm=mimebit-game
/+  native=mimebit-collect, activity=mimebit-activity, score=mimebit-score
|_  [our=@p now=@da excluded=(set @p)]
+*  source  ~(. native [our now])
    a       ~(. activity [our now excluded])
+$  feed  [key=@tas app=@tas =path =mark]
++  feeds
  ^-  (list feed)
  :~  [%chat %chat /v4 %writ-response-4]
      [%channels %channels /v4 %channel-response-5]
      [%groups %groups /v3/groups %group-response-3]
      [%glurff %glurff /card/(scot %p our) %glurff-update]
      [%signs %glurff /signs/(scot %p our) %glurff-update]
      [%noltbook %noltbook /api/results %noltbook-update]
      [%rumors %rumors /rumors %rumor]
      [%relay %rumors /~/gossip/gossip %gossip-rumor]
      [%ur808 %ur808 /catalog/(scot %p our) %json]
      [%ursketch-gallery %ursketch-gallery /mine/(scot %p our) %json]
      [%wopr %wopr /ui %json]
  ==
++  watches
  |=  [providers=(set @tas) existing=boat:gall]
  ^-  (list card:agent:gall)
  %+  murn  feeds
  |=  [key=@tas app=@tas =path =mark]
  ^-  (unit card:agent:gall)
  ?:  |((~(has in providers) key) (~(has by existing) [/game/native/[key] our app]))  ~
  ?.  (up:source app)  ~
  `[%pass /game/native/[key] %agent [our app] %watch path]
::  Optional, version-dependent reads run as individual local events. A
::  missing path cannot cancel the next timer or roll back a day's awards.
++  tasks
  |=  daily=?
  ^-  (list card:agent:gall)
  =/  jobs=(list @tas)
    ?:(daily ~[%identity %friends %notes] ~[%calls %rooms %guests])
  %+  murn  jobs
  |=  key=@tas
  ^-  (unit card:agent:gall)
  =/  ready
    ?+  key  |
      %identity  (up:source %id)
      %friends  |((up:source %pals) (up:source %noltbook))
      ?(%notes %calls)  (up:source %noltbook)
      ?(%guests %rooms)  (up:source %glurff)
    ==
  ?.  ready  ~
  `[%pass /game/sample/[key] %agent [our %mimebit] %poke %noun !>([%mimebit-sample key])]
++  sample
  |=  [r=intake:gm key=@tas]
  ^-  intake:gm
  =.  r  (start:a r)
  ?:  =(%friends key)
    =/  has-pals  (up:source %pals)
    =/  has-nb  (up:source %noltbook)
    ?.  |(has-pals has-nb)  r
    =/  raw  ?.(has-pals ~ (read:source %gx (local:source %pals /mutuals/noun)))
    =/  pals  ?~(raw ~ ((soft (set @p)) u.raw))
    =/  nb  (json-read:source %noltbook /api/contacts)
    ?.  |(?=(^ pals) ?=(^ nb))  r
    (mutuals:a r (fall pals ~) (fall nb ~))
  =/  got=(unit json)
    ?+  key  ~
      %identity  (json-read:source %id /mine)
      %notes     (json-read:source %noltbook /api/notes)
      %calls     (json-read:source %noltbook /api/calls)
      %rooms     (json-read:source %glurff /calls)
      %guests    (json-read:source %glurff /lease)
    ==
  ?~  got  r
  ?+  key  r
    %identity  (identity:a r u.got)
    %notes     (notes:a r u.got)
    %calls     (calls:a r u.got &)
    %rooms     (rooms:a r u.got)
    %guests    (guests:a r u.got)
  ==
+$  api-result
  [%api-result rid=@ud ok=? code=@tas @t note=(unit @ta) mid=(unit @da) eid=(unit @uv) art=(unit @ta) call=(unit @ta)]
++  notebook
  |=  [r=intake:gm raw=*]
  ^-  intake:gm
  =/  event  ((soft api-result) raw)
  ?~  event  r
  ?.  ok.u.event  r
  =/  code  code.u.event
  ?:  &(?=(?(%call-started %call-joined %accepted) code) ?=(^ call.u.event))
    =/  got  (json-read:source %noltbook /api/calls)
    ?~(got r (calls:a r u.got |))
  =/  note  note.u.event
  ?~  note  r
  =/  mid  mid.u.event
  =/  active  =(%active-set code)
  ?:  active
    ?:  |((full:a r %glurff-visit) =((get:a r %visit-hour) hour:a))  r
    ::  Glurff refreshes its active flag. Only inspect it once every five
    ::  minutes until we have credited the hour. No timer or active polling.
    =/  slot  (div now ~m5)
    ?:  =((get:a r %active-check) slot)  r
    =.  r  (put:a r %active-check slot)
    =/  meta  (json-read:source %noltbook /api/notes/[u.note]/meta)
    ?~(meta r (visit:a r u.meta))
  ?.  ?=(?(%posted %forwarded) code)  r
  ?~  mid  r
  ?.  (fresh:a u.mid)  r
  ::  Bound metadata reads even in a very busy room.
  =.  r  (start:a r)
  =/  scanned  (bucket:a r %classified)
  ?:  (gte ~(wyt in scanned) 64)  r
  =/  id=@uv  (sham [u.note u.mid])
  ?:  (~(has in scanned) id)  r
  =.  r  r(m m.r(seen (~(put by seen.m.r) %classified (~(put in scanned) id))))
  =/  meta  (json-read:source %noltbook /api/notes/[u.note]/meta)
  ?~(meta r (message:a r u.note u.mid u.meta))
+$  rumor  [when=@da what=@t]
+$  relay  [[%0 hops=@ud] %rumor data=rumor]
++  gossip
  |=  [r=intake:gm key=@tas raw=*]
  ^-  intake:gm
  =/  row=(unit rumor)
    ?:  =(%rumors key)  ((soft rumor) raw)
    =/  f  ((soft relay) raw)
    ?~  f  ~
    ?.  =(0 hops.u.f)  ~
    `data.u.f
  ?~  row  r
  ?.  &((lte when.u.row now) (gte when.u.row (sub now ~d1)) (lte (met 3 what.u.row) 1.024))  r
  =/  id=@uv  (sham [our today:a u.row])
  ?:  =(%rumors key)
    (earn:a r %rumors-received id)
  ::  A relay is only eligible if we observed the incoming rumor today.
  =/  bag  (bucket:a r %rumors-received)
  ?.  (~(has in bag) (sham [our today:a %rumors-received id]))  r
  (earn:a r %rumors-relay id)
++  fact
  |=  [r=intake:gm key=@tas =mark raw=*]
  ^-  intake:gm
  ?.  (lien feeds |=(f=feed &(=(key key.f) =(mark mark.f))))  r
  ?+  key  r
    %chat      (chat:a r raw)
    %channels  (channels:a r raw)
    %groups    (groups:a r raw)
    %glurff    (world:a r raw)
    %signs     (signs:a r raw)
    %noltbook  (notebook r raw)
    ?(%rumors %relay)  (gossip r key raw)
    ?(%ur808 %ursketch-gallery %wopr)
      =/  doc  ((soft json) raw)
      ?~  doc  r
      ?:  =(%ur808 key)  (music:a r u.doc)
      ?:  =(%wopr key)  (wopr:a r u.doc)
      (gallery:a r u.doc)
  ==
--
