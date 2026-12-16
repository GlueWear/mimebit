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
+$  social
  $:  hearing=?
      received=@ud
      greetings=(list greeting)
      log-second=@ud
      log-count=@ud
  ==
+$  trigger  ?(%init %manual %daily)
+$  checkpoint
  [day=@ud at=@da schema=@ud trigger=trigger reads=@ud digest=@uv]
+$  journal  [schema=@ud trigger=trigger days=(list checkpoint)]
+$  action
  $?  %collect
      %feed
      %hear-on
      %hear-off
      %refresh-sources
      %fleet-code
      [%fleet-link code=@uv]
      [%fleet-check who=@p]
      [%fleet-forget who=@p]
      [%long-hi message=@t]
      [%send-hi who=@p message=@t]
  ==
::
::  Frozen 0.13 shapes. Only on-load reads these.
+$  fleet-member-13
  $:  linked=@da
      last-ok=(unit @da)
      status=?(%unconfirmed %checking %ok %no-reply %rejected)
      checked=(unit @ud)
      next-allowed=@da
      probe=(unit [nonce=@uv until=@da])
  ==
+$  social-13
  $:  hearing=?
      received=@ud
      greetings=(list greeting)
      fleet=(map @p fleet-member-13)
      pairings=(map @p [code=@uv until=@da])
      log-second=@ud
      log-count=@ud
  ==
+$  trigger-13  ?(%init %manual %daily %test %legacy)
+$  checkpoint-13
  [day=@ud at=@da schema=@ud trigger=trigger-13 reads=@ud digest=@uv]
+$  journal-13
  [schema=@ud trigger=trigger-13 days=(list checkpoint-13) verse-day=(unit @ud) wake-kind=?(%daily %test)]
--
