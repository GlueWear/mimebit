::  Regression tests for uncapped progression, daily care, and bounded history.
/-  mb=mimebit
/+  *test, rules=mimebit, view=mimebit-json
|%
++  test-action-erased-fleet-link
  =/  payload=vase  !>(`*`[%fleet-link 0vabc])
  (expect-eq !>(`[%fleet-link 0vabc]) !>((decode-action:rules q.payload)))
++  test-action-typed-fleet-link
  =/  payload=vase  !>(`action:mb`[%fleet-link 0vabc])
  (expect-eq !>(`[%fleet-link 0vabc]) !>((decode-action:rules q.payload)))
++  test-action-all-shapes
  =/  actions=(list action:mb)
    ~[%collect %feed %pause %resume %noop %test-timer %hear-on %hear-off %verse-read %fleet-code [%fleet-link 0vabc] [%fleet-check ~nec] [%fleet-forget ~nec]]
  =/  decoded
    (turn actions |=(act=action:mb (need (decode-action:rules `*`act))))
  (expect-eq !>(actions) !>(decoded))
++  test-action-reject-unknown-tag
  (expect-eq !>(~) !>((decode-action:rules [%fleet-unknown 0vabc])))
++  test-action-reject-cell-code
  (expect-eq !>(~) !>((decode-action:rules [%fleet-link [1 2]])))
++  test-action-reject-missing-code
  (expect-eq !>(~) !>((decode-action:rules %fleet-link)))
++  test-action-reject-unexpected-tail
  (expect-eq !>(~) !>((decode-action:rules [%fleet-link 0vabc ~])))
++  test-starting-level
  (expect-eq !>([1 0]) !>((progress:rules 0)))
++  test-before-level
  (expect-eq !>([1 99]) !>((progress:rules 99)))
++  test-exact-level
  (expect-eq !>([2 0]) !>((progress:rules 100)))
++  test-carryover
  (expect-eq !>([4 3]) !>((progress:rules (add 298 5))))
++  test-unbounded-level
  (expect-eq !>([1.000.000.000.000.000.001 37]) !>((progress:rules 100.000.000.000.000.000.037)))
++  test-trait-isolation
  (expect-eq !>(`powers:mb`[0 0 0 12 0 0]) !>((gain:rules empty:rules %wisdom 12)))
++  test-first-feed
  (expect-eq !>([& `powers:mb`[0 0 0 0 0 1] `10]) !>((feed:rules 10 empty:rules ~)))
++  test-repeat-feed
  (expect-eq !>([| `powers:mb`[0 0 0 0 0 1] `10]) !>((feed:rules 10 [0 0 0 0 0 1] `10)))
++  test-next-day-feed
  (expect-eq !>([& `powers:mb`[0 0 0 0 0 2] `11]) !>((feed:rules 11 [0 0 0 0 0 1] `10)))
++  test-backward-day
  (expect-eq !>([| `powers:mb`[0 0 0 0 0 1] `10]) !>((feed:rules 9 [0 0 0 0 0 1] `10)))
++  test-daily-deduplication
  (expect-eq !>(~[& | & |]) !>(~[(fresh-day:rules 10 ~) (fresh-day:rules 10 `10) (fresh-day:rules 11 `10) (fresh-day:rules 9 `10)]))
++  test-history-bound
  (expect-eq !>(1) !>((lent (retain:rules *snapshot:mb (reap 20 *snapshot:mb)))))
++  test-next-midnight
  (expect-eq !>(~2026.12.9) !>((next-day:rules ~2026.12.8..15.00.00)))
++  test-midnight-not-now
  (expect-eq !>(~2026.12.9) !>((next-day:rules ~2026.12.8)))
++  test-json-digits
  (expect-eq !>('12345678901234567890') !>((digits:view 12.345.678.901.234.567.890)))
++  test-json-number
  (expect-eq !>(`json`n+'1234567') !>((number:view 1.234.567)))
--
