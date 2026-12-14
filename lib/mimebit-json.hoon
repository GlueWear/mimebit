/-  mb=mimebit
/+  rules=mimebit
|%
++  digits
  |=  n=@ud
  ^-  @t
  (crip (skip (scow %ud n) |=(c=@t =(c '.'))))
++  number
  |=  n=@ud
  ^-  json
  n+(digits n)
++  date
  |=  d=(unit @da)
  ^-  json
  ?~(d ~ s+(scot %da u.d))
++  reading
  |=  r=reading:mb
  ^-  json
  %-  pairs:enjs:format
  :~  ['key' s+(scot %tas key.r)]
      ['available' b+available.r]
      ['value' (number value.r)]
  ==
++  snapshot
  |=  s=snapshot:mb
  ^-  json
  %-  pairs:enjs:format
  :~  ['at' s+(scot %da at.s)]
      ['reads' (number reads.s)]
      ['rows' a+(turn rows.s reading)]
      ['agents' a+(turn agents.s agent)]
      ['distributions' a+(turn distributions.s distribution)]
  ==
++  agent
  |=  a=agent-check:mb
  ^-  json
  %-  pairs:enjs:format
  :~  ['name' s+(scot %tas name.a)]
      ['available' b+available.a]
      ['running' b+running.a]
  ==
++  distribution
  |=  d=distribution:mb
  ^-  json
  %-  pairs:enjs:format
  :~  ['desk' s+(scot %tas desk.d)]
      ['available' b+available.d]
      ['subscribers' (number subscribers.d)]
  ==
++  state
  |=  [our=@p now=@da s=state-0:mb]
  ^-  json
  =/  powers=(list json)
    %+  turn  traits:rules
    |=  t=trait:mb
    =/  xp  (value:rules powers.s t)
    =/  p  (progress:rules xp)
    %-  pairs:enjs:format
    :~  ['trait' s+(scot %tas t)]
        ['xp' s+(digits xp)]
        ['level' s+(digits level.p)]
        ['points' (number points.p)]
    ==
  %-  pairs:enjs:format
  :~  ['ship' s+(scot %p our)]
      ['version' s+'0.1.0']
      ['auditMode' b+|]
      ['powers' a+powers]
      ['fedToday' b+?~(fed.s | =(u.fed.s (day:rules now)))]
      ['feeds' (number feeds.s)]
      ['collections' (number collections.s)]
      ['dailyDays' (number daily-days.s)]
      ['enabled' b+enabled.s]
      ['nextWake' (date next-wake.s)]
      ['latest' ?~(history.s ~ (snapshot i.history.s))]
      ['budget' (pairs:enjs:format ~[['maxReads' (number 28)] ['maxSnapshots' (number 1)] ['maxDailyCheckpoints' (number 14)] ['manualCooldownSeconds' (number 60)] ['maxDistributionDesks' (number 8)] ['outboundPeerRequests' (number 0)]])]
  ==

++  greeting
  |=  g=greeting:mb
  ^-  json
  (pairs:enjs:format ~[['at' s+(scot %da at.g)] ['from' s+(scot %p from.g)] ['message' s+message.g]])
++  social
  |=  [our=@p now=@da s=social:mb]
  ^-  json
  %-  pairs:enjs:format
  :~  ['hearing' b+hearing.s]
      ['received' (number received.s)]
      ['greetings' a+(turn greetings.s greeting)]
      ['maxGreetings' (number 32)]
      ['observationRewards' b+&]
  ==
++  checkpoint
  |=  c=checkpoint:mb
  ^-  json
  %-  pairs:enjs:format
  :~  ['day' (number day.c)]
      ['at' s+(scot %da at.c)]
      ['schema' (number schema.c)]
      ['trigger' s+(scot %tas trigger.c)]
      ['reads' (number reads.c)]
      ['digest' s+(scot %uv digest.c)]
  ==
++  full
  |=  [our=@p now=@da s=state-0:mb extra=social:mb j=journal:mb]
  ^-  json
  =/  base  (state our now s)
  ?>  ?=(%o -.base)
  =/  fields  (~(put by p.base) 'version' s+'0.11.0')
  =.  fields  (~(put by fields) 'social' (social our now extra))
  =.  fields  (~(put by fields) 'collectorSchema' (number schema.j))
  =.  fields  (~(put by fields) 'lastTrigger' s+(scot %tas trigger.j))
  =.  fields  (~(put by fields) 'dailyCheckpoints' a+(turn days.j checkpoint))
  =.  fields  (~(put by fields) 'verseReadToday' b+?~(verse-day.j | =((day:rules now) u.verse-day.j)))
  =.  fields  (~(put by fields) 'wakeKind' s+wake-kind.j)
  o+fields
--
