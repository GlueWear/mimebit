::  Greetings seen in the Terminal. Fleet links moved to lib/fleet.hoon.
/-  mb=mimebit
/+  rules=mimebit
|%
+$  card  card:agent:gall
++  fresh
  ^-  social:mb
  [& 0 ~ ~ ~ 0 0]
++  parse-hi
  |=  [now=@da text=tape]
  ^-  (unit greeting:mb)
  ?.  =("< " (scag 2 text))  ~
  =/  short  (scag 257 text)
  ?:  (gth (lent short) 256)  ~
  ?.  =("< " (scag 2 short))  ~
  =/  tail  (slag 2 short)
  =/  colon  (find ": " tail)
  ?~  colon  ~
  =/  from  (slaw %p (crip (scag u.colon tail)))
  ?~  from  ~
  =/  message=tape  (slag (add 2 u.colon) tail)
  ?:  (lien message |=(c=@t (lth c 32)))  ~
  ::  Hood prints atom transfers with this prefix too; do not call them greetings.
  ?:  =("atom: " (scag 6 message))  ~
  ?:  =("mimebit fleet availability check" message)  ~
  `[now u.from (crip message)]
++  sent-hi
  |=  log=told:dill
  ^-  (unit @p)
  ?.  ?=(%text -.log)  ~
  ?.  =("hi " (scag 3 p.log))  ~
  =/  text  (scag 81 p.log)
  ?:  (gth (lent text) 80)  ~
  =/  trail  (find " successful" text)
  ?~  trail  ~
  ?.  (gth u.trail 3)  ~
  ?.  =(" successful" (slag u.trail text))  ~
  (slaw %p (crip (scag (sub u.trail 3) (slag 3 text))))
++  valid-long
  |=  message=@t
  =/  bytes  (met 3 message)
  &((gth bytes 100) (lte bytes 1.024) (levy (trip message) |=(c=@t &((gte c 32) !=(c 127)))))
++  remember
  |=  [g=greeting:mb s=social:mb]
  s(received +(received.s), greetings (scag 32 `(list greeting:mb)`[g greetings.s]))
++  observe
  |=  [now=@da log=told:dill s=social:mb]
  ^-  (quip card social:mb)
  ?.  hearing.s  [~ s]
  ::  Unrelated output must not mutate Mimebit's saved state.
  ?.  ?=(%text -.log)  [~ s]
  =/  parsed  (parse-hi now p.log)
  ?~  parsed  [~ s]
  =/  second=@ud  (div now ~s1)
  =/  count=@ud  ?:(=(second log-second.s) +(log-count.s) 1)
  ::  Stop if verbose logging creates a feedback burst. Never print from this arm.
  ?:  (gth count 64)
    [~[[%pass /greetings %arvo %d %logs ~]] s(hearing |, log-second second, log-count count)]
  =.  s  s(log-second second, log-count count)
  [~ (remember u.parsed s)]
--
