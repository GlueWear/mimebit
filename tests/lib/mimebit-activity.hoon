/-  gm=mimebit-game, mb=mimebit
/+  *test, activity=mimebit-activity, observer=mimebit-observe, score=mimebit-score,
    combat=mimebit-game, game-view=mimebit-game-json, world=mimebit-world
|%
++  at  ~2026.12.12..12.00.00
++  a  ~(. activity [~nec at (silt ~[~zod])])
++  obs  ~(. observer [~nec at (silt ~[~zod])])
++  blank  ^-  intake:gm  [fresh:combat *meter:gm]
++  total
  |=  [r=intake:gm k=@tas]
  =/  day  (day-view:score today:a g.r)
  (~(gut by totals.day) k 0)
++  j  pairs:enjs:format
++  tic  (time:enjs:format at)
++  call
  |=  members=(list json)
  =/  c  (j ~[['status' s+'active'] ['startedBy' s+'~nec'] ['callId' s+'sid'] ['participants' a+members]])
  (j ~[['calls' a+~[c]]])
++  test-chat
  =/  dm  [[%ship ~bud] [~nec at] %add [['private' ~nec at] ~] 1 at]
  =/  r  (fact:obs blank %chat %writ-response-4 dm)
  =.  r  (chat:a r dm)
  =.  r  (chat:a r [[%ship ~bud] [~bud at] %reply [~nec (sub at ~s1)] ~ %add [[~ ~nec at] ~] at])
  (expect-eq !>(2) !>((total r %tlon-dm)))
++  test-dm-reject-self-fleet-incoming-stale-and-unrelated
  =/  r  (chat:a blank [[%ship ~nec] [~nec at] %add [[~ ~nec at] ~] 1 at])
  =.  r  (chat:a r [[%ship ~zod] [~nec at] %add [[~ ~nec at] ~] 1 at])
  =.  r  (chat:a r [[%ship ~bud] [~bud at] %add [[~ ~nec at] ~] 1 at])
  =.  r  (chat:a r [[%ship ~bud] [~nec (sub at ~d1)] %add [[~ ~nec at] ~] 1 at])
  =.  r  (chat:a r [[%ship ~bud] [~nec at] %add [[~ ~bud at] ~] 1 at])
  =.  r  (chat:a r [[%ship ~bud] [~nec at] %del ~])
  =.  r  (fact:obs r %chat %noun [[%ship ~bud] [~nec at] %add [[~ ~nec at] ~] 1 at])
  (expect-eq !>(&) !>(=(r blank)))
++  test-tlon-confirmed-post-and-reply
  =/  room  [%chat ~bud %test]
  =/  body  [~ 0 ['private' ~nec at] ~ ~ ~]
  =/  r  (fact:obs blank %channels %channel-response-5 [room %post at %set & body])
  =.  r  (channels:a r [room %post at %reply at ~ %set & body])
  =.  r  (channels:a r [room %post at %reply at ~ %set & body])
  (expect-eq !>([1 1]) !>([(total r %tlon-post) (total r %tlon-reply)]))
++  test-channels-exclude-edits-pending-import-bot-and-deletes
  =/  room  [%diary ~nec %test]
  =/  r  (channels:a blank [room %post at %set & ~ 1 [~ ~nec at] ~])
  =.  r  (channels:a r [room %pending ~])
  =.  r  (channels:a r [room %posts ~])
  =.  r  (channels:a r [room %post at %set & ~ 0 [~ [~nec 'bot'] at] ~])
  =.  r  (channels:a r [room %post at %set | ~])
  (expect-eq !>(&) !>(=(r blank)))
++  test-hosting-counts-people
  =/  r  (channels:a blank [[%heap ~nec %one] %post at %set & ~ 0 [~ ~bud at] ~])
  =.  r  (channels:a r [[%chat ~nec %two] %post at %set & ~ 0 [~ ~bud at] ~])
  =.  r  (channels:a r [[%chat ~bud %two] %post at %set & ~ 0 [~ ~bus at] ~])
  =.  r  (groups:a r [[~nec %club] %create ~])
  =.  r  (groups:a r [[~bud %club] %create ~])
  =.  r  (groups:a r [[~nec %club] %seat (silt ~[~nec ~zod ~bud ~bus]) %add ~])
  (expect-eq !>([1 1 2]) !>([(total r %tlon-host) (total r %tlon-group) (total r %tlon-join)]))
++  test-no-message-content-in-state
  =/  x  (chat:a blank [[%ship ~bud] [~nec at] %add [['one' ~nec at] ~] 1 at])
  =/  y  (chat:a blank [[%ship ~bud] [~nec at] %add [['two' ~nec at] ~] 1 at])
  (expect-eq !>(&) !>(=(x y)))
++  test-diminishing-rewards-and-bounded-memory
  =/  r  (roll (gulf 1 100) |=([i=@ud r=_blank] (earn:a r %tlon-post i)))
  =/  bag  (bucket:a r %tlon-post)
  (expect-eq !>([16 16 1 2 3 4]) !>([(total r %tlon-post) ~(wyt in bag) (curve:score 1 1) (curve:score 1 4) (curve:score 1 9) (curve:score 1 16)]))
++  test-next-day-frees-seen
  =/  r  (earn:a (put:a blank %example 42) %tlon-dm 9)
  =/  b  ~(. activity [~nec (add at ~d1) ~])
  =.  r  (start:b r)
  (expect-eq !>([~ 42]) !>([seen.m.r (get:b r %example)]))
++  test-glurff-release
  =/  r  (world:a blank [%world-card ~nec `[~.room 'a' `[9 0xa 1]]])
  =/  baseline  (total r %glurff-release)
  =.  r  (world:a r [%world-card ~nec `[~.room 'a' `[10 0xa 1]]])
  =.  r  (world:a r [%world-card ~nec `[~.room 'a' `[8 0xb 1]]])
  =/  unchanged  (total r %glurff-release)
  =.  r  (world:a r [%world-card ~nec `[~.room 'a' `[11 0xb 1]]])
  (expect-eq !>([1 0 0 1]) !>([(total r %glurff-world) baseline unchanged (total r %glurff-release)]))
++  test-visiting-signs
  =/  r  (signs:a blank [%signs ~nec (malt ~[['a' ['text' ~bud (sub at ~s1)]]])])
  =/  first  (total r %glurff-sign)
  =.  r  (signs:a r [%signs ~nec (malt ~[['a' ['text' ~bud at]] ['b' ['x' ~nec at]]])])
  (expect-eq !>([0 1]) !>([first (total r %glurff-sign)]))
++  test-first-sign-after-empty-snapshot
  =/  r  (signs:a blank [%signs ~nec ~])
  =.  r  (signs:a r [%signs ~nec (malt ~[['a' ['a' ~bud at]]])])
  (expect-eq !>(1) !>((total r %glurff-sign)))
++  test-lease-dedups-tabs
  =/  live  (j ~[['who' s+'~bud'] ['last' s+(scot %da at)]])
  =/  old  (j ~[['who' s+'~bus'] ['last' s+(scot %da (sub at ~m2))]])
  =/  r  (guests:a blank (j ~[['seats' a+~[live live old]]]))
  (expect-eq !>(1) !>((total r %glurff-guest)))
++  test-host-call-without-host
  =/  recent  s+(scot %da at)
  =/  seen  (j ~[['~bud' recent] ['~bus' recent]])
  =/  c  (j ~[['seen' seen] ['inc' n+'1']])
  =/  r  (rooms:a blank (j ~[['1' c]]))
  (expect-eq !>([1 0]) !>([(total r %glurff-call-host) (total r %glurff-call)]))
++  test-owner-in-glurff-call
  =/  recent  s+(scot %da at)
  =/  seen  (j ~[['~bud' recent] ['~nec' recent]])
  =/  c  (j ~[['seen' seen] ['inc' n+'7']])
  =/  r  (rooms:a blank (j ~[['1' c]]))
  (expect-eq !>([1 1]) !>([(total r %glurff-call-host) (total r %glurff-call)]))
++  test-record-api-message-once
  =/  app  (j ~[['desk' s+'glurff']])
  =/  meta  (j ~[['id' s+'room'] ['type' s+'group'] ['userCount' n+'3'] ['app' app]])
  =/  r  (message:a blank ~.room at meta)
  =.  r  (message:a r ~.room at meta)
  (expect-eq !>([1 0]) !>([(total r %glurff-post) (total r %noltbook-post)]))
++  test-notebook-categories
  =/  meta  |=([kind=@t size=@ud] (j ~[['id' s+'room'] ['type' s+kind] ['userCount' (numb:enjs:format size)]]))
  =/  r  (message:a blank ~.room at (meta 'dm' 1))
  =/  solo  (total r %noltbook-dm)
  =.  r  (message:a r ~.room at (meta 'dm' 2))
  =.  r  (message:a r ~.room at (meta 'gossip' 1))
  =.  r  (message:a r ~.room at (meta 'group' 2))
  (expect-eq !>([0 1 1 1]) !>([solo (total r %noltbook-dm) (total r %noltbook-gossip) (total r %noltbook-post)]))
++  test-rejected-or-imported-noltbook-event
  =/  r  (notebook:obs blank [%api-result 1 | %posted '' `~.room `at ~ ~ ~])
  =.  r  (notebook:obs r [%api-result 2 & %imported '' `~.room `at ~ ~ ~])
  (expect-eq !>(&) !>(=(r blank)))
++  test-presence-with-own-attribution
  =/  own  (j ~[['desk' s+'glurff'] ['setBy' s+'~nec']])
  =/  r  (visit:a blank (j ~[['gossipActive' a+~[own]]]))
  =.  r  (visit:a r (j ~[['active' own]]))
  (expect-eq !>(1) !>((total r %glurff-visit)))
++  test-noltbook-call-genuine-company
  =/  r  (calls:a blank (call ~[s+'~nec' s+'~zod']) &)
  =.  r  (calls:a r (call ~[s+'~bud' s+'~bus']) &)
  (expect-eq !>(0) !>((total r %noltbook-call)))
++  test-call-reconnect-and-stay
  =/  c  (call ~[s+'~nec' s+'~bud'])
  =/  r  (calls:a blank c |)
  =.  r  (calls:a r c &)
  =/  b  ~(. activity [~nec (add at ~h1) ~])
  =.  r  (calls:b r c &)
  (expect-eq !>([1 1 1]) !>([(total r %noltbook-call) (total r %noltbook-call-host) (total r %noltbook-call-stay)]))
++  test-call-gap-earns-no-stay
  =/  c  (call ~[s+'~nec' s+'~bud'])
  =/  r  (calls:a blank c &)
  =/  b  ~(. activity [~nec (add at ~h2) ~])
  =.  r  (calls:b r c &)
  (expect-eq !>(0) !>((total r %noltbook-call-stay)))
++  test-rumors-require-seen-before-relay
  =/  rumor  [at 'a rumor']
  =/  envelope  [[%0 0] %rumor rumor]
  =/  r  (fact:obs blank %relay %gossip-rumor envelope)
  =/  first  (total r %rumors-relay)
  =.  r  (fact:obs r %rumors %rumor rumor)
  =.  r  (fact:obs r %rumors %rumor rumor)
  =.  r  (fact:obs r %relay %gossip-rumor [[%0 1] %rumor rumor])
  =/  replay  (total r %rumors-relay)
  =.  r  (fact:obs r %relay %gossip-rumor envelope)
  (expect-eq !>([0 0 1 1]) !>([first replay (total r %rumors-received) (total r %rumors-relay)]))
++  test-pals-merged-mirror
  =/  row  (j ~[['palStatus' s+'mutual'] ['ship' s+'~bud']])
  =/  ignored  (j ~[['palStatus' s+'requested'] ['ship' s+'~bus']])
  =/  doc  (j ~[['contacts' a+~[row ignored]]])
  =/  r  (mutuals:a blank (silt ~[~bud ~zod ~nec]) doc)
  =/  n  (get:a r %pals-mutual)
  =.  r  (mutuals:a r (silt ~[~bud ~bus]) doc)
  =.  r  (mutuals:a r ~ doc)
  =.  r  (mutuals:a r (silt ~[~bus]) doc)
  (expect-eq !>([1 1 1]) !>([n (total r %pals-present) (total r %pals-mutual)]))
++  test-notebook-host-growth
  =/  room  (j ~[['type' s+'group'] ['creator' s+'~nec'] ['userCount' n+'3']])
  =/  mesh  (j ~[['type' s+'gossip'] ['creator' s+'~nec']])
  =/  empty  (j ~[['type' s+'group'] ['creator' s+'~nec'] ['userCount' n+'1']])
  =/  r  (notes:a blank (j ~[['notes' a+~[empty]]]))
  =.  r  (notes:a r (j ~[['notes' a+~[room mesh]]]))
  (expect-eq !>([1 1]) !>([(total r %noltbook-group) (total r %noltbook-publish)]))
++  test-id-configure-once-and-growing-reciprocity
  =/  line  (j ~[['value' s+'sensitive']])
  =/  r  (identity:a blank (j ~[['lines' a+~[line]] ['mutual' a+~[s+'~bud']]]))
  =/  first  (total r %id-share)
  =/  after  (j ~[['lines' a+~[line]] ['mutual' a+~[s+'~bud' s+'~bus' s+'~zod']]])
  =.  r  (identity:a r after)
  =.  r  (identity:a r after)
  (expect-eq !>([0 1 1]) !>([first (total r %id-ready) (total r %id-share)]))
++  test-empty-id-excluded
  =/  line  (j ~[['value' s+'']])
  =/  r  (identity:a blank (j ~[['lines' a+~[line]]]))
  (expect-eq !>(0) !>((total r %id-ready)))
++  test-ur808-publish-and-remix
  =/  mk
    |=  [id=@t when=@da]
    =/  source  (j ~[['host' s+'~bud']])
    =/  lineage  (j ~[['source' source]])
    (j ~[['author' s+'~nec'] ['id' s+id] ['updated' (time:enjs:format when)] ['published' b+&] ['lineage' lineage]])
  =/  lib  |=(rows=(list json) (j ~[['author' s+'~nec'] ['songs' a+rows]]))
  =/  r  (music:a blank (lib ~[(mk 'prior' (sub at ~s1))]))
  =/  base  (total r %ur808-publish)
  =/  doc  (lib ~[(mk 'prior' at) (mk 'new' at) (mk 'bundled-neon-horizon' at)])
  =.  r  (fact:obs r %ur808 %json doc)
  =.  r  (music:a r (lib ~))
  =.  r  (music:a r (lib ~[(mk 'new' (add at ~s1))]))
  (expect-eq !>([0 1 1]) !>([base (total r %ur808-publish) (total r %ur808-remix)]))
++  test-ursketch-artist-and-distinct-games
  =/  lib  |=(rows=(list json) (j ~[['kind' s+'archive-list'] ['entries' a+rows]]))
  =/  artist  (j ~[['ship' s+'~bud']])
  =/  one  (j ~[['id' s+'a'] ['game' s+'club'] ['artist' s+'~nec'] ['at' tic] ['artists' a+~[artist]]])
  =/  two  (j ~[['id' s+'b'] ['game' s+'club'] ['artist' s+'~nec'] ['at' tic]])
  =/  guest  (j ~[['id' s+'c'] ['game' s+'solo'] ['artist' s+'~bud'] ['at' tic]])
  =/  r  (gallery:a blank (lib ~))
  =.  r  (gallery:a r (lib ~[one two guest]))
  =.  r  (gallery:a r (lib ~[one two guest]))
  (expect-eq !>([2 1 1]) !>([(total r %ursketch-save) (total r %ursketch-round) (total r %ursketch-collab)]))
++  test-archive-subscription-baseline
  =/  entry  (j ~[['id' s+'a'] ['game' s+'g'] ['artist' s+'~nec'] ['at' tic]])
  =/  r  (gallery:a blank (j ~[['kind' s+'archive-list'] ['entries' a+~[entry]]]))
  (expect-eq !>(0) !>((total r %ursketch-save)))
++  test-wopr-requires-seat-and-action
  =/  me  (j ~[['n' n+'1'] ['ship' s+'~nec']])
  =/  other  (j ~[['n' n+'2'] ['ship' s+'~bud']])
  =/  log  (j ~[['round' n+'1'] ['vote' n+'2'] ['back' a+~[n+'1']] ['at' tic]])
  =/  doc
    |=  [seats=(list json) logs=(list json)]
    =/  game  (j ~[['id' n+'3'] ['you' n+'1'] ['seats' a+seats] ['logs' a+logs] ['ended' tic] ['end' (j ~[['how' s+'win']])]])
    (j ~[['room' (j ~[['host' s+'~nec'] ['game' game]])]])
  =/  r  (wopr:a blank (doc ~[me] ~[log]))
  =.  r  (wopr:a r (doc ~[me other] ~[~]))
  =/  skipped  (total r %wopr-round)
  =.  r  (wopr:a r (doc ~[me other] ~[log]))
  =.  r  (wopr:a r (doc ~[me other] ~[log]))
  (expect-eq !>([0 1 1 1]) !>([skipped (total r %wopr-round) (total r %wopr-finish) (total r %wopr-return)]))
++  test-unknown-source-and-wrong-mark
  =/  r  (fact:obs blank %arbitrary %noun [%1 %tlon-post at 99])
  =.  r  (fact:obs r %wopr %noun ['a' 'b'])
  =.  r  (fact:obs r %groups %group-response-3 [%unfamiliar ~])
  (expect-eq !>(&) !>(=(blank r)))
++  test-snapshot-preserves-existing-credits
  =/  r  (earn:a blank %tlon-post 1)
  =.  r  (calls:a r (call ~[s+'~nec' s+'~bud']) &)
  =.  r  (rooms:a r (j ~))
  =.  r  (guests:a r ~)
  =.  r  (gallery:a r (j ~[['kind' s+'archive-list'] ['entries' a+~]]))
  (expect-eq !>([1 1]) !>([(total r %tlon-post) (total r %noltbook-call)]))
::  Day 3 is Wisdom in the Verse rotation.
++  test-verse-only-while-live
  =/  live  (silt `(list @tas)`~[%verse %groups])
  =/  kept=found:score  [(silt `(list @tas)`~[%hits]) ~]
  =/  one  (daily-awards:score 3 catalog:score ~ live kept fresh:combat)
  =/  two  (daily-awards:score 3 catalog:score ~ live kept +.one)
  =/  off  (daily-awards:score 3 catalog:score ~ ~ kept +.two)
  =/  back  (daily-awards:score 3 catalog:score ~ live kept +.off)
  (expect-eq !>([4 ~[[%desk-verse %wisdom 1]] ~ ~[[%desk-verse %wisdom 1]]]) !>([(award-total:combat -.one) -.two -.off -.back]))
++  test-verse-trait-follows-the-calendar
  =/  days  (gulf 12 17)
  =/  paid
    %+  turn  days
    |=  d=@ud
    =/  r  (daily-awards:score d catalog:score ~ (silt ~[%verse]) [~ ~] fresh:combat)
    trait:(snag 0 -.r)
  (expect-eq !>(`(list trait:mb)`~[%strength %speed %guard %wisdom %cunning %endurance]) !>(paid))
++  test-heritage-have-then-bring-back
  =/  have=found:score  [(silt ~[%chess]) ~]
  =/  back=found:score  [(silt ~[%chess]) (silt ~[%chess])]
  =/  one  (daily-awards:score 3 catalog:score ~ ~ have fresh:combat)
  =/  two  (daily-awards:score 3 catalog:score ~ ~ have +.one)
  =/  three  (daily-awards:score 3 catalog:score ~ ~ back +.two)
  =/  four  (daily-awards:score 3 catalog:score ~ ~ back +.three)
  (expect-eq !>([~[[%desk-chess %cunning 1]] ~ ~[[%desk-chess-live %cunning 4]] ~]) !>([-.one -.two -.three -.four]))
++  test-heritage-running-first-pays-both
  =/  back=found:score  [(silt ~[%landscape]) (silt ~[%landscape])]
  =/  one  (daily-awards:score 3 catalog:score ~ ~ back fresh:combat)
  =/  g  fresh:combat
  =/  old  (daily-awards:score 3 catalog:score ~ ~ back g(heritage (silt ~[%desk-landscape])))
  (expect-eq !>([5 ~[[%desk-landscape-live %wisdom 4]]]) !>([(award-total:combat -.one) -.old]))
++  test-heritage-list
  =/  desks  (turn heritage-list:score |=([d=@tas *] d))
  =/  base  (silt (turn rules-base:score |=(r=rule:gm app.r)))
  (expect-eq !>([155 155 |]) !>([(lent desks) ~(wyt in (silt desks)) (lien desks |=(d=@tas (~(has in base) d)))]))
++  test-heritage-tip-text
  %+  expect-eq
    !>(['Do you have %chess? Why not?' '%chess misses you.' 'Be a hero. Bring back %chess.' 'Revive %chess and grow.'])
  !>([(heritage-tip:score %chess | 0) (heritage-tip:score %chess | 4) (heritage-tip:score %chess & 0) (heritage-tip:score %chess & 5)])
++  test-heritage-card-names
  =/  w  ~(. world [~nec at])
  %+  expect-eq
    !>([& & & & | |])
  !>  :*  (named:w 'Grove' 'Grove [alpha]' %grove)
          (named:w 'Maat (alpha)' 'Maat (alpha)' %maat)
          (named:w 'Temple-o-Chess' 'Temple-o-Chess' %templeochess)
          (named:w 'Chess' 'Fully Different' %chess)
          (named:w 'My Fake' 'Chess' %chess)
          (named:w '' 'Chess' %chess)
      ==
++  test-regular-suspended-does-not-count
  =/  first  (daily-awards:score 3 catalog:score ~ ~ [~ ~] fresh:combat)
  (expect-eq !>(~) !>(-.first))
++  test-score-ignores-old-verse-browser-claim
  =/  first  (daily-awards:score 3 catalog:score (malt ~[[%verse-read 9]]) ~ [~ ~] fresh:combat)
  (expect-eq !>(~) !>(-.first))
++  test-hi-any-peer-dedup
  =/  g  (hello-sent:score at ~bud fresh:combat)
  =.  g  (hello-sent:score at ~bud g)
  =.  g  (hello:score at ~bud g)
  =.  g  (hello:score at ~bud g)
  =/  row  (day-view:score today:a g)
  (expect-eq !>([1 1]) !>([(~(got by totals.row) %hi-sent) (~(got by totals.row) %hi-received)]))
++  test-tips-and-unique-rules
  =/  ids  (turn catalog:score |=(r=rule:gm id.r))
  =/  keys  (silt ids)
  =/  ok  (levy catalog:score |=(r=rule:gm &(|(=(%heritage mode.r) =(=(id.r %noltbook-gossip) =('' (tip-text:score r)))) (lte (met 3 hint.r) 280))))
  (expect-eq !>([& &]) !>([=((lent ids) ~(wyt in keys)) ok]))
++  test-retired-gossip-tip-still-earns-cunning
  =/  r  (need (get-rule:score %noltbook-gossip fresh:combat))
  =/  g  (set-rule:score r(hint 'Legacy tip') fresh:combat)
  =/  api  ~(. game-view [~nec at])
  =/  tip  (opening:api 0x1 g | ~ ~)
  =/  saved  (need (get-rule:score %noltbook-gossip g))
  =/  awards  (daily-awards:score 3 (all:score g) (malt ~[[%noltbook-gossip 4]]) ~ [~ ~] g)
  (expect-eq !>(['' 'rule' & ~[[%noltbook-gossip %cunning 2]]]) !>([(text:a (rule:api saved) 'hint') (text:a tip 'kind') !=('noltbook-gossip' (text:a tip 'id')) -.awards]))
++  test-verse-tip-gated-on-same-draw
  =/  api  ~(. game-view [~nec at])
  =/  on  (opening:api 0x3 fresh:combat & ~ ~)
  =/  off  (opening:api 0x3 fresh:combat | ~ ~)
  =/  regular  (opening:api 0x1 fresh:combat & ~ ~)
  (expect-eq !>(['verse' '/verse/verse.svg' 'rule' 'rule']) !>([(text:a on 'kind') (text:a on 'source') (text:a off 'kind') (text:a regular 'kind')]))
++  test-activity-preview-matches-settlement
  =/  api  ~(. game-view [~nec at])
  =/  rule  (need (get-rule:score %tlon-post fresh:combat))
  =/  table  (arr:a (rule:api rule) 'pointsByCount')
  =/  awards  (daily-awards:score 3 ~[rule] (malt ~[[%tlon-post 40]]) ~ [~ ~] fresh:combat)
  (expect-eq !>([17 n+'4' 4]) !>([(lent table) (snag 16 table) (award-total:combat -.awards)]))
++  test-new-desk-rule-requires-no-feed
  =/  r=rule:gm  [%desk-sample %sample %speed %present 2 'Run Sample to earn Speed.']
  =/  g  (set-rule:score r fresh:combat)
  =/  live  (silt ~[%sample])
  =/  off  (daily-awards:score 3 (all:score g) ~ ~ [~ ~] g)
  =/  first  (daily-awards:score 3 (all:score g) ~ live [~ ~] +.off)
  =/  again  (daily-awards:score 3 (all:score g) ~ live [~ ~] +.first)
  =/  api  ~(. game-view [~nec at])
  =/  tip  (opening:api 0x3 g & ~ ~)
  (expect-eq !>([~ ~[[%desk-sample %speed 2]] ~ 'new-rule' hint.r]) !>([-.off -.first -.again (text:a tip 'kind') (text:a tip 'text')]))
++  test-weight-override-used-by-settlement-and-hint
  =/  r  (need (get-rule:score %tlon-post fresh:combat))
  =/  g  (set-rule:score r(weight 2, hint 'Post on Tlon for Strength.') fresh:combat)
  =/  result  (daily-awards:score 3 (all:score g) (malt ~[[%tlon-post 4]]) ~ [~ ~] g)
  (expect-eq !>([4 'Post on Tlon for Strength.']) !>([(award-total:combat -.result) (text:a (tip-for 'tlon-post' g) 'text')]))
::  the first opening, by nonce, that shows the tip for .id
++  tip-for
  |=  [id=@t g=game:gm]
  ^-  json
  =/  api  ~(. game-view [~nec at])
  =/  n=@ud  1
  |-  ^-  json
  =/  o  (opening:api `@ux`n g | ~ ~)
  ?:  |(=(id (text:a o 'id')) (gte n 2.000))  o
  $(n +(n))
++  test-heritage-tips-share-the-openings
  =/  api  ~(. game-view [~nec at])
  =/  ids  (silt (turn heritage-rules:score |=(r=rule:gm id.r)))
  =/  kinds
    %+  turn  (gulf 1 200)
    |=  n=@ud
    =/  o  (opening:api `@ux`n fresh:combat | ~ ~)
    (~(has in ids) (@tas (text:a o 'id')))
  =/  old  (lent (skim kinds |=(k=? k)))
  (expect-eq !>([& &]) !>([(gth old 20) (lth old 80)]))
++  test-midnight-activity-separate-from-previous-day
  =/  day  today:a
  =/  before  (earn:a blank %tlon-post 5)
  =/  b  ~(. activity [~nec (add at ~d1) ~])
  =/  after  (earn:b before %tlon-post 5)
  =/  now  (add at ~d1)
  =/  one  (complete:score now [now 0 ~ ~ ~ ~] [0 0 0 0 0 0] [0 %init ~ ~ %daily] [0 0 0] g.after ~ [~ ~])
  =/  current  (day-view:score +(day) +.one)
  (expect-eq !>([1 1]) !>([strength.-.one (~(gut by totals.current) %tlon-post 0)]))
--
