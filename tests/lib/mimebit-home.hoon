/+  *test, home-lib=mimebit-home, view=mimebit-json
|%
++  at  ~2026.12.13..12.00.00
++  h  ~(. home-lib [~nec at])
++  tip  (frond:enjs:format 'kind' s+'rule')
++  kind
  |=  j=json
  ^-  @t
  ?.  ?=(%o -.j)  ''
  =/  k  (~(gut by p.j) 'kind' ~)
  ?:(?=([%s @] k) p.k '')
++  radio
  |=  [index=@ud key=@ud]
  ^-  (map @t @t)
  (malt ~[['kind' 'radio'] ['day' (digits:view today:h)] ['cursor' (digits:view index)] ['program' (digits:view key)]])
++  rumor
  |=  timestamp=@ud
  ^-  (map @t @t)
  (malt ~[['kind' 'rumor'] ['day' (digits:view today:h)] ['timestamp' (digits:view timestamp)]])
++  test-home-priority
  =/  high=(list @t)  ~['notice' 'new-rule' 'verse' 'none']
  =/  protected
    |=  k=@t
    =/  j  (frond:enjs:format 'kind' s+k)
    &(=(j (offer:h j 0 at ~ &)) =(j (offer:h j 2 at ~ &)))
  (expect-eq !>(&) !>((levy high protected)))
++  test-home-slots
  =/  picks  (turn (gulf 0 15) |=(n=@ud (kind (offer:h tip n at ~ &))))
  =/  count  |=(k=@t (lent (skim picks |=(t=@t =(t k)))))
  (expect-eq !>([2 1 13]) !>([(count 'radio') (count 'rumor') (count 'rule')]))
++  test-home-no-rumors
  =/  off  (need (update:h %home-rumors (malt ~[['value' 'off']]) ~))
  =/  on  (need (update:h %home-rumors (malt ~[['value' 'on']]) off))
  =/  result  (update:h %seen-opening (rumor seconds:h) off)
  (expect-eq !>([tip tip 'rumor' ~]) !>([(offer:h tip 2 at ~ |) (offer:h tip 2 at off &) (kind (offer:h tip 2 at on &)) result]))
++  test-home-radio-idempotent
  =/  a  (radio 0 0)
  =/  m  (need (update:h %seen-opening a ~))
  =/  h2  ~(. home-lib [~nec (add at ~d1)])
  =/  same  (update:h %seen-opening (radio 1 0) m)
  =/  stale  (update:h2 %seen-opening a m)
  %-  expect-eq
  :-  !>([1 ~ ~ ~ tip 'radio' 'rumor'])
  !>([(read-mark:h m %radio-index) (update:h %seen-opening a m) same stale (offer:h tip 0 at m &) (kind (offer:h2 tip 1 at m &)) (kind (offer:h tip 2 at m &))])
++  test-home-next-program
  =/  m  (malt `(list [@tas @ud])`~[[%radio-index 29] [%gallery 42]])
  =/  done  (need (update:h %seen-opening (radio 29 48) m))
  %-  expect-eq
  :-  !>([30 48 42 ~ ~ ~])
  !>([(read-mark:h done %radio-index) (read-mark:h done %radio-key) (read-mark:h done %gallery) (update:h %seen-opening (radio 29 49) m) (update:h %seen-opening (radio 29 0) m) (update:h %seen-opening (radio 28 0) m)])
++  test-home-rumor-freshness
  =/  m  (need (update:h %seen-opening (rumor seconds:h) ~))
  =/  same  (update:h %seen-opening (rumor seconds:h) m)
  =/  future  (update:h %seen-opening (rumor +(seconds:h)) ~)
  =/  old  (update:h %seen-opening (rumor (sub seconds:h 1.209.601)) ~)
  %-  expect-eq
  :-  !>([tip 'radio' seconds:h ~ ~ ~])
  !>([(offer:h tip 2 at m &) (kind (offer:h tip 0 at m &)) (read-mark:h m %rumor-time) same future old])
++  test-home-ack-malformed
  =/  bad  (~(put by (radio 0 0)) 'cursor' '0bad')
  (expect-eq !>([~ ~ ~]) !>([(update:h %seen-opening bad ~) (update:h %home-rumors ~ ~) (update:h %seen-opening ~ ~)]))
++  test-home-returning
  =/  m  (need (update:h %seen-opening (radio 0 0) ~))
  =/  early  ~(. home-lib [~nec (add at ~d13)])
  =/  late  ~(. home-lib [~nec (add at ~d14)])
  =/  flag
    |=  j=json
    ?>  ?=(%o -.j)
    (~(gut by p.j) 'returning' ~)
  %-  expect-eq
  :-  !>([b+| b+| b+&])
  !>([(flag (offer:h tip 1 at ~ &)) (flag (offer:early tip 1 at m &)) (flag (offer:late tip 1 at m &))])
++  test-home-rumor-next-day
  =/  m  (need (update:h %seen-opening (rumor seconds:h) ~))
  =/  tomorrow  ~(. home-lib [~nec (add at ~d1)])
  =/  newer  (~(put by (rumor +(seconds:h))) 'day' (digits:view today:tomorrow))
  =/  old  (~(put by newer) 'timestamp' (digits:view seconds:h))
  =/  next  (need (update:tomorrow %seen-opening newer m))
  %-  expect-eq
  :-  !>([~ +(seconds:h) 0])
  !>([(update:tomorrow %seen-opening old m) (read-mark:h next %rumor-time) (read-mark:h next %radio-index)])
++  test-home-radio-later-sets
  =/  m  (malt `(list [@tas @ud])`~[[%radio-index 59] [%radio-key 4]])
  =/  done  (need (update:h %seen-opening (radio 59 49) m))
  %-  expect-eq
  :-  !>([60 49 ~ ~])
  !>([(read-mark:h done %radio-index) (read-mark:h done %radio-key) (update:h %seen-opening (radio 59 48) m) (update:h %seen-opening (radio 59 97) m)])
--
