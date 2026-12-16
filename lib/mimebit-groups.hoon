::  Where pals post. Each ship counts its own new posts and replies per
::  Tlon channel. Once a day, with its %hits report, it tells its pals the
::  groups it posted in most this week. Secret groups are never named.
::  Nothing here writes to Tlon; it only reads the groups list.
/-  gm=mimebit-game
/+  native=mimebit-collect, activity=mimebit-activity, rules=mimebit
|_  [our=@p now=@da]
++  local  ~(. native [our now])
++  a  ~(. activity [our now ~])
++  window  7                                         ::  days that count
++  max-groups  8                                     ::  groups one ship reports
++  max-shown  12                                     ::  groups on the screen
::  +hear: a %channels fact. Counts our own new posts and replies.
++  hear
  |=  [t=talk:gm raw=*]
  ^-  talk:gm
  =/  hit=(unit [room=chan:gm id=@da w=written:a])
    =/  post  ((soft channel-write:a) raw)
    ?^  post  `[room.u.post root.u.post w.u.post]
    =/  reply  ((soft channel-reply:a) raw)
    ?~  reply  ~
    `[room.u.reply id.u.reply w.u.reply]
  ?~  hit  t
  ?.  &(=(our author.w.u.hit) =(0 rev.w.u.hit) (fresh:a sent.w.u.hit))  t
  (post t room.u.hit id.u.hit)
::  +post: one more of ours in .room today, once per post id.
++  post
  |=  [t=talk:gm room=chan:gm id=@da]
  ^-  talk:gm
  =/  today  (day:rules now)
  =/  key  (sham [room id])
  =?  seen.t  !=(today day.seen.t)  [today ~]
  ?:  (~(has in ids.seen.t) key)  t
  =.  ids.seen.t  (~(put in ids.seen.t) key)
  =/  days  (recent (~(gut by posted.t) room ~))
  t(posted (~(put by posted.t) room (~(put by days) today +((~(gut by days) today 0)))))
::  +recent: the days inside the window.
++  recent
  |=  d=(map @ud @ud)
  ^-  (map @ud @ud)
  =/  from  (sub (day:rules now) (dec window))
  (malt (skim ~(tap by d) |=([n=@ud @ud] (gte n from))))
::  +index: each channel of a public or private group, from Tlon's light
::  groups list: its group and the group's title.
++  index
  |=  j=json
  ^-  (map chan:gm [=flag:gm title=@t])
  ?.  ?=([%o *] j)  ~
  %-  malt
  %-  zing
  %+  turn  ~(tap by p.j)
  |=  [k=@t v=json]
  ^-  (list [chan:gm flag:gm @t])
  =/  f  (rush k ;~((glue fas) ;~(pfix sig fed:ag) sym))
  ?~  f  ~
  =/  privacy  (text (field (field `v 'admissions') 'privacy'))
  ?.  |(=(`'public' privacy) =(`'private' privacy))  ~
  =/  title  (fall (text (field (field `v 'meta') 'title')) +.u.f)
  =.  title  ?:((lte (met 3 title) 80) title (end [3 80] title))
  =/  chans  (field `v 'channels')
  ?.  ?=([~ %o *] chans)  ~
  %+  murn  ~(tap in ~(key by p.u.chans))
  |=  c=@t
  =/  n  (rush c ;~((glue fas) sym ;~(pfix sig fed:ag) sym))
  ?~  n  ~
  `[u.n u.f title]
++  field
  |=  [j=(unit json) k=@t]
  ^-  (unit json)
  ?.  ?=([~ %o *] j)  ~
  (~(get by p.u.j) k)
++  text
  |=  j=(unit json)
  ^-  (unit @t)
  ?.  ?=([~ %s *] j)  ~
  `p.u.j
::  +mine: the groups we posted in most this week. Reads Tlon's groups
::  list once; channels outside a public or private group don't count.
++  mine
  |=  t=talk:gm
  ^-  (list group-hit:gm)
  ?.  (up:local %groups)  ~
  =/  j  (json-read:local %groups /v2/light/groups)
  ?~  j  ~
  (top (index u.j) t)
++  top
  |=  [idx=(map chan:gm [=flag:gm title=@t]) t=talk:gm]
  ^-  (list group-hit:gm)
  =/  totals=(map flag:gm [title=@t posts=@ud])
    %+  roll  ~(tap by posted.t)
    |=  [[c=chan:gm d=(map @ud @ud)] acc=(map flag:gm [title=@t posts=@ud])]
    =/  g  (~(get by idx) c)
    ?~  g  acc
    =/  n  (roll ~(val by (recent d)) add)
    ?:  =(0 n)  acc
    =/  old  (~(gut by acc) flag.u.g [title=title.u.g posts=0])
    (~(put by acc) flag.u.g [title.u.g (add n posts.old)])
  %+  scag  max-groups
  %+  sort  (turn ~(tap by totals) |=([f=flag:gm t=@t n=@ud] `group-hit:gm`[f t n]))
  |=([x=group-hit:gm y=group-hit:gm] (gth posts.x posts.y))
::  +accept: a pal's report, at most one a day. .new: we hadn't seen it.
++  accept
  |=  [who=@p day=@ud groups=(list group-hit:gm) pals=(set @p) t=talk:gm]
  ^-  [new=? talk:gm]
  =/  today  (day:rules now)
  ?.  ?&  (~(has in pals) who)
          (lte day today)
          (gte day (dec today))
          (lte (lent (scag +(max-groups) groups)) max-groups)
      ==
    [| t]
  =/  prior  (~(get by heard.t) who)
  ?.  ?~(prior & (gth day day.u.prior))  [| t]
  =/  clean
    %~  val  by
    %-  malt
    %+  murn  groups
    |=  h=group-hit:gm
    ?.  ?&  (gth posts.h 0)
            (lte (met 3 title.h) 80)
            ((sane %tas) name.flag.h)
            (lte (met 3 host.flag.h) 16)
        ==
      ~
    `[flag.h h]
  =/  current  (malt (skim ~(tap by heard.t) |=([w=@p *] (~(has in pals) w))))
  [& t(heard (~(put by current) who [day clean]))]
::  +ranks: pals' groups from the last two days, most posts first, then
::  the most pals.
++  ranks
  |=  t=talk:gm
  ^-  (list [=flag:gm title=@t posts=@ud pals=@ud])
  =/  today  (day:rules now)
  =/  rows=(map flag:gm [title=@t posts=@ud pals=@ud])
    %+  roll  ~(val by heard.t)
    |=  [[day=@ud groups=(list group-hit:gm)] acc=(map flag:gm [title=@t posts=@ud pals=@ud])]
    ?.  (gte +(+(day)) today)  acc
    %+  roll  groups
    |=  [h=group-hit:gm b=_acc]
    =/  old  (~(gut by b) flag.h [title=title.h posts=0 pals=0])
    (~(put by b) flag.h [title.old (add posts.old posts.h) +(pals.old)])
  %+  scag  max-shown
  %+  sort  (turn ~(tap by rows) |=([f=flag:gm r=[title=@t posts=@ud pals=@ud]] [f r]))
  |=  [x=[flag:gm title=@t posts=@ud pals=@ud] y=[flag:gm title=@t posts=@ud pals=@ud]]
  ?.  =(posts.x posts.y)  (gth posts.x posts.y)
  (gth pals.x pals.y)
++  view
  |=  t=talk:gm
  ^-  json
  %+  frond:enjs:format  'groups'
  :-  %a
  %+  turn  (ranks t)
  |=  [f=flag:gm title=@t posts=@ud pals=@ud]
  %-  pairs:enjs:format
  :~  ['host' s+(scot %p host.f)]
      ['name' s+name.f]
      ['title' s+title]
      ['posts' (numb:enjs:format posts)]
      ['pals' (numb:enjs:format pals)]
  ==
--
