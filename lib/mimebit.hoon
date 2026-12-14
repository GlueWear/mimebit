::  Pure protocol and progression helpers. The +1 feeding award is a prototype default.
/-  mb=mimebit
|%
++  decode-action
  |=  raw=*
  ^-  (unit action:mb)
  ::  Remote %noun cages carry an erased type. Check the noun before casting.
  ?.  ?=(action:mb raw)  ~
  `;;(action:mb raw)
++  traits  ^-  (list trait:mb)
  ~[%strength %speed %guard %wisdom %cunning %endurance]
++  empty  ^-  powers:mb  [0 0 0 0 0 0]
++  progress
  |=  xp=@ud
  ^-  [level=@ud points=@ud]
  [(add 1 (div xp 100)) (mod xp 100)]
++  day
  |=  now=@da
  ^-  @ud
  (div now ~d1)
++  next-day
  |=  now=@da
  ^-  @da
  (mul (add 1 (day now)) ~d1)
++  value
  |=  [p=powers:mb t=trait:mb]
  ^-  @ud
  ?-  t
    %strength   strength.p
    %speed      speed.p
    %guard      guard.p
    %wisdom     wisdom.p
    %cunning    cunning.p
    %endurance  endurance.p
  ==
++  gain
  |=  [p=powers:mb t=trait:mb amount=@ud]
  ^-  powers:mb
  ?-  t
    %strength   p(strength (add strength.p amount))
    %speed      p(speed (add speed.p amount))
    %guard      p(guard (add guard.p amount))
    %wisdom     p(wisdom (add wisdom.p amount))
    %cunning    p(cunning (add cunning.p amount))
    %endurance  p(endurance (add endurance.p amount))
  ==
++  feed
  |=  [today=@ud p=powers:mb last=(unit @ud)]
  ^-  [awarded=? powers:mb fed=(unit @ud)]
  ?.  (fresh-day today last)  [| p last]
  [& (gain p %endurance 1) `today]
::  Feeds a day that earn a point; more still feed, for fun.
++  meals-max  3
++  fresh-day
  |=  [today=@ud last=(unit @ud)]
  ^-  ?
  ?~  last  &
  (gth today u.last)
++  retain
  |=  [new=snapshot:mb old=(list snapshot:mb)]
  ^-  (list snapshot:mb)
  ~[new]
++  schema  4
++  fresh-journal  ^-  journal:mb
  [0 %init ~ ~ %daily]
++  digest
  |=  s=snapshot:mb
  ^-  @uv
  (sham s(at *@da))
++  migrate-journal
  |=  history=(list snapshot:mb)
  ^-  journal:mb
  =/  days=(list checkpoint:mb)  ~
  |-  ^-  journal:mb
  ?~  history  [0 %legacy (scag 14 (flop days)) ~ %daily]
  =/  s  i.history
  =/  d  (day at.s)
  ?:  (lien days |=(c=checkpoint:mb =(day.c d)))
    $(history t.history)
  $(history t.history, days [[d at.s 0 %legacy reads.s (digest s)] days])
++  fresh-enough
  |=  [now=@da s=state-0:mb j=journal:mb]
  ^-  ?
  ?~  history.s  |
  ?&  =(schema schema.j)
      =((day now) (day at.i.history.s))
      (gte now at.i.history.s)
      (lth (sub now at.i.history.s) ~m1)
  ==
++  record
  |=  [observed=snapshot:mb why=trigger:mb s=state-0:mb j=journal:mb]
  ^-  [state-0:mb journal:mb]
  =/  today  (day at.observed)
  =/  new-day=?  (fresh-day today last-day.s)
  =/  hash  (digest observed)
  =/  changed=?
    ?~  history.s  &
    |(new-day !=(schema schema.j) !=(hash (digest i.history.s)))
  ?.  changed  [s j]
  =/  saved=state-0:mb
    s(history ~[observed], collections +(collections.s), daily-days (add daily-days.s ?:(new-day 1 0)), last-day ?:(new-day `today last-day.s))
  =/  memo=journal:mb  j(schema schema, trigger why)
  ?:  (lien days.j |=(c=checkpoint:mb =(today day.c)))
    [saved memo]
  [saved memo(days (scag 14 `(list checkpoint:mb)`[[today at.observed schema why reads.observed hash] days.j]))]
--
