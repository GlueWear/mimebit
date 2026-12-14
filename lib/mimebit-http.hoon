/-  mb=mimebit, gm=mimebit-game, ft=fleet
/+  server, rules=mimebit, combat=mimebit-game, score=mimebit-score, game-view=mimebit-game-json,
    world=mimebit-world, observer=mimebit-observe, home-lib=mimebit-home
|_  [our=@p now=@da]
+*  api  ~(. game-view [our now])
    world-view  ~(. world [our now])
++  home  ~(. home-lib [our now])
+$  card  card:agent:gall
++  json-response
  |=  id=@ta
  |=  [code=@ud data=json]
  ^-  (list card)
  %+  give-simple-payload:app:server  id
  :-  [code ~[['content-type' 'application/json; charset=utf-8'] ['cache-control' 'no-store']]]
  `(as-octs:mimes:html (en:json:html data))
++  error-json
  |=  message=@t
  (frond:enjs:format 'error' s+message)
++  apps-report
  |=  play=game:gm
  ^-  json
  =/  refs  (ranks:world-view play)
  (frond:enjs:format 'apps' a+(turn refs |=(a=app-ref:gm (app:api a play))))
++  game-read
  |=  [verb=@tas args=(map @t @t) powers=powers:mb play=game:gm f=fleet:ft born=@da providers=(set @tas) marks=(map @tas @ud)]
  ^-  (unit json)
  ?+  verb  ~
    %game        `(with-settings:home (owner:api powers play) marks)
    %collection  `(collection:api play)
    %rules
      :-  ~
      ^-  json
      a+(turn (all:score play) rule:api)
    %apps        `(apps-report play)
    %providers
      :-  ~
      ^-  json
      =/  sources  ~(. observer [our now ~])
      :-  %a
      %+  turn  feeds:sources
      |=  [key=@tas app=@tas =path =mark]
      (pairs:enjs:format ~[['app' s+app] ['source' s+key] ['connected' b+(~(has in providers) key)]])
    %profile
      =/  who  (slaw %p (~(gut by args) 'ship' ''))
      ?~  who  ~
      ?:  =(u.who our)  `(profile:api our (make-profile:world-view powers play f born))
      `(lookup:api u.who play)
    %find
      `(find-player (~(gut by args) 'q' '') play)
    %duel
      =/  id  (slaw %ux (~(gut by args) 'id' ''))
      ?~  id  ~
      =/  found  (~(get by duels.play) u.id)
      ?~  found  ~
      `(duel:api u.found)
    %app
      =/  desk  (slaw %tas (~(gut by args) 'desk' ''))
      ?~  desk  ~
      ?.  (valid-desk:world-view u.desk)  ~
      `(app-detail:api u.desk (slaw %p (~(gut by args) 'from' '')) play)
    %system-desk
      =/  d  (slaw %tas (~(gut by args) 'desk' ''))
      ?~  d  ~
      ?.  (valid-desk:world-view u.d)  ~
      `(system-desk u.d play)
    %opening
      =/  nonce  (slaw %ux (~(gut by args) 'nonce' '0x0'))
      ?~  nonce  ~
      =/  n  local:world-view
      =/  live  live:n
      =/  running  &((~(has in live) %verse) (up:n %verse))
      =/  base  (opening:api u.nonce play running desks:world-view live)
      =/  slot  (draw:home u.nonce)
      =/  rumors  &(=(slot 2) (enabled:home marks) (~(has in live) %rumors) (up:n %rumors))
      `(offer:home base slot born marks rumors)
  ==
++  find-player
  |=  [q=@t g=game:gm]
  ^-  json
  =/  term  (scag 96 (cass (trip q)))
  =/  known
    %+  roll  ~(tap by reports.g)
    |=  [[who=@p r=app-report:gm] found=(set @p)]
    ?.  &((gte day.r (sub (day:rules now) 2)) (lien ~(tap by apps.r) |=([a=app-ref:gm @da] =(%mimebit desk.a))))  found
    (~(put in found) who)
  =.  known  (~(uni in known) ~(key by profiles.g))
  =/  ships
    %+  scag  32
    %+  skim  ~(tap in known)
    |=  who=@p
    =/  record  (~(get by profiles.g) who)
    =/  name  ?~(record '' display-name.value.u.record)
    |(?=(~ term) ?=(^ (find term (scow %p who))) ?=(^ (find term (cass (trip name)))))
  (frond:enjs:format 'players' a+(turn ships |=(s=@p (lookup:api s g))))
++  system-desk
  |=  [desk=@tas g=game:gm]
  ^-  json
  =/  n  local:world-view
  =/  ship-state  (read:n %cx (local:n %$ /tire))
  =/  states=(unit (map term desk-status:mb))
    ?~(ship-state ~ ((soft (map term desk-status:mb)) u.ship-state))
  =/  status  ?~(states ~ (~(get by u.states) desk))
  =/  agent  (read:n %gu (local:n desk /$))
  =/  agent-json=json  ?~(agent ~ ?:(=(u.agent &) b+& b+|))
  =/  up  (read:n %gx (local:n %hood /kiln/sources/noun))
  =/  upstream
    ?~  up  ~
    =/  map  ((soft origins-map:world-view) u.up)
    ?~(map ~ (~(get by u.map) desk))
  =/  origin=json
    ?~  upstream  ~
    (pairs:enjs:format ~[['ship' (ship:api provider.u.upstream)] ['desk' (tag:api remote.u.upstream)]])
  =/  have  (~(has in desks:world-view) desk)
  =/  rows
    %+  murn  (all:score g)
    |=  r=rule:gm
    ?:  =(desk app.r)  `(rule:api r)
    ~
  %-  pairs:enjs:format
  :~  ['desk' (tag:api desk)]
      ['present' b+have]
      ['zest' ?~(status ~ (tag:api zest.u.status))]
      ['sameNameAgentRunning' agent-json]
      ['upstream' origin]
      ['observedAt' s+(scot %da now)]
      ['rules' a+rows]
  ==
++  fleet-describe
  |=  args=(map @t @t)
  ^-  [ship=@p kind=kind:ft label=@t]
  =/  arg  |=(key=@t (~(gut by args) key ''))
  :+  (slav %p (arg 'ship'))
    (need ((soft kind:ft) (slav %tas (arg 'kind'))))
  (arg 'label')
++  game-action
  |=  [verb=@tas args=(map @t @t)]
  ^-  owner-action:gm
  =/  arg  |=(key=@t (~(gut by args) key ''))
  ?+  verb  !!
    %challenge   [%challenge (slav %p (arg 'ship'))]
    %lookup      [%lookup (slav %p (arg 'ship'))]
    %accept      [%accept (slav %ux (arg 'id'))]
    %decline     [%decline (slav %ux (arg 'id'))]
    %withdraw    [%withdraw (slav %ux (arg 'id'))]
    %seen-rule   [%seen-rule (slav %tas (arg 'id'))]
    %notice
      =/  message  (arg 'text')
      ?:  =('' message)  [%notice ~]
      =/  days  (slav %ud (arg 'days'))
      ?>  &((gte days 1) (lte days 30))
      [%notice `[(slav %tas (arg 'id')) message (add now (mul days ~d1))]]
    %rule-put
      =/  trait  (need ((soft trait:mb) (slav %tas (arg 'trait'))))
      =/  mode  (need ((soft ?(%present %heritage %activity %system)) (slav %tas (arg 'mode'))))
      [%rule-put [(slav %tas (arg 'id')) (slav %tas (arg 'app')) trait mode (slav %ud (arg 'weight')) (arg 'hint')]]
  ==
--
