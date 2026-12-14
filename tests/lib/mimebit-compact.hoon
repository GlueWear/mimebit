/-  mb=mimebit
/+  *test, rules=mimebit, view=mimebit-json
|%
++  sample
  |=  at=@da
  ^-  snapshot:mb
  [at 19 ~[[%desks & 44]] ~ ~ ~]
++  initial
  ^-  state-0:mb
  [%0 ~2026.12.8 [1 2 3 4 5 6] `1 3 ~ 40 3 & `~2026.12.11 ~]
++  test-unchanged-check-has-no-write
  =/  first  (record:rules (sample ~2026.12.10) %daily initial fresh-journal:rules)
  (expect-eq !>(first) !>((record:rules (sample ~2026.12.10..12.00.00) %manual -.first +.first)))
++  test-change-replaces-latest
  =/  first  (record:rules (sample ~2026.12.10) %daily initial fresh-journal:rules)
  =/  changed  (sample ~2026.12.10..12.00.00)
  =.  changed  changed(rows ~[[%desks & 45]])
  =/  after  (record:rules changed %manual -.first +.first)
  (expect-eq !>([1 1 42 4]) !>([(lent history.-.after) (lent days.+.after) collections.-.after daily-days.-.after]))
++  test-next-day-checkpoint-even-unchanged
  =/  first  (record:rules (sample ~2026.12.10) %daily initial fresh-journal:rules)
  =/  after  (record:rules (sample ~2026.12.11) %daily -.first +.first)
  (expect-eq !>([1 2 42 5]) !>([(lent history.-.after) (lent days.+.after) collections.-.after daily-days.-.after]))
++  test-manual-cooldown
  =/  first  (record:rules (sample ~2026.12.10) %daily initial fresh-journal:rules)
  (expect-eq !>([& | |]) !>([(fresh-enough:rules ~2026.12.10..00.00.30 -.first +.first) (fresh-enough:rules ~2026.12.10..00.01.00 -.first +.first) (fresh-enough:rules ~2026.12.11 -.first +.first)]))
++  test-migration-preserves-dates-without-snapshots
  =/  j  (migrate-journal:rules ~[(sample ~2026.12.10..12.00.00) (sample ~2026.12.10) (sample ~2026.12.9)])
  (expect-eq !>([2 %legacy 0]) !>([(lent days.j) trigger.j schema.j]))
++  test-reading-status-change-is-observed
  =/  first  (record:rules (sample ~2026.12.10) %daily initial fresh-journal:rules)
  =/  changed  (sample ~2026.12.10..12.00.00)
  =.  changed  changed(rows ~[[%desks | 0]])
  =/  after  (record:rules changed %manual -.first +.first)
  (expect-eq !>([| 42]) !>([available:(snag 0 rows:(snag 0 history.-.after)) collections.-.after]))
++  test-compact-does-not-alter-powers
  =/  first  (record:rules (sample ~2026.12.10) %manual initial fresh-journal:rules)
  (expect-eq !>(`powers:mb`[1 2 3 4 5 6]) !>(powers.-.first))
++  test-checkpoint-limit
  =/  pair  [initial fresh-journal:rules]
  =/  left=@ud  25
  =/  now=@da  ~2026.12.10
  |-  ^-  tang
  ?:  =(0 left)
    (expect-eq !>([1 14]) !>([(lent history.-.pair) (lent days.+.pair)]))
  $(left (dec left), now (add now ~d1), pair (record:rules (sample now) %daily -.pair +.pair))
--
