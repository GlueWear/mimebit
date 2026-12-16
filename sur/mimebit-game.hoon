/-  mb=mimebit, dk=docket, ft=fleet
|%
+$  duel-status
  ?(%pending %committing %completed %declined %withdrawn %expired %unavailable %incompatible %interrupted)
::  A Mimebit's place on its birth certificate: overall and within its type.
+$  rank  [number=@ud kind=@ud]
::  .lanes and .replay only drive the replay animation.
+$  battle
  [winner=(unit @p) upset=? roll=@ud lanes=(list @tas) replay=@ux]
+$  award  [rule=@tas trait=trait:mb points=@ud]
::  .own and .revealed are each side's secret salt.
+$  duel
  $:  id=@ux  peer=@p  challenger=@p  created=@da  until=@da  status=duel-status
      own=(unit @ux)  lock=(unit @ux)  revealed=(unit @ux)
      result=(unit battle)  awards=(list award)
  ==
+$  milestone  [met=@da win=(unit @da)]
+$  rule
  [id=@tas app=@tas trait=trait:mb mode=?(%present %heritage %activity %system) weight=@ud hint=@t]
+$  day-counts  [totals=(map @tas @ud) hours=@ud greeted=(set @p)]
+$  ledger  [day=@ud awards=(list award) totals=(map @tas @ud) hours=@ud]
::  Public projection. .week is XP earned per UTC day, oldest first,
::  ending today. .played and .victories count completed duels.
+$  public-profile
  $:  phase=@ud  met=@ud  won=@ud  display-name=@t
      fleet=(list view:ft)
      born=@da  played=@ud  victories=@ud
      week=(list @ud)
  ==
+$  app-ref  [desk=@tas provider=(unit @p) remote=@tas]
+$  app-docket  [ship=@p desk=@tas revision=* hash=@uv value=docket:dk]
+$  docket-cache  [at=@da data=app-docket]
::  A pal's apps, each with when its desk first arrived on their ship.
+$  app-report  [day=@ud apps=(map app-ref @da)]
::  Where pals post. A Tlon channel and group; a group with its title and
::  how many posts and replies one ship made there this week.
+$  chan  [kind=@tas host=@p name=@tas]
+$  flag  [host=@p name=@tas]
+$  group-hit  [=flag title=@t posts=@ud]
::  .posted: our own new posts and replies per channel per UTC day.
::  .seen: today's post ids, so a repeated fact counts once.
::  .heard: each pal's latest report.
+$  talk
  $:  posted=(map chan (map @ud @ud))
      seen=[day=@ud ids=(set @uv)]
      heard=(map @p [day=@ud groups=(list group-hit)])
  ==
::  Where pals post in Noltbook. A public or private note, its host and
::  name, and how many posts one ship made there this week.
+$  note-hit  [host=@p id=@ta name=@t posts=@ud]
::  .ours: our list as worked out today. .heard: each pal's latest list.
+$  noted
  $:  ours=[day=@ud notes=(list note-hit)]
      heard=(map @p [day=@ud notes=(list note-hit)])
  ==
+$  remote-profile
  [at=@da value=public-profile]
+$  lookup  [request=@ux until=@da status=?(%waiting %unavailable %ready)]
+$  peer-action
  $%  [%invite id=@ux version=@ud sent=@da]
      [%accept id=@ux version=@ud digest=@ux]
      [%commit id=@ux digest=@ux]
      [%reveal id=@ux salt=@ux practice=?]
      [%cancel id=@ux reason=?(%declined %withdrawn %incompatible)]
      [%profile-request request=@ux]
      [%profile-answer request=@ux value=public-profile]
      [%apps-report day=@ud apps=(list [app-ref @da])]
      [%groups-report day=@ud groups=(list group-hit)]
      [%notes-report day=@ud notes=(list note-hit)]
      ::  fleet: how many ships subscribe to the desks you publish?
      [%fleet-ask nonce=@uv]
      [%fleet-subs nonce=@uv desks=(list [desk=@tas subs=@ud])]
  ==
::  What a fleet ship running Mimebit said about the desks it publishes.
::  .asked stays set until it answers: one open ask per ship, ever.
+$  reach  [asked=(unit [nonce=@uv at=@da]) desks=(list [desk=@tas subs=@ud]) at=(unit @da)]
+$  owner-action
  $%  [%challenge ship=@p]
      [%accept id=@ux]
      [%decline id=@ux]
      [%withdraw id=@ux]
      [%lookup ship=@p]
  ==
+$  game
  $:  duels=(map @ux duel)
      collection=(map @ud milestone)
      daily=(map @ud day-counts)
      settled=(unit @ud)
      ledger=(list ledger)
      held=(set @tas)
      heritage=(set @tas)
      last-native=(map @tas @ud)
      profiles=(map @p remote-profile)
      lookups=(map @p lookup)
      pals=(set @p)
      reports=(map @p app-report)
      reported=(unit @ud)
      sequences=(map @tas @ud)
      dockets=(map @tas docket-cache)
      earned=(map @ud @ud)
      weeks=(map @ud @ud)                             ::  by Monday's day number
      played=@ud
      victories=@ud
  ==
::  .meals counts today's feeds that earned a point; .watched holds the
::  finished duels the owner has seen played back.
+$  meals  [day=@ud n=@ud]
::  Only bounded, opaque day keys and aggregate checkpoints are persisted.
+$  meter
  $:  day=@ud
      seen=(map @tas (set @uv))
      marks=(map @tas @ud)
      songs=(set @uv)
  ==
+$  intake  [g=game m=meter]
::
::  Frozen 0.13 shapes. Only on-load reads these.
+$  input-13  [stats=powers:mb salt=@ux]
+$  duel-13
  $:  id=@ux  peer=@p  challenger=@p  created=@da  until=@da  status=duel-status
      own=(unit input-13)  lock=(unit @ux)  revealed=(unit input-13)
      result=(unit battle)  awards=(list award)
  ==
+$  public-profile-13
  $:  phase=@ud  met=@ud  won=@ud  display-name=@t
      fleet=(list view:ft)
      born=@da  played=@ud  victories=@ud
      week=(list @ud)
      total=(unit @ud)
  ==
+$  game-13
  $:  duels=(map @ux duel-13)
      collection=(map @ud milestone)
      daily=(map @ud day-counts)
      settled=(unit @ud)
      ledger=(list ledger)
      held=(set @tas)
      heritage=(set @tas)
      retention=(map @tas @ud)
      last-native=(map @tas @ud)
      rated=(map @p @ud)
      rated-day=@ud
      rated-count=@ud
      profiles=(map @p [at=@da value=public-profile-13])
      lookups=(map @p lookup)
      pals=(set @p)
      reports=(map @p app-report)
      reported=(unit @ud)
      rules=(map @tas rule)
      notice=(unit [id=@tas text=@t until=@da])
      announced=(unit @tas)
      sequences=(map @tas @ud)
      calls=(map [@tas @ux] [session=@ux at=@da social=? counted=? hosted=?])
      rumor-recent=(list @ux)
      dockets=(map @tas docket-cache)
      earned=(map @ud @ud)
      weeks=(map @ud @ud)
      played=@ud
      victories=@ud
  ==
+$  saved-11
  $:  %11  core=state-0:mb  social=social-13:mb  journal=journal-13:mb  game=game-13
      =fleet:ft  reach=(map @p reach)  =meals  watched=(set @ux)  =meter
  ==
--
