/-  mb=mimebit, gm=mimebit-game, ft=fleet
|%
+$  realm  ?(%test %live)
+$  policy
  $:  net=realm  issuer=@p  kid=@ud  pin=@ux  testers=(set @p)
      previous=(map [@p @ud] [pin=@ux last=@ud])
  ==
::  .number counts every Mimebit the issuer has registered; .kind counts
::  only those of the holder's type (1 = the first of its type).
+$  body
  [net=realm issuer=@p kid=@ud holder=@p number=@ud kind=@ud at=@da]
+$  certificate  [data=body signature=@ux]
+$  archive  [net=realm last=@ud entries=(map @p certificate)]
+$  office  [secret=@ux sealed=? records=archive]
+$  enrollment  [status=?(%waiting %failed %ready) answer=(unit certificate)]
+$  action
  $%  [%enroll-v1 net=realm kid=@ud]
      [%registered-v1 value=certificate]
      [%enable-registry ~]
      [%freeze-registry ~]
      [%import-registry value=archive]
      [%request-birth ~]
  ==
+$  book
  $:  registry=(unit office)  person=(unit enrollment)
      peers=(map @p certificate)
      frozen=(map @ux certificate)
  ==
::  Everything the agent saves.
+$  saved
  $:  %15
      core=state-0:mb
      social=social:mb
      journal=journal:mb
      game=game:gm
      fleet=fleet:ft
      reach=(map @p reach:gm)
      meals=meals:gm
      watched=(set @ux)
      meter=meter:gm
      births=book
      talk=talk:gm
      noted=noted:gm
  ==
+$  packet  [%v3 act=peer-action:gm cert=(unit certificate)]
::
::  Frozen shapes. Only on-load reads these.
+$  saved-14
  $:  %14
      core=state-0:mb
      social=social:mb
      journal=journal:mb
      game=game:gm
      fleet=fleet:ft
      reach=(map @p reach:gm)
      meals=meals:gm
      watched=(set @ux)
      meter=meter:gm
      births=book
      talk=talk:gm
  ==
+$  book-13
  $:  registry=(unit office)  person=(unit enrollment)
      peers=(map @p certificate)
      frozen=(map @ux certificate)
      retired=(map @tas rule:gm)
  ==
+$  saved-13  [%13 prior=saved-11:gm births=book-13 talk=talk:gm]
--
