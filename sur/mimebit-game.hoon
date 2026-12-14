/-  mb=mimebit, dk=docket, ft=fleet
|%
+$  duel-status
  ?(%pending %committing %completed %declined %withdrawn %expired %unavailable %incompatible %interrupted)
+$  input  [stats=powers:mb salt=@ux]
+$  battle
  [winner=(unit @p) upset=? roll=@ud lanes=(list @tas) replay=@ux]
+$  award  [rule=@tas trait=trait:mb points=@ud]
+$  duel
  $:  id=@ux  peer=@p  challenger=@p  created=@da  until=@da  status=duel-status
      own=(unit input)  lock=(unit @ux)  revealed=(unit input)
      result=(unit battle)  awards=(list award)
  ==
+$  milestone  [met=@da win=(unit @da)]
+$  rule
  [id=@tas app=@tas trait=trait:mb mode=?(%present %heritage %activity %system) weight=@ud hint=@t]
+$  notice  [id=@tas text=@t until=@da]
+$  day-counts  [totals=(map @tas @ud) hours=@ud greeted=(set @p)]
+$  ledger  [day=@ud awards=(list award) totals=(map @tas @ud) hours=@ud]
::  Public projection, version 2. .week is XP earned per UTC day, oldest
::  first, ending today. .played and .victories count completed duels.
+$  public-profile
  $:  phase=@ud  met=@ud  won=@ud  display-name=@t
      fleet=(list view:ft)
      born=@da  played=@ud  victories=@ud
      week=(list @ud)
  ==
+$  app-ref  [desk=@tas provider=(unit @p) remote=@tas]
+$  app-docket  [ship=@p desk=@tas revision=* hash=@uv value=docket:dk]
+$  docket-cache  [at=@da data=app-docket]
+$  app-report  [day=@ud apps=(set app-ref)]
+$  remote-profile
  [at=@da value=public-profile]
+$  lookup  [request=@ux until=@da status=?(%waiting %unavailable %ready)]
+$  peer-action
  $%  [%invite id=@ux version=@ud sent=@da]
      [%accept id=@ux version=@ud digest=@ux]
      [%commit id=@ux digest=@ux]
      [%reveal id=@ux stats=powers:mb salt=@ux practice=?]
      [%cancel id=@ux reason=?(%declined %withdrawn %incompatible)]
      [%profile-request request=@ux]
      [%profile-answer request=@ux value=public-profile]
      [%apps-report day=@ud apps=(list app-ref)]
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
      [%notice value=(unit notice)]
      [%rule-put value=rule]
      [%seen-rule id=@tas]
  ==
+$  call-check
  [session=@ux at=@da social=? counted=? hosted=?]
+$  game
  $:  duels=(map @ux duel)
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
      profiles=(map @p remote-profile)
      lookups=(map @p lookup)
      pals=(set @p)
      reports=(map @p app-report)
      reported=(unit @ud)
      rules=(map @tas rule)
      notice=(unit notice)
      announced=(unit @tas)
      sequences=(map @tas @ud)
      calls=(map [@tas @ux] call-check)
      rumor-recent=(list @ux)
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
+$  saved  [%9 prior=saved-8 meter=meter]
+$  saved-8
  $:  %8  core=state-0:mb  social=social:mb  journal=journal:mb  =game  =fleet:ft
      reach=(map @p reach)  =meals  watched=(set @ux)
  ==
::  Before 0.8.0: one counted feed a day, and duel playback was remembered per browser.
+$  saved-7  [%7 core=state-0:mb social=social:mb journal=journal:mb =game =fleet:ft reach=(map @p reach)]
::  Before 0.7.0: the same shape, but .collection was keyed by each rival's own galaxy.
+$  saved-6  [%6 core=state-0:mb social=social:mb journal=journal:mb =game =fleet:ft reach=(map @p reach)]
::  0.6.x: no fleet subscriber counts yet.
+$  saved-5  [%5 core=state-0:mb social=social:mb journal=journal:mb =game =fleet:ft]
::  0.5.0 and 0.6.0: the same shape, but .weeks was keyed by day/7 (Saturday weeks).
+$  saved-4  [%4 core=state-0:mb social=social:mb journal=journal:mb =game =fleet:ft]
::
::  Frozen 0.4.0 shapes. Only on-load reads these.
+$  fleet-description-3
  [public=? label=@t role=@t desks=(set @tas)]
+$  public-fleet-3
  [ship=@p description=fleet-description-3 status=@tas last-ok=(unit @da)]
+$  public-profile-3
  [phase=@ud met=@ud won=@ud display-name=@t fleet=(list public-fleet-3)]
+$  remote-profile-3  [at=@da value=public-profile-3]
+$  game-3
  $:  duels=(map @ux duel)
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
      fleet=(map @p fleet-description-3)
      profiles=(map @p remote-profile-3)
      lookups=(map @p lookup)
      pals=(set @p)
      reports=(map @p app-report)
      reported=(unit @ud)
      rules=(map @tas rule)
      notice=(unit notice)
      announced=(unit @tas)
      sequences=(map @tas @ud)
      calls=(map [@tas @ux] call-check)
      rumor-recent=(list @ux)
      dockets=(map @tas docket-cache)
  ==
+$  saved-3  [%3 core=state-0:mb social=social:mb journal=journal:mb game=game-3]
--
