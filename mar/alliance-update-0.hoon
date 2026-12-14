::  Gall validates facts from other ships with this desk's marks.
::  Fleet checks read a ship's published desks from its Treaty /alliance.
/-  ft=fleet
|_  data=alliance-update:ft
++  grow  |%
  ++  noun  data
  --
++  grab  |%
  ++  noun  alliance-update:ft
  --
++  grad  %noun
--
