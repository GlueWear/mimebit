::  Saved-state conversions. Only on-load uses these.
/-  mb=mimebit, gm=mimebit-game, br=mimebit-birth
|%
::  +from-13: the 0.13 save. Duels still open can't finish under the new
::  rules, and fields nothing reads any more are dropped.
++  from-13
  |=  old=saved-13:br
  ^-  saved-14:br
  =*  p  prior.old
  =*  o  social.p
  =*  j  journal.p
  =*  g  game.p
  =/  when
    |=  t=trigger-13:mb
    ^-  trigger:mb
    ?:(?=(?(%test %legacy) t) %daily t)
  =/  duels=(map @ux duel:gm)
    %-  ~(run by duels.g)
    |=  d=duel-13:gm
    ^-  duel:gm
    :*  id.d  peer.d  challenger.d  created.d  until.d
        ?:(?=(?(%pending %committing) status.d) %incompatible status.d)
        (bind own.d |=(i=input-13:gm salt.i))
        lock.d
        (bind revealed.d |=(i=input-13:gm salt.i))
        result.d
        awards.d
    ==
  =/  profiles=(map @p remote-profile:gm)
    %-  ~(run by profiles.g)
    |=  [at=@da v=public-profile-13:gm]
    ^-  remote-profile:gm
    [at [phase.v met.v won.v display-name.v fleet.v born.v played.v victories.v week.v]]
  :*  %14
      core.p
      [hearing.o received.o greetings.o log-second.o log-count.o]
      :+  schema.j  (when trigger.j)
      %+  turn  days.j
      |=  c=checkpoint-13:mb
      ^-  checkpoint:mb
      [day.c at.c schema.c (when trigger.c) reads.c digest.c]
      :*  duels  collection.g  daily.g  settled.g  ledger.g  held.g  heritage.g
          last-native.g  profiles  lookups.g  pals.g  reports.g  reported.g
          sequences.g  dockets.g  earned.g  weeks.g  played.g  victories.g
      ==
      fleet.p
      reach.p
      meals.p
      watched.p
      meter.p
      [registry person peers frozen]:births.old
      talk.old
  ==
::  +blank: a save that was never started. If on-init fails (say, a ship
::  outside the test group), Gall keeps the agent with empty state, and the
::  next upgrade hands that state to on-load.
++  blank
  |=  s=saved:br
  ^-  ?
  =(*@da born.core.s)
::  +from-14: the 0.14 save, before pals shared their Noltbook notes.
++  from-14
  |=  old=saved-14:br
  ^-  saved:br
  :*  %15  core.old  social.old  journal.old  game.old  fleet.old  reach.old
      meals.old  watched.old  meter.old  births.old  talk.old  *noted:gm
  ==
--
