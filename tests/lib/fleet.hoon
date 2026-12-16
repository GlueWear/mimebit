/-  ft=fleet
/+  *test, fl=fleet
|%
++  at  ~2026.12.9
++  made  (new-code:fl ~zod at 7 fresh:fl)
++  secret  -:made
++  ready  +:made
++  linked  (need (link:fl ~zod ~nec at secret ready))
++  asked  (check:fl ~zod ~nec at 1 linked)
++  opened  (need check:(~(got by members:+:asked) ~nec))
::  Treaty acks, then sends the desks it publishes.
++  answered
  =/  n  nonce:opened
  =/  acked  (treaty-ack:fl ~nec n (add at ~s1) & +:asked)
  =/  bad  (@tas 'Bad Desk')
  =/  list=cage
    :-  %alliance-update-0
    !>(`alliance-update:ft`[%ini (silt `(list [@p @tas])`~[[~nec %ur808] [~nec %mimebit] [~bud %other] [~nec bad]])])
  (treaty-fact:fl ~nec n (add at ~s2) list +.acked)
::
::  Linking
::
++  test-any-ship-can-use-a-code
  =/  other  (link:fl ~zod ~bud at secret ready)
  (expect-eq !>([& &]) !>([(~(has by members:linked) ~nec) ?=(^ other)]))
++  test-code-is-one-use
  (expect-eq !>(~) !>((link:fl ~zod ~bud at secret linked)))
++  test-wrong-code
  (expect-eq !>(~) !>((link:fl ~zod ~nec at +(secret) ready)))
++  test-expired-code
  (expect-eq !>(~) !>((link:fl ~zod ~nec (add at ~m10) secret ready)))
++  test-no-self-link
  (expect-eq !>(~) !>((link:fl ~zod ~zod at secret ready)))
++  test-new-member-defaults
  =/  m  (~(got by members:linked) ~nec)
  (expect-eq !>([%other '' | %unconfirmed ~]) !>([kind.m label.m hidden.m status.m served.m]))
++  test-code-cap
  =/  f  fresh:fl
  =.  f  +:(new-code:fl ~zod at 1 f)
  =.  f  +:(new-code:fl ~zod at 2 f)
  =.  f  +:(new-code:fl ~zod at 3 f)
  =.  f  +:(new-code:fl ~zod at 4 f)
  =/  fifth  (mole |.((new-code:fl ~zod at 5 f)))
  =/  later  (mole |.((new-code:fl ~zod (add at ~m11) 5 f)))
  (expect-eq !>([| &]) !>([?=(^ fifth) ?=(^ later)]))
++  test-member-cap
  =/  full=fleet:ft
    [(malt (turn (gulf 1 16) |=(n=@ud [`@p`(add 256 n) *member:ft]))) ~[[secret (add at ~m10)]]]
  (expect-eq !>(~) !>((link:fl ~zod ~nec at secret full)))
++  test-command
  (expect-eq !>(':~zod/mimebit [%fleet-link 0vabc]') !>((command:fl ~zod 0vabc)))
++  test-describe
  =/  f  (describe:fl ~nec %distribution 'Music box' linked)
  =/  m  (~(got by members.f) ~nec)
  =/  bad  (mole |.((describe:fl ~nec %backup 'two\0alines' linked)))
  (expect-eq !>([%distribution 'Music box' ~]) !>([kind.m label.m bad]))
++  test-relink-keeps-check-rate
  =/  again  (new-code:fl ~zod (add at ~s1) 9 +:asked)
  =/  relinked  (need (link:fl ~zod ~nec (add at ~s1) -.again +.again))
  =/  result  (check:fl ~zod ~nec (add at ~s1) 3 relinked)
  (expect-eq !>(0) !>((lent -.result)))
::
::  Checking
::
++  test-check-asks-treaty-quietly
  =/  watch=card:fl  [%pass (treaty-wire:fl ~nec nonce:opened) %agent [~nec %treaty] %watch /alliance]
  (expect-eq !>([2 watch %treaty]) !>([(lent -:asked) (snag 0 -:asked) via:opened]))
++  test-one-open-check-per-ship
  =/  again  (check:fl ~zod ~nec (add at ~m5) 2 +:asked)
  (expect-eq !>(0) !>((lent -.again)))
++  test-treaty-list-sets-served
  =/  m  (~(got by members:+:answered) ~nec)
  =/  served=(set @tas)  (silt `(list @tas)`~[%ur808 %mimebit])
  (expect-eq !>([%ok `(add at ~s2) served ~ 2]) !>([status.m last-ok.m served.m check.m (lent -:answered)]))
++  test-treaty-refusal-still-counts
  =/  done  (treaty-ack:fl ~nec nonce:opened (add at ~s1) | +:asked)
  =/  m  (~(got by members.+.done) ~nec)
  (expect-eq !>([%ok ~ ~]) !>([status.m served.m check.m]))
++  test-no-treaty-falls-back-to-hi
  =/  t  (timeout:fl ~nec nonce:opened (add at ~s20) +:asked)
  =/  m  (~(got by members.+.t) ~nec)
  (expect-eq !>([2 %hi %checking]) !>([(lent -.t) via:(need check.m) status.m]))
++  test-hi-answer-counts
  =/  t  (timeout:fl ~nec nonce:opened (add at ~s20) +:asked)
  =/  done  (hi-ack:fl ~nec nonce:opened (add at ~s21) & +.t)
  =/  m  (~(got by members.+.done) ~nec)
  (expect-eq !>([%ok `(add at ~s21) ~]) !>([status.m last-ok.m check.m]))
::  Every |hi to a ship goes on one wire, so it opens one Ames flow.
++  test-hi-wire-is-per-ship
  =/  t  (timeout:fl ~nec nonce:opened (add at ~s20) +:asked)
  =/  c  (snag 0 -.t)
  ?>  ?=(%pass -.c)
  (expect-eq !>(/fleet/check/~nec) !>(p.c))
++  test-hi-answer-finds-the-check
  =/  t  (timeout:fl ~nec nonce:opened (add at ~s20) +:asked)
  =/  done  (hi-answer:fl ~nec (add at ~s21) & +.t)
  =/  m  (~(got by members.+.done) ~nec)
  (expect-eq !>([%ok `(add at ~s21) ~]) !>([status.m last-ok.m check.m]))
::  An ack for an old |hi does not answer a check that sent none.
++  test-hi-answer-needs-a-hi
  =/  done  (hi-answer:fl ~nec (add at ~s1) & +:asked)
  (expect-eq !>([0 +:asked]) !>([(lent -.done) +.done]))
++  test-hi-refusal-is-rejected
  =/  t  (timeout:fl ~nec nonce:opened (add at ~s20) +:asked)
  =/  done  (hi-ack:fl ~nec nonce:opened (add at ~s21) | +.t)
  =/  m  (~(got by members.+.done) ~nec)
  (expect-eq !>([%rejected ~ ~]) !>([status.m last-ok.m check.m]))
++  test-silence-is-no-reply-and-stays-open
  =/  t  (timeout:fl ~nec nonce:opened (add at ~s20) +:asked)
  =/  t2  (timeout:fl ~nec nonce:opened (add at ~s40) +.t)
  =/  m  (~(got by members.+.t2) ~nec)
  =/  next  (daily:fl ~zod (add at ~d1) 3 +.t2)
  (expect-eq !>([%no-reply ~ & 0]) !>([status.m last-ok.m late:(need check.m) (lent -.next)]))
++  test-late-answer-closes-without-credit
  =/  t  (timeout:fl ~nec nonce:opened (add at ~s20) +:asked)
  =/  t2  (timeout:fl ~nec nonce:opened (add at ~s40) +.t)
  =/  done  (hi-ack:fl ~nec nonce:opened (add at ~h1) & +.t2)
  =/  m  (~(got by members.+.done) ~nec)
  (expect-eq !>([%no-reply ~ ~]) !>([status.m last-ok.m check.m]))
++  test-stale-nonce-ignored
  =/  done  (treaty-ack:fl ~nec 0v1 (add at ~s1) & +:asked)
  (expect-eq !>([1 +:asked]) !>([(lent -.done) +.done]))
++  test-daily-once-a-day
  =/  d1  (daily:fl ~zod at 1 linked)
  =/  again  (daily:fl ~zod (add at ~h12) 2 +.d1)
  (expect-eq !>([2 0]) !>([(lent -.d1) (lent -.again)]))
++  test-daily-next-day-after-answer
  =/  done  (treaty-ack:fl ~nec nonce:opened (add at ~s1) | +:asked)
  =/  next  (daily:fl ~zod (add at ~d1) 2 +.done)
  (expect-eq !>(2) !>((lent -.next)))
++  test-restore-keeps-future-deadline
  =/  r  (restore:fl (add at ~s1) +:asked)
  (expect-eq !>([2 +:asked]) !>([(lent -.r) +.r]))
++  test-restore-applies-passed-deadline
  =/  r  (restore:fl (add at ~s21) +:asked)
  =/  m  (~(got by members.+.r) ~nec)
  (expect-eq !>([3 %hi]) !>([(lent -.r) via:(need check.m)]))
++  test-forget-cleans-up
  =/  r  (forget:fl ~nec +:asked)
  (expect-eq !>([2 |]) !>([(lent -.r) (~(has by members.+.r) ~nec)]))
::
::  Settling and reading
::
++  test-settle-survives-next-check
  ::  The 0.4.0 bug: the midnight check for the new day wiped the day being settled.
  =/  midnight  (mul +((div at ~d1)) ~d1)
  =/  next  (daily:fl ~zod midnight 2 +:answered)
  =/  m  (~(got by members.+.next) ~nec)
  (expect-eq !>([%checking 1 2]) !>([status.m (settle:fl (div at ~d1) +.next)]))
++  test-settle-counts-distinct-desks-from-answering-ships
  =/  today  (div at ~d1)
  =/  a=member:ft  [at %distribution '' | %ok `at `today at ~ (silt `(list @tas)`~[%ur808 %wopr]) `at]
  =/  b=member:ft  [at %backup '' | %ok `at `today at ~ (silt `(list @tas)`~[%ur808]) `at]
  =/  c=member:ft  [at %distribution '' | %no-reply ~ `today at ~ (silt `(list @tas)`~[%big]) `(sub at ~d2)]
  =/  f=fleet:ft  [(malt ~[[~nec a] [~bud b] [~wes c]]) ~]
  (expect-eq !>([2 2]) !>((settle:fl today f)))
++  test-old-answers-do-not-count
  =/  m=member:ft  [at %backup '' | %ok `(sub at ~d1) ~ at ~ ~ ~]
  (expect-eq !>([0 0]) !>((settle:fl (div at ~d1) [(malt ~[[~nec m]]) ~])))
++  test-public-view-skips-hidden
  =/  a=member:ft  [at %backup 'Spare' | %ok `at ~ at ~ ~ ~]
  =/  h=member:ft  [at %bot '' & %ok `at ~ at ~ ~ ~]
  =/  f=fleet:ft  [(malt ~[[~nec a] [~bud h]]) ~]
  (expect-eq !>(`(list view:ft)`~[[~nec %backup 'Spare' %ok `at ~]]) !>((views:fl f)))
--
