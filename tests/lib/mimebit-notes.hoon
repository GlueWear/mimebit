/-  gm=mimebit-game
/+  *test, notes-lib=mimebit-notes
|%
++  at  ~2026.12.15..12.00.00
++  me  ~nec
++  pal  ~bud
++  other  ~wes
++  n  ~(. notes-lib [me at])
++  today  (div at ~d1)
::  Noltbook's notes list: one note of each kind that counts and four that
::  don't (secret, a DM, a personal notebook, the rumors note).
++  list-json
  %-  need
  %-  de:json:html
  '''
  {"notes":[
   {"id":"note-a","name":"Open Room","type":"group","creator":"~zod","visibility":"public","userCount":5},
   {"id":"note-b","name":"Club","type":"group","creator":"~bud","visibility":"private","userCount":3},
   {"id":"note-c","name":"Zine","type":"gossip","creator":"~wes","visibility":"public","userCount":1},
   {"id":"note-d","name":"Hush","type":"group","creator":"~zod","visibility":"secret","userCount":2},
   {"id":"note-e","name":"~bud","type":"dm","creator":"~nec","visibility":"secret","userCount":2},
   {"id":"note-f","name":"Mine","type":"notebook","creator":"~nec","visibility":"secret","userCount":1},
   {"id":"ars-rumors","name":"Rumors","type":"gossip","creator":"~nec","visibility":"public","userCount":1}
  ]}
  '''
++  test-shared-keeps-public-and-private-notes
  %+  expect-eq
    !>(~[['note-a' ~zod 'Open Room'] ['note-b' ~bud 'Club'] ['note-c' ~wes 'Zine']])
  !>((shared:n list-json))
++  test-held-has-every-note
  ;:  weld
    (expect-eq !>(&) !>((~(has in (held:n list-json)) [~zod 'note-d'])))
    (expect-eq !>(|) !>((~(has in (held:n list-json)) [~bud 'note-a'])))
  ==
::  Today's list is worked out once; later calls reuse it.
++  test-today-reuses-the-list
  =/  kept=noted:gm  [[today ~[[~zod 'note-a' 'Open Room' 4]]] ~]
  (expect-eq !>([notes.ours.kept kept]) !>((today:n kept)))
::  Only pals count, at most one report a day, and bad rows drop out.
++  test-accept-checks-reports
  =/  pals  (silt ~[pal])
  =/  good=(list note-hit:gm)  ~[[~zod 'note-a' 'Open Room' 4]]
  =/  bad=(list note-hit:gm)
    :~  [~zod 'note-x' 'No posts' 0]
        [~zod 'NOTE X' 'Bad id' 2]
        [~zod 'note-y' (crip (reap 81 'a')) 2]
    ==
  =/  stranger  (accept:n other today good pals *noted:gm)
  =/  first  (accept:n pal today (weld good bad) pals *noted:gm)
  =/  again  (accept:n pal today good pals +.first)
  =/  stale  (accept:n pal (sub today 2) good pals *noted:gm)
  ;:  weld
    (expect-eq !>(|) !>(new.stranger))
    (expect-eq !>(&) !>(new.first))
    (expect-eq !>(`[today good]) !>((~(get by heard:+.first) pal)))
    (expect-eq !>(|) !>(new.again))
    (expect-eq !>(|) !>(new.stale))
  ==
::  Pals' notes add up by host and id: most posts first, then most pals.
++  test-ranks
  =/  rows=(list [@p @ud (list note-hit:gm)])
    :~  [~bud today ~[[~zod 'note-a' 'Open Room' 4] [~wes 'note-c' 'Zine' 2]]]
        [~wes today ~[[~zod 'note-a' 'Open Room' 1] [~bud 'note-b' 'Club' 2]]]
        [~nec (sub today 3) ~[[~zod 'note-z' 'Old' 50]]]
    ==
  =/  h=noted:gm  [[0 ~] (malt rows)]
  %+  expect-eq
    !>(~[[~zod 'note-a' 'Open Room' 5 2] [~wes 'note-c' 'Zine' 2 1] [~bud 'note-b' 'Club' 2 1]])
  !>((ranks:n h))
::  A join goes only to a note a pal reported.
++  test-join-needs-a-reported-note
  (expect-eq !>(~) !>((join:n ~zod 'note-a' *noted:gm)))
--
