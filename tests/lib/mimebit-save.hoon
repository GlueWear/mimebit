/-  mb=mimebit, gm=mimebit-game, br=mimebit-birth
/+  *test, save=mimebit-save
|%
::  A 0.13 save: an open duel can't finish, reveals keep only the salt,
::  old triggers read as daily, and the registrar keeps its key.
++  test-from-13
  =/  open=duel-13:gm
    [0x1 ~zod ~zod ~2026.1.1 ~2026.1.2 %committing `[[1 2 3 4 5 6] 0xab] ~ ~ ~ ~]
  =/  done=duel-13:gm
    [0x2 ~bud ~bud ~2026.1.1 ~2026.1.2 %completed `[*powers:mb 0xcd] `0x9 `[*powers:mb 0xef] `[`~bud | 7 ~ 0x0] ~]
  =/  p=public-profile-13:gm  [3 1 0 'x' ~ ~2026.1.1 2 1 ~[1 2] `50]
  =/  o=saved-13:br  *saved-13:br
  =.  duels.game.prior.o  (malt ~[[0x1 open] [0x2 done]])
  =.  profiles.game.prior.o  (malt ~[[~bud [~2026.1.3 p]]])
  =.  days.journal.prior.o  ~[[1 ~2026.1.1 4 %legacy 3 0v1] [2 ~2026.1.2 4 %manual 3 0v2]]
  =.  trigger.journal.prior.o  %test
  =.  registry.births.o  `[0x77 | [%test 0 ~]]
  =.  retired.births.o  (malt ~[[%old [%old %old %speed %present 1 '']]])
  =/  n  (from-13:save o)
  ;:  weld
    (expect-eq !>(%14) !>(-.n))
    (expect-eq !>([%incompatible `0xab ~]) !>([status own revealed]:(~(got by duels.game.n) 0x1)))
    (expect-eq !>([%completed `0xcd `0xef `[`~bud | 7 ~ 0x0]]) !>([status own revealed result]:(~(got by duels.game.n) 0x2)))
    (expect-eq !>(`[3 1 0 'x' ~ ~2026.1.1 2 1 ~[1 2]]) !>((bind (~(get by profiles.game.n) ~bud) tail)))
    (expect-eq !>([%daily ~[%daily %manual]]) !>([trigger.journal.n (turn days.journal.n |=(c=checkpoint:mb trigger.c))]))
    (expect-eq !>(`[0x77 | [%test 0 ~]]) !>(registry.births.n))
  ==
::  A 0.14 save keeps everything and starts with no notes heard.
++  test-from-14
  =/  o=saved-14:br  *saved-14:br
  =.  heard.talk.o  (malt ~[[~bud [3 ~]]])
  =.  registry.births.o  `[0x77 | [%test 0 ~]]
  =/  n  (from-14:save o)
  ;:  weld
    (expect-eq !>(%15) !>(-.n))
    (expect-eq !>(heard.talk.o) !>(heard.talk.n))
    (expect-eq !>(registry.births.o) !>(registry.births.n))
    (expect-eq !>(*noted:gm) !>(noted.n))
  ==
::  A never-started save is blank; a started one is not.
++  test-blank
  =/  o=saved:br  *saved:br
  =/  started  o(born.core ~2026.12.15)
  ;:  weld
    (expect-eq !>(&) !>((blank:save o)))
    (expect-eq !>(|) !>((blank:save started)))
  ==
--
