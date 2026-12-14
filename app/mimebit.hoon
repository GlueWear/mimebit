::  Mimebit game and private ship observations.
/-  mb=mimebit, gm=mimebit-game, ft=fleet
/+  default-agent, server, rules=mimebit, native=mimebit-collect, diag=mimebit-diag,
    view=mimebit-json, social-lib=mimebit-social, combat=mimebit-game,
    score=mimebit-score, transport=mimebit-transport, game-view=mimebit-game-json,
    world=mimebit-world, http-lib=mimebit-http, fleet-lib=fleet, observer=mimebit-observe
=>
|%
+$  card  card:agent:gall
++  fresh
  |=  now=@da
  ^-  state-0:mb
  [%0 now empty:rules ~ 0 ~ 0 0 & ~ ~]
++  hour-plan
  |=  [enabled=? current=(unit @da) now=@da]
  ^-  [(list card) (unit @da)]
  ?.  &(enabled ?=(~ current))  [~ current]
  =/  when  (top-hour:score now)
  [~[[%pass /hour %arvo %b %wait when]] `when]
::  0.4.0 kept fleet links in .social and descriptions in the game.
++  migrate-fleet
  |=  [old=social:mb notes=(map @p fleet-description-3:gm)]
  ^-  fleet:ft
  :_  ~
  %-  malt
  %+  turn  ~(tap by fleet.old)
  |=  [who=@p m=fleet-member:mb]
  ^-  [@p member:ft]
  =/  note  (~(get by notes) who)
  =/  label=@t
    ?~  note  ''
    =/  text=@t  ?:(=('' label.u.note) role.u.note label.u.note)
    ?:((valid-label:fleet-lib text) text '')
  =/  kind=kind:ft
    ?~  note  %other
    ?.  =(~ desks.u.note)  %distribution
    (fall ((soft kind:ft) role.u.note) %other)
  =/  open=(unit check:ft)
    ?~  probe.m  ~
    `[nonce.u.probe.m until.u.probe.m %hi | =(%no-reply status.m)]
  [who [linked.m kind label | status.m last-ok.m checked.m next-allowed.m open ~ ~]]
++  migrate-game
  |=  [our=@p old=game-3:gm]
  ^-  game:gm
  =/  g=game:gm
    :*  duels.old  collection.old  daily.old  settled.old  ledger.old
        held.old  heritage.old  retention.old  last-native.old  rated.old
        rated-day.old  rated-count.old
        ::  Cached remote profiles had the old public shape. Look them up again.
        ~  ~
        ::  App lists then had no install dates; pals send new ones.
        pals.old  ~  ~  rules.old  notice.old
        announced.old  sequences.old  calls.old  rumor-recent.old  dockets.old
        ~  ~  0  0
    ==
  =.  g
    %+  roll  ledger.old
    |=  [l=ledger:gm acc=_g]
    (credit:combat day.l (award-total:combat awards.l) acc)
  =/  done  (skim ~(val by duels.old) |=(d=duel:gm =(%completed status.d)))
  %=  g
    played     (lent done)
    victories  (lent (skim done |=(d=duel:gm ?~(result.d | =(`our winner.u.result.d)))))
  ==
::  +upgrade-game: from 0.11.x and before. A saved Dossier gets an unknown
::  total. Pals' app lists had no install dates, so they go, and ours is
::  sent again at load.
++  upgrade-game
  |=  old=game-10:gm
  ^-  game:gm
  =/  profiles=(map @p remote-profile:gm)
    %-  ~(run by profiles.old)
    |=  r=remote-profile-10:gm
    =*  v  value.r
    [at.r [phase.v met.v won.v display-name.v fleet.v born.v played.v victories.v week.v ~]]
  :*  duels.old  collection.old  daily.old  settled.old  ledger.old
      held.old  heritage.old  retention.old  last-native.old  rated.old
      rated-day.old  rated-count.old  profiles  lookups.old
      pals.old  ~  ~  rules.old  notice.old
      announced.old  sequences.old  calls.old  rumor-recent.old  dockets.old
      earned.old  weeks.old  played.old  victories.old
  ==
::  +ask-reach: ask fleet ships how many ships subscribe to what they publish.
::
::    Only one ask is ever open per ship. A ship without Mimebit holds the
::    request until Mimebit is installed, so asks never pile up there.
::
++  ask-reach
  |=  [our=@p now=@da eny=@uvJ whom=(list @p) f=fleet:ft reach=(map @p reach:gm)]
  ^-  [(list card) (map @p reach:gm)]
  %+  roll  whom
  |=  [who=@p cards=(list card) r=_reach]
  ?.  (~(has by members.f) who)  [cards r]
  =/  one  (~(gut by r) who *reach:gm)
  ?^  asked.one  [cards r]
  =/  n=@uv  (end [0 64] (sham [%fleet-ask our who now eny]))
  :-  [(send:~(. transport [our now eny]) who [%fleet-ask n]) cards]
  (~(put by r) who one(asked `[n now]))
::  +fight-note: tell Landscape someone wants to fight.
::
::    Sent as a plain noun: %hark's own mark turns it into an action, so
::    we don't carry Landscape's types.
::
++  fight-note
  |=  [our=@p now=@da eny=@uvJ desk=@tas who=@p id=@ux]
  ^-  (list card)
  ?.  .^(? %gu /(scot %p our)/hark/(scot %da now)/$)  ~
  =/  yarn
    :*  (end 7 (shas %mimebit-fight eny))
        [~ ~ desk /fight/(scot %ux id)]
        now
        ~[[%ship who] ' wants to fight your Mimebit']
        /apps/mimebit
        ~
    ==
  ~[[%pass /hark %agent [our %hark] %poke-as %hark-action %noun !>([%add-yarn & & yarn])]]
::  +with-watched: the owner's game view, plus the finished duels already seen.
++  with-watched
  |=  [j=json watched=(set @ux)]
  ^-  json
  ?.  ?=(%o -.j)  j
  o+(~(put by p.j) 'watched' a+(turn ~(tap in watched) |=(i=@ux s+(scot %ux i))))
++  reach-json
  |=  reach=(map @p reach:gm)
  ^-  json
  %-  pairs:enjs:format
  %+  turn  ~(tap by reach)
  |=  [who=@p r=reach:gm]
  :-  (scot %p who)
  %-  pairs:enjs:format
  :~  :-  'desks'
      :-  %a
      %+  turn  desks.r
      |=([d=@tas n=@ud] (pairs:enjs:format ~[desk+s+d subs+(numb:enjs:format n)]))
      ['at' ?~(at.r ~ s+(scot %da u.at.r))]
      ['asked' ?~(asked.r ~ s+(scot %da at.u.asked.r))]
  ==
--
=|  [state-0:mb extra=social:mb journal=journal:mb manual-until=(unit @da) play=game:gm hour-due=(unit @da) providers=(set @tas) pending-dockets=(map @tas @da) fleet=fleet:ft reach=(map @p reach:gm) meals=meals:gm watched=(set @ux) meter=meter:gm]
=*  state  -<
^-  agent:gall
|_  =bowl:gall
+*  this  .
    def   ~(. (default-agent this %|) bowl)
    net   ~(. transport [our.bowl now.bowl eny.bowl])
    api   ~(. game-view [our.bowl now.bowl])
    world-view  ~(. world [our.bowl now.bowl])
    http  ~(. http-lib [our.bowl now.bowl])
    obs   ~(. observer [our.bowl now.bowl ~(key by members.fleet)])
::
++  on-init
  ^-  (quip card _this)
  =.  state  (fresh now.bowl)
  =.  extra  fresh:social-lib
  =.  journal  fresh-journal:rules
  =.  play  (refresh-pals:world-view fresh:combat)
  =.  fleet  fresh:fleet-lib
  =/  collector  ~(. native [our.bowl now.bowl])
  =/  observed  collect:collector
  =/  recorded  (record:rules observed %init state journal)
  =.  state  -.recorded
  =.  journal  +.recorded
  ::  Tell pals our app list now, not at the first midnight.
  =^  cards  play  (daily-reports:net play)
  =^  scheduled  this  (on-poke %noun !>(%resume))
  :_  this
  %+  weld  :(weld (watches:obs providers wex.bowl) (tasks:obs &) cards scheduled)
  `(list card)`~[[%pass /eyre-bind %arvo %e %connect [~ /apps/mimebit] %mimebit] [%pass /greetings %arvo %d %logs `~]]
::
++  on-save  !>(`saved:gm`[%11 state extra journal play fleet reach meals watched meter])
::
++  on-load
  |=  old=vase
  ^-  (quip card _this)
  ?>  ?=(^ q.old)
  =/  current=(unit saved:gm)  ?:(=(%11 -.q.old) `!<(saved:gm old) ~)
  =/  nine=(unit saved-9:gm)
    ?:  =(%10 -.q.old)  `prior:!<(saved-10:gm old)
    ?:(=(%9 -.q.old) `!<(saved-9:gm old) ~)
  =.  meter  ?^(current meter.u.current ?~(nine *meter:gm meter.u.nine))
  =/  loaded=stage-8:gm
    ?^  current
      =*  c  u.current
      [%8 core.c social.c journal.c game.c fleet.c reach.c meals.c watched.c]
    =/  eight=(unit saved-8:gm)
      ?^  nine  `prior.u.nine
      ?:(=(%8 -.q.old) `!<(saved-8:gm old) ~)
    ?^  eight
      =*  e  u.eight
      [%8 core.e social.e journal.e (upgrade-game game.e) fleet.e reach.e meals.e watched.e]
    =/  seven=stage-7:gm
    ?:  =(%7 -.q.old)
      =/  s  !<(saved-7:gm old)
      [%7 core.s social.s journal.s (upgrade-game game.s) fleet.s reach.s]
    =/  six=stage-6:gm
    ?:  =(%0 -.q.old)
      =/  prior  !<(state-0:mb old)
      [%6 prior fresh:social-lib (migrate-journal:rules history.prior) fresh:combat fresh:fleet-lib ~]
    ?:  =(%1 -.q.old)
      =/  prior  !<(state-1:mb old)
      =/  moved  (migrate-fleet social.prior ~)
      [%6 core.prior social.prior(fleet ~, pairings ~) (migrate-journal:rules history.core.prior) fresh:combat moved ~]
    ?:  =(%2 -.q.old)
      =/  prior  !<(state-2:mb old)
      =/  moved  (migrate-fleet social.prior ~)
      [%6 core.prior social.prior(fleet ~, pairings ~) journal.prior fresh:combat moved ~]
    ?:  =(%3 -.q.old)
      =/  prior  !<(saved-3:gm old)
      :*  %6
          core.prior
          social.prior(fleet ~, pairings ~)
          journal.prior
          (migrate-game our.bowl game.prior)
          (migrate-fleet social.prior fleet.game.prior)
          ~
      ==
    ?:  =(%4 -.q.old)
      =/  prior  !<(saved-4:gm old)
      [%6 core.prior social.prior journal.prior (monday-weeks:combat (upgrade-game game.prior)) fleet.prior ~]
    ?:  =(%5 -.q.old)
      =/  prior  !<(saved-5:gm old)
      [%6 core.prior social.prior journal.prior (upgrade-game game.prior) fleet.prior ~]
    =/  s  !<(saved-6:gm old)
    [%6 core.s social.s journal.s (upgrade-game game.s) fleet.s reach.s]
    [%7 core.six social.six journal.six (rekey:combat our.bowl game.six) fleet.six reach.six]
  ::  Duels already finished count as seen, so the inbox starts empty.
  =/  done=(set @ux)
    %-  silt
    %+  murn  ~(tap by duels.game.seven)
    |=([id=@ux d=duel:gm] ?~(result.d ~ `id))
  =/  fed-day  fed.core.seven
  [%8 core.seven social.seven journal.seven game.seven fleet.seven reach.seven ?~(fed-day [0 0] [u.fed-day 1]) done]
  =.  state  core.loaded(history (scag 1 history.core.loaded))
  ::  Prototype states carried a placeholder hatch date.
  =?  born  (lth born ~2025.1.1)  now.bowl
  =.  extra  social.loaded
  =.  journal  journal.loaded
  =.  play  (refresh-pals:world-view game.loaded)
  =.  fleet  fleet.loaded
  =.  reach  reach.loaded
  =.  meals  meals.loaded
  =.  watched  watched.loaded
  =.  providers
    %-  silt
    %+  murn  ~(tap by wex.bowl)
    |=  [[=wire who=@p app=@tas] acked=? =path]
    ^-  (unit @tas)
    ?.  &(acked =(who our.bowl) ?=([%game %native @ ~] wire))  ~
    =/  key  i.t.t.wire
    ?.  (lien feeds:obs |=(f=feed:obs &(=(key key.f) =(app app.f) =(path path.f))))  ~
    `key
  =/  old-dockets=(list card)
    %+  murn  ~(tap by wex.bowl)
    |=  [[=wire who=@p app=@tas] *]
    ^-  (unit card)
    ::  Retire only our own legacy subscriptions on this ship.
    ?.  |(&(=(app %treaty) ?=([%game %docket *] wire)) &(=(who our.bowl) ?=([%game %activity @ ~] wire)))  ~
    `[%pass wire %agent [who app] %leave ~]
  =^  bootstrap  fleet  (restore:fleet-lib now.bowl fleet)
  =.  bootstrap
    :*  [%pass /eyre-bind %arvo %e %connect [~ /apps/mimebit] %mimebit]
        [%pass /greetings %arvo %d %logs ?:(hearing.extra `~ ~)]
        bootstrap
    ==
  =^  hourly  hour-due  (hour-plan enabled hour-due now.bowl)
  =.  bootstrap  :(weld bootstrap old-dockets (watches:obs providers wex.bowl) hourly)
  ?.  enabled  [bootstrap this]
  =.  bootstrap  (weld bootstrap (tasks:obs &))
  ::  Tell pals our app list if today's has not gone out (at once after an upgrade).
  =^  reports  play  (daily-reports:net play)
  =.  bootstrap  (weld bootstrap reports)
  =/  when=@da
    ?~  next-wake  (next-day:rules now.bowl)
    ?:  (gth u.next-wake now.bowl)  u.next-wake
    (add now.bowl ~s1)
  =/  cards=(list card)
    ?~  next-wake  ~
    ~[[%pass /daily %arvo %b %rest u.next-wake]]
  :_  this(next-wake `when)
  (weld bootstrap (weld cards `(list card)`~[[%pass /daily %arvo %b %wait when]]))
::
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  ?+  mark  (on-poke:def mark vase)
      %mimebit-peer
    =/  act  (need ((soft peer-action:gm) q.vase))
    ::  Counts only for desks we already publish. We can't tell which ship
    ::  keeps us (the link command only told them), and Mimebit only asks
    ::  its own fleet ships.
    ?:  ?=(%fleet-ask -.act)
      :_  this
      ~[(send:net src.bowl [%fleet-subs nonce.act served:~(. native [our.bowl now.bowl])])]
    ?:  ?=(%fleet-subs -.act)
      =/  one  (~(get by reach) src.bowl)
      ?.  ?&  (~(has by members.fleet) src.bowl)
              ?=(^ one)
              ?=(^ asked.u.one)
              =(nonce.act nonce.u.asked.u.one)
          ==
        `this
      =/  desks  (scag 16 (skim desks.act |=([d=@tas *] ((sane %tas) d))))
      `this(reach (~(put by reach) src.bowl [~ desks `now.bowl]))
    =/  update  (peer:net src.bowl act powers play [fleet born])
    ::  A new challenge, once: resends of the same invite stay quiet.
    =/  note=(list card)
      ?.  ?=(%invite -.act)  ~
      ?:  (~(has by duels.play) id.act)  ~
      =/  d  (~(get by duels.g.update) id.act)
      ?.  ?&(?=(^ d) =(%pending status.u.d) =(src.bowl challenger.u.d))  ~
      (fight-note our.bowl now.bowl eny.bowl q.byk.bowl src.bowl id.act)
    [(weld cards.update note) this(powers stats.update, play g.update)]
  ::
      %mimebit-owner
    ?>  =(src.bowl our.bowl)
    =/  act  (need ((soft owner-action:gm) q.vase))
    =/  update  (owner:net act powers play [fleet born])
    [cards.update this(powers stats.update, play g.update)]
  ::
      %noun
    ?:  ?=([%mimebit-sample @] q.vase)
      ?>  =(src.bowl our.bowl)
      ?.  enabled  `this
      =/  key=@tas  +.q.vase
      =/  res  (mole |.((sample:obs [play meter] key)))
      ?~  res  `this
      `this(play g.u.res, meter m.u.res)
    =/  act  (need (decode-action:rules q.vase))
    ::  The only action another ship may send: a fleet code it was given.
    ?:  ?=([%fleet-link *] act)
      =/  linked  (link:fleet-lib our.bowl src.bowl now.bowl code.act fleet)
      ?>  ?=(^ linked)
      =.  fleet  u.linked
      =^  cards  fleet  (check:fleet-lib our.bowl src.bowl now.bowl eny.bowl fleet)
      =^  asks  reach  (ask-reach our.bowl now.bowl eny.bowl ~[src.bowl] fleet reach)
      [(weld cards asks) this]
    ?:  ?=([%long-hi *] act)
      ?.  &(hearing.extra (valid-ship:world-view src.bowl) (valid-long:social-lib message.act))  `this
      ::  Keep back-to-back repeats from one sender out of the inbox.
      ?:  (lien greetings.extra |=(g=greeting:mb &(=(src.bowl from.g) (gth at.g (sub now.bowl ~s1)))))  `this
      `this(extra (remember:social-lib [now.bowl src.bowl message.act] extra), play ?:(&(enabled !(~(has by members.fleet) src.bowl)) (hello:score now.bowl src.bowl play) play))
    ?>  =(src.bowl our.bowl)
    ?-  act
        [%send-hi *]
      ?>  &((valid-ship:world-view who.act) (valid-long:social-lib message.act))
      :_  this
      ~[[%pass /greetings/send/(scot %p who.act) %agent [who.act %mimebit] %poke %noun !>([%long-hi message.act])]]
        %hear-on
      :_  this(extra extra(hearing &, log-count 0, log-second 0))
      ~[[%pass /greetings %arvo %d %logs `~]]
        %hear-off
      :_  this(extra extra(hearing |))
      ~[[%pass /greetings %arvo %d %logs ~]]
        %fleet-code
      =/  made  (new-code:fleet-lib our.bowl now.bowl eny.bowl fleet)
      `this(fleet +.made)
        [%fleet-check *]
      =^  cards  fleet  (check:fleet-lib our.bowl who.act now.bowl eny.bowl fleet)
      =^  asks  reach  (ask-reach our.bowl now.bowl eny.bowl ~[who.act] fleet reach)
      [(weld cards asks) this]
        [%fleet-forget *]
      =^  cards  fleet  (forget:fleet-lib who.act fleet)
      [cards this(reach (~(del by reach) who.act))]
        %verse-read
      ::  Old browsers still send this. Verse is credited only at settlement.
      `this
        %refresh-sources
      [(watches:obs providers wex.bowl) this]
        %noop  `this
        %collect
      ?:  ?~(manual-until | (gth u.manual-until now.bowl))  `this
      ::  One small control scalar throttles attempts even when data is unchanged.
      ::  It is deliberately outside on-save: reload may clear this UI throttle.
      =.  manual-until  `(add now.bowl ~m1)
      ::  Pals learn our app list at most once a day; a manual check can send
      ::  the first one before the daily run.
      =^  reports  play  (daily-reports:net play)
      ?:  (fresh-enough:rules now.bowl state journal)  [reports this]
      =/  collector  ~(. native [our.bowl now.bowl])
      =/  observed=snapshot:mb  collect:collector
      =/  result  (record:rules observed %manual state journal)
      [reports this(state -.result, journal +.result)]
    ::
        %feed
      ::  Feeding always works. The first three a day each earn a point,
      ::  every one going to the next trait in turn.
      =/  today  (day:rules now.bowl)
      =/  n  ?:(=(day.meals today) n.meals 0)
      ?:  (gte n meals-max:rules)  `this
      =.  play  (credit:combat today 1 play)
      =/  trait  (snag (mod feeds 6) traits:rules)
      `this(powers (gain:rules powers trait 1), fed `today, feeds +(feeds), meals [today +(n)])
    ::
        %pause
      =/  cards=(list card)
        ?~(next-wake ~ ~[[%pass /daily %arvo %b %rest u.next-wake]])
      =/  hours=(list card)
        ?~(hour-due ~ ~[[%pass /hour %arvo %b %rest u.hour-due]])
      [(weld cards hours) this(enabled |, next-wake ~, hour-due ~)]
    ::
        %resume
      ?:  &(enabled ?=(^ next-wake))  `this
      =/  when  (next-day:rules now.bowl)
      =.  enabled  &
      =^  hourly  hour-due  (hour-plan enabled hour-due now.bowl)
      [(weld hourly `(list card)`~[[%pass /daily %arvo %b %wait when]]) this(next-wake `when, journal journal(wake-kind %daily))]
    ::
        %test-timer
      ?>  enabled
      =/  when=@da  (add now.bowl ~s3)
      =/  cards=(list card)
        ?~  next-wake  ~
        ~[[%pass /daily %arvo %b %rest u.next-wake]]
      :_  this(next-wake `when, journal journal(wake-kind %test))
      (weld cards `(list card)`~[[%pass /daily %arvo %b %wait when]])
    ==
  ::
      %handle-http-request
    =+  !<([eyre-id=@ta =inbound-request:eyre] vase)
    ?.  authenticated.inbound-request
      :_  this
      %+  give-simple-payload:app:server  eyre-id
      (login-redirect:gen:server request.inbound-request)
    ?>  =(src.bowl our.bowl)
    =/  line=request-line:server
      (parse-request-line:server url.request.inbound-request)
    ?:  ?=([%apps %mimebit %api @ ~] site.line)
      =/  verb=@tas  i.t.t.t.site.line
      =/  args  (malt args.line)
      =/  respond  (json-response:http eyre-id)
      ?:  =(method.request.inbound-request 'GET')
        =/  reply  (game-read:http verb args powers play fleet born providers marks.meter)
        ?~  reply  [(respond 404 (error-json:http 'unknown endpoint or argument')) this]
        [(respond 200 ?:(=(%game verb) (with-watched u.reply watched) u.reply)) this]
      ?.  =(method.request.inbound-request 'POST')
        [(respond 405 (error-json:http 'method not allowed')) this]
      ?:  ?=(?(%seen-opening %home-rumors) verb)
        =/  next  (update:home:http verb args marks.meter)
        ?~  next  [(respond 409 (error-json:http 'stale or invalid home card')) this]
        :_  this(marks.meter u.next)
        (respond 200 (frond:enjs:format 'homeRumors' b+(enabled:home:http u.next)))
      ::  The owner has seen this finished duel played back.
      ?:  =(%watched verb)
        =/  id  (slaw %ux (~(gut by args) 'id' ''))
        ?~  id  [(respond 400 (error-json:http 'invalid duel')) this]
        ?.  (~(has by duels.play) u.id)  [(respond 404 (error-json:http 'no such duel')) this]
        =/  kept  (silt (skim ~(tap in watched) |=(i=@ux (~(has by duels.play) i))))
        [(respond 200 (frond:enjs:format 'ok' b+&)) this(watched (~(put in kept) u.id))]
      ?:  =(%fleet-describe verb)
        =/  parsed  (mole |.((fleet-describe:http args)))
        ?~  parsed  [(respond 400 (error-json:http 'invalid fleet description')) this]
        ?.  (~(has by members.fleet) ship.u.parsed)
          [(respond 404 (error-json:http 'not in your fleet')) this]
        =/  next  (mole |.((describe:fleet-lib ship.u.parsed kind.u.parsed label.u.parsed fleet)))
        ?~  next  [(respond 400 (error-json:http 'label too long or not plain text')) this]
        [(respond 200 (frond:enjs:format 'ok' b+&)) this(fleet u.next)]
      ?:  ?=(?(%app-info %install) verb)
        =/  wanted  (slaw %tas (~(gut by args) 'desk' ''))
        ?~  wanted  [(respond 400 (error-json:http 'invalid desk')) this]
        ::  from: a pal's fleet ship that serves the desk; else the %hits distributor
        =/  ref  (offered:world-view u.wanted (slaw %p (~(gut by args) 'from' '')) play)
        ?~  ref  [(respond 404 (error-json:http 'no known distributor for this app')) this]
        ?~  provider.u.ref  [(respond 409 (error-json:http 'distributor unavailable')) this]
        =/  who  u.provider.u.ref
        =/  d  remote.u.ref
        =/  desk  desk.u.ref
        ?:  =(%install verb)
          =/  confirmed  (slaw %p (~(gut by args) 'ship' ''))
          ?.  =([~ who] confirmed)  [(respond 400 (error-json:http 'confirm distributor')) this]
          =/  cached  (~(get by dockets.play) desk)
          ?~  cached  [(respond 409 (error-json:http 'verify the app card first')) this]
          ?.  &((gte at.u.cached (sub now.bowl ~d1)) =(ship.data.u.cached who) =(desk.data.u.cached d))
            [(respond 409 (error-json:http 'app card is stale')) this]
          ?:  (~(has in desks:world-view) desk)
            [(respond 409 (error-json:http 'desk is already installed')) this]
          =/  route  [%pass /game/install/[desk] %agent [our.bowl %hood] %poke %kiln-install !>([desk who d])]
          [(snoc (respond 202 (frond:enjs:format 'queued' b+&)) route) this]
        =/  pending  (~(get by pending-dockets) desk)
        ?:  |(?=(^ pending) (gte ~(wyt by pending-dockets) 8))
          [(respond 409 (error-json:http 'app lookup is already pending or busy')) this]
        =/  until  (add now.bowl ~m1)
        =/  wire  /game/docket/[desk]/(scot %p who)/[d]/(scot %da until)
        =/  cards=(list card)
          :~  [%pass wire %agent [who %treaty] %watch /treaty/(scot %p who)/[d]]
              [%pass wire %arvo %b %wait until]
          ==
        :_  this(pending-dockets (~(put by pending-dockets) desk until))
        (weld (respond 202 (frond:enjs:format 'queued' b+&)) cards)
      =/  parsed  (mole |.((game-action:http verb args)))
      ?~  parsed  [(respond 400 (error-json:http 'invalid action arguments')) this]
      =/  result  (mole |.((owner:net u.parsed powers play [fleet born])))
      ?~  result  [(respond 409 (error-json:http 'action unavailable in current state')) this]
      [(weld (respond 200 (frond:enjs:format 'ok' b+&)) cards.u.result) this(powers stats.u.result, play g.u.result)]
    ::  Breach one of our moons: hood bumps its rift, and every ship
    ::  drops what it held for the moon. It must boot fresh after.
    ?:  ?&  =(method.request.inbound-request 'POST')
            ?=([%apps %mimebit %moon-breach ~] site.line)
        ==
      =/  reply  |=(code=@ud (give-simple-payload:app:server eyre-id [[code ~] ~]))
      =/  who  (slaw %p (~(gut by (malt args.line)) 'ship' ''))
      ?~  who  [(reply 400) this]
      ?.  &(=(%earl (clan:title u.who)) =(our.bowl (end 5 u.who)))  [(reply 400) this]
      :_  this
      :_  (reply 204)
      [%pass /moon-breach/(scot %p u.who) %agent [our.bowl %hood] %poke %helm-moon-breach !>(u.who)]
    ?:  =(method.request.inbound-request 'POST')
      =/  act=(unit action:mb)
        ?+  site.line  ~
          [%apps %mimebit %hear-on ~]     `%hear-on
          [%apps %mimebit %hear-off ~]    `%hear-off
          [%apps %mimebit %fleet-code ~]  `%fleet-code
          [%apps %mimebit mode=?(%fleet-check %fleet-forget) ~]
        =/  value  (~(get by (malt args.line)) 'ship')
        ?~  value  ~
        =/  who  (slaw %p u.value)
        ?~  who  ~
        ?-  i.t.t.site.line
          %fleet-check   `[%fleet-check u.who]
          %fleet-forget  `[%fleet-forget u.who]
        ==
          [%apps %mimebit %collect ~]     `%collect
          [%apps %mimebit %feed ~]        `%feed
          [%apps %mimebit %verse-read ~]  `%verse-read
          [%apps %mimebit %refresh-sources ~]  `%refresh-sources
          [%apps %mimebit %pause ~]       `%pause
          [%apps %mimebit %resume ~]      `%resume
          [%apps %mimebit %test-timer ~]  `%test-timer
        ==
      ?~  act
        :_  this
        %+  give-simple-payload:app:server  eyre-id
        [[404 ~] ~]
      =^  cards  this  (on-poke %noun !>(u.act))
      :-  (weld cards (give-simple-payload:app:server eyre-id [[204 ~] ~]))
      this
    ::  The client bundle: plain names under /lib/mimebit/static with four
    ::  known extensions. Versioned URLs (?v=hash) never change, so cache them.
    ?:  ?&  =(method.request.inbound-request 'GET')
            ?=([%apps %mimebit %static @ ~] site.line)
            ?=([~ ?(%js %css %woff2 %txt)] ext.line)
        ==
      =/  name=@ta  i.t.t.t.site.line
      =/  ext=@ta  (need ext.line)
      =/  safe=?
        ?&  (lte (met 3 name) 40)
            !=(0 (met 3 name))
            (levy (trip name) |=(c=@t |(&((gte c 'a') (lte c 'z')) &((gte c '0') (lte c '9')) =(c '-'))))
        ==
      =/  file=path
        [(scot %p our.bowl) q.byk.bowl (scot %da now.bowl) %lib %mimebit %static name ext ~]
      ?.  &(safe .^(? %cu file))
        :_  this
        %+  give-simple-payload:app:server  eyre-id
        [[404 ~] ~]
      =/  body=octs
        ?+  ext  (as-octs:mimes:html .^(@t %cx file))
          %woff2  .^(octs %cx file)
          %txt    (as-octs:mimes:html (of-wain:format .^(wain %cx file)))
        ==
      =/  kind=@t
        ?+  ext  'text/plain; charset=utf-8'
          %js     'text/javascript; charset=utf-8'
          %css    'text/css; charset=utf-8'
          %woff2  'font/woff2'
        ==
      =/  cache=@t
        ?:  (~(has by (malt args.line)) 'v')  'private, max-age=31536000, immutable'
        'private, max-age=300'
      :_  this
      %+  give-simple-payload:app:server  eyre-id
      :-  [200 ~[['content-type' kind] ['cache-control' cache] ['x-content-type-options' 'nosniff']]]
      `body
    ::  Only these bundled image paths are served; never arbitrary Clay paths.
    =/  asset=(unit [name=term ext=term kind=@t])
      ?+  [ext.line site.line]  ~
        [[~ %webp] [%apps %mimebit %background ~]]  `[%background %webp 'image/webp']
        [[~ %svg] [%apps %mimebit %icon ~]]         `[%icon %svg 'image/svg+xml']
      ==
    ?:  &(=(method.request.inbound-request 'GET') ?=(^ asset))
      =/  asset-path=path
        [(scot %p our.bowl) q.byk.bowl (scot %da now.bowl) %lib %mimebit name.u.asset ext.u.asset ~]
      =/  image=@  .^(@ %cx asset-path)
      ::  RIFF records the byte length; preserve WebP's trailing zero bytes.
      =/  bytes=octs
        ?:  =(%webp ext.u.asset)
          [(add 8 (cut 3 [4 4] image)) image]
        (as-octs:mimes:html image)
      :_  this
      %+  give-simple-payload:app:server  eyre-id
      :-  [200 ~[['content-type' kind.u.asset] ['cache-control' 'private, max-age=3600']]]
      `bytes
    ::  Accept a bookmarked launch URL with or without its final slash.
    ?.  &(=(method.request.inbound-request 'GET') ?=([%apps %mimebit ?(~ [%$ ~])] site.line))
      :_  this
      %+  give-simple-payload:app:server  eyre-id
      [[404 ~] ~]
    =/  html-path=path
      [(scot %p our.bowl) q.byk.bowl (scot %da now.bowl) /lib/mimebit/index/html]
    =/  page=@t  .^(@t %cx html-path)
    :_  this
    %+  give-simple-payload:app:server  eyre-id
    :-  [200 ~[['content-type' 'text/html; charset=utf-8'] ['cache-control' 'no-store']]]
    `(as-octs:mimes:html page)
  ==
::
++  on-watch
  |=  =path
  ^-  (quip card _this)
  ?+  path  (on-watch:def path)
    [%http-response *]  `this
  ::  One public answer for mimebit.com and other clients: the same
  ::  profile any ship gets with %profile-request, then a kick.
      [%public %v1 ~]
    :_  this
    :~  [%give %fact ~ %json !>((profile:api our.bowl (make-profile:world-view powers play fleet born)))]
        [%give %kick ~ ~]
    ==
  ==
::
++  on-peek
  |=  =path
  ^-  (unit (unit cage))
  ?>  =(src.bowl our.bowl)
  ?+  path  (on-peek:def path)
      [%x %state ~]
    =/  report  (full:view our.bowl now.bowl state extra journal)
    ?>  ?=(%o -.report)
    =/  fields  (~(put by p.report) 'manualCheckAfter' (date:view manual-until))
    =.  fields  (~(put by fields) 'creature' (creature:api our.bowl (phase:combat powers)))
    =.  fields  (~(put by fields) 'fleet' (owner-json:fleet-lib our.bowl now.bowl fleet))
    =.  fields  (~(put by fields) 'reach' (reach-json reach))
    =.  fields  (~(put by fields) 'fedCount' (numb:enjs:format ?:(=(day.meals (day:rules now.bowl)) n.meals 0)))
    =.  fields  (~(put by fields) 'mealsMax' (numb:enjs:format meals-max:rules))
    ``json+!>(o+fields)
      [%x %fleet ~]  ``json+!>((owner-json:fleet-lib our.bowl now.bowl fleet))
      [%x %game ~]  ``json+!>((with-watched (owner:api powers play) watched))
      [%x %public ~]  ``json+!>((profile:api our.bowl (make-profile:world-view powers play fleet born)))
      [%x %collection ~]  ``json+!>((collection:api play))
      [%x %rules ~]  ``json+!>(`json`a+(turn (all:score play) rule:api))
      [%x %apps ~]  ``json+!>((apps-report:http play))
  ::  System diagnostics, one section per peek (see lib/mimebit-diag).
      [%x %diag @ ~]
    =/  d  ~(. diag [our.bowl now.bowl])
    =/  today  (day:rules now.bowl)
    :^  ~  ~  %json
    !>  ^-  json
    ?+  i.t.t.path  ~|(%unknown-diag !!)
      %identity  identity:d
      %runtime   runtime:d
      %network   network:d
      %apps      apps:d
      %agents    agents:d
      %web       web:d
      %moons     moons:d
        %time
      =/  now-row  (~(get by daily.play) today)
      %^  timers:d  today  ?~(now-row 0 hours.u.now-row)
      (turn ledger.play |=(l=ledger:gm [day.l hours.l]))
    ==
  ==
::
++  on-arvo
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ?+  wire  (on-arvo:def wire sign-arvo)
      [%eyre-bind ~]
    [~ this]
  ::
      [%hour ~]
    ?.  ?=([%behn %wake *] sign-arvo)  `this
    =/  pending  hour-due
    ?~  pending  `this
    ?.  &(enabled (gte now.bowl u.pending))  `this
    ::  Credit only a slot that actually woke on time.
    =?  play  (lth now.bowl (add u.pending ~m5))  (hour:score u.pending play)
    =^  next  hour-due  (hour-plan enabled ~ now.bowl)
    ::  Reuse the hourly wake. Sample daily high-water counts before
    ::  midnight so today's deltas settle with today's live events.
    =/  daily  =(23 (mod (div now.bowl ~h1) 24))
    [:(weld next (tasks:obs |) ?:(daily (tasks:obs &) ~)) this]
  ::
      [%daily ~]
    ?>  ?=([%behn %wake *] sign-arvo)
    =/  due=?  ?~(next-wake | (gte now.bowl u.next-wake))
    ?.  &(enabled due)  `this
    ::  A wake set for midnight is the daily run, whatever a test left
    ::  in .wake-kind: a stale %test must never skip a day's settlement.
    =/  why=trigger:mb
      ?:  &(?=(^ next-wake) =(0 (mod u.next-wake ~d1)))  %daily
      wake-kind.journal
    =.  next-wake  ~
    =/  collector  ~(. native [our.bowl now.bowl])
    =/  observed=snapshot:mb  collect:collector
    =/  recorded  (record:rules observed why state journal)
    =.  state  -.recorded
    =.  journal  +.recorded
    =^  scheduled  this  (on-poke %noun !>(%resume))
    =/  cards=(list card)  ~
    =^  fleet-cards  fleet
      ?.(=(why %daily) [~ fleet] (daily:fleet-lib our.bowl now.bowl eny.bowl fleet))
    =^  asks  reach
      ?.  =(why %daily)  [~ reach]
      (ask-reach our.bowl now.bowl eny.bowl ~(tap in ~(key by members.fleet)) fleet reach)
    =.  fleet-cards  (weld fleet-cards asks)
    ?.  =(%daily why)  [(weld fleet-cards scheduled) this]
    =^  reports  play  (daily-reports:net play)
    =/  counts  (settle:fleet-lib (dec (day:rules now.bowl)) fleet)
    =/  moons=@ud  (fall (mole |.(moons-live:~(. diag [our.bowl now.bowl]))) 0)
    =/  result
      %:  complete:score
        now.bowl  observed  powers  journal
        [answered.counts published.counts moons]
        play  live:collector  heritage-found:world-view
      ==
    =.  powers  -.result
    =.  play  +.result
    [(weld (watches:obs providers wex.bowl) (weld reports (weld fleet-cards scheduled))) this]
  ::
      [%greetings ~]
    ?.  ?=([%dill %logs *] sign-arvo)  `this
    =/  [%dill %logs log=told:dill]  sign-arvo
    =/  outbound  (sent-hi:social-lib log)
    =?  play  &(enabled hearing.extra ?=(^ outbound) !=(u.outbound our.bowl) !(~(has by members.fleet) u.outbound))
      (hello-sent:score now.bowl u.outbound play)
    =/  before  received.extra
    =^  cards  extra  (observe:social-lib now.bowl log extra)
    ?.  (gth received.extra before)  [cards this]
    ?~  greetings.extra  [cards this]
    =/  who  from.i.greetings.extra
    =?  play  &(enabled !=(our.bowl who) !(~(has by members.fleet) who))  (hello:score now.bowl who play)
    [cards this]
  ::
      [%game %docket @ @ @ @ ~]
    ?.  ?=([%behn %wake *] sign-arvo)  `this
    =/  desk  i.t.t.wire
    =/  who  (slav %p i.t.t.t.wire)
    =/  until  (slav %da i.t.t.t.t.t.wire)
    ?.  =([~ until] (~(get by pending-dockets) desk))  `this
    [~[[%pass wire %agent [who %treaty] %leave ~]] this(pending-dockets (~(del by pending-dockets) desk))]
  ::
      [%fleet %timeout @ @ ~]
    ?.  ?=([%behn %wake *] sign-arvo)  `this
    =/  who  (slaw %p i.t.t.wire)
    =/  token  (slaw %uv i.t.t.t.wire)
    ?~  who  `this
    ?~  token  `this
    =^  cards  fleet  (timeout:fleet-lib u.who u.token now.bowl fleet)
    [cards this]
  ==
::
++  on-agent
  |=  [=wire =sign:agent:gall]
  ^-  (quip card _this)
  ?+  wire  (on-agent:def wire sign)
      [%greetings %send @ ~]
    ?.  ?=([%poke-ack ~] sign)  `this
    ?.  &(enabled hearing.extra !(~(has by members.fleet) src.bowl) =(`src.bowl (slaw %p i.t.t.wire)))  `this
    `this(play (hello-sent:score now.bowl src.bowl play))
      [%game %install @ ~]  `this
      [%hark ~]  `this
      [%moon-breach @ ~]  `this
      [%game %docket @ @ @ @ ~]
    =/  desk  i.t.t.wire
    =/  who  (slav %p i.t.t.t.wire)
    =/  remote  i.t.t.t.t.wire
    =/  until  (slav %da i.t.t.t.t.t.wire)
    ?.  &(=(who src.bowl) =([~ until] (~(get by pending-dockets) desk)))  `this
    ?:  ?=(%watch-ack -.sign)
      ?~  p.sign  `this
      [~[[%pass wire %arvo %b %rest until]] this(pending-dockets (~(del by pending-dockets) desk))]
    ?:  ?=(%kick -.sign)
      [~[[%pass wire %arvo %b %rest until]] this(pending-dockets (~(del by pending-dockets) desk))]
    ?.  ?=(%fact -.sign)  `this
    ?.  =(%treaty-0 p.cage.sign)  `this
    =/  result  ((soft app-docket:gm) q.q.cage.sign)
    =?  play  ?&(?=(^ result) =(who ship.u.result) =(remote desk.u.result) (lte now.bowl until))
      (fall (mole |.((cache-docket:world-view desk u.result play))) play)
    :_  this(pending-dockets (~(del by pending-dockets) desk))
    :~  [%pass wire %agent [who %treaty] %leave ~]
        [%pass wire %arvo %b %rest until]
    ==
  ::
      [%game %peer @ @ @ ~]
    ?.  ?=(%poke-ack -.sign)  `this
    ?~  p.sign  `this
    =/  who  (slaw %p i.t.t.t.wire)
    =/  ref  (slaw %ux i.t.t.t.t.wire)
    ?~  who  `this
    ?~  ref  `this
    ?.  =(src.bowl u.who)  `this
    ::  An older Mimebit refused the ask; ask again at the next check.
    =?  reach  &(=(%fleet-ask i.t.t.wire) (~(has by reach) u.who))
      (~(jab by reach) u.who |=(r=reach:gm r(asked ~)))
    `this(play (failure:net i.t.t.wire u.who u.ref play))
  ::
      [%game %activity @ ~]  `this
      [%game %sample @ ~]    `this
      [%game %native @ ~]
    ?.  =(src.bowl our.bowl)  `this
    =/  key  i.t.t.wire
    ?+  -.sign  `this
      %watch-ack
        ?~  p.sign  `this(providers (~(put in providers) key))
        `this(providers (~(del in providers) key))
      %kick  `this(providers (~(del in providers) key))
      %fact
        ?.  enabled  `this
        =/  res  (mole |.((fact:obs [play meter] key p.cage.sign q.q.cage.sign)))
        ?~  res  `this
        `this(play g.u.res, meter m.u.res)
    ==
  ::
      [%fleet %check @ @ ~]
    ?.  ?=(%poke-ack -.sign)  `this
    =/  who  (slaw %p i.t.t.wire)
    =/  token  (slaw %uv i.t.t.t.wire)
    ?~  who  `this
    ?~  token  `this
    ?.  =(src.bowl u.who)  `this
    =^  cards  fleet  (hi-ack:fleet-lib u.who u.token now.bowl ?=(~ p.sign) fleet)
    [cards this]
  ::
      [%fleet %treaty @ @ ~]
    =/  who  (slaw %p i.t.t.wire)
    =/  token  (slaw %uv i.t.t.t.wire)
    ?~  who  `this
    ?~  token  `this
    ?.  =(src.bowl u.who)  `this
    =^  cards  fleet
      ?+  -.sign  [~ fleet]
        %watch-ack  (treaty-ack:fleet-lib u.who u.token now.bowl ?=(~ p.sign) fleet)
        %fact       (treaty-fact:fleet-lib u.who u.token now.bowl cage.sign fleet)
        %kick       (treaty-kick:fleet-lib u.who u.token now.bowl fleet)
      ==
    [cards this]
  ==
++  on-leave  on-leave:def
++  on-fail   on-fail:def
--
