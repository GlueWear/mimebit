/-  br=mimebit-birth
/+  combat=mimebit-game
|_  cfg=policy:br
++  allowed
  |=  who=@p
  ^-  ?
  &((lte (met 3 who) 16) |(=(%live net.cfg) =(who issuer.cfg) (~(has in testers.cfg) who)))
++  player
  |=  who=@p
  &(!=(who issuer.cfg) (allowed who))
++  key-ok
  |=  k=@
  &(!=(0 k) (lte (met 3 k) 32))
++  pub
  |=  seed=@ux
  ^-  @ux
  (puck:ed:crypto seed)
++  key-for
  |=  [source=@p id=@ud number=@ud]
  ^-  (unit @ux)
  ?:  &((key-ok pin.cfg) =(source issuer.cfg) =(id kid.cfg))  `pin.cfg
  =/  old  (~(get by previous.cfg) [source id])
  ?~  old  ~
  ?.  &((key-ok pin.u.old) (lte number last.u.old))  ~
  `pin.u.old
++  birth-text
  |=  d=body:br
  (jam [%mimebit-birth-v2 d])
++  valid
  |=  [who=@p now=@da c=certificate:br]
  ^-  ?
  =*  d  data.c
  ?.  ?&  (player who)
          =(net.cfg net.d)
          =(who holder.d)
          (gth number.d 0)
          (lte (met 3 number.d) 6)
          (gth kind.d 0)
          (lte kind.d number.d)
          (lte (met 3 signature.c) 64)
          (gth at.d 0)
          (lte at.d now)
      ==
    |
  =/  key  (key-for issuer.d kid.d number.d)
  ?~  key  |
  =([~ &] (mole |.((veri:ed:crypto signature.c (birth-text d) u.key))))
++  registered
  |=  b=book:br
  ^-  (unit certificate:br)
  ?~  person.b  ~
  ?~  answer.u.person.b  ~
  answer.u.person.b
++  seed
  |=  [use=@tas who=@p eny=@]
  ^-  @ux
  ?>  !=(eny 0)
  (shax (jam [%mimebit-local-key-v1 net.cfg use who eny]))
++  enable
  |=  [our=@p eny=@ b=book:br]
  ^-  book:br
  ?>  =(our issuer.cfg)
  ?^  registry.b  b
  ::  Never silently recreate a lost issuer or continue another issuer's
  ::  serials from zero. A handover starts sealed until archive import.
  ?>  =(0 pin.cfg)
  =/  sec  (seed %issuer our eny)
  b(registry `[sec !=(~ previous.cfg) net.cfg 0 ~])
++  issue
  |=  [our=@p src=@p now=@da realm=realm:br id=@ud b=book:br]
  ^-  [answer=certificate:br next=book:br]
  ?>  &(=(our issuer.cfg) (player src) =(net.cfg realm) =(kid.cfg id))
  =/  office  (need registry.b)
  ?>  &(!sealed.office =(net.records.office net.cfg) (key-ok pin.cfg) =((pub secret.office) pin.cfg))
  =/  old  (~(get by entries.records.office) src)
  =/  n  +(last.records.office)
  =/  type  (galaxy:combat src)
  =/  k
    %-  lent
    %+  skim  ~(val by entries.records.office)
    |=(c=certificate:br =(type (galaxy:combat holder.data.c)))
  =/  d=body:br  [net.cfg our kid.cfg src n +(k) now]
  =/  c=certificate:br
    ?^  old  u.old
    [d (sign:ed:crypto (birth-text d) secret.office)]
  ?>  (valid src now c)
  ?^  old  [c b]
  =.  records.office  [net.cfg n (~(put by entries.records.office) src c)]
  [c b(registry `office)]
++  freeze
  |=  [our=@p b=book:br]
  ^-  book:br
  ?>  =(our issuer.cfg)
  =/  office  (need registry.b)
  b(registry `office(sealed &))
++  restore
  |=  [our=@p now=@da a=archive:br b=book:br]
  ^-  book:br
  ?>  &(=(our issuer.cfg) =(net.cfg net.a) !=(~ previous.cfg))
  =/  office  (need registry.b)
  ?>  &(sealed.office =(0 last.records.office) =((pub secret.office) pin.cfg))
  =/  cutoff  (roll ~(val by previous.cfg) |=([[pk=@ux n=@ud] top=@ud] (max top n)))
  ?>  &(=(cutoff last.a) =(last.a ~(wyt by entries.a)))
  =/  ids=(set @ud)
    %-  silt
    %+  turn  ~(tap by entries.a)
    |=  [who=@p c=certificate:br]
    ?>  &((valid who now c) (lte number.data.c last.a) (~(has by previous.cfg) [issuer.data.c kid.data.c]))
    number.data.c
  ?>  =(last.a ~(wyt in ids))
  b(registry `office(sealed |, records a))
++  request
  |=  [our=@p b=book:br force=?]
  ^-  [(list card:agent:gall) book:br]
  ?.  &((player our) (key-ok pin.cfg))  [~ b]
  ?^  (registered b)  [~ b]
  ?.  |(force ?=(~ person.b))  [~ b]
  =/  message=action:br  [%enroll-v1 net.cfg kid.cfg]
  :_  b(person `[%waiting ~])
  ~[[%pass /birth/request %agent [issuer.cfg %mimebit] %poke %noun !>(message)]]
++  receive
  |=  [our=@p src=@p now=@da c=certificate:br b=book:br]
  ^-  book:br
  ?>  &(=(src issuer.cfg) (valid our now c))
  =/  p  (need person.b)
  ?^  answer.p
    ?>  =(u.answer.p c)
    b
  b(person `[%ready `c])
++  failed
  |=  b=book:br
  ^-  book:br
  ?~  person.b  b
  ?^  answer.u.person.b  b
  b(status.u.person %failed)
--
