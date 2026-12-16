/-  br=mimebit-birth
|%
::  Staged test build. A zero pin disables registration and ALL automatic
::  enrollment traffic. On the issuer only, :mimebit %enable-registry
::  creates the key once. Copy the printed PUBLIC key into pin before
::  distributing to the testers. No private key belongs on this desk.
::  Going live: a new issuer key with an empty .previous, so test-era
::  birth numbers do not carry over.
++  config
  ^-  policy:br
  :*  %test
      ~siglup-narwet
      1
      0x5497.7b50.8d04.a172.ae01.1368.3aaf.f0b1.6ae2.f6d5.ed53.4f95.0c86.5fb6.c756.f996
      (silt ~[~mignes-magtel ~dolten-dilpun ~disden-talhes])
      ~
  ==
--
