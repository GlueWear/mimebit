::  Private Home cards. The existing meter keeps bounded numeric watermarks
::  across UTC rollovers. No transcript or remote profile fields.
/+  combat=mimebit-game, view=mimebit-json
|_  [our=@p now=@da]
+$  marks  (map @tas @ud)
::  Use small UTC day and second offsets in the owner API.
++  seconds  (div (sub now ~1970.1.1) ~s1)
++  today  (div seconds 86.400)
++  num  number:view
++  obj  pairs:enjs:format
++  read-mark
  |=  [m=marks k=@tas]
  ^-  @ud
  (~(gut by m) k 0)
++  enabled
  |=  m=marks
  =(0 (read-mark m %rumor-muted))
++  with-settings
  |=  [j=json m=marks]
  ^-  json
  ?.  ?=(%o -.j)  j
  o+(~(put by p.j) 'homeRumors' b+(enabled m))
++  draw
  |=  nonce=@ux
  ^-  @ud
  (mod (hash:combat [%mimebit-home-v1 our today nonce]) 16)
::  A special can replace only an ordinary tip. Derive a separate roll
::  so choosing a regular or heritage hint never selects a special.
++  offer
  |=  [base=json slot=@ud born=@da m=marks live=?]
  ^-  json
  ?.  ?=(%o -.base)  base
  ?.  =(`json`s+'rule' (~(gut by p.base) 'kind' ~))  base
  ?:  (lth slot 2)
    =/  last  (read-mark m %radio-day)
    ?.  (lth last today)  base
    %-  obj
    :~  ['kind' s+'radio']
        ['fallback' base]
        ['day' (num today)]
        ['edition' (num 1)]
        ['returning' b+&(!=(last 0) (gte today (add last 14)))]
        ['salt' s+(scot %ux (hash:combat [%mimebit-radio-v1 our born]))]
        ['cursor' (num (read-mark m %radio-index))]
        ['program' (num (read-mark m %radio-key))]
    ==
  ?.  &(=(2 slot) live (enabled m) (lth (read-mark m %rumor-day) today))  base
  %-  obj
  :~  ['kind' s+'rumor']
      ['fallback' base]
      ['day' (num today)]
      ['now' (num seconds)]
      ['after' (num (read-mark m %rumor-time))]
  ==
::  An expired tab, a double tap, or a second device cannot skip a card.
::  Program zero is the first set. At its end only a choice from the
::  next set's 48 keys can be accepted.
++  update
  |=  [verb=@tas args=(map @t @t) m=marks]
  ^-  (unit marks)
  =/  arg  |=(k=@t (~(gut by args) k ''))
  ?:  =(%home-rumors verb)
    ?:  =('on' (arg 'value'))  `(~(del by m) %rumor-muted)
    ?.  =('off' (arg 'value'))  ~
    `(~(put by m) %rumor-muted 1)
  ?.  =(%seen-opening verb)  ~
  =/  decimal
    |=  k=@t
    ^-  (unit @ud)
    =/  s  (arg k)
    ?:  (gth (met 3 s) 12)  ~
    (rush s dem)
  ?.  =(`today (decimal 'day'))  ~
  ?:  =('radio' (arg 'kind'))
    =/  index  (read-mark m %radio-index)
    ?.  &(=(`index (decimal 'cursor')) (lth (read-mark m %radio-day) today))  ~
    =/  key  (decimal 'program')
    ?~  key  ~
    =/  first  (mul (div index 30) 48)
    =/  valid=?
      ?:  =(29 (mod index 30))
        &((gth u.key first) (lte u.key (add first 48)))
      =(u.key (read-mark m %radio-key))
    ?.  valid  ~
    =.  m  (~(put by m) %radio-day today)
    =.  m  (~(put by m) %radio-index +(index))
    `(~(put by m) %radio-key u.key)
  ?.  &(=('rumor' (arg 'kind')) (enabled m) (lth (read-mark m %rumor-day) today))  ~
  =/  at  (decimal 'timestamp')
  ?~  at  ~
  ?.  &((gth u.at (read-mark m %rumor-time)) (lte u.at seconds) (lte seconds (add u.at 1.209.600)))  ~
  =.  m  (~(put by m) %rumor-day today)
  `(~(put by m) %rumor-time u.at)
--
