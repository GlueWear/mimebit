::  Fleet protocol, version 1: the other ships an owner runs.
::
::  A member is linked when that ship sends back a one-use code, so both
::  sides agreed. The owner's claims (kind, label) stay separate from what
::  was observed (answers to checks, apps the ship publishes through Treaty).
::  Nothing here is Mimebit-specific; another app could reuse it as is.
|%
++  version  1
+$  kind  ?(%backup %distribution %host %bot %dev %moon %other)
+$  status  ?(%unconfirmed %checking %ok %no-reply %rejected)
::  An open check. Treaty first; |hi only when Treaty never answers.
::  It stays open until some answer arrives, so a ship that is down never
::  has more than one request waiting in its queue.
+$  check  [nonce=@uv until=@da via=?(%treaty %hi) acked=? late=?]
+$  member
  $:  linked=@da
      =kind
      label=@t
      hidden=?                    ::  reserved for later; always %.n for now
      =status
      last-ok=(unit @da)          ::  last answer that arrived in time
      checked=(unit @ud)          ::  UTC day of the last check sent
      next-allowed=@da
      check=(unit check)
      served=(set @tas)           ::  desks it publishes, as its Treaty said
      served-at=(unit @da)
  ==
+$  code  [secret=@uv until=@da]
+$  fleet  [members=(map @p member) codes=(list code)]
::  What anyone may see about one member.
+$  view
  [ship=@p =kind label=@t =status last-ok=(unit @da) served=(list @tas)]
::  Treaty's alliance-update-0, as received from another ship.
+$  alliance-update
  $%  [%ini init=(set [ship=@p desk=@tas])]
      [%add ship=@p desk=@tas]
      [%del ship=@p desk=@tas]
  ==
--
