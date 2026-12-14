/* ON THE WIRE. A thread through the gaps in a computer. Keep the 'radio'
   API fields and named draws for continuity across desk upgrades. */
function wireStory(ship, salt, key, stock, returning = false) {
  // A draw is named so changing one detail cannot reshuffle the rest.
  const seed = `${ship}|${salt}|${key}|`;
  function roll(name, n) {
    let x = 2166136261;
    for (const c of seed + name) x = Math.imul(x ^ c.charCodeAt(0), 16777619);
    x = Math.imul(x ^ (x >>> 16), 0x7feb352d);
    x = Math.imul(x ^ (x >>> 15), 0x846ca68b);
    return ((x ^ (x >>> 16)) >>> 0) % n;
  }
  const pick = (name, options) => options[roll(name, options.length)];
  function mix(name, options) {
    const a = [...options];
    for (let i = a.length - 1; i > 0; i--) {
      const j = roll(name + i, i + 1);
      [a[i], a[j]] = [a[j], a[i]];
    }
    return a;
  }
  const word = (name, words) => pick(name, words.split(' '));
  const desk = (name, words) => '%' + word(name, words);

  // Fixed banks keep the actors stable when the catalog changes mid-story.
  const source = word('borrow', 'scooore noodle books feeds million fafa keep board grove');
  const vowels = [...source].filter(c => 'aeiou'.includes(c));
  const doubled = vowels.filter(c => source.indexOf(c) !== source.lastIndexOf(c));
  const vowel = pick('letter', doubled.length ? doubled : vowels);
  const at = source.indexOf(vowel) + Number(source.includes(vowel.repeat(3)));
  const from = '%' + source, little = 'the little ' + vowel;
  const gap = '%' + source.slice(0, at) + '·' + source.slice(at + 1);
  const echo = vowel.repeat(5 + roll('sustain', 7));
  const flyer = desk('orbit', 'noodle straw basket deskjam mask hut slab plug tile page');
  const [lap, whoosh, trail] = pick('orbitmove', [
    ['lap', 'wheeeee', 'a tiny checkered flag'],
    ['pass', 'nyooooom', 'a very long scarf'],
    ['loop', 'zooooop', 'a little silver trail']
  ]);
  const turn = pick('curve', ['the fan', 'the copper loop', 'the clock pin', 'the reset button']);
  const print = desk('print', 'picture canvas studio scratch page');
  const thing = word('product', 'sunset snowflake hiccup shadow cloud daydream minute yawn bubble sneeze');
  const spare = 'the spare ' + thing;
  const maker = desk('toy', 'micro volt zig click board plug engram scratch');
  const part = word('part', 'dial button switch lever knob');
  const toy = pick('machine', ['giggle machine', 'moon polisher', 'thunder thimble', 'pocket rainbow', 'pudding printer']);
  const noise = word('sound', 'bip plip honk bwip ding');
  const crew = pick('backing', ['keepalives', 'lost packets', 'spare pixels', 'mutual pals', 'bent pins',
    'tiny delays', 'sleepy beeps', 'quiet clicks', 'slow blinks', 'unread hellos']);
  const home = desk('hall', 'hut grove campfire silo studio cave portal graph-store park citadel');
  const [food, topping, piece, sound] = pick('menu', [
    ['cake', 'frosting', 'a corner piece', 'ding'],
    ['popcorn', 'butter', 'the big bowl', 'pop pop pop'],
    ['waffles', 'syrup', 'the crispy one', 'pssssst'],
    ['ice cream', 'sprinkles', 'the first scoop', 'brrrr'],
    ['cookies', 'crumbs', 'the wonky one', 'crunch']
  ]);
  const [law, effect] = pick('measure', [
    ['optional gravity', 'hold on to the rug'],
    ['double tuesday', 'see you yesterday'],
    ['moon wheels', 'look both ways'],
    ['no bedtime', 'nobody yawn'],
    ['no slow motion', 'blink carefully'],
    ['sky pockets', 'check for loose change']
  ]);
  const prize = pick('medal', ['a foil star', 'a gold sticker', 'a victory snack', 'a very small crown', 'the shiny spoon']);
  const track = desk('race', 'cliff grove gate trackur yard park surface garden');
  const winner = pick('finish', ['the finish line', 'the starting line', 'the grandstand', 'the trophy']);

  // Interleave two little events, then let one get inside the other.
  const scenes = {
    borrow: [
      pick('loan', [
        `plink. a little ${vowel} just fell out of ${from}.`,
        `did you hear the ${vowel} fall out of ${from}?`,
        `“can we borrow one ${vowel}?” “ask ${from}.”`
      ]),
      pick('gap', [
        `${gap}. somebody put a cushion in the gap.`,
        `${gap} looks cold. lend it your scarf.`,
        `${gap}. psst. that dot’s saving a seat.`
      ]),
      pick('voice', [
        `${little} got into the fan. ${echo}!`,
        `first words from ${little}. “${echo}!”`,
        `echo in the copper pipe. ${vowel}? ${echo}!`
      ])
    ],
    orbit: [
      pick('mission', [
        `hear the rattle? ${flyer} is racing round ${turn}.`,
        `a little chalk arrow on ${turn}. ${flyer} went that way.`,
        `${flyer} took the bend at ${turn} on one pixel.`
      ]),
      pick('speed', [
        `left ear, right ear. there goes ${flyer}. ${whoosh}.`,
        `${flyer}, ${lap} two. ${whoosh}!`,
        `“was that ${flyer}?” “${whoosh}.” “yes.”`
      ]),
      pick('gift', [
        `${flyer} came home wearing ${trail}.`,
        `look under the chip. ${flyer}’s towing ${trail}.`,
        `who gave ${flyer} ${trail}?`
      ])
    ],
    copy: [
      pick('copydeal', [
        `“what’s in the clipboard?” “a ${thing}. careful.”`,
        `somebody saved a ${thing} in ${print}.`,
        `a whole ${thing} fits in one memory cell. just.`
      ]),
      pick('print2', [
        `two little clicks. ${print} made another ${thing}.`,
        `two ${thing}s. both say “one of a kind.”`,
        `somebody leaned on paste. now we have two ${thing}s.`
      ]),
      pick('original', [
        `${spare} wants to know which one’s the copy.`,
        `${spare} signed the original.`,
        `“after you.” “after you.” both ${thing}s are still there.`
      ])
    ],
    gadget: [
      pick('kit', [
        `behind the ${maker} chip. a ${toy}. still warm.`,
        `tiny screws on a saucer. ${maker}’s building a ${toy}.`,
        `“what’s humming under enter?” “the ${toy}.”`
      ]),
      pick('test', [
        `the ${part} on ${maker} goes up to tomorrow.`,
        `one poke on the ${part}. ${noise}. ${noise} ${noise}.`,
        `“what does this ${part} d${'o'.repeat(4 + roll('oo', 7))}?”`
      ]),
      pick('review', [
        `the ${toy} works! the ${part} fell off!`,
        `oh. that ${part} was the whole ${toy}.`,
        `“please stop tickling the ${toy}.”`
      ])
    ],
    neighbors: [
      pick('move', [
        `tiny feet under ${home}. the ${crew} are moving in.`,
        `“who lives under ${home}?” “the ${crew}.”`,
        `the ${crew} found a room behind ${home}.`
      ]),
      pick('furniture', [
        `the ${crew} ordered a sofa one byte wide.`,
        `a sofa for the ${crew}. “mind the pins!”`,
        `“sofa for the ${crew}?” “up one bit.”`
      ]),
      pick('door', [
        `sofa’s stuck in the gate. “turn it sideways!”`,
        `the sofa fits through a 0. how do we open the 0?`,
        `“take the legs off.” “ours or the sofa’s?”`
      ])
    ],
    kitchen: [
      pick('recipe', [
        `“${food}?” “shh. the chip’s still warming up.”`,
        `follow the smell of ${food} to the little heat sink.`,
        `tiny writing in the steam on the chip. “${food}.”`
      ]),
      pick('cooking', [
        `${sound}! hot little kitchen. cold little floor.`,
        `the fan smells like ${food}. so does the wind outside.`,
        `“${food}? in here?” “it was a recipe a second ago.”`
      ]),
      pick('share', [
        `${topping} in the keyboard. even the shift key’s sweet.`,
        `saved you ${piece}. under the space bar.`,
        `a trail of ${topping} leads straight to %talk.`
      ])
    ],
    vote: [
      pick('poll', [
        `bit 0 leans over to bit 1. “what about ${law}?”`,
        `a motion from the bottom row of pins. ${law}!`,
        `tiny meeting in the logic gate. all in favor of ${law}?`
      ]),
      pick('count', [
        `“how did the zeros vote?” “very quietly.”`,
        `%tally counted one yes and one very yes.`,
        `a tie! the dot on the i gets a vote.`
      ]),
      pick('law', [
        `${law} passed! ${effect}.`,
        `it’s official. ${law}. ${effect}.`,
        `first day of ${law}. ${effect}!`
      ])
    ],
    race: [
      pick('sprint', [
        `slowest bit to ${track} gets ${prize}.`,
        `a slow race down the ${track} wire. ${prize} for last.`,
        `last one round the ${track} chip wins ${prize}.`
      ]),
      pick('flaw', [
        `wait. ${winner} just moved.`,
        `photo finish at ${track}. say cheese very slowly.`,
        `a new record at ${track}. zero pixels per hour.`
      ]),
      pick('results', [
        `the clock ticked once. ${winner} won.`,
        `upset at ${track}! ${winner} takes it.`,
        `“who came in last?” “${winner}.”`
      ])
    ]
  };
  // Name the subject again when the previous line was a fortnight ago.
  if (returning) {
    scenes.borrow[2] = `${little} from ${from} just said “${echo}”.`;
    scenes.gadget[1] = `one poke on the ${toy} ${part}. ${noise}. ${noise} ${noise}.`;
    scenes.neighbors[2] = `the ${crew} got their sofa stuck in a logic gate.`;
    scenes.kitchen[2] = `remember the ${food}? ${topping} all over the keyboard.`;
    scenes.vote[1] = `last call for ${law}. even the dots can vote.`;
    scenes.race[2] = `slow race at ${track}. ${winner} won.`;
  }
  const endings = {
    borrow: {
      neighbors: vowel === 'o' ? 'the little o rolled under the sofa. now it’s got wheels.'
        : `${little} squeezed the sofa through the eye of an i.`,
      kitchen: `${little} fell asleep in the ${topping}. ${from} can wait.`,
      vote: `${little} voted for ${law}. it signed in cursive.`,
      race: `${little} took ${prize} back to ${from}. fits perfectly.`
    },
    orbit: {
      neighbors: `there goes ${flyer} again. with the sofa. ${whoosh}!`,
      kitchen: `that’s how ${flyer} got ${topping} on ${turn}.`,
      vote: `${flyer} does a victory ${lap} for ${law}. ${whoosh}!`,
      race: `${flyer} gave ${winner} a ride home. ${whoosh}!`
    },
    copy: {
      neighbors: `the sofa’s still outside. ${spare} pasted it indoors.`,
      kitchen: `${spare} got ${piece}. quick, paste another.`,
      vote: `${spare} voted twice. that explains ${law}.`,
      race: `${spare} copied the prize. one for each bit.`
    },
    gadget: {
      neighbors: `one ${noise} from the ${toy}. the sofa folds into a bit.`,
      kitchen: `oh. the ${part} on ${maker} makes ${food}. again!`,
      vote: `that ${part} on ${maker} turns ${law} on and off.`,
      race: `${winner} traded ${prize} for the ${toy}.`
    }
  };

  const left = mix('left', ['borrow', 'orbit', 'copy', 'gadget']);
  const right = mix('right', ['neighbors', 'kitchen', 'vote', 'race']);
  const guest = { borrow: little, orbit: flyer, copy: spare, gadget: 'the ' + toy }[left[0]];

  const initial = left[0] === 'borrow' ? vowel : guest.replace(/^(the |%)/, '')[0];

  // These are historical distribution shortcodes, never a claim of authorship.
  const origins = [
    ['~paldev', 'fafa picture scooore million face cliff'],
    ['~pocwet', 'deskjam hut journal squad straw tally docs'],
    ['~nodmyn-dosrux', 'noodle lemur houston basket vita'],
    ['~bitdeg', 'hits near'], ['~ridlyd', 'slam micro page board'],
    ['~tirrel', 'studio'], ['~pandux', 'turf'], ['~bacrys', 'pongo pokur']
  ];
  const [origin, desks] = pick('origin', origins);
  const stamp = `${desk('imprint', desks)} [${origin}]`;

  // Cards 1, 11, 21 and 30 revisit the same place. An early character
  // turns up in it, then the final whisper brings in the owner's ship.
  const place = pick('place', [
    [
      pick('room', ['tap tap. there’s a little gap between the 1 and the 0.',
        'a door just clicked shut between the 1 and the 0.',
        '“you live between the bits?” “yes. number 01.”']),
      `a rug between the bits. ${stamp} sewn into the hem.`,
      `${guest} moved in. two pairs of shoes by the door.`,
      `psst, ${ship}. key’s under the rug.`
    ],
    [
      pick('rail', ['chka chka. there’s a train under the keyboard.',
        'the space bar rattled. tiny train going through.',
        'hear the little wheels under shift? all aboard.']),
      `one ticket on the floor. ${stamp}.`,
      `${guest} got a window seat on the space bar express.`,
      `next stop, ${ship}. mind the gap between bits.`
    ],
    [
      pick('river', ['shhh. little oars in a river of solder.',
        'a ferry bell. right where the two wires meet.',
        '“how deep’s the current?” “about six pixels.”']),
      `a boat the size of a comma. ${stamp} on the bow.`,
      `${guest} paid the ferryman with a zero. it floated.`,
      `two short splashes mean home, ${ship}.`
    ],
    [
      pick('tea', ['that clink inside the chip? two tiny spoons.',
        '“where’s the kettle?” “on the warmest pin.”',
        'the chip just whistled. must be teatime.']),
      `bottom of a tiny teacup. ${stamp} in blue.`,
      `${guest} dunked a bit in the tea. just a nibble.`,
      `tea, ${ship}? one lump or zero?`
    ],
    [
      pick('garden', ['hear the rain? someone’s watering the circuit board.',
        'someone planted %grove between two transistors.',
        'tiny green shoots coming up between the pins.']),
      `a seed packet caught in the fan. ${stamp}.`,
      `${guest} grew a row of zeros. peas, probably.`,
      `look, ${ship}. a whole byte in a pod.`
    ],
    [
      pick('post', ['there’s a mail slot in the dot over the i.',
        'clack. a tiny postbox under the return key.',
        'the little red flag on the last pin just went up.']),
      `an envelope folded into a bit. ${stamp} on the flap.`,
      `a letter from ${guest}. just the letter ${initial}.`,
      `one very small |hi for ${ship}. lift with both hands.`
    ]
  ]);

  // Only stand-alone asides draw from the changing rule catalog.
  const a = '%' + pick('free', stock);
  const b = '%' + pick('visitor', stock.length > 1 ? stock.filter(d => '%' + d !== a) : stock);
  const asides = mix('scraps', [
    pick('dust', [`someone wrote ${a} in the dust on the fan.`,
      `shh. ${a} is building a nest out of curly braces.`,
      `“can ${a} come out?” “after the next tick.”`,
      `${a} drew a little face on the back of a bit.`]),
    pick('knock', [`${b} knocked twice. the second knock said “ow.”`,
      `“how far to ${b}?” “two blinks and a left.”`,
      `a tiny ${b} sticker on the bottom of the mouse.`,
      `${b} tied a bow in the wire. a packet’s trying it on.`]),
    ...mix('seams', [
      pick('bits', ['“half a pixel each?” “▌” “▐”', '“1?” “0.” “oh.” “no, zero.”',
        'two bits holding hands. 11.', 'a 0 on its side. still a 0.']),
      pick('pins', ['“mind the gap.” “that’s my bedroom.”', 'somebody’s hung the wash out on a wire.',
        'the pins are standing on tiptoe.', 'the last pin has a tiny sock on it.']),
      pick('keys', ['“where do the stairs go?” “up to shift.”', 'a small sneeze under the escape key.',
        '“leave a space.” “how big?” “about a mouse.”', 'a very small knock from inside caps lock.']),
      pick('clock', ['a little late today. the clock had to tie its shoes.',
        '“what time is it?” “tick.” “still?”', 'the clock skipped a beat. hopscotch.',
        'a whole picnic between tick and tock.']),
      pick('copper', ['ear to the wire. somebody’s peeling an orange.',
        '“pass it on.” “pass what on?” “the whisper.”',
        'a packet stopped to pet the mouse.', 'pspspsps. here, little packet.']),
      pick('dots', ['a pixel blinked. its reflection was late.',
        '“are we there yet?” “we’re the cursor.”', 'one dot. two dots. oh, footprints.',
        'a pixel slid off the screen. tiny plop.'])
    ]).slice(0, 3)
  ]);
  const out = [];
  for (let i = 0; i < 3; i++) {
    const x = left[i], y = right[i];
    const X = scenes[x], Y = scenes[y];
    if (x === 'orbit' && out.some(line => line.includes('your scarf')) && trail.includes('scarf')) {
      X[2] = `wave to ${flyer}! hey, that’s your scarf!`;
    }
    out.push(place[i], X[0]);
    if (i < 2) out.push(asides.pop());
    out.push(Y[0]);
    if (roll('splice' + i, 2)) out.push(X[1], Y[1], asides.pop(), X[2], Y[2]);
    else out.push(Y[1], asides.pop(), X[1], Y[2], X[2]);
    out.push(endings[x][y]);
  }
  out.push(place[3]);
  return out;
}

// Regenerate, compare and discard. Only the chosen key goes back to the ship.
function nextKey(ship, salt, set, stock, current) {
  const heard = new Set(current);
  let best, least = Infinity;
  for (let i = 1; i <= 48; i++) {
    const key = 48 * (set - 1) + i;
    const candidate = wireStory(ship, salt, key, stock);
    const overlap = candidate.reduce((n, line) => n + Number(heard.has(line)), 0);
    if (overlap < least) { best = key; least = overlap; }
    if (!overlap) break;
  }
  return best;
}

export function radioCard(ship, offer, catalog) {
  const { edition, cursor, salt, program } = offer;
  if (edition !== 1 || !Number.isSafeInteger(cursor) || cursor < 0 ||
      !Number.isSafeInteger(program) || program < 0 || !salt || !ship) return null;
  const stock = [...new Set(catalog.filter(r => r.weight > 0 &&
    (r.mode === 'heritage' || r.mode === 'present') && r.app !== 'radio' &&
    typeof r.app === 'string' && /^[a-z][a-z0-9-]{0,13}$/.test(r.app))
    .map(r => r.app))].sort();
  if (!stock.length) return null;
  const last = cursor % 30 === 29;
  const current = wireStory(ship, salt, program, stock, offer.returning && !last);
  const next = last ? nextKey(ship, salt, Math.floor(cursor / 30) + 1, stock, current) : program;
  return { text: current[cursor % 30], ack: { kind: 'radio', day: offer.day, cursor, program: next } };
}
