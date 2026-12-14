/-  mb=mimebit, gm=mimebit-game
/+  rules=mimebit, combat=mimebit-game
|%
++  catalog
  ^-  (list rule:gm)
  (weld rules-base heritage-rules)
++  rules-base
  ^-  (list rule:gm)
  :~  [%desk-noltbook %noltbook %wisdom %present 2 'You earn Wisdom the first time Mimebit sees Noltbook running.']
      [%desk-groups %groups %guard %present 2 'Run Tlon Groups to earn Guard.']
      [%desk-glurff %glurff %speed %present 2 'Run Glurff to earn Speed the first time Mimebit sees it.']
      [%desk-rumors %rumors %cunning %present 2 'Start Paldev Rumors to earn Cunning.']
      [%desk-pals %pals %guard %present 2 'Start Pals to earn Guard.']
      [%desk-verse %verse %wisdom %present 1 'Keep Verse running for a point each day. The trait changes daily. A verse may turn up here.']
      [%desk-webterm %webterm %endurance %present 2 'Run Webterm to earn Endurance. You can send |hi from its Dojo.']
      [%desk-id %id %guard %present 2 'Start ID to earn Guard.']
      [%desk-ur808 %ur808 %cunning %present 2 'A live Ur808 desk earns Cunning.']
      [%desk-wopr %wopr %wisdom %present 2 'Start WOPR to earn Wisdom.']
      [%desk-ursketch %ursketch %speed %present 2 'Start Ursketch to earn Speed.']
      [%tlon-dm %groups %guard %activity 1 'Sending a Tlon DM to another ship builds Guard. Replies count too.']
      [%tlon-post %groups %strength %activity 1 'Posting in a Tlon channel builds Strength. Editing the same post adds nothing.']
      [%tlon-reply %groups %wisdom %activity 1 'Replying in a Tlon thread builds Wisdom.']
      [%tlon-group %groups %guard %activity 2 'Creating a Tlon group on your ship builds Guard.']
      [%tlon-join %groups %speed %activity 1 'Welcoming new members to a Tlon group you host builds Speed. Each ship counts once a day.']
      [%tlon-host %groups %endurance %activity 1 'Other ships posting in channels you host builds Endurance. Each visitor counts once a day.']
      [%glurff-world %glurff %strength %activity 3 'Publishing your first live Glurff builds Strength.']
      [%glurff-release %glurff %wisdom %activity 2 'Publishing a changed Glurff world builds Wisdom. The same release only counts once.']
      [%glurff-guest %glurff %endurance %activity 1 'Keeping a leased Glurff room occupied by guests builds Endurance at hourly checks.']
      [%glurff-sign %glurff %cunning %activity 1 'A visitor editing a sign in your Glurff builds Cunning.']
      [%glurff-call %glurff %speed %activity 2 'Joining someone in a call in your own Glurff builds Speed at hourly checks.']
      [%glurff-call-host %glurff %strength %activity 1 'Hosting a Glurff call with two people builds Strength, even while you are away.']
      [%glurff-post %glurff %speed %activity 1 'Sending messages through Noltbook in a Glurff room builds Speed.']
      [%glurff-visit %glurff %endurance %activity 1 'Spending time in Glurff builds Endurance. Noltbook can confirm your presence once per hour.']
      [%noltbook-dm %noltbook %guard %activity 1 'Sending DMs through apps using the Noltbook API builds Guard.']
      [%noltbook-post %noltbook %strength %activity 1 'Posting to a shared note through the Noltbook API builds Strength.']
      [%noltbook-gossip %noltbook %cunning %activity 1 '']
      [%noltbook-group %noltbook %guard %activity 2 'Hosting another Noltbook group with members builds Guard.']
      [%noltbook-publish %noltbook %wisdom %activity 1 'Hosting another Noltbook gossip note builds Wisdom.']
      [%noltbook-call %noltbook %guard %activity 2 'Share a Noltbook call with another ship to earn Guard. Mimebit checks hourly and on reported joins.']
      [%noltbook-call-host %noltbook %strength %activity 1 'Starting a Noltbook call that someone joins builds Strength.']
      [%noltbook-call-stay %noltbook %endurance %activity 1 'Sharing the same Noltbook call at two hourly checks builds Endurance.']
      [%rumors-received %rumors %cunning %activity 1 'Receiving distinct rumors in Paldev Rumors builds Cunning.']
      [%rumors-relay %rumors %endurance %activity 1 'Rebroadcasting a rumor your ship received builds Endurance.']
      [%id-ready %id %guard %activity 2 'Filling in your ID builds Guard once. A single field is enough.']
      [%id-share %id %guard %activity 2 'Growing your set of mutual ID exchanges builds Guard.']
      [%ur808-publish %ur808 %cunning %activity 2 'Publishing a new song in Ur808 builds Cunning. The demo is excluded.']
      [%ur808-remix %ur808 %wisdom %activity 1 'Publishing a remix credited to another ship builds Wisdom.']
      [%ursketch-save %ursketch %wisdom %activity 1 'Adding a new drawing to your Ursketch gallery builds Wisdom.']
      [%ursketch-round %ursketch %speed %activity 1 'Saving drawings from different Ursketch games builds Speed.']
      [%ursketch-collab %ursketch %guard %activity 1 'Saving a drawing with another credited artist builds Guard.']
      [%wopr-round %wopr %cunning %activity 1 'Playing a full WOPR round builds Cunning. Practice games are excluded.']
      [%wopr-finish %wopr %endurance %activity 2 'Finishing a multiplayer WOPR game you took part in builds Endurance.']
      [%wopr-return %wopr %wisdom %activity 2 'Predicting the right player to return after elimination in WOPR builds Wisdom.']
      [%pals-mutual %pals %guard %activity 2 'Growing your circle of mutual pals builds Guard. A friendship counts once across Pals and Noltbook.']
      [%hi-received %mimebit %guard %activity 1 'A hello from another ship helps build Guard. Each sender counts once a day.']
      [%hi-sent %mimebit %speed %activity 1 'Sending |hi outside your fleet builds Speed. Each ship counts once per day.']
      [%hours %mimebit %endurance %system 1 'An awake ship builds Endurance through hourly observations.']
      [%distribution %mimebit %strength %system 1 'Serving a desk with observed subscribers builds Strength.']
      [%fleet-available %mimebit %guard %system 1 'Fleet ships that answer their daily check build Guard.']
      [%fleet-distribution %mimebit %strength %system 2 'Apps published by fleet ships that answered build Strength.']
      [%pals-present %pals %guard %system 1 'Your first mutual pal in Pals or Noltbook builds Guard.']
      [%route-ack %mimebit %speed %system 1 'Fresh routing keepalive acknowledgements build a little Speed.']
      [%moons-live %mimebit %cunning %system 1 'Moons that answered today build Cunning.']
  ==
::  Heritage desks: apps from Urbit's past. Having one, even suspended, pays
::  +1 once; one of its own agents running pays +4 more, once. Either needs
::  the desk's app card to carry the app's title or the desk's name.
++  heritage-list
  ^-  (list [desk=@tas trait=trait:mb title=@t])
  :~
      ::  strength
      [%albums %strength 'Albums']
      [%atlas %strength 'Atlas']
      [%basket %strength 'Basket']
      [%blog %strength 'Blog']
      [%board %strength 'Board']
      [%canvas %strength 'Canvas']
      [%cave %strength 'Cave']
      [%channel %strength 'Channel']
      [%deskjam %strength 'Deskjam']
      [%engram %strength 'Engram']
      [%eyas %strength 'Eyas']
      [%feature %strength 'Feature']
      [%file-share %strength 'File-Share']
      [%forms %strength 'Forms']
      [%grove %strength 'Grove [alpha]']
      [%hydra %strength 'Hydra']
      [%inet2022 %strength 'Invisible Networks 2022']
      [%inet2023 %strength 'Invisible Networks 2023']
      [%page %strength 'Page']
      [%pantheon %strength 'Pantheon']
      [%plan %strength 'Plan']
      [%plug %strength 'Plug']
      [%portal %strength 'Portal']
      [%scratch %strength 'Scratch']
      [%studio %strength 'Studio']
      [%trill %strength 'Trill']
      ::  speed
      [%campfire %speed 'Campfire']
      [%chatstead %speed 'Chatstead']
      [%click %speed 'Click (game)']
      [%crow %speed 'Crow']
      [%escape %speed 'EScape']
      [%faux %speed 'Faux']
      [%gate %speed 'Gate']
      [%gather %speed 'Gather']
      [%gato %speed 'gato']
      [%homestead %speed 'homestead']
      [%hut %speed 'Hut']
      [%lemur %speed 'Lemur']
      [%live %speed 'Live']
      [%micro %speed 'Micro']
      [%near %speed 'Near']
      [%orca %speed 'Orca']
      [%penpai %speed 'PenpAI']
      [%pongo %speed 'Pongo']
      [%pony %speed 'Pony']
      [%radio %speed 'Radio']
      [%surface %speed 'Surface']
      [%tile %speed 'Tile']
      [%transit %speed 'Transit']
      [%turf %speed 'Turf']
      [%urbhue %speed 'Hue']
      [%zlack %speed 'zlack']
      ::  guard
      [%aera %guard 'Aera']
      [%ballot %guard 'Ballot']
      [%bless %guard 'Bless']
      [%bord %guard 'bord']
      [%crunch %guard 'crunch']
      [%emissary %guard 'Emissary']
      [%expo %guard 'Expo']
      [%face %guard 'Face']
      [%fart %guard 'Fart']
      [%farttwo %guard 'Fart 2']
      [%gora %guard 'Gora']
      [%graph-store %guard 'Graph Store']
      [%handshake %guard 'Handshake']
      [%keep %guard 'Keep']
      [%mask %guard 'Mask']
      [%minaera %guard 'Minaera']
      [%peat %guard 'Peat']
      [%places %guard 'Places']
      [%prayers %guard 'Prayers']
      [%safe %guard 'Safe']
      [%sentinel %guard 'Sentinel']
      [%squad %guard 'Squad']
      [%straw %guard 'Straw']
      [%tally %guard 'Tally']
      [%whom %guard 'Contacts']
      [%zone %guard 'Zone']
      ::  wisdom
      [%ama %wisdom 'AMA']
      [%astrolabe %wisdom 'Astrolabe']
      [%ccrur %wisdom 'CCRUR']
      [%cell %wisdom 'Cell']
      [%docs %wisdom 'Docs']
      [%feeds %wisdom 'Feeds']
      [%funes-notes %wisdom 'Funes Notes']
      [%graph-query %wisdom 'graph query']
      [%headline %wisdom 'Headline RSS']
      [%heed %wisdom 'Heed']
      [%hits %wisdom 'Hits']
      [%journal %wisdom 'Journal']
      [%kenning %wisdom 'Kenning']
      [%landscape %wisdom 'Landscape']
      [%maat %wisdom 'Maat (alpha)']
      [%membrane %wisdom 'Membrane']
      [%mentat %wisdom 'Mentat']
      [%noodle %wisdom 'Noodle']
      [%proposal-nested-goals %wisdom 'Nested Goals']
      [%quorum %wisdom 'Quorum']
      [%recipe-book %wisdom 'Recipe book']
      [%sphinx %wisdom 'Sphinx']
      [%talk %wisdom 'Talk']
      [%ufa %wisdom 'Urbit Feed Aggregator']
      [%wiki %wisdom 'Wiki']
      [%yijing %wisdom 'Yi Jing']
      ::  cunning
      [%alphabet %cunning 'Alphabet']
      [%bitcoin %cunning 'Bitcoin']
      [%bizbaz %cunning 'Bizbaz']
      [%books %cunning 'Books']
      [%cgol %cunning 'Cgol']
      [%chess %cunning 'Chess']
      [%classifieds %cunning 'Classifieds']
      [%dukebox %cunning 'Dukebox']
      [%fund %cunning 'Fund']
      [%hodl %cunning 'Hodl']
      [%laurel %cunning 'laurel']
      [%million %cunning 'Million $ Urbit app']
      [%osmosis %cunning 'Osmosis']
      [%pokur %cunning 'Pokur']
      [%pokur-server %cunning 'Pokur server']
      [%scooore %cunning 'Scooore']
      [%slab %cunning 'Slab']
      [%slam %cunning 'Slam']
      [%tahuti %cunning 'Tahuti (beta)']
      [%templeochess %cunning 'Temple-o-Chess']
      [%uniswap %cunning 'Uniswap']
      [%urbit-go %cunning 'Go']
      [%urbitswap %cunning 'Urbitswap']
      [%urdl %cunning 'Urdl']
      [%volt %cunning 'Volt']
      [%wrdu %cunning 'Wrdu']
      ::  endurance
      [%ahoy %endurance 'Ahoy']
      [%app-store %endurance 'App Store']
      [%argo %endurance 'Argo']
      [%citadel %endurance 'Citadel']
      [%cliff %endurance 'Cliff']
      [%fafa %endurance 'Fafa']
      [%fleet %endurance 'fleet']
      [%fount %endurance 'Fount']
      [%garden %endurance 'System']
      [%grafter %endurance 'yard']
      [%graph %endurance 'graph']
      [%homunculus %endurance 'Homunculus']
      [%houston %endurance 'Houston']
      [%monkey %endurance 'Monkey']
      [%oger %endurance 'Oger']
      [%park %endurance 'Park']
      [%picture %endurance 'Picture']
      [%realm %endurance 'Realm']
      [%sanctum %endurance 'Sailbox']
      [%seer %endurance 'Seer']
      [%silo %endurance 'Silo']
      [%trackur %endurance 'Trackur']
      [%vita %endurance 'Vita']
      [%yard %endurance 'yard']
      [%zig %endurance 'Uqbar Development Suite']
  ==
++  heritage-rules
  ^-  (list rule:gm)
  %+  turn  heritage-list
  |=  [desk=@tas trait=trait:mb title=@t]
  [(cat 3 'desk-' desk) desk trait %heritage 1 '']
++  revival  4
++  revived
  |=  key=@tas
  ^-  @tas
  (cat 3 key '-live')
::  Opening tips for a heritage desk, the desk's name in the middle.
++  heritage-tip
  |=  [desk=@tas asleep=? n=@ud]
  ^-  @t
  =/  away=(list [@t @t])
    :~  ['Do you have ' '? Why not?']
        ['Old apps never die. Find ' '.']
        ['' ' was here first. Give it a home.']
        ['Dig up ' ' for a heritage point.']
        ['' ' misses you.']
        ['A real collector has ' '.']
    ==
  =/  home=(list [@t @t])
    :~  ['Be a hero. Bring back ' '.']
        ['' ' is asleep on your ship. Wake it for a bonus.']
        ['Revive ' ' and grow.']
    ==
  =/  rows  ?:(asleep home away)
  =/  row  (snag (mod n (lent rows)) rows)
  (rap 3 ~[-.row '%' desk +.row])
::  Verse pays one point a day; the trait follows the calendar.
++  verse-trait
  |=  day=@ud
  ^-  trait:mb
  (snag (mod day 6) traits:rules)
::  Maximum distinct qualifying observations per UTC day. At weight 1,
::  four contributions earn two points and sixteen earn four.
++  limit
  |=  key=@tas
  ^-  @ud
  ?+  key  1
    ?(%tlon-post %tlon-dm %noltbook-post %noltbook-dm %glurff-post)  16
    ?(%tlon-reply %noltbook-gossip %ursketch-save %rumors-received %wopr-round)  9
    ?(%tlon-join %tlon-host %glurff-sign %glurff-guest %glurff-visit %glurff-call-host %ursketch-round %rumors-relay %hi-sent %hi-received)  4
    ?(%ur808-publish %id-share %pals-mutual %glurff-call %noltbook-call)  4
  ==
::  Suppress the retired tip even on ships carrying a saved copy of it.
::  The rule and its daily reward remain active.
++  tip-text
  |=  r=rule:gm
  ^-  @t
  ?:(=(id.r %noltbook-gossip) '' hint.r)
++  all
  |=  g=game:gm
  ^-  (list rule:gm)
  =/  base  (malt (turn catalog |=(r=rule:gm [id.r r])))
  ~(val by (~(uni by base) rules.g))
++  get-rule
  |=  [key=@tas g=game:gm]
  ^-  (unit rule:gm)
  =/  override  (~(get by rules.g) key)
  ?^  override  override
  (find-rule key catalog)
++  find-rule
  |=  [key=@tas rows=(list rule:gm)]
  ^-  (unit rule:gm)
  ?~  rows  ~
  ?:  =(key id.i.rows)  `i.rows
  $(rows t.rows)
++  set-rule
  |=  [r=rule:gm g=game:gm]
  ^-  game:gm
  ?>  &((lth ~(wyt by rules.g) 32) (lte weight.r 10) (lte (met 3 hint.r) 280) !=(0 id.r) !=(0 app.r))
  =/  old  (get-rule id.r g)
  ::  New rules use a local desk presence read. Other modes need a provider.
  ?~  old
    ?>  ?=(?(%present %heritage) mode.r)
    g(rules (~(put by rules.g) id.r r), announced `id.r)
  ?>  &(=(mode.r mode.u.old) =(app.r app.u.old))
  g(rules (~(put by rules.g) id.r r), announced `id.r)
++  empty-day  ^-  day-counts:gm  [~ 0 ~]
++  day-view
  |=  [day=@ud g=game:gm]
  (fall (~(get by daily.g) day) empty-day)
++  put-day
  |=  [day=@ud counts=day-counts:gm g=game:gm]
  ^-  game:gm
  =/  recent
    %-  malt
    (skim ~(tap by daily.g) |=([old=@ud day-counts:gm] (gte +(old) day)))
  g(daily (~(put by recent) day counts))
++  count
  |=  [today=@ud key=@tas quantity=@ud g=game:gm]
  ^-  game:gm
  =/  old  (day-view today g)
  =/  before  (fall (~(get by totals.old) key) 0)
  (put-day today old(totals (~(put by totals.old) key (add before quantity))) g)
++  hello
  |=  [now=@da who=@p g=game:gm]
  ^-  game:gm
  =/  today  (day:rules now)
  =/  row  (day-view today g)
  ?:  |((gte ~(wyt in greeted.row) (limit %hi-received)) (~(has in greeted.row) who))  g
  =/  next  (put-day today row(greeted (~(put in greeted.row) who)) g)
  (count today %hi-received 1 next)
++  hello-sent
  |=  [now=@da who=@p g=game:gm]
  ^-  game:gm
  =/  today  (day:rules now)
  =/  id=@tas  (cat 3 'hi-sent-' (scot %p who))
  ?:  =([~ today] (~(get by sequences.g) id))  g
  =/  row  (day-view today g)
  ?:  (gte (~(gut by totals.row) %hi-sent 0) (limit %hi-sent))  g
  ::  Remove expired outgoing greeting keys. Other source watermarks persist.
  =/  current
    %-  malt
    %+  skim  ~(tap by sequences.g)
    |=  [key=@tas value=@ud]
    |(!=('hi-sent-' (end 3^8 key)) =(value today))
  (count today %hi-sent 1 g(sequences (~(put by current) id today)))
++  top-hour
  |=  now=@da
  ^-  @da
  (mul (add 1 (div now ~h1)) ~h1)
++  hour
  |=  [at=@da g=game:gm]
  ^-  game:gm
  =/  today  (day:rules at)
  =/  old  (day-view today g)
  =/  bit  (bex (mod (div at ~h1) 24))
  (put-day today old(hours (con hours.old bit)) g)
++  bits
  |=  n=@ud
  =/  number=@ud  0
  |-  ^-  @ud
  ?:  =(0 n)  number
  $(n (rsh 0 n), number (add number (end 0 n)))
++  curve
  |=  [weight=@ud n=@ud]
  ^-  @ud
  p:(sqt (mul (mul weight weight) n))
::  .found: heritage desks whose app card checks out, and those of them
::  with one of their own agents running.
+$  found  [titled=(set @tas) running=(set @tas)]
++  complete
  |=  [now=@da observed=snapshot:mb stats=powers:mb journal=journal:mb fleet=[answered=@ud published=@ud moons=@ud] g=game:gm present=(set @tas) =found]
  ^-  [powers:mb game:gm]
  =/  today  (day:rules now)
  =/  done  (dec today)
  ?.  (fresh-day:rules done settled.g)  [stats g]
  =/  row  (day-view done g)
  =/  totals  totals.row
  =/  hour-count  (bits hours.row)
  =.  totals  (~(put by totals) %hours (div hour-count 4))
  ::  Fleet counts are for the day being settled (see settle:fleet).
  ::  Every kind of ship counts the same for answering; only published apps
  ::  earn more, so a label alone never adds points.
  =.  totals  (~(put by totals) %fleet-available (min 4 answered.fleet))
  =.  totals  (~(put by totals) %fleet-distribution (min 3 published.fleet))
  ::  Our own moons, heard from in the last day.
  =.  totals  (~(put by totals) %moons-live (min 3 moons.fleet))
  =/  served
    (skim distributions.observed |=(d=distribution:mb &(available.d (gth subscribers.d 0))))
  =.  totals  (~(put by totals) %distribution (min 3 (lent served)))
  ::  Track an acknowledged sequence only within the same routing connection.
  =/  link  keepalive.observed
  =^  native-totals  g
    ?~  link  [totals g]
    =/  fingerprint=@ud  `@ud`(sham [peer.u.link rift.u.link life.u.link bone.u.link])
    =/  prior  (~(get by last-native.g) %route-anchor)
    =/  before  (~(get by last-native.g) %route-seq)
    =?  totals  &(?=(^ before) =(prior `fingerprint))
      (~(put by totals) %route-ack ?:((gth current.u.link u.before) (min 9 (sub current.u.link u.before)) 0))
    [totals g(last-native (malt `(list [@tas @ud])`~[[%route-anchor fingerprint] [%route-seq current.u.link]]))]
  =.  totals  native-totals
  =/  result
    (daily-awards done (all g) totals present found g)
  =.  g  +.result
  =/  record=ledger:gm  [done -.result totals hour-count]
  =/  newer  (~(get by daily.g) today)
  =.  g  g(settled `done, daily ?~(newer ~ (malt ~[[today u.newer]])), ledger (scag 14 `(list ledger:gm)`[record ledger.g]))
  =.  g  (credit:combat done (award-total:combat -.result) g)
  [(apply-awards:combat stats -.result) g]
++  daily-awards
  |=  [day=@ud catalog=(list rule:gm) totals=(map @tas @ud) present=(set @tas) =found g=game:gm]
  ^-  [(list award:gm) game:gm]
  =/  earned=(list award:gm)  ~
  |-  ^-  [(list award:gm) game:gm]
  ?~  catalog  [(flop earned) g]
  =/  r  i.catalog
  =/  key  id.r
  =/  amount=@ud  0
  ?-  mode.r
    %present
      ::  Current rules require a live desk. Historical rules can also
      ::  recognise a suspended desk. Verse pays once each live day.
      ?:  &((~(has in present) app.r) |(=(key %desk-verse) !(~(has in held.g) key)))
        =.  g  g(held (~(put in held.g) key))
        =/  verse=?  =(key %desk-verse)
        =.  amount  ?:(verse 1 weight.r)
        =/  trait=trait:mb  ?:(verse (verse-trait day) trait.r)
        $(catalog t.catalog, earned ?:(=(0 amount) earned [[key trait amount] earned]))
      $(catalog t.catalog)
    %heritage
      ?:  =(0 weight.r)  $(catalog t.catalog)
      =/  back  (revived key)
      =/  have=?  &((~(has in titled.found) app.r) !(~(has in heritage.g) key))
      =/  woke=?  &((~(has in running.found) app.r) !(~(has in heritage.g) back))
      =?  earned  have  [[key trait.r weight.r] earned]
      =?  g  have  g(heritage (~(put in heritage.g) key))
      =?  earned  woke  [[back trait.r revival] earned]
      =?  g  woke  g(heritage (~(put in heritage.g) back))
      $(catalog t.catalog)
    ?(%activity %system)
      =/  units  (fall (~(get by totals) key) 0)
      =?  units  =(%activity mode.r)  (min units (limit key))
      =.  amount  (curve weight.r units)
      $(catalog t.catalog, earned ?:(=(0 amount) earned [[key trait.r amount] earned]))
  ==
--
