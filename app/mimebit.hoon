::  Mimebit game and private ship observations.
/-  mb=mimebit, gm=mimebit-game, ft=fleet, br=mimebit-birth
/+  default-agent, server, rules=mimebit, native=mimebit-collect, diag=mimebit-diag,
    view=mimebit-json, social-lib=mimebit-social, combat=mimebit-game,
    score=mimebit-score, transport=mimebit-transport, game-view=mimebit-game-json,
    world=mimebit-world, http-lib=mimebit-http, fleet-lib=fleet, observer=mimebit-observe,
    deployment=mimebit-deployment, registry=mimebit-registry,
    admission=mimebit-admission, groups-lib=mimebit-groups, save=mimebit-save,
    notes-lib=mimebit-notes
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
=|  [state-0:mb extra=social:mb journal=journal:mb manual-until=(unit @da) play=game:gm hour-due=(unit @da) providers=(set @tas) pending-dockets=(map @tas @da) fleet=fleet:ft reach=(map @p reach:gm) meals=meals:gm watched=(set @ux) meter=meter:gm births=book:br talk=talk:gm noted=noted:gm]
=*  state  -<
^-  agent:gall
|_  =bowl:gall
+*  this  .
    cfg   config:deployment
    registrar  ~(. registry cfg)
    guard  ~(. admission [cfg our.bowl now.bowl])
    def   ~(. (default-agent this %|) bowl)
    net   ~(. transport [our.bowl now.bowl eny.bowl])
    api   ~(. game-view [our.bowl now.bowl])
    world-view  ~(. world [our.bowl now.bowl])
    http  ~(. http-lib [our.bowl now.bowl])
    obs   ~(. observer [our.bowl now.bowl ~(key by members.fleet)])
    pal-groups  ~(. groups-lib [our.bowl now.bowl])
    pal-notes  ~(. notes-lib [our.bowl now.bowl])
    ::  Keep the ten Gall arms as the sole external entry points.
    ::  Internal calls return raw cards. Only the boundary seals them.
    handlers
      |%
      ::  Attach only validated, public certificate fields. The issuer secret
      ::  lives solely in its saved Gall state and never enters an HTTP response.
      ++  birth-json
        |=  who=@p
        ^-  json
        =/  c  ?:(=(who our.bowl) (registered:registrar births) (~(get by peers.births) who))
        ?~  c
          =/  status=@tas
            ?.  =(who our.bowl)  %unknown
            ?:  =(0 pin.cfg)  %staged
            ?~(person.births %waiting status.u.person.births)
          (pairs:enjs:format ~[['status' s+status] ['realm' s+net.cfg] ['issuer' s+(scot %p issuer.cfg)]])
        =*  d  data.u.c
        %-  pairs:enjs:format
        :~  ['status' s+'registered']
            ['realm' s+net.d]
            ['issuer' s+(scot %p issuer.d)]
            ['holder' s+(scot %p holder.d)]
            ['number' (number:view number.d)]
            ['typeNumber' (number:view kind.d)]
            ['at' (date:view `at.d)]
            ['keyId' (number:view kid.d)]
        ==
      ++  with-birth
        |=  [who=@p j=json]
        ^-  json
        ?.  ?=(%o -.j)  j
        o+(~(put by p.j) 'birth' (birth-json who))
      ++  public
        (with-birth our.bowl (profile:api our.bowl (make-profile:world-view powers play fleet birthday)))
      ++  birthday
        ^-  @da
        =/  c  (registered:registrar births)
        ?~(c born at.data.u.c)
      ++  registrar-action
        |=  a=action:br
        ^-  (quip card _this)
        ?:  ?=(%enroll-v1 -.a)
          =^  c  births  (issue:registrar our.bowl src.bowl now.bowl net.a kid.a births)
          :_  this
          ~[[%pass /birth/answer %agent [src.bowl %mimebit] %poke %noun !>([%registered-v1 c])]]
        ?:  ?=(%registered-v1 -.a)
          `this(births (receive:registrar our.bowl src.bowl now.bowl value.a births))
        ?>  =(src.bowl our.bowl)
        ?-  -.a
          %enable-registry
            =.  births  (enable:registrar our.bowl eny.bowl births)
            =/  office  (need registry.births)
            ~&  [%mimebit-issuer-public (pub:registrar secret.office)]
            `this
          %freeze-registry  `this(births (freeze:registrar our.bowl births))
          %import-registry  `this(births (restore:registrar our.bowl now.bowl value.a births))
          %request-birth
            =^  cards  births  (request:registrar our.bowl births &)
            [cards this]
        ==
      ::  Today's reports to pals, once a day: our apps (%hits) and, with
      ::  them, the groups and Noltbook notes we posted in most this week.
      ::  The notes list is worked out here and kept for the day. Pals out
      ::  of reach (see +away in mimebit-diag) are skipped.
      ++  daily-cards
        |=  g=game:gm
        ^-  (quip card game:gm)
        =/  today  (day:rules now.bowl)
        ?.  (fresh-day:rules today reported.g)  [~ g]
        =/  skip=(set @p)
          (away:~(. diag [our.bowl now.bowl]) ~(tap in direct-pals:world-view) ~d1 &)
        =^  cards  g  (daily-reports:net skip g)
        ?~  cards  [~ g]
        =/  ours  (fall (mole |.((mine:pal-groups talk))) ~)
        =/  jots=(list note-hit:gm)  -:(today:pal-notes noted)
        =/  sent=(list card)
          %-  zing
          %+  turn  ~(tap in (~(dif in pals.g) skip))
          |=  who=@p
          ^-  (list card)
          ~[(send:net who [%groups-report today ours]) (send:net who [%notes-report today jots])]
        [(weld `(list card)`cards sent) g]
      ++  owner-update
        |=  act=owner-action:gm
        ^-  transition:net
        ?>  (check-owner:guard act births)
        ::  A ship out of reach would leave the ask waiting in Ames.
        ?:  &(?=([%lookup *] act) (out-of-reach ship.act))
          [~ powers (missed:world-view ship.act play)]
        ?<  &(?=([%challenge *] act) (out-of-reach ship.act))
        (owner:net act powers play [fleet birthday ~])
      ::  Their Gall runs no %mimebit, or Ames has had no reply from them.
      ++  out-of-reach
        |=  who=@p
        ^-  ?
        (~(has in (away:~(. diag [our.bowl now.bowl]) ~[who] `@dr`0 |)) who)
      ++  finish
        |=  cards=(list card)
        ^-  (quip card _this)
        =^  result  births  (protect:guard cards play births)
        [result this]
      ++  permitted-fleet
        ^-  fleet:ft
        fleet(members (malt (skim ~(tap by members.fleet) |=([who=@p *] (player:registrar who)))))
      ++  fleet-run
        |=  resume=?
        ^-  (quip card fleet:ft)
        =/  scoped  permitted-fleet
        =^  cards  scoped
          ?:  resume  (restore:fleet-lib now.bowl scoped)
          (daily:fleet-lib our.bowl now.bowl eny.bowl scoped)
        =/  merged  (~(uni by members.scoped) (~(dif by members.fleet) members.scoped))
        [cards fleet(members merged)]
      ++  start
        ^-  (quip card _this)
        =.  state  (fresh now.bowl)
        =.  extra  fresh:social-lib
        =.  journal  fresh-journal:rules
        =.  play  fresh:combat
        ?:  =(our.bowl issuer.cfg)  `this(enabled |, hearing.extra |)
        =^  join  births  (request:registrar our.bowl births |)
        =.  play  (refresh-pals:world-view play)
        =.  fleet  fresh:fleet-lib
        =/  collector  ~(. native [our.bowl now.bowl])
        =/  observed  collect:collector
        =/  recorded  (record:rules observed %init state journal)
        =.  state  -.recorded
        =.  journal  +.recorded
        ::  Tell pals our app list now, not at the first midnight.
        =^  cards  play  (daily-cards play)
        =^  scheduled  this  schedule
        :_  this
        %+  weld  :(weld (watches:obs providers wex.bowl) (tasks:obs &) cards scheduled join)
        `(list card)`~[[%pass /eyre-bind %arvo %e %connect [~ /apps/mimebit] %mimebit] [%pass /greetings %arvo %d %logs `~]]
      ::
      ++  reload
        |=  old=vase
        ^-  (quip card _this)
        ?>  ?=(^ q.old)
        ::  Saves from 0.13 on carry forward. Nothing older is supported.
        =/  loaded=saved:br
          ?:  =(%15 -.q.old)  !<(saved:br old)
          ?:  =(%14 -.q.old)  (from-14:save !<(saved-14:br old))
          (from-14:save (from-13:save !<(saved-13:br old)))
        ::  Never started (see +blank:save): start now, as a new install.
        ?:  &((blank:save loaded) !=(our.bowl issuer.cfg))  start
        =.  state  core.loaded(history (scag 1 history.core.loaded))
        =.  extra  social.loaded
        =.  journal  journal.loaded
        =.  play  game.loaded
        =.  fleet  fleet.loaded
        =.  reach  reach.loaded
        =.  meals  meals.loaded
        =.  watched  watched.loaded
        =.  meter  meter.loaded
        =.  births  births.loaded
        =.  talk  talk.loaded
        =.  noted  noted.loaded
        ?:  =(our.bowl issuer.cfg)
          ::  A former player may still have local watches. The registrar
          ::  has no game loop, greeting listener, or daily reports.
          =/  stop=(list card)
            %+  murn  ~(tap by wex.bowl)
            |=  [[=wire who=@p app=@tas] *]
            ^-  (unit card)
            ?.  &(=(who our.bowl) ?=([%game %native *] wire))  ~
            `[%pass wire %agent [who app] %leave ~]
          =?  stop  hearing.extra  [[%pass /greetings %arvo %d %logs ~] stop]
          =?  stop  ?=(^ next-wake)  [[%pass /daily %arvo %b %rest u.next-wake] stop]
          [stop this(enabled |, hearing.extra |, next-wake ~)]
        =/  c  (registered:registrar births)
        ?>  ?~(c & (valid:registrar our.bowl now.bowl u.c))
        =?  peers.births  !=(~ peers.births)
          %-  malt
          (skim ~(tap by peers.births) |=([who=@p cert=certificate:br] (valid:registrar who now.bowl cert)))
        =.  play  (refresh-pals:world-view play)
        =^  join  births  (request:registrar our.bowl births |)
        =.  providers
          %-  silt
          %+  murn  ~(tap by wex.bowl)
          |=  [[=wire who=@p app=@tas] acked=? =path]
          ^-  (unit @tas)
          ?.  &(acked =(who our.bowl) ?=([%game %native @ ~] wire))  ~
          =/  key  i.t.t.wire
          ?.  (lien feeds:obs |=(f=feed:obs &(=(key key.f) =(app app.f) =(path path.f))))  ~
          `key
        =^  bootstrap  fleet  (fleet-run &)
        =.  bootstrap
          :*  [%pass /eyre-bind %arvo %e %connect [~ /apps/mimebit] %mimebit]
              [%pass /greetings %arvo %d %logs ?:(hearing.extra `~ ~)]
              bootstrap
          ==
        ::  Players always run; only the registrar sits still.
        =.  enabled  &
        =^  hourly  hour-due  (hour-plan enabled hour-due now.bowl)
        =.  bootstrap  :(weld join bootstrap (watches:obs providers wex.bowl) hourly (tasks:obs &))
        ::  Tell pals our app list if today's has not gone out (at once after an upgrade).
        =^  reports  play  (daily-cards play)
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
      ::  Wake at the next midnight for the daily run, and on the hour.
      ++  schedule
        ^-  (quip card _this)
        ?:  &(enabled ?=(^ next-wake))  `this
        =/  when  (next-day:rules now.bowl)
        =.  enabled  &
        =^  hourly  hour-due  (hour-plan enabled hour-due now.bowl)
        [(weld hourly `(list card)`~[[%pass /daily %arvo %b %wait when]]) this(next-wake `when)]
      ::
      ++  handle-poke
        |=  [=mark =vase]
        ^-  (quip card _this)
        ?+  mark  (on-poke:def mark vase)
            %mimebit-peer
          =/  packet  (need ((soft packet:br) q.vase))
          =/  act  act.packet
          =^  before  births  (incoming:guard src.bowl packet play births)
          =.  play  before
          ::  Counts only for desks we already publish. We can't tell which ship
          ::  keeps us (the link command only told them), and Mimebit only asks
          ::  its own fleet ships.
          ?:  ?=(%groups-report -.act)
            =/  got  (accept:pal-groups src.bowl day.act groups.act pals.play talk)
            =.  talk  +.got
            ::  A pal's list we had not seen today: send ours back, if ours
            ::  already went out today, so an upgrade doesn't wait a day.
            ?.  &(new.got =(reported.play `(day:rules now.bowl)))  `this
            =/  ours  (fall (mole |.((mine:pal-groups talk))) ~)
            :_  this
            ~[(send:net src.bowl [%groups-report (day:rules now.bowl) ours])]
          ?:  ?=(%notes-report -.act)
            =/  got  (accept:pal-notes src.bowl day.act notes.act pals.play noted)
            =.  noted  +.got
            ?.  &(new.got =(reported.play `(day:rules now.bowl)))  `this
            =^  ours  noted  (today:pal-notes noted)
            :_  this
            ~[(send:net src.bowl [%notes-report (day:rules now.bowl) ours])]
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
          ::  A reveal is settled by both birth certificates, checked above.
          =/  ranks=(unit [rank:gm rank:gm])
            ?.  ?=(%reveal -.act)  ~
            =/  mine  (registered:registrar births)
            ?~  mine  ~
            ?~  cert.packet  ~
            `[[number kind]:data.u.mine [number kind]:data.u.cert.packet]
          =/  update  (peer:net src.bowl act powers play [fleet birthday ranks])
          =/  awarded=(list award:gm)
            ?.  ?=(%reveal -.act)  ~
            =/  was  (~(got by duels.play) id.act)
            =/  now  (~(got by duels.g.update) id.act)
            ?.  &(=(%committing status.was) =(%completed status.now))  ~
            awards.now
          =.  powers  (apply-awards:combat powers awarded)
          ::  A new challenge, once: resends of the same invite stay quiet.
          =/  note=(list card)
            ?.  ?=(%invite -.act)  ~
            ?:  (~(has by duels.play) id.act)  ~
            =/  d  (~(get by duels.g.update) id.act)
            ?.  ?&(?=(^ d) =(%pending status.u.d) =(src.bowl challenger.u.d))  ~
            (fight-note our.bowl now.bowl eny.bowl q.byk.bowl src.bowl id.act)
          [(weld cards.update note) this(play g.update)]
        ::
            %mimebit-owner
          ?>  =(src.bowl our.bowl)
          =/  act  (need ((soft owner-action:gm) q.vase))
          =/  update  (owner-update act)
          [cards.update this(play g.update)]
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
            ?>  (player:registrar who.act)
            ?>  &((valid-ship:world-view who.act) (valid-long:social-lib message.act))
            ?<  (out-of-reach who.act)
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
            ?>  (player:registrar who.act)
            =^  cards  fleet  (check:fleet-lib our.bowl who.act now.bowl eny.bowl fleet)
            =^  asks  reach  (ask-reach our.bowl now.bowl eny.bowl ~[who.act] fleet reach)
            [(weld cards asks) this]
              [%fleet-forget *]
            =^  cards  fleet  (forget:fleet-lib who.act fleet)
            [cards this(reach (~(del by reach) who.act))]
              %refresh-sources
            [(watches:obs providers wex.bowl) this]
              %collect
            ?:  ?~(manual-until | (gth u.manual-until now.bowl))  `this
            ::  One small control scalar throttles attempts even when data is unchanged.
            ::  It is deliberately outside on-save: reload may clear this UI throttle.
            =.  manual-until  `(add now.bowl ~m1)
            ::  Pals learn our app list at most once a day; a manual check can send
            ::  the first one before the daily run.
            =^  reports  play  (daily-cards play)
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
            ?:  &(=(method.request.inbound-request 'GET') =(%groups verb))
              [(respond 200 (view:pal-groups talk)) this]
            ?:  &(=(method.request.inbound-request 'GET') =(%notes verb))
              [(respond 200 (view:pal-notes noted)) this]
            ?:  =(method.request.inbound-request 'GET')
              =/  reply  (game-read:http verb args powers play fleet birthday providers marks.meter)
              ?~  reply  [(respond 404 (error-json:http 'unknown endpoint or argument')) this]
              =?  u.reply  =(%profile verb)
                (with-birth (need (slaw %p (~(gut by args) 'ship' ''))) u.reply)
              [(respond 200 ?:(=(%game verb) (with-watched u.reply watched) u.reply)) this]
            ?.  =(method.request.inbound-request 'POST')
              [(respond 405 (error-json:http 'method not allowed')) this]
            ::  Ask to join a note a pal reported, through Noltbook's API.
            ?:  =(%join-note verb)
              =/  host  (slaw %p (~(gut by args) 'host' ''))
              =/  id  (~(gut by args) 'id' '')
              ?.  &(?=(^ host) ((sane %ta) id))  [(respond 400 (error-json:http 'invalid note')) this]
              =/  ask  (join:pal-notes u.host id noted)
              ?~  ask  [(respond 409 (error-json:http 'cannot ask to join')) this]
              [(weld ~[u.ask] (respond 200 (frond:enjs:format 'ok' b+&))) this]
            ?:  =(%seen-opening verb)
              =/  next  (update:home:http verb args marks.meter)
              ?~  next  [(respond 409 (error-json:http 'stale or invalid home card')) this]
              :_  this(marks.meter u.next)
              (respond 200 (frond:enjs:format 'ok' b+&))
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
              ?.  (allowed:registrar who)  [(respond 409 (error-json:http 'outside the test group')) this]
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
            =/  result  (mole |.((owner-update u.parsed)))
            ?~  result  [(respond 409 (error-json:http 'action unavailable in current state')) this]
            [(weld (respond 200 (frond:enjs:format 'ok' b+&)) cards.u.result) this(play g.u.result)]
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
                [%apps %mimebit %refresh-sources ~]  `%refresh-sources
              ==
            ?~  act
              :_  this
              %+  give-simple-payload:app:server  eyre-id
              [[404 ~] ~]
            =^  cards  this  (handle-poke %noun !>(u.act))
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
      ++  handle-arvo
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
          =.  next-wake  ~
          =/  collector  ~(. native [our.bowl now.bowl])
          =/  observed=snapshot:mb  collect:collector
          =/  recorded  (record:rules observed %daily state journal)
          =.  state  -.recorded
          =.  journal  +.recorded
          =^  scheduled  this  schedule
          =^  fleet-cards  fleet  (fleet-run |)
          =^  asks  reach
            (ask-reach our.bowl now.bowl eny.bowl ~(tap in ~(key by members:permitted-fleet)) fleet reach)
          =^  reports  play  (daily-cards play)
          =/  counts  (settle:fleet-lib (dec (day:rules now.bowl)) fleet)
          =/  moons=@ud  (fall (mole |.(moons-live:~(. diag [our.bowl now.bowl]))) 0)
          =/  result
            %:  complete:score
              now.bowl  observed  powers  journal
              [answered.counts published.counts moons]
              play  live:collector  heritage-found:world-view
              (galaxy:combat our.bowl)
            ==
          =.  powers  -.result
          =.  play  +.result
          [(weld (watches:obs providers wex.bowl) :(weld reports fleet-cards asks scheduled)) this]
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
          ?.  (player:registrar u.who)  `this
          =^  cards  fleet  (timeout:fleet-lib u.who u.token now.bowl fleet)
          [cards this]
        ==
      ::
      ++  handle-agent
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
        ::  /game/peer/kind/ship. Older wires end in a ref, which is ignored.
            [%game %peer @ @ *]
          ?.  ?=(%poke-ack -.sign)  `this
          ?~  p.sign  `this
          =/  who  (slaw %p i.t.t.t.wire)
          ?~  who  `this
          ?.  =(src.bowl u.who)  `this
          ::  An older Mimebit refused the ask; ask again at the next check.
          =?  reach  &(=(%fleet-ask i.t.t.wire) (~(has by reach) u.who))
            (~(jab by reach) u.who |=(r=reach:gm r(asked ~)))
          `this(play (failure:net i.t.t.wire u.who play))
        ::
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
              =?  talk  &(=(%channels key) =(%channel-response-5 p.cage.sign))
                (fall (mole |.((hear:pal-groups talk q.q.cage.sign))) talk)
              =/  res  (mole |.((fact:obs [play meter] key p.cage.sign q.q.cage.sign)))
              ?~  res  `this
              `this(play g.u.res, meter m.u.res)
          ==
        ::
            [%fleet %check @ ~]
          ?.  ?=(%poke-ack -.sign)  `this
          =/  who  (slaw %p i.t.t.wire)
          ?~  who  `this
          ?.  =(src.bowl u.who)  `this
          =^  cards  fleet  (hi-answer:fleet-lib u.who now.bowl ?=(~ p.sign) fleet)
          [cards this]
        ::  An older |hi wire, with the check's nonce.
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
      --
::
++  on-init
  ^-  (quip card _this)
  ?>  (allowed:registrar our.bowl)
  =^  cards  this  start:handlers
  (finish:handlers cards)
++  on-load
  |=  old=vase
  ^-  (quip card _this)
  ?>  (allowed:registrar our.bowl)
  =^  cards  this  (reload:handlers old)
  (finish:handlers cards)
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  ?>  (allowed:registrar src.bowl)
  ?:  &(?=(%noun mark) ?=(?(%enable-registry %freeze-registry %request-birth) q.vase))
    (registrar-action:handlers (need ((soft action:br) [q.vase ~])))
  ?:  &(?=(%noun mark) ?=([?(%enroll-v1 %registered-v1 %import-registry) *] q.vase))
    (registrar-action:handlers (need ((soft action:br) q.vase)))
  ?>  !=(our.bowl issuer.cfg)
  =^  cards  this  (handle-poke:handlers mark vase)
  (finish:handlers cards)
++  on-arvo
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ?:  =(our.bowl issuer.cfg)  `this
  =^  cards  this  (handle-arvo:handlers wire sign-arvo)
  (finish:handlers cards)
++  on-agent
  |=  [=wire =sign:agent:gall]
  ^-  (quip card _this)
  ?:  ?=([%birth %request ~] wire)
    ?.  &(=(src.bowl issuer.cfg) ?=([%poke-ack ^] sign))  `this
    `this(births (failed:registrar births))
  ?:  |(=(our.bowl issuer.cfg) ?=([%birth %answer ~] wire) !(allowed:registrar src.bowl))  `this
  =^  cards  this  (handle-agent:handlers wire sign)
  (finish:handlers cards)
::
++  on-save  !>(`saved:br`[%15 state extra journal play fleet reach meals watched meter births talk noted])
::
++  on-watch
  |=  =path
  ^-  (quip card _this)
  ?>  &(!=(our.bowl issuer.cfg) (allowed:registrar src.bowl))
  ?+  path  (on-watch:def path)
    [%http-response *]  `this
  ::  One public answer for mimebit.com and other clients: the same
  ::  profile any ship gets with %profile-request, then a kick.
      [%public %v1 ~]
    :_  this
    :~  [%give %fact ~ %json !>(public:handlers)]
        [%give %kick ~ ~]
    ==
  ==
::
++  on-peek
  |=  =path
  ^-  (unit (unit cage))
  ?>  =(src.bowl our.bowl)
  ?:  ?=([%x %birth %key ~] path)
    ?>  =(our.bowl issuer.cfg)
    =/  office  (need registry.births)
    ``noun+!>((pub:registrar secret.office))
  ?:  ?=([%x %birth %archive ~] path)
    ?>  =(our.bowl issuer.cfg)
    =/  office  (need registry.births)
    ?>  sealed.office
    ``noun+!>(records.office)
  ?:  =(our.bowl issuer.cfg)  ~
  ?+  path  (on-peek:def path)
      [%x %state ~]
    =/  report  (full:view our.bowl now.bowl state extra journal)
    ?>  ?=(%o -.report)
    =/  fields  (~(put by p.report) 'manualCheckAfter' (date:view manual-until))
    =/  born  birthday:handlers
    =.  fields  (~(put by fields) 'creature' (creature:api our.bowl (stage:combat powers born now.bowl)))
    =.  fields  (~(put by fields) 'birth' (birth-json:handlers our.bowl))
    =.  fields  (~(put by fields) 'fleet' (owner-json:fleet-lib our.bowl now.bowl fleet))
    =.  fields  (~(put by fields) 'reach' (reach-json reach))
    =.  fields  (~(put by fields) 'fedCount' (numb:enjs:format ?:(=(day.meals (day:rules now.bowl)) n.meals 0)))
    =.  fields  (~(put by fields) 'mealsMax' (numb:enjs:format meals-max:rules))
    ``json+!>(o+fields)
      [%x %fleet ~]  ``json+!>((owner-json:fleet-lib our.bowl now.bowl fleet))
      [%x %game ~]  ``json+!>((with-watched (owner:api powers play birthday:handlers) watched))
      [%x %public ~]  ``json+!>(public:handlers)
      [%x %collection ~]  ``json+!>((collection:api play))
      [%x %rules ~]  ``json+!>(`json`a+(turn catalog:score rule:api))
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
++  on-leave  on-leave:def
++  on-fail   on-fail:def
--
