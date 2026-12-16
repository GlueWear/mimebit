/-  gm=mimebit-game
/+  *test, groups-lib=mimebit-groups
|%
++  at  ~2026.12.15..12.00.00
++  me  ~nec
++  pal  ~bud
++  other  ~wes
++  g  ~(. groups-lib [me at])
::  Tlon's light groups list: one public, one private, one secret group.
++  list-json
  %-  need
  %-  de:json:html
  '''
  {"~zod/open":{"meta":{"title":"Open Door"},"admissions":{"privacy":"public"},"channels":{"chat/~zod/lobby":{},"heap/~zod/pics":{}}},
   "~zod/club":{"meta":{"title":"The Club"},"admissions":{"privacy":"private"},"channels":{"chat/~zod/club-chat":{}}},
   "~zod/hush":{"meta":{"title":"Hush"},"admissions":{"privacy":"secret"},"channels":{"chat/~zod/hush-chat":{}}}}
  '''
++  chan
  |=  [kind=@tas name=@tas]
  ^-  chan:gm
  [kind ~zod name]
::  A new post of ours, the shape %channels sends.
++  write
  |=  [room=chan:gm id=@da author=@p rev=@ud]
  [room %post id %set & [~ rev [~ author id] ~]]
++  test-index-maps-channels
  =/  idx  (index:g list-json)
  %+  expect-eq
    !>  :~  [(chan %chat %lobby) [~zod %open] 'Open Door']
            [(chan %heap %pics) [~zod %open] 'Open Door']
            [(chan %chat %club-chat) [~zod %club] 'The Club']
        ==
  !>  %+  turn  ~[(chan %chat %lobby) (chan %heap %pics) (chan %chat %club-chat)]
      |=(c=chan:gm [c (need (~(get by idx) c))])
++  test-index-skips-secret-groups
  (expect-eq !>(~) !>((~(get by (index:g list-json)) (chan %chat %hush-chat))))
::  Our own new posts count once each; edits, other authors and old posts don't.
++  test-hear-counts-our-new-posts-once
  =/  t  *talk:gm
  =.  t  (hear:g t (write (chan %chat %lobby) at me 0))
  =.  t  (hear:g t (write (chan %chat %lobby) at me 0))
  =.  t  (hear:g t (write (chan %chat %lobby) (add at ~s1) me 0))
  =.  t  (hear:g t (write (chan %chat %lobby) (add at ~s2) me 1))
  =.  t  (hear:g t (write (chan %chat %lobby) (add at ~s3) pal 0))
  =.  t  (hear:g t (write (chan %chat %lobby) (sub at ~d1) me 0))
  (expect-eq !>(`2) !>((~(get by (~(got by posted.t) (chan %chat %lobby))) (div at ~d1))))
::  Channels add up by group; the secret group and old days drop out.
++  test-top-groups
  =/  today  (div at ~d1)
  =/  t  *talk:gm
  =.  posted.t
    %-  malt
    :~  [(chan %chat %lobby) (malt ~[[today 3] [(sub today 2) 2] [(sub today 9) 50]])]
        [(chan %heap %pics) (malt ~[[today 1]])]
        [(chan %chat %club-chat) (malt ~[[today 9]])]
        [(chan %chat %hush-chat) (malt ~[[today 99]])]
    ==
  %+  expect-eq
    !>(~[[[~zod %club] 'The Club' 9] [[~zod %open] 'Open Door' 6]])
  !>((top:g (index:g list-json) t))
::  Only pals, one report a day, and pals' groups rank by posts, then pals.
++  test-accept-and-rank
  =/  today  (div at ~d1)
  =/  pals  (silt ~[pal other])
  =/  open=group-hit:gm  [[~zod %open] 'Open Door' 4]
  =/  club=group-hit:gm  [[~zod %club] 'The Club' 6]
  =/  one  (accept:g pal today ~[open club] pals *talk:gm)
  =/  two  (accept:g other today ~[open(posts 3)] pals +.one)
  =/  stranger  (accept:g ~sev today ~[club] pals +.two)
  =/  again  (accept:g pal today ~[club(posts 50)] pals +.two)
  ;:  weld
    (expect-eq !>([& & | |]) !>([new.one new.two new.stranger new.again]))
    %+  expect-eq
      !>(~[[[~zod %open] 'Open Door' 7 2] [[~zod %club] 'The Club' 6 1]])
    !>((ranks:g +.again))
  ==
++  test-stale-reports-drop
  =/  today  (div at ~d1)
  =/  t  +:(accept:g pal (dec today) ~[[[~zod %open] 'Open Door' 4]] (silt ~[pal]) *talk:gm)
  =/  later  ~(. groups-lib [me (add at ~d3)])
  (expect-eq !>([1 0]) !>([(lent (ranks:g t)) (lent (ranks:later t))]))
--
