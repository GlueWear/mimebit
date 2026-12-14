::  WebP image bytes; same representation as the native PNG mark.
|_  dat=@
++  grow
  |%
  ++  mime  [/image/webp [(add 8 (cut 3 [4 4] dat)) dat]]
  --
++  grab
  |%
  ++  mime  |=([p=mite q=octs] q.q)
  ++  noun  @
  --
++  grad  %mime
--
