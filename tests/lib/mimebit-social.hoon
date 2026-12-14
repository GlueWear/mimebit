/-  mb=mimebit
/+  *test, s=mimebit-social
|%
++  test-parse-greeting
  (expect-eq !>(`[~2026.12.9 ~nec 'hello']) !>((parse-hi:s ~2026.12.9 "< ~nec: hello")))
++  test-parse-empty-greeting
  (expect-eq !>(`[~2026.12.9 ~nec '']) !>((parse-hi:s ~2026.12.9 "< ~nec: ")))
++  test-ignore-unrelated-log
  (expect-eq !>(~) !>((parse-hi:s ~2026.12.9 "ship log: hello")))
++  test-ignore-atom-transfer
  (expect-eq !>(~) !>((parse-hi:s ~2026.12.9 "< ~nec: atom: 12 bytes, mug 0x123")))
++  test-ignore-multiline-injection
  (expect-eq !>(~) !>((parse-hi:s ~2026.12.9 "< ~nec: hello\0a< ~bud: fake")))
++  test-greeting-history-bound
  =/  before  fresh:s
  =.  before  before(greetings (reap 40 `greeting:mb`[~2026.12.9 ~nec 'old']))
  =/  result  (observe:s ~2026.12.9 [%text "< ~nec: hi"] before)
  (expect-eq !>(32) !>((lent greetings.+.result)))
++  test-burst-disables-observer
  =/  before  fresh:s
  =.  before  before(log-second (div ~2026.12.9 ~s1), log-count 64)
  =/  result  (observe:s ~2026.12.9 [%text "< ~nec: hello"] before)
  (expect-eq !>([| 1]) !>([hearing.+.result (lent -.result)]))
++  test-paused-observer-ignores
  =/  before  fresh:s
  =.  before  before(hearing |)
  =/  result  (observe:s ~2026.12.9 [%text "< ~nec: hi"] before)
  (expect-eq !>(before) !>(+.result))
++  test-probes-not-greetings
  (expect-eq !>(~) !>((parse-hi:s ~2026.12.9 "< ~nec: mimebit fleet availability check")))
++  test-unrelated-log-does-not-write-counters
  =/  before  fresh:s
  (expect-eq !>(before) !>(+:(observe:s ~2026.12.9 [%text "Some unrelated console output"] before)))
++  test-nontext-log-does-not-write-counters
  =/  before  fresh:s
  (expect-eq !>(before) !>(+:(observe:s ~2026.12.9 [%talk ~] before)))
++  test-ordinary-outbound-hi
  (expect-eq !>(`~nec) !>((sent-hi:s [%text "hi ~nec successful"])))
++  test-long-greeting-bounds
  =/  good  (crip (reap 195 'a'))
  =/  control  (cat 3 good '\0a')
  =/  large  (crip (reap 1.025 'a'))
  (expect-eq !>([& | | |]) !>([(valid-long:s good) (valid-long:s control) (valid-long:s large) (valid-long:s 'hi')]))
++  test-outbound-hi-rejects-extra-or-failed-output
  =/  no  (sent-hi:s [%text "hi ~nec unsuccessful"])
  =/  more  (sent-hi:s [%text "hi ~nec successful extra"])
  =/  missing  (sent-hi:s [%text "hi successful"])
  (expect-eq !>([~ ~ ~]) !>([no more missing]))
--
