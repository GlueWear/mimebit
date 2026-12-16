::  Where pals post in Noltbook. Once a day each ship reads its own public
::  and private notes through Noltbook's API, counts its posts from the
::  last seven days, and tells its pals the notes it posted in most.
::  Secret notes, DMs and personal notebooks are never named. Nothing here
::  writes to Noltbook; a join goes through Noltbook's own API.
/-  gm=mimebit-game
/+  native=mimebit-collect, rules=mimebit
|_  [our=@p now=@da]
++  local  ~(. native [our now])
++  window  7                                         ::  days that count
++  max-notes  8                                      ::  notes one ship reports
++  max-shown  12                                     ::  notes on the screen
++  max-read  64                                      ::  notes read a day
++  millis  (div (mul 1.000 (sub now ~1970.1.1)) ~s1)
::  +shared: the public or private group and gossip notes we're in.
++  shared
  |=  j=json
  ^-  (list [id=@ta host=@p name=@t])
  %+  murn  (list-at `j 'notes')
  |=  n=json
  ^-  (unit [@ta @p @t])
  =/  id  (text (field `n 'id'))
  =/  host  (biff (text (field `n 'creator')) (cury slaw %p))
  =/  kind  (text (field `n 'type'))
  =/  seen  (text (field `n 'visibility'))
  ?~  id  ~
  ?~  host  ~
  ?.  &((lte (met 3 u.id) 160) ((sane %ta) u.id))  ~
  ?:  =('ars-rumors' u.id)  ~
  ?.  |(=(`'group' kind) =(`'gossip' kind))  ~
  ?.  |(=(`'public' seen) =(`'private' seen))  ~
  `[u.id u.host (clip (fall (text (field `n 'name')) u.id))]
::  +held: every note we're in, by host and id.
++  held
  |=  j=json
  ^-  (set [@p @ta])
  %-  silt
  %+  murn  (list-at `j 'notes')
  |=  n=json
  ^-  (unit [@p @ta])
  =/  id  (text (field `n 'id'))
  =/  host  (biff (text (field `n 'creator')) (cury slaw %p))
  ?~  id  ~
  ?~  host  ~
  `[u.host u.id]
++  clip
  |=  t=@t
  ^-  @t
  ?:((lte (met 3 t) 80) t (end [3 80] t))
::  +posts: our posts in one note since .since (Unix milliseconds).
++  posts
  |=  [id=@ta since=@ud]
  ^-  @ud
  =/  j  (json-read:local %noltbook /api/notes/[id])
  ?~  j  0
  =/  me  (scot %p our)
  %+  roll  (list-at j 'messages')
  |=  [m=json n=@ud]
  ?.  =(`me (text (field `m 'author')))  n
  ?.  (gte (fall (numb (field `m 'timestamp')) 0) since)  n
  +(n)
::  +mine: the notes we posted in most this week.
++  mine
  ^-  (list note-hit:gm)
  ?.  (up:local %noltbook)  ~
  =/  j  (json-read:local %noltbook /api/notes)
  ?~  j  ~
  =/  since  (sub millis (mul window 86.400.000))
  %+  scag  max-notes
  %+  sort
    %+  murn  (scag max-read (shared u.j))
    |=  [id=@ta host=@p name=@t]
    ^-  (unit note-hit:gm)
    =/  n  (posts id since)
    ?:(=(0 n) ~ `[host id name n])
  |=([x=note-hit:gm y=note-hit:gm] (gth posts.x posts.y))
::  +today: our list, worked out at most once a day.
++  today
  |=  n=noted:gm
  ^-  [(list note-hit:gm) noted:gm]
  =/  d  (day:rules now)
  ?:  =(d day.ours.n)  [notes.ours.n n]
  =/  got  (fall (mole |.(mine)) ~)
  [got n(ours [d got])]
::  +accept: a pal's report, at most one a day. .new: we hadn't seen it.
++  accept
  |=  [who=@p day=@ud notes=(list note-hit:gm) pals=(set @p) n=noted:gm]
  ^-  [new=? noted:gm]
  =/  d  (day:rules now)
  ?.  ?&  (~(has in pals) who)
          (lte day d)
          (gte day (dec d))
          (lte (lent (scag +(max-notes) notes)) max-notes)
      ==
    [| n]
  =/  prior  (~(get by heard.n) who)
  ?.  ?~(prior & (gth day day.u.prior))  [| n]
  =/  clean
    %~  val  by
    %-  malt
    %+  murn  notes
    |=  h=note-hit:gm
    ?.  ?&  (gth posts.h 0)
            (lte (met 3 name.h) 80)
            (lte (met 3 id.h) 160)
            ((sane %ta) id.h)
            (lte (met 3 host.h) 16)
        ==
      ~
    `[[host.h id.h] h]
  =/  current  (malt (skim ~(tap by heard.n) |=([w=@p *] (~(has in pals) w))))
  [& n(heard (~(put by current) who [day clean]))]
::  +ranks: pals' notes from the last two days, most posts first, then
::  the most pals.
++  ranks
  |=  n=noted:gm
  ^-  (list [host=@p id=@ta name=@t posts=@ud pals=@ud])
  =/  d  (day:rules now)
  =/  rows=(map [@p @ta] [name=@t posts=@ud pals=@ud])
    %+  roll  ~(val by heard.n)
    |=  [[day=@ud notes=(list note-hit:gm)] acc=(map [@p @ta] [name=@t posts=@ud pals=@ud])]
    ?.  (gte +(+(day)) d)  acc
    %+  roll  notes
    |=  [h=note-hit:gm b=_acc]
    =/  old  (~(gut by b) [host.h id.h] [name=name.h posts=0 pals=0])
    (~(put by b) [host.h id.h] [name.old (add posts.old posts.h) +(pals.old)])
  %+  scag  max-shown
  %+  sort
    %+  turn  ~(tap by rows)
    |=([[h=@p i=@ta] r=[name=@t posts=@ud pals=@ud]] [h i r])
  |=  [x=[@p @ta name=@t posts=@ud pals=@ud] y=[@p @ta name=@t posts=@ud pals=@ud]]
  ?.  =(posts.x posts.y)  (gth posts.x posts.y)
  (gth pals.x pals.y)
::  +view: the screen. .in: we're in it already, so it opens in Noltbook.
++  view
  |=  n=noted:gm
  ^-  json
  =/  live  (up:local %noltbook)
  =/  have  ?.(live ~ (held (fall (json-read:local %noltbook /api/notes) ~)))
  %-  pairs:enjs:format
  :~  ['noltbook' b+live]
    :-  'notes'
    :-  %a
    %+  turn  (ranks n)
    |=  [host=@p id=@ta name=@t posts=@ud pals=@ud]
    %-  pairs:enjs:format
    :~  ['host' s+(scot %p host)]
        ['id' s+id]
        ['name' s+name]
        ['posts' (numb:enjs:format posts)]
        ['pals' (numb:enjs:format pals)]
        ['in' b+(~(has in have) [host id])]
    ==
  ==
::  +join: ask to join a note a pal reported, through Noltbook's API.
::  Noltbook's own mark turns the request into its action, so nothing of
::  Noltbook is copied here. A public note lets us in; a private one asks
::  its host.
++  join
  |=  [host=@p id=@ta n=noted:gm]
  ^-  (unit card:agent:gall)
  ?.  (lien (ranks n) |=([h=@p i=@ta *] &(=(h host) =(i id))))  ~
  ?.  (up:local %noltbook)  ~
  =/  tube  (mole |.(.^(tube:clay %cc (local:local %noltbook /json/noltbook-api))))
  ?~  tube  ~
  =/  ask=json
    %-  pairs:enjs:format
    :~  ['action' s+'request-join']
        ['data' (pairs:enjs:format ~[['noteId' s+id] ['host' s+(scot %p host)]])]
    ==
  =/  made  (mole |.((u.tube !>(ask))))
  ?~  made  ~
  `[%pass /notes/join/(scot %p host)/[id] %agent [our %noltbook] %poke %noltbook-api u.made]
++  field
  |=  [j=(unit json) k=@t]
  ^-  (unit json)
  ?.  ?=([~ %o *] j)  ~
  (~(get by p.u.j) k)
++  list-at
  |=  [j=(unit json) k=@t]
  ^-  (list json)
  =/  v  (field j k)
  ?.  ?=([~ %a *] v)  ~
  p.u.v
++  text
  |=  j=(unit json)
  ^-  (unit @t)
  ?.  ?=([~ %s *] j)  ~
  `p.u.j
++  numb
  |=  j=(unit json)
  ^-  (unit @ud)
  ?.  ?=([~ %n *] j)  ~
  (rush p.u.j dem)
--
