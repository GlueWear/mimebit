/-  mb=mimebit, gm=mimebit-game, ft=fleet
/+  combat=mimebit-game, rules=mimebit, score=mimebit-score, world=mimebit-world
|_  [our=@p now=@da eny=@]
+$  card  card:agent:gall
+$  transition  [cards=(list card) stats=powers:mb g=game:gm]
::  What duels and profiles need from outside the game state.
::  .ranks: both birth certificates, set when a reveal arrives.
+$  context  [f=fleet:ft born=@da ranks=(unit [mine=rank:gm peer=rank:gm])]
++  local  ~(. world [our now])
::  One wire per message kind and ship, so each gets one Ames flow. Gall
::  never closes a poke's flow, so a wire made new per message leaves a
::  flow behind for every message sent.
++  send
  |=  [who=@p act=peer-action:gm]
  ^-  card
  [%pass /game/peer/[-.act]/(scot %p who) %agent [who %mimebit] %poke %mimebit-peer !>(act)]
++  owner
  |=  [act=owner-action:gm stats=powers:mb g=game:gm =context]
  ^-  transition
  ?-  act
    [%challenge *]
      =/  who  ship.act
      ?>  (valid-ship:local who)
      ?>  (admit:combat now who g)
      =/  id  (duel-id:combat our who now eny)
      =/  d  (invited:combat id who our now)
      [~[(send who [%invite id version:combat now])] stats (keep:combat now d g)]
    [%accept *]
      =/  d  (~(got by duels.g) id.act)
      ?>  &(!=(challenger.d our) =(%pending (status:combat now d)))
      =/  own  (secret:combat our id.d now eny)
      =/  lock  (commit:combat our id.d own)
      =.  d  d(own `own, status %committing, until (add now exchange-life:combat))
      [~[(send peer.d [%accept id.d version:combat lock])] stats (put:combat d g)]
    [%decline *]
      =/  d  (~(got by duels.g) id.act)
      ?>  &(!=(challenger.d our) =(%pending (status:combat now d)))
      [~[(send peer.d [%cancel id.d %declined])] stats (put:combat d(status %declined) g)]
    [%withdraw *]
      =/  d  (~(got by duels.g) id.act)
      ?>  &(=(challenger.d our) =(%pending (status:combat now d)))
      [~[(send peer.d [%cancel id.d %withdrawn])] stats (put:combat d(status %withdrawn) g)]
    [%lookup *]
      =/  req  (hash:combat [%mimebit-lookup our ship.act now eny])
      =.  g  (ask:local ship.act req g)
      [~[(send ship.act [%profile-request req])] stats g]
  ==
++  peer
  |=  [who=@p act=peer-action:gm stats=powers:mb g=game:gm =context]
  ^-  transition
  ?>  (valid-ship:local who)
  ?-  act
    [%invite *]
      ?:  (~(has by duels.g) id.act)  [~ stats g]
      ?>  (lte (met 3 id.act) 32)
      ?>  &((lte sent.act (add now ~m5)) (gth (add sent.act invite-life:combat) now))
      ?>  (admit:combat now who g)
      =/  d  (invited:combat id.act who who sent.act)
      ?.  =(version.act version:combat)
        [~[(send who [%cancel id.act %incompatible])] stats (keep:combat now d(status %incompatible) g)]
      [~ stats (keep:combat now d g)]
    [%accept *]
      =/  d  (find-duel who id.act g)
      ?.  &(=(challenger.d our) =(%pending (status:combat now d)))  [~ stats g]
      ?.  =(version.act version:combat)
        [~ stats (put:combat d(status %incompatible) g)]
      ?>  (lte (met 3 digest.act) 32)
      =/  own  (secret:combat our id.d now eny)
      =/  lock  (commit:combat our id.d own)
      =.  d  d(status %committing, own `own, lock `digest.act, until (add now exchange-life:combat))
      [~[(send who [%commit id.d lock])] stats (put:combat d g)]
    [%commit *]
      =/  d  (find-duel who id.act g)
      ?.  &(!=(challenger.d our) =(%committing (status:combat now d)) ?=(~ lock.d))  [~ stats g]
      ?>  (lte (met 3 digest.act) 32)
      =/  own  (need own.d)
      [~[(send who [%reveal id.d own |((~(has by members.f.context) who) (kin:combat our who))])] stats (put:combat d(lock `digest.act) g)]
    [%reveal *]
      =/  d  (find-duel who id.act g)
      ?.  =(%committing (status:combat now d))  [~ stats g]
      =/  done  (after-reveal:combat our now d salt.act practice.act g f.context (need ranks.context))
      =/  own  (need own.d)
      =/  cards=(list card)
        ?:(=(challenger.d our) ~[(send who [%reveal id.d own |((~(has by members.f.context) who) (kin:combat our who))])] ~)
      [cards (apply-awards:combat stats awards.-.done) (put:combat -.done +.done)]
    [%cancel *]
      =/  d  (find-duel who id.act g)
      ?.  =(%pending (status:combat now d))  [~ stats g]
      ?>  =(=(challenger.d who) =(%withdrawn reason.act))
      [~ stats (put:combat d(status reason.act) g)]
    [%profile-request *]
      ?>  (lte (met 3 request.act) 32)
      [~[(send who [%profile-answer request.act (make-profile:local stats g f.context born.context)])] stats g]
    [%profile-answer *]
      [~ stats (accept-profile:local who request.act value.act g)]
    [%apps-report *]
      =/  next  (accept-report:local who day.act apps.act g)
      ::  A pal's list we had not seen today: send ours back, so a pal that
      ::  missed it (say, mid-upgrade) has it now, not tomorrow.
      ?:  =((~(get by reports.next) who) (~(get by reports.g) who))  [~ stats next]
      ?.  =(reported.g `(day:rules now))  [~ stats next]
      [~[(send who [%apps-report (day:rules now) hits:local])] stats next]
    ::  The agent answers these; they need the fleet and the namespace.
    [%groups-report *]  [~ stats g]
    [%notes-report *]   [~ stats g]
    [%fleet-ask *]   [~ stats g]
    [%fleet-subs *]  [~ stats g]
  ==
++  find-duel
  |=  [who=@p id=@ux g=game:gm]
  ^-  duel:gm
  =/  d  (~(got by duels.g) id)
  ?>  =(who peer.d)
  d
::  A refused message. The wire names the kind and ship, not the duel:
::  at most one duel per ship is open, and each kind is sent at one stage.
++  failure
  |=  [tag=@tas who=@p g=game:gm]
  ^-  game:gm
  ?:  =(%profile-request tag)
    =/  p  (~(get by lookups.g) who)
    ?~  p  g
    ?.  =(%waiting status.u.p)  g
    g(lookups (~(put by lookups.g) who u.p(status %unavailable)))
  ?.  ?=(?(%invite %accept %commit %reveal) tag)  g
  =/  open
    %+  skim  ~(val by duels.g)
    |=  d=duel:gm
    ?&  =(who peer.d)
        ?:  =(%invite tag)
          &(=(our challenger.d) =(%pending (status:combat now d)))
        =(%committing (status:combat now d))
    ==
  ?~  open  g
  (put:combat i.open(status ?:(=(tag %invite) %unavailable %interrupted)) g)
::  .skip: pals out of reach today (see +away in mimebit-diag).
++  daily-reports
  |=  [skip=(set @p) g=game:gm]
  ^-  [(list card) game:gm]
  =/  today  (day:rules now)
  ?.  (fresh-day:rules today reported.g)  [~ g]
  =.  g  (refresh-pals:local g)
  =/  apps  hits:local
  =/  cards
    %+  turn  ~(tap in (~(dif in pals.g) skip))
    |=(who=@p (send who [%apps-report today apps]))
  [cards g(reported `today)]
--
