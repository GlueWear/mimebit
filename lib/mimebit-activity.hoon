::  Local activity reducers. Only aggregate counts, watermarks and bounded
::  fingerprints escape this door. Never hash an entire Gall update.
/-  gm=mimebit-game
/+  rules=mimebit, score=mimebit-score
|_  [our=@p now=@da excluded=(set @p)]
++  today  (day:rules now)
++  hour  (div now ~h1)
++  other
  |=  who=@p
  &(!=(who our) !(~(has in excluded) who) (lte (met 3 who) 16))
++  fresh
  |=  at=@da
  &((lte at (add now ~m2)) (gte at (sub now ~m5)) =((day:rules at) today))
++  millis  (div (mul 1.000 (sub now ~1970.1.1)) ~s1)
++  recent
  |=  ms=@ud
  &((lte ms (add millis 120.000)) =((div ms 86.400.000) (div millis 86.400.000)))
++  start
  |=  r=intake:gm
  ^-  intake:gm
  ?.  (gth today day.m.r)  r
  r(m m.r(day today, seen ~))
++  bucket
  |=  [r=intake:gm key=@tas]
  ^-  (set @uv)
  ?.  =(today day.m.r)  ~
  (~(gut by seen.m.r) key ~)
++  full
  |=  [r=intake:gm key=@tas]
  =/  bag  (bucket r key)
  (gte ~(wyt in bag) (limit:score key))
++  earn
  |=  [r=intake:gm key=@tas id=*]
  ^-  intake:gm
  ?.  &((fresh-day:rules today settled.g.r) (gte today day.m.r))  r
  =.  r  (start r)
  =/  bag  (bucket r key)
  ?:  (gte ~(wyt in bag) (limit:score key))  r
  =/  sig=@uv  (sham [our today key id])
  ?:  (~(has in bag) sig)  r
  =/  seen  (~(put by seen.m.r) key (~(put in bag) sig))
  [(count:score today key 1 g.r) m.r(seen seen)]
++  get
  |=  [r=intake:gm key=@tas]
  (~(gut by marks.m.r) key 0)
++  put
  |=  [r=intake:gm key=@tas n=@]
  ^-  intake:gm
  r(m m.r(marks (~(put by marks.m.r) key `@ud`n)))
++  once
  |=  [r=intake:gm key=@tas]
  ^-  intake:gm
  ?:  (~(has by marks.m.r) key)  r
  (earn (put r key 1) key 0)
++  peak
  |=  [r=intake:gm key=@tas n=@ud]
  ^-  intake:gm
  =/  last  (~(get by marks.m.r) key)
  ?~  last  (put r key n)
  ?.  (gth n u.last)  r
  =.  r  (put r key n)
  =/  left  (min (limit:score key) (sub n u.last))
  |-  ^-  intake:gm
  ?:  =(0 left)  r
  $(left (dec left), r (earn r key (sub n (dec left))))
::  Decode only the fields used by a rule.
++  field
  |=  [j=json k=@t]
  ^-  json
  ?.  ?=([%o *] j)  ~
  (~(gut by p.j) k ~)
++  text
  |=  [j=json k=@t]
  ^-  @t
  =/  x  (field j k)
  ?:(?=([%s *] x) p.x '')
++  num
  |=  [j=json k=@t]
  ^-  @ud
  =/  x  (field j k)
  ?.  ?=([%n *] x)  0
  ?:  (gth (met 3 p.x) 22)  0
  (fall (rush p.x dem) 0)
++  arr
  |=  [j=json k=@t]
  ^-  (list json)
  =/  x  (field j k)
  ?:(?=([%a *] x) p.x ~)
++  ship
  |=  x=json
  ^-  (unit @p)
  ?.  ?=([%s *] x)  ~
  ?:  (gth (met 3 p.x) 64)  ~
  (slaw %p p.x)
++  visitor
  |=  x=json
  =/  who  (ship x)
  ?~(who | (other u.who))
++  mine
  |=  j=json
  =(`our (ship j))
::  Only new, confirmed writes. No edits, deletes, reactions, bot authors,
::  pending posts, bulk channel imports or historical channel traversals.
+$  memo  [[content=* writer=@p sent=@da] rest=*]
+$  dm-write  [[%ship peer=@p] [author=@p stamp=@da] %add msg=memo @ud @da]
+$  dm-reply  [[%ship peer=@p] * %reply [author=@p stamp=@da] * %add msg=memo @da]
+$  channel-write  [room=nest %post root=@da %set %.y w=written]
+$  channel-reply  [room=nest %post @da %reply id=@da * %set %.y w=written]
+$  group-create  [[host=@p name=@tas] %create *]
+$  group-seat  [[host=@p @tas] %seat ships=(set @p) %add *]
+$  world-card  [%world-card host=@p card=(unit [note=@ta @t live=(unit [n=@ud doc=@ux @ud])])]
+$  sign-map  [%signs host=@p rows=(map @t [@t writer=@p at=@da])]
++  chat
  |=  [r=intake:gm raw=*]
  ^-  intake:gm
  =/  post  ((soft dm-write) raw)
  ?^  post
    ?.  &((other peer.u.post) =(our author.u.post) =(our writer.msg.u.post) (fresh stamp.u.post))  r
    (earn r %tlon-dm [peer.u.post stamp.u.post])
  =/  reply  ((soft dm-reply) raw)
  ?~  reply  r
  ?.  &((other peer.u.reply) =(our author.u.reply) =(our writer.msg.u.reply) (fresh stamp.u.reply))  r
  (earn r %tlon-dm [peer.u.reply stamp.u.reply])
+$  nest  [kind=?(%chat %heap %diary) host=@p name=@tas]
+$  written  [seal=* rev=@ud [body=* author=@p sent=@da] rest=*]
++  channels
  |=  [r=intake:gm raw=*]
  ^-  intake:gm
  =/  post  ((soft channel-write) raw)
  ?^  post  (channel r %tlon-post room.u.post root.u.post w.u.post)
  =/  reply  ((soft channel-reply) raw)
  ?~  reply  r
  (channel r %tlon-reply room.u.reply id.u.reply w.u.reply)
++  channel
  |=  [r=intake:gm key=@tas room=nest id=@da w=written]
  ^-  intake:gm
  ?.  &(=(0 rev.w) (fresh sent.w))  r
  ?:  =(our author.w)  (earn r key [room id])
  ?.  &(=(our host.room) (other author.w))  r
  (earn r %tlon-host author.w)
++  groups
  |=  [r=intake:gm raw=*]
  ^-  intake:gm
  =/  created  ((soft group-create) raw)
  ?^  created
    ?.  =(our host.u.created)  r
    (earn r %tlon-group name.u.created)
  =/  added  ((soft group-seat) raw)
  ?~  added  r
  ?.  =(our host.u.added)  r
  %+  roll  ~(tap in ships.u.added)
  |=  [who=@p acc=_r]
  ?:((other who) (earn acc %tlon-join who) acc)
++  world
  |=  [r=intake:gm raw=*]
  ^-  intake:gm
  =/  update  ((soft world-card) raw)
  ?~  update  r
  ?.  =(our host.u.update)  r
  =/  card  card.u.update
  ?~  card  r
  =.  r  (put r %home-note (sham note.u.card))
  =/  live  live.u.card
  ?~  live  r
  =/  previous  (~(get by marks.m.r) %release)
  =.  r  (once r %glurff-world)
  ?^  previous
    ?.  (gth n.u.live u.previous)  r
    =.  r  (put r %release n.u.live)
    ?:  =(doc.u.live (get r %document))  r
    (earn (put r %document doc.u.live) %glurff-release doc.u.live)
  (put (put r %release n.u.live) %document doc.u.live)
++  signs
  |=  [r=intake:gm raw=*]
  ^-  intake:gm
  =/  update  ((soft sign-map) raw)
  ?~  update  r
  ?.  =(our host.u.update)  r
  =/  prior  (~(get by marks.m.r) %signs)
  =.  r  (put r %signs (fall prior 0))
  %+  roll  ~(val by rows.u.update)
  |=  [[@t who=@p at=@da] acc=_r]
  ?:  (gth at (add now ~m2))  acc
  =.  acc  (put acc %signs (max at (get acc %signs)))
  ?~  prior  acc
  ?.  &((gth at u.prior) (fresh at) (other who))  acc
  (earn acc %glurff-sign who)
::  Public catalogue updates and gallery summaries. A subscription's first
::  snapshot establishes a floor. Never credit an initial archive as a batch.
++  music
  |=  [r=intake:gm j=json]
  ^-  intake:gm
  ?.  &((mine (field j 'author')) ?=([%a *] (field j 'songs')))  r
  =/  prior  (~(get by marks.m.r) %music)
  =.  r  (put r %music (fall prior 0))
  %+  roll  (scag 128 (arr j 'songs'))
  |=  [s=json acc=_r]
  =/  id  (text s 'id')
  =/  at  (num s 'updated')
  ?.  &(!=(id '') !=(id 'bundled-neon-horizon') =(b+& (field s 'published')) (mine (field s 'author')) (gth at 0) (lte at (add millis 120.000)))  acc
  =.  acc  (put acc %music (max at (get acc %music)))
  =/  sig=@uv  (sham [our id])
  ?:  (~(has in songs.m.acc) sig)  acc
  =/  songs  songs.m.acc
  =?  songs  (gte ~(wyt in songs) 128)  (~(del in songs) (snag 0 ~(tap in songs)))
  =.  acc  acc(m m.acc(songs (~(put in songs) sig)))
  ?~  prior  acc
  ?.  &((gth at u.prior) (recent at))  acc
  =.  acc  (earn acc %ur808-publish sig)
  =/  source  (field (field s 'lineage') 'source')
  ?.  (visitor (field source 'host'))  acc
  (earn acc %ur808-remix sig)
++  gallery
  |=  [r=intake:gm j=json]
  ^-  intake:gm
  ?.  &(=('archive-list' (text j 'kind')) ?=([%a *] (field j 'entries')))  r
  =/  prior  (~(get by marks.m.r) %gallery)
  =.  r  (put r %gallery (fall prior 0))
  %+  roll  (scag 32 (arr j 'entries'))
  |=  [e=json acc=_r]
  =/  at  (num e 'at')
  =/  id  (text e 'id')
  ?.  &(!=(id '') (gth at (fall prior 0)) (lte at (add millis 120.000)))  acc
  =.  acc  (put acc %gallery (max at (get acc %gallery)))
  ?~  prior  acc
  ?.  (recent at)  acc
  =/  artists=(list json)  [(field e 'artist') (turn (arr e 'artists') |=(a=json (field a 'ship')))]
  ?.  (lien artists mine)  acc
  =.  acc  (earn acc %ursketch-save id)
  =/  game  (text e 'game')
  =?  acc  !=(game '')  (earn acc %ursketch-round game)
  ?.  (lien artists visitor)  acc
  (earn acc %ursketch-collab id)
++  wopr
  |=  [r=intake:gm j=json]
  ^-  intake:gm
  =/  room  (field j 'room')
  =/  host  (ship (field room 'host'))
  ?~  host  r
  =/  game  (field room 'game')
  =/  seat  (field game 'you')
  ?.  &(?=([%n *] seat) ?=([%n *] (field game 'id')))  r
  =/  people  (arr game 'seats')
  ?.  (lien people |=(p=json &(=(seat (field p 'n')) (mine (field p 'ship')))))  r
  ?.  (lien people |=(p=json (visitor (field p 'ship'))))  r
  =/  id  [u.host (num game 'id') (num game 'started')]
  =/  logs  (arr game 'logs')
  =/  active=?  |
  |-  ^-  intake:gm
  ?~  logs
    ?.  &(active ?=([%o *] (field game 'end')) (recent (num game 'ended')))  r
    (earn r %wopr-finish id)
  =/  entry  i.logs
  ?.  |(?=([%n *] (field entry 'vote')) ?=([%n *] (field entry 'guess')))  $(logs t.logs)
  ?.  (recent (num entry 'at'))  $(logs t.logs, active &)
  =/  rnd  [id (num entry 'round')]
  =.  r  (earn r %wopr-round rnd)
  =?  r  (lien (arr entry 'back') |=(a=json =(seat a)))  (earn r %wopr-return rnd)
  $(logs t.logs, active &)
++  identity
  |=  [r=intake:gm j=json]
  ^-  intake:gm
  =?  r  (lien (arr j 'lines') |=(l=json !=('' (text l 'value'))))  (once r %id-ready)
  ?.  ?=([%a *] (field j 'mutual'))  r
  =/  peers  (silt (skim (murn (arr j 'mutual') ship) other))
  (peak r %id-share ~(wyt in peers))
++  mutuals
  |=  [r=intake:gm pals=(set @p) j=json]
  ^-  intake:gm
  =/  rows  (arr j 'contacts')
  =/  peers
    %+  murn  rows
    |=  p=json
    ^-  (unit @p)
    ?.  &(=('mutual' (text p 'palStatus')) !=(b+& (field p 'isBlocked')))  ~
    (ship (field p 'ship'))
  =/  eligible  (silt (skim (weld peers ~(tap in pals)) other))
  =?  r  ?=(^ eligible)  (once r %pals-present)
  (peak r %pals-mutual ~(wyt in eligible))
++  notes
  |=  [r=intake:gm j=json]
  ^-  intake:gm
  ?.  ?=([%a *] (field j 'notes'))  r
  =/  own  (skim (arr j 'notes') |=(a=json (mine (field a 'creator'))))
  =/  shared  (skim own |=(a=json &(=('group' (text a 'type')) (gte (num a 'userCount') 2))))
  =/  gossip  (skim own |=(a=json =('gossip' (text a 'type'))))
  (peak (peak r %noltbook-group (lent shared)) %noltbook-publish (lent gossip))
++  glurff-active
  |=  j=json
  &((mine (field j 'setBy')) =('glurff' (text j 'desk')))
++  presence
  |=  j=json
  |((glurff-active (field j 'active')) (lien (arr j 'gossipActive') glurff-active))
++  glurff-note
  |=  [r=intake:gm note=@ta j=json]
  |(=('glurff' (text (field j 'app') 'desk')) =((sham note) (get r %home-note)) =(note 'note-~2026.09.26..03.54.17..5634'))
++  message
  |=  [r=intake:gm note=@ta mid=@da j=json]
  ^-  intake:gm
  ?.  &((fresh mid) =(note (text j 'id')))  r
  =/  kind  (text j 'type')
  ?.  |(=('gossip' kind) =(note %ars-rumors) (gte (num j 'userCount') 2))  r
  =/  id  [note mid]
  ?:  =(note %ars-rumors)  (earn r %noltbook-gossip id)
  ?:  |((glurff-note r note j) (presence j))  (earn r %glurff-post id)
  ?+  kind  r
    %dm  (earn r %noltbook-dm id)
    %gossip  (earn r %noltbook-gossip id)
    ?(%group %notebook %cover)  (earn r %noltbook-post id)
  ==
++  visit
  |=  [r=intake:gm j=json]
  ^-  intake:gm
  ?.  (presence j)  r
  (earn (put r %visit-hour hour) %glurff-visit hour)
++  calls
  |=  [r=intake:gm j=json scheduled=?]
  ^-  intake:gm
  %+  roll  (scag 32 (arr j 'calls'))
  |=  [c=json acc=_r]
  =/  participants  (arr c 'participants')
  =/  id  (text c 'callId')
  ?.  &(!=(id '') =('active' (text c 'status')) (lien participants mine) (lien participants visitor))  acc
  =/  session  [(text c 'noteId') id (num c 'started')]
  =.  acc  (earn acc %noltbook-call session)
  =?  acc  (mine (field c 'startedBy'))  (earn acc %noltbook-call-host session)
  ?.  scheduled  acc
  =/  sig  (sham session)
  =?  acc  &((gth hour 0) =((get acc %call-hour) (dec hour)) =((get acc %call) sig))
    (earn acc %noltbook-call-stay session)
  (put (put acc %call sig) %call-hour hour)
++  alive
  |=  [date=@t ttl=@dr]
  ^-  ?
  =/  at  (slaw %da date)
  ?~(at | &((lte u.at now) (lte (sub now u.at) ttl)))
++  guests
  |=  [r=intake:gm j=json]
  ^-  intake:gm
  %+  roll  (arr j 'seats')
  |=  [s=json acc=_r]
  =/  who  (field s 'who')
  ?.  &((visitor who) (alive (text s 'last') ~s45))  acc
  (earn acc %glurff-guest who)
++  rooms
  |=  [r=intake:gm j=json]
  ^-  intake:gm
  ?.  ?=([%o *] j)  r
  %+  roll  ~(tap by p.j)
  |=  [[place=@t c=json] acc=_r]
  =/  seen  (field c 'seen')
  ?.  ?=([%o *] seen)  acc
  =/  people
    %+  murn  ~(tap by p.seen)
    |=  [who=@t date=json]
    ^-  (unit @p)
    ?.  ?=([%s *] date)  ~
    ?.  (alive p.date ~m3)  ~
    (slaw %p who)
  =/  us  (lien people |=(p=@p =(our p)))
  =/  count  (lent (skim people other))
  ?.  (gte count ?:(us 1 2))  acc
  =/  id  [place (num c 'inc')]
  =?  acc  us  (earn acc %glurff-call id)
  (earn acc %glurff-call-host id)
--
