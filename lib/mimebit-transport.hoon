/-  mb=mimebit, gm=mimebit-game, ft=fleet
/+  combat=mimebit-game, rules=mimebit, score=mimebit-score, world=mimebit-world
|_  [our=@p now=@da eny=@]
+$  card  card:agent:gall
+$  transition  [cards=(list card) stats=powers:mb g=game:gm]
::  What duels and profiles need from outside the game state.
+$  context  [f=fleet:ft born=@da]
++  local  ~(. world [our now])
++  send
  |=  [who=@p act=peer-action:gm]
  ^-  card
  =/  tag=@tas  -.act
  =/  ref=@ux
    ?-  act
      [%profile-request *]  request.act
      [%profile-answer *]   request.act
      [%apps-report *]      `@ux`day.act
      [%fleet-ask *]        `@ux`nonce.act
      [%fleet-subs *]       `@ux`nonce.act
      *                     id.act
    ==
  [%pass /game/peer/[tag]/(scot %p who)/(scot %ux ref) %agent [who %mimebit] %poke %mimebit-peer !>(act)]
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
      =/  own  (secret:combat our id.d now eny stats)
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
    [%notice *]
      ?^  value.act
        ?>  &((lte (met 3 text.u.value.act) 500) (gth until.u.value.act now) (lte until.u.value.act (add now ~d30)))
        [~ stats g(notice value.act)]
      [~ stats g(notice ~)]
    [%rule-put *]  [~ stats (set-rule:score value.act g)]
    [%seen-rule *]  [~ stats ?:(=(`id.act announced.g) g(announced ~) g)]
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
      =/  own  (secret:combat our id.d now eny stats)
      =/  lock  (commit:combat our id.d own)
      =.  d  d(status %committing, own `own, lock `digest.act, until (add now exchange-life:combat))
      [~[(send who [%commit id.d lock])] stats (put:combat d g)]
    [%commit *]
      =/  d  (find-duel who id.act g)
      ?.  &(!=(challenger.d our) =(%committing (status:combat now d)) ?=(~ lock.d))  [~ stats g]
      ?>  (lte (met 3 digest.act) 32)
      =/  own  (need own.d)
      [~[(send who [%reveal id.d stats.own salt.own |((~(has by members.f.context) who) (kin:combat our who))])] stats (put:combat d(lock `digest.act) g)]
    [%reveal *]
      =/  d  (find-duel who id.act g)
      ?.  =(%committing (status:combat now d))  [~ stats g]
      =/  other=input:gm  [stats.act salt.act]
      =/  done  (after-reveal:combat our now d other practice.act g f.context)
      =/  own  (need own.d)
      =/  cards=(list card)
        ?:(=(challenger.d our) ~[(send who [%reveal id.d stats.own salt.own |((~(has by members.f.context) who) (kin:combat our who))])] ~)
      [cards (apply-awards:combat stats awards.-.done) (put:combat -.done +.done)]
    [%cancel *]
      =/  d  (find-duel who id.act g)
      ?.  =(%pending (status:combat now d))  [~ stats g]
      ?>  =(=(challenger.d who) =(%withdrawn reason.act))
      [~ stats (put:combat d(status reason.act) g)]
    [%profile-request *]
      ?>  (lte (met 3 request.act) 32)
      [~[(send who [%profile-answer request.act (make-profile:local stats g context)])] stats g]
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
    [%fleet-ask *]   [~ stats g]
    [%fleet-subs *]  [~ stats g]
  ==
++  find-duel
  |=  [who=@p id=@ux g=game:gm]
  ^-  duel:gm
  =/  d  (~(got by duels.g) id)
  ?>  =(who peer.d)
  d
++  failure
  |=  [tag=@tas who=@p ref=@ux g=game:gm]
  ^-  game:gm
  ?:  =(%profile-request tag)
    =/  p  (~(get by lookups.g) who)
    ?~  p  g
    ?.  &(=(request.u.p ref) =(%waiting status.u.p))  g
    g(lookups (~(put by lookups.g) who u.p(status %unavailable)))
  ?.  ?=(?(%invite %accept %commit %reveal) tag)  g
  =/  found  (~(get by duels.g) ref)
  ?~  found  g
  ?.  =(who peer.u.found)  g
  ?.  (active:combat now u.found)  g
  (put:combat u.found(status ?:(=(tag %invite) %unavailable %interrupted)) g)
++  daily-reports
  |=  [g=game:gm]
  ^-  [(list card) game:gm]
  =/  today  (day:rules now)
  ?.  (fresh-day:rules today reported.g)  [~ g]
  =.  g  (refresh-pals:local g)
  =/  apps  hits:local
  =/  cards
    %+  turn  ~(tap in pals.g)
    |=(who=@p (send who [%apps-report today apps]))
  [cards g(reported `today)]
--
