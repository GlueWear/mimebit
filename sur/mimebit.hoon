::  Mimebit measurement foundation. Counters stay local; no remote probes.
|%
+$  trait  ?(%strength %speed %guard %wisdom %cunning %endurance)
+$  powers
  $:  strength=@ud  speed=@ud  guard=@ud
      wisdom=@ud  cunning=@ud  endurance=@ud
  ==
+$  desk-status  [zest=term wic=*]
+$  peer-tag  [mode=term kind=term]
+$  publication  [ship=@p desk=term]
+$  publications  [kind=term entries=(set publication)]
+$  reading  [key=term available=? value=@ud]
+$  agent-check  [name=term available=? running=?]
+$  distribution  [desk=term available=? subscribers=@ud]
+$  keepalive
  [peer=@p rift=@ud life=@ud bone=@ud current=@ud next=@ud]
+$  snapshot
  $:  at=@da
      reads=@ud
      rows=(list reading)
      agents=(list agent-check)
      distributions=(list distribution)
      keepalive=(unit keepalive)
  ==
+$  state-0
  $:  %0
      born=@da
      =powers
      fed=(unit @ud)
      feeds=@ud
      last-day=(unit @ud)
      collections=@ud
      daily-days=@ud
      enabled=?
      next-wake=(unit @da)
      history=(list snapshot)
  ==

+$  greeting  [at=@da from=@p message=@t]
+$  pairing  [code=@uv until=@da]
+$  fleet-probe  [nonce=@uv until=@da]
+$  fleet-member
  $:  linked=@da
      last-ok=(unit @da)
      status=?(%unconfirmed %checking %ok %no-reply %rejected)
      checked=(unit @ud)
      next-allowed=@da
      probe=(unit fleet-probe)
  ==
::  .fleet and .pairings are retired; the fleet lives in sur/fleet.hoon now.
+$  social
  $:  hearing=?
      received=@ud
      greetings=(list greeting)
      fleet=(map @p fleet-member)
      pairings=(map @p pairing)
      log-second=@ud
      log-count=@ud
  ==
+$  state-1  [%1 core=state-0 =social]
::  Keep state-0/state-1 frozen so existing ships can migrate without loss.
+$  trigger  ?(%init %manual %daily %test %legacy)
+$  checkpoint
  [day=@ud at=@da schema=@ud trigger=trigger reads=@ud digest=@uv]
+$  journal
  [schema=@ud trigger=trigger days=(list checkpoint) verse-day=(unit @ud) wake-kind=?(%daily %test)]
+$  state-2  [%2 core=state-0 =social =journal]
+$  action
  $?  %collect
      %feed
      %pause
      %resume
      %noop
      %test-timer
      %hear-on
      %hear-off
      %verse-read
      %refresh-sources
      %fleet-code
      [%fleet-link code=@uv]
      [%fleet-check who=@p]
      [%fleet-forget who=@p]
      [%long-hi message=@t]
      [%send-hi who=@p message=@t]
  ==
--
