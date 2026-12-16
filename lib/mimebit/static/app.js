/* Mimebit client kit: one-ink LCD screens, synthesized sound, and the roster's sprites. */
'use strict';
const MB = (() => {
  const G = {
    heart: ['.#.#.', '#####', '#####', '.###.', '..#..'], heart3: ['#.#', '###', '.#.'], spark: ['.#.', '#.#', '.#.'], plus: ['.#.', '###', '.#.'],
    burst: ['#.#.#', '.###.', '##.##', '.###.', '#.#.#'], z: ['####', '..#.', '.#..', '####'], tear: ['#', '#'],
    food0: ['.###.', '#.###', '#####', '###.#', '.###.'], food1: ['..##.', '..###', '.####', '..#.#', '..##.'], food2: ['.....', '...##', '...##', '....#', '.....'], food3: ['.....', '.....', '.....', '...#.', '.....']
  };
  const reduce = window.matchMedia ? window.matchMedia('(prefers-reduced-motion: reduce)') : { matches: false };
  let muted = false;
  try { muted = localStorage.getItem('mb:muted') === '1'; } catch (e) {}

  // ---- sound: everything synthesized, through one gentle limiter; silent until a tap unlocks audio ----
  let ac = null, bus = null;
  const audioContext = () => {
    if (muted) return null;
    if (!ac) { const A = window.AudioContext || window.webkitAudioContext; if (!A) return null; ac = new A(); }
    return ac;
  };
  const au = () => {
    const a = audioContext();
    if (a?.state === 'suspended') a.resume().catch(() => {});
    return a;
  };
  // Create/resume inside the trusted tap. A blocked or interrupted audio
  // device must never leave the owner stuck on the first screen.
  const unlockAudio = async () => {
    let timer;
    try {
      const a = audioContext();
      if (a && a.state !== 'running') {
        await Promise.race([a.resume(), new Promise(done => { timer = setTimeout(done, 800); })]);
      }
    } catch (_) {
      // The visual hatch can still play.
    } finally { clearTimeout(timer); }
  };
  const out = (a) => {
    if (bus) return bus;
    bus = a.createDynamicsCompressor();
    bus.threshold.value = -10; bus.knee.value = 6; bus.ratio.value = 4; bus.attack.value = 0.003; bus.release.value = 0.15;
    bus.connect(a.destination); return bus;
  };
  const tone = (f, t, d, type, vol, f2) => {
    const a = au(); if (!a) return;
    const s = a.currentTime + t, o = a.createOscillator(), g = a.createGain();
    o.type = type || 'square'; o.frequency.setValueAtTime(f, s);
    if (f2) o.frequency.exponentialRampToValueAtTime(f2, s + d);
    const at = Math.min(0.01, d * 0.5);
    g.gain.setValueAtTime(0.0001, s); g.gain.exponentialRampToValueAtTime(vol || 0.05, s + at); g.gain.exponentialRampToValueAtTime(0.0001, s + d);
    o.connect(g); g.connect(out(a)); o.start(s); o.stop(s + d + 0.03);
    return o;
  };
  const hiss = (t, d, vol) => {
    const a = au(); if (!a) return;
    const n = Math.floor(a.sampleRate * d), b = a.createBuffer(1, n, a.sampleRate), ch = b.getChannelData(0);
    for (let i = 0; i < n; i++) ch[i] = (Math.random() * 2 - 1) * (1 - i / n);
    const s = a.createBufferSource(), g = a.createGain(); s.buffer = b; g.gain.value = vol || 0.08;
    s.connect(g); g.connect(out(a)); s.start(a.currentTime + t);
    return s;
  };
  const N = (semi) => 523.25 * Math.pow(2, semi / 12);
  const SFX = {
    wake: (v) => { tone(N(-5) * v, 0, 0.09, 'square', 0.05, N(7) * v); tone(N(12) * v, 0.13, 0.08, 'square', 0.05); },
    happy: (v) => [0, 4, 7, 12].forEach((s, i) => tone(N(s) * v, i * 0.07, 0.08, 'square', 0.045)),
    chomp: (v) => { tone(N(-12) * v, 0, 0.06, 'square', 0.05, N(-19) * v); hiss(0, 0.04, 0.05); },
    ding: (v) => tone(N(19) * v, 0, 0.18, 'triangle', 0.07),
    sad: (v) => { tone(N(7) * v, 0, 0.28, 'triangle', 0.07, N(4) * v); tone(N(3) * v, 0.3, 0.45, 'triangle', 0.07, N(-2) * v); },
    lock: () => [0, 0.1, 0.2].forEach((t) => tone(N(24), t, 0.04, 'square', 0.03)),
    lunge: (v) => tone(N(-17) * v, 0, 0.08, 'square', 0.04, N(-5) * v),
    hit: () => { hiss(0, 0.09, 0.09); tone(N(-12), 0, 0.12, 'square', 0.05, N(-28)); },
    win: (v) => { [0, 4, 7, 12, 16].forEach((s, i) => tone(N(s) * v, i * 0.06, 0.07, 'square', 0.045)); tone(N(24) * v, 0.34, 0.2, 'triangle', 0.06); },
    tick: (v) => tone(N(12) * v, 0, 0.04, 'square', 0.03),
    comet: () => {
      if (muted || document.hidden || !ac || ac.state !== 'running') return;
      const started = ac.currentTime;
      // Keep the sources for this hatch only so skipping it cancels future notes.
      const sounds = [
        tone(N(24), 0, 1.4, 'triangle', 0.035, N(0)), hiss(0.3, 1.1, 0.015),
        tone(N(-24), 1.5, 0.3, 'square', 0.07, N(-36)), hiss(1.5, 0.35, 0.12)
      ];
      for (const t of [2.75, 3.25, 3.62]) sounds.push(tone(N(19), t, 0.04, 'square', 0.04), hiss(t, 0.05, 0.05));
      sounds.push(tone(N(7), 4.1, 0.12, 'square', 0.05, N(19)));
      [0, 4, 7, 12].forEach((s, i) => sounds.push(tone(N(s), 5.0 + i * 0.07, 0.08, 'square', 0.045)));
      return {
        frame: () => Math.floor((ac.currentTime - started) * 8),
        stop: () => sounds.forEach(s => s.stop())
      };
    },
    evolve: (v) => { [0, 2, 4, 7, 9, 12, 14, 16, 19, 24].forEach((s, i) => tone(N(s - 12) * v, i * 0.09, 0.1, 'square', 0.04)); tone(N(24) * v, 1.0, 0.4, 'triangle', 0.06); }
  };
  // each Mimebit's voice is pitched from its galaxy number, about a quarter octave either way
  const voice = (g) => Math.pow(2, (((g || 0) % 13) - 6) / 24);

  // ---- sprites ----
  const R = window.MB_ROSTER;
  const cache = new Map();
  const dec = (s) => {
    if (cache.has(s)) return cache.get(s);
    const w = parseInt(s[0], 36), h = parseInt(s[1], 36), bin = atob(s.slice(2).padEnd(Math.ceil((s.length - 2) / 4) * 4, '=')), rows = [];
    for (let y = 0; y < h; y++) {
      let r = '';
      for (let x = 0; x < w; x++) { const i = y * w + x; r += (bin.charCodeAt(i >> 3) >> (7 - (i & 7))) & 1 ? '#' : '.'; }
      rows.push(r);
    }
    cache.set(s, rows); return rows;
  };
  const MOODS = R.moods;
  // the early form is tiny, so draw it with 2x2 dots
  const double = (rows) => { const o = []; rows.forEach((r) => { const d = r.split('').map((c) => c + c).join(''); o.push(d, d); }); return o; };
  const podOf = (m) => double(dec(R.pod.split(' ')[MOODS.indexOf(m)]));
  const finalOf = (galaxy) => { const src = R.types[galaxy & 255][5].split(' '), m = {}; MOODS.forEach((k, i) => { m[k] = dec(src[i]); }); return m; };
  // a creature's look at a phase: the pod at 1, its own final art at 24, and in between the pod
  // growing into it a few dots a phase. Worked out, not drawn: see grow.
  const looks = new Map();
  const look = (galaxy, phase) => {
    const p = Math.max(1, Math.min(LAST, phase || 1)), key = (galaxy & 255) + '|' + p;
    if (looks.has(key)) return looks.get(key);
    const m = {}, f = p > 1 ? finalOf(galaxy) : null;
    MOODS.forEach((k) => { m[k] = p === 1 ? podOf(k) : p === LAST ? f[k] : grow(f, p, k); });
    looks.set(key, m); return m;
  };
  // ---- growth: from the pod (phase 1) to the final art (phase 24), adding dots every phase ----
  // The pod is the head: it rises to where the final face sits while the body grows in under and
  // around it. At phase S its shell drops and the face under it is the final one; what's left then
  // comes in a share a phase. Dots go where the head won't pass over them later, so none vanish, and
  // dots touching what's already there go first. Every type gains at least one dot every phase.
  const LAST = 24, SHED = 0.52;
  const mix = (n) => { n = Math.imul(n ^ 0x9e3779b9, 0x45d9f3b) >>> 0; n = Math.imul(n ^ (n >>> 16), 0x45d9f3b) >>> 0; return ((n ^ (n >>> 16)) >>> 0) / 4294967296; };
  const seg = (px, py, ax, ay, bx, by) => {
    const vx = bx - ax, vy = by - ay, l = vx * vx + vy * vy, u = l ? Math.max(0, Math.min(1, ((px - ax) * vx + (py - ay) * vy) / l)) : 0, dx = px - ax - u * vx, dy = py - ay - u * vy;
    return Math.sqrt(dx * dx + dy * dy);
  };
  const grow = (moods, phase, mood) => {
    const f = moods[mood], p = podOf(mood), d0 = moods.dot;
    const W = Math.max(f[0].length, p[0].length), H = Math.max(f.length, p.length);
    const fx = Math.floor((W - f[0].length) / 2), fy = H - f.length, pw = p[0].length, ph = p.length;
    // the face: dots that change between moods
    const F = [];
    MOODS.forEach((k) => { const o = moods[k]; if (o.length !== d0.length || o[0].length !== d0[0].length) return; for (let y = 0; y < d0.length; y++) for (let x = 0; x < d0[0].length; x++) if (o[y][x] !== d0[y][x]) F.push([x, y]); });
    const ax = W / 2, ay = H - ph / 2;
    let bx = ax, by = ay;
    if (F.length) { bx = 0; by = 0; F.forEach((v) => { bx += v[0] + fx + 0.5; by += v[1] + fy + 0.5; }); bx /= F.length; by /= F.length; }
    by = Math.max(ph / 2, Math.min(ay, by)); bx = Math.max(pw / 2, Math.min(W - pw / 2, bx));
    const T = (k) => (k - 1) / (LAST - 1);
    let S = 2; while (T(S) < SHED) S++;
    // where the pod sits at phase k, [left, top]: it rises fast at first and is there by phase S
    const at = (k) => { const u = Math.min(1, T(k) / T(S - 1)), e = 1 - (1 - u) * (1 - u); return [Math.round(ax + (bx - ax) * e - pw / 2), Math.round(ay + (by - ay) * e - ph / 2)]; };
    const inside = (o, X, Y) => X >= o[0] && X < o[0] + pw && Y >= o[1] && Y < o[1] + ph;
    // the pod hides what's under it, except its open top corners and the gaps between its feet
    const hides = (o, X, Y) => { if (!inside(o, X, Y)) return false; const lx = X - o[0], ly = Y - o[1], r = ly >> 1; return !((r === 0 || r === ph / 2 - 1) && p[ly][lx] === '.'); };
    const spots = []; for (let q = 2; q < S; q++) spots.push(at(q));
    const head = at(S), fset = new Set(F.map((v) => (v[0] + fx) + ',' + (v[1] + fy)));
    // the body nearest the line from the pod up to the face first; in the head, the face first
    const body = [], top = [];
    for (let y = 0; y < f.length; y++) for (let x = 0; x < f[0].length; x++) if (f[y][x] === '#') {
      const X = x + fx, Y = y + fy, j = mix(x * 131 + y * 7919) * 0.7;
      if (inside(head, X, Y)) top.push([X, Y, fset.has(X + ',' + Y) ? -1 : Math.hypot(X + 0.5 - bx, Y + 0.5 - by) + j]);
      else body.push([X, Y, seg(X + 0.5, Y + 0.5, ax, ay, bx, by) + j]);
    }
    body.sort((a, b) => a[2] - b[2]); top.sort((a, b) => a[2] - b[2]);
    const all = body.concat(top), nb = body.length, shown = new Uint8Array(all.length), lit = new Set();
    let left = all.length;
    const add = (i) => { shown[i] = 1; left--; lit.add(all[i][0] + ',' + all[i][1]); };
    const touches = (v, o) => { for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) { const X = v[0] + dx, Y = v[1] + dy; if (lit.has(X + ',' + Y) || (o && inside(o, X, Y))) return true; } return false; };
    // take n dots that pass ok, in order, touching what's already there first
    const take = (n, ok, o) => { for (let pass = 0; pass < 2 && n > 0; pass++) for (let i = 0; i < all.length && n > 0; i++) if (!shown[i] && ok(i) && (pass || touches(all[i], o))) { add(i); n--; } };
    // before the shell drops: a dot is free from the phase on which the head won't pass it again;
    // keep some back for phases where nothing new frees up
    const free = all.map((v) => { for (let e = 2; e < S; e++) { let ok = true; for (let s = e - 2; s < spots.length && ok; s++) ok = !hides(spots[s], v[0], v[1]); if (ok) return e; } return S; });
    const per = Math.max(1, Math.floor(nb * 0.55 / (S - 2)));
    for (let q = 2; q < S && q <= phase; q++) {
      let have = 0, save = 0, fresh = 0;
      for (let i = 0; i < all.length; i++) if (!shown[i] && free[i] <= q) have++;
      for (let r = q + 1; r < S; r++) { for (let i = 0; i < all.length; i++) if (free[i] === r) fresh++; save = Math.max(save, r - q - fresh); }
      take(Math.max(1, Math.min(per, have - save)), (i) => free[i] <= q, at(q));
    }
    // the shell drops: the face and most of the head are there under it
    if (phase >= S) {
      let k = Math.max(0, Math.min(Math.ceil(top.length * 0.6), left - (LAST - S)));
      for (let i = nb; i < all.length && k > 0; i++) if (!shown[i]) { add(i); k--; }
      for (let i = nb; i < all.length; i++) if (!shown[i] && all[i][2] < 0) add(i);
      for (let q = S + 1; q <= phase; q++) take(Math.ceil(left / (LAST - q + 1)), () => true);
    }
    const g = Array.from({ length: H }, () => new Array(W).fill('.'));
    for (let i = 0; i < all.length; i++) if (shown[i]) g[all[i][1]][all[i][0]] = '#';
    // the pod on top: whole until S, about half of it at S, gone after
    if (phase <= S) {
      const o = at(phase);
      for (let y = 0; y < ph; y++) for (let x = 0; x < pw; x++) {
        const gy = y + o[1], gx = x + o[0];
        if (gy < 0 || gy >= H || gx < 0 || gx >= W || !hides(o, gx, gy)) continue;
        if (phase < S || mix(x * 17 + y * 101 + 5) < 0.45) g[gy][gx] = p[y][x];
      }
    }
    return g.map((r) => r.join(''));
  };

  // ---- the first open: a comet falls, the rock cracks, the pod pops out. 40 x 22 dots. ----
  const ROCK = ['..#####..', '.#######.', '#########', '#########', '#########', '.#######.'];
  const HALF_L = ['..###', '.####', '#####', '#####', '#####', '.####'], HALF_R = ['##...', '###..', '####.', '####.', '####.', '###..'];
  const STARS = [[3, 2], [9, 5], [15, 1], [27, 3], [33, 7], [6, 9], [38, 2], [22, 6]];
  const COMET = 64, CG = 20, CX = 20;
  // draws frame f on L; past the end it's the opened rock, and the pod is the caller's to draw
  const comet = (L, f) => {
    const dot = (x, y) => L.dot(x, y), rx = CX - 4, ry = CG - ROCK.length + 1;
    const shake = f >= 12 && f < 15 ? (f % 2 ? 1 : -1) : 0;
    for (let x = 0; x < 40; x++) dot(x, CG + 1);
    STARS.forEach((s, i) => { if (f < 12 || (f + i) % 5) dot(s[0], s[1]); });
    if (f < 12) {
      // the comet: a bright head sliding down, a broken tail behind it
      const t = f / 11, hx = Math.round(37 - 17 * t), hy = Math.round(-1 + (CG - 2) * t);
      L.stamp(['.#.', '###', '.#.'], hx - 1, hy - 1);
      for (let k = 2; k <= 9; k++) if (k < 4 || (k + f) % 2 === 0) dot(hx + Math.round(k * 1.6), hy - Math.round(k * 1.8));
    } else if (f < 15) {
      // impact: a flash and flying dirt
      const r = f - 11;
      L.stamp(G.burst, CX - 2 + shake, CG - 6);
      [[-1, 0], [1, 0], [-1, -1], [1, -1], [0, -1]].forEach((d) => dot(CX + d[0] * (3 + r * 3) + shake, CG - 1 + d[1] * r * 2));
    } else if (f < 33) {
      // a hot rock, smoking, then cracking
      const wob = f === 24 || f === 25 || f === 29 ? (f % 2 ? 1 : -1) : 0, rock = ROCK.map((s) => s.split(''));
      if (f >= 22) [[4, 0], [4, 1], [3, 2], [4, 3]].forEach((p) => { rock[p[1]][p[0]] = '.'; });
      if (f >= 26) [[5, 3], [4, 4], [5, 5]].forEach((p) => { rock[p[1]][p[0]] = '.'; });
      if (f >= 29) [[2, 2], [6, 2]].forEach((p) => { rock[p[1]][p[0]] = '.'; });
      L.stamp(rock.map((r) => r.join('')), rx + wob, ry);
      if (f < 22) { const s = (f - 15) % 6; dot(CX - 2, ry - 2 - (s >> 1)); dot(CX + 2, ry - 3 - (((s + 3) % 6) >> 1)); }
    } else {
      // it splits, and the pod is inside: surprised, a blink, then a happy hop and a heart
      const o = Math.min(8, (f - 32) * 2);
      L.stamp(HALF_L, rx - o, ry + (o > 4 ? 1 : 0)); L.stamp(HALF_R, rx + 4 + o, ry + (o > 4 ? 1 : 0));
      if (f < COMET) {
        const pf = f < 37 ? 'oh' : f < 39 ? 'sleepy' : f < 40 ? 'dot' : 'happy', hop = f >= 40 && f < 48 ? [0, -2, -3, -2, 0, -2, -3, -2][f - 40] : 0;
        L.put(podOf(pf), CX, CG + 1, hop);
        if (f >= 40 && f < 50) L.glyph('heart', CX + 6, CG - 13 - ((f - 40) >> 2));
      }
    }
  };
  const type = (galaxy) => { const t = R.types[galaxy & 255]; return { name: t[0], bit: t[1], serial: t[2], patp: t[3], group: t[4], galaxy: galaxy & 255 }; };

  // ---- LCD screens: screen #b3be9b, lit dot #1f2719, shadow +2px, faint unlit dots; 125 ms frames ----
  const list = new Set();
  let raf = 0;
  const make = (el, gw, gh, k, scene) => {
    const r = window.devicePixelRatio || 1;
    el.width = gw * k * r; el.height = gh * k * r; el.style.width = gw * k + 'px'; el.style.height = gh * k + 'px';
    const cx = el.getContext('2d'); cx.setTransform(r, 0, 0, r, 0, 0);
    const L = { el, gw, gh, k, cx, g: new Uint8Array(gw * gh), ox: 0, t0: performance.now(), anim: 'idle', scene, last: -1 };
    L.stamp = (rows, x, y, flip) => {
      for (let j = 0; j < rows.length; j++) {
        const row = rows[j];
        for (let i = 0; i < row.length; i++) {
          if (row[flip ? row.length - 1 - i : i] !== '#') continue;
          const X = x + i + L.ox, Y = y + j;
          if (X >= 0 && Y >= 0 && X < gw && Y < gh) L.g[Y * gw + X] = 1;
        }
      }
    };
    L.glyph = (name, x, y) => L.stamp(G[name], x, y);
    L.put = (rows, cx0, ground, dy, flip) => { const w = rows[0].length, h = rows.length, x = cx0 - Math.floor(w / 2), y = ground - h + (dy || 0); L.stamp(rows, x, y, flip); return { x, y, w, h }; };
    L.dot = (x, y) => { if (x >= 0 && y >= 0 && x < gw && y < gh) L.g[y * gw + x] = 1; };
    L.reticle = (b, n) => {
      const x0 = b.x - 2, y0 = b.y - 2, x1 = b.x + b.w + 1, y1 = b.y + b.h + 1;
      for (let i = 0; i < n; i++) [[x0 + i, y0], [x0, y0 + i], [x1 - i, y0], [x1, y0 + i], [x0 + i, y1], [x0, y1 - i], [x1 - i, y1], [x1, y1 - i]].forEach((p) => L.dot(p[0], p[1]));
    };
    L.play = (name) => { L.anim = name; L.t0 = performance.now(); L.last = -1; };
    L.paint = () => {
      const c = L.cx, d = k - 2;
      c.fillStyle = '#b3be9b'; c.fillRect(0, 0, gw * k, gh * k);
      c.fillStyle = 'rgba(31,39,25,0.075)';
      for (let y = 0; y < gh; y++) for (let x = 0; x < gw; x++) c.fillRect(x * k + 1, y * k + 1, d, d);
      c.fillStyle = 'rgba(31,39,25,0.16)';
      for (let y = 0; y < gh; y++) for (let x = 0; x < gw; x++) if (L.g[y * gw + x]) c.fillRect(x * k + 3, y * k + 3, d, d);
      c.fillStyle = '#1f2719';
      for (let y = 0; y < gh; y++) for (let x = 0; x < gw; x++) if (L.g[y * gw + x]) c.fillRect(x * k + 1, y * k + 1, d, d);
    };
    L.stop = () => list.delete(L);
    list.add(L); start();
    return L;
  };
  const tick = (now) => {
    raf = list.size && !document.hidden ? requestAnimationFrame(tick) : 0;
    const fg = Math.floor(now / 125);
    for (const L of list) {
      if (fg === L.last) continue;
      if (!L.el.isConnected) { list.delete(L); continue; }
      L.last = fg; L.g.fill(0); L.ox = 0;
      try { L.scene(L, Math.floor((now - L.t0) / 125), reduce.matches && L.anim === 'idle' ? 0 : fg); } catch (e) { console.error(e); }
      L.paint();
    }
  };
  const start = () => { if (!raf && !document.hidden) raf = requestAnimationFrame(tick); };
  document.addEventListener('visibilitychange', () => { if (document.hidden) { cancelAnimationFrame(raf); raf = 0; if (ac) ac.suspend(); } else start(); });
  // a still thumbnail: integer dots, centred, no animation
  const thumb = (el, rows, px, size, alpha) => {
    const r = window.devicePixelRatio || 1, c = el.getContext('2d'), S = size * px;
    el.width = S * r; el.height = S * r; el.style.width = S + 'px'; el.style.height = S + 'px'; c.setTransform(r, 0, 0, r, 0, 0);
    c.clearRect(0, 0, S, S); c.globalAlpha = alpha == null ? 1 : alpha; c.fillStyle = '#1f2719';
    const x0 = Math.floor((size - rows[0].length) / 2), y0 = Math.floor((size - rows.length) / 2);
    rows.forEach((row, y) => { for (let x = 0; x < row.length; x++) if (row[x] === '#') c.fillRect((x0 + x) * px, (y0 + y) * px, px, px); });
  };
  return {
    G, make, thumb, look, type, voice, MOODS, comet, COMET, unlockAudio,
    still: () => reduce.matches,
    sfx: (n, v) => { if (SFX[n]) try { return SFX[n](v || 1); } catch (e) {} },
    muted: () => muted,
    setMuted: (m) => { muted = !!m; try { localStorage.setItem('mb:muted', muted ? '1' : '0'); } catch (e) {} if (muted && ac) ac.suspend(); },
    stopAll: () => { list.clear(); }
  };
})();

(() => {
/* Mimebit app: data, routes and screens. Everything shown comes from your ship; nothing here awards points. */
const BASE = '/apps/mimebit';
const mobile = matchMedia('(max-width: 899px), (pointer: coarse) and (max-height: 540px)');
const $ = (s, r = document) => r.querySelector(s);
const esc = (v) => String(v == null ? '' : v).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
const qs = (a) => { if (!a) return ''; const p = new URLSearchParams(); for (const k in a) if (a[k] != null) p.set(k, a[k]); const s = p.toString(); return s ? '?' + s : ''; };
const PATP = /^~[a-z]{3}(?:[a-z]{3})?(?:-[a-z]{6})*(?:--[a-z]{6}(?:-[a-z]{6})*)?$/;
const cleanShip = (s) => { s = String(s || '').trim().toLowerCase(); if (s && s[0] !== '~') s = '~' + s; return PATP.test(s) ? s : null; };

// ---- icons ----
const ICON = {
  back: 'M15 5l-7 7 7 7', out: 'M14 4h6v6M20 4l-9 9M18 14v6H4V6h6', qr: 'M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h2v2h-2zM18 14h2M14 18h2v2M18 18h2v2h-2z', cam: 'M4 8h3l2-3h6l2 3h3v11H4zM12 17a4 4 0 1 0 0-8 4 4 0 0 0 0 8z',
  check: 'M5 12l5 5 9-10', x: 'M6 6l12 12M18 6L6 18', chev: 'M9 5l7 7-7 7', copy: 'M8 8h11v11H8zM5 16V5h11', photo: 'M4 5h16v14H4zM4 15l5-5 4 4 3-3 4 4M15 9h.01',
  lock: 'M6 11h12v10H6zM9 11V8a3 3 0 0 1 6 0v3', eye: 'M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12zM12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6z',
  sound: 'M4 9h4l5-4v14l-5-4H4zM16.5 8.5a5 5 0 0 1 0 7M19 6a8.5 8.5 0 0 1 0 12', mute: 'M4 9h4l5-4v14l-5-4H4zM17 9l5 6M22 9l-5 6', plus: 'M12 5v14M5 12h14',
  down: 'M12 4v12M6 11l6 6 6-6M5 20h14', play: 'M8 5v14l11-7z', share: 'M12 3v12M7 8l5-5 5 5M5 13v6a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-6'
};
const ic = (n, size = 20, sw = 2) => `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="${sw}" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${ICON[n]}"/></svg>`;
const LOGO = '<svg width="26" height="26" viewBox="0 0 13 13" aria-hidden="true" shape-rendering="crispEdges"><path d="M0 0h4v1H1v3H0zM9 0h4v4h-1V1H9zM0 9h1v3h3v1H0zM12 9h1v4H9v-1h3z" fill="#ff6fae"/><path d="M4 4h2v1h1V4h2v2H8v1H7v1H6V7H5V6H4z" fill="#eeece6"/></svg>';
const TABS = [['', 'Mebit', '<rect x="4" y="5" width="16" height="15" rx="4"/><path d="M9 11v1M15 11v1M10 16h4M7 5l1-3M17 5l-1-3"/>'],
  ['arena', 'Arena', '<circle cx="12" cy="12" r="7"/><path d="M12 2v5M12 17v5M2 12h5M17 12h5"/>'],
  ['dossier', 'Dossier', '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M7 10h4M7 14h6M15 9h2v4h-2z"/>'],
  ['system', 'System', '<path d="M2 12h4l3-7 4 14 3-7h6"/>']];
const TRAITS = [['strength', 'Strength', 'STR'], ['speed', 'Speed', 'SPD'], ['guard', 'Guard', 'GRD'], ['wisdom', 'Wisdom', 'WIS'], ['cunning', 'Cunning', 'CUN'], ['endurance', 'Endurance', 'END']];
const AB = Object.fromEntries(TRAITS.map((t) => [t[0], t[2]]));
const KINDS = { backup: 'Backup', distribution: 'Distribution', host: 'Host', bot: 'Bot', dev: 'Dev', moon: 'Moon', other: 'Other' };
// what a fleet ship publishes, with subscriber counts when its Mimebit told us: "%pong (3 subscribers)"
const served = (m) => {
  const r = ((D.state && D.state.reach) || {})[m.ship], by = new Map(((r && r.desks) || []).map((d) => [d.desk, d.subs]));
  return [...new Set([...(m.serves || []), ...by.keys()])].map((d) => '%' + d + (by.has(d) ? ` (${by.get(d).toLocaleString('en')} subscriber${by.get(d) === 1 ? '' : 's'})` : '')).join(' · ');
};

// ---- time: ship dates are @da text, always UTC ----
const da = (s) => { const m = /^~(\d+)\.(\d+)\.(\d+)(?:\.\.(\d+)\.(\d+)\.(\d+))?/.exec(s || ''); return m ? new Date(Date.UTC(+m[1], +m[2] - 1, +m[3], +(m[4] || 0), +(m[5] || 0), +(m[6] || 0))) : null; };
const ago = (d) => { if (!d) return ''; const s = (Date.now() - d) / 1000; return s < 60 ? 'just now' : s < 3600 ? Math.floor(s / 60) + ' min ago' : s < 86400 ? Math.floor(s / 3600) + 'h ago' : s < 172800 ? 'yesterday' : Math.floor(s / 86400) + 'd ago'; };
const mmss = (s) => Math.floor(s / 60) + ':' + String(Math.floor(s % 60)).padStart(2, '0');
const left = (d) => { const s = Math.max(0, (d - Date.now()) / 1000); return s < 3600 ? mmss(s) : Math.floor(s / 3600) + 'h ' + Math.floor((s % 3600) / 60) + 'm'; };
// Marks need age as well as points. Set while points are ahead of age.
const hhmm = (d) => d ? String(d.getUTCHours()).padStart(2, '0') + ':' + String(d.getUTCMinutes()).padStart(2, '0') : '';
const dmy = (d) => d ? d.toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric', timeZone: 'UTC' }) : '';
const dm = (d) => d ? d.toLocaleDateString('en-GB', { day: 'numeric', month: 'short', timeZone: 'UTC' }) : '';
const WD = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
const mk = (mark) => 'MK ' + mark;

// ---- data ----
const D = { state: null, game: null, me: null, rules: [], rule: new Map(), names: new Map(), opening: null, dismissed: new Set(), ready: false, err: '', profiles: new Map() };
const getJSON = async (url) => {
  const r = await fetch(url, { cache: 'no-store', credentials: 'same-origin' });
  if (!r.ok) throw Object.assign(Error('HTTP ' + r.status), { status: r.status });
  return r.json();
};
const api = {
  get: (verb, args) => getJSON(BASE + '/api/' + verb + qs(args)),
  post: async (verb, args) => {
    try {
      const r = await fetch(BASE + '/api/' + verb + qs(args), { method: 'POST', keepalive: verb === 'seen-opening', headers: { 'Content-Type': 'application/json' }, body: '{}', credentials: 'same-origin' });
      let body = null; try { body = await r.json(); } catch (e) {}
      return { ok: r.ok, status: r.status, body };
    } catch (e) { return { ok: false, status: 0, body: null }; }
  },
  act: async (name, args) => {
    try { const r = await fetch(BASE + '/' + name + qs(args), { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}', credentials: 'same-origin' }); return r.ok; } catch (e) { return false; }
  }
};
// Opening specials are proposals. Only an observed Home card advances a watermark.
let openingRequested = false;
function requestOpening() {
  if (openingRequested || document.hidden || !view?.home || !D.game) return;
  openingRequested = true;
  const nonce = '0x' + (1 + Math.floor(Math.random() * 65534)).toString(16);
  api.get('opening', { nonce }).then(async offer => {
    if (!offer || offer.kind === 'none') return;
    const chosen = await prepareOpening(offer);
    D.opening = chosen;
    soon();
  }).catch(() => { openingRequested = false; });
}

async function prepareOpening(offer) {
  if (offer.kind !== 'radio' && offer.kind !== 'rumor') return offer;
  const controller = new AbortController();
  let timer;
  try {
    const wait = new Promise(resolve => {
      timer = setTimeout(() => { controller.abort(); resolve(null); }, 2000);
    });
    const special = offer.kind === 'radio'
      ? import(window.MB_ASSETS.radio).then(m => m.radioCard(me(), offer, D.rules))
      : !document.hidden && view?.home
        ? readRumor(offer, controller.signal)
        : null;
    const result = await Promise.race([special, wait]);
    if (result?.text) return { ...result, kind: offer.kind, fallback: offer.fallback };
  } catch (_) {
    // Missing assets, an unsupported Rumors page or a suspended agent leave a normal tip.
  } finally {
    clearTimeout(timer);
  }
  return offer.fallback;
}

// Paldev 1.2.10 filters the public history again when rendering /rumors.
// Parse its inert listing, never mount the page or reuse a node, URL or handler.
async function readRumor(offer, signal) {
  const res = await fetch('/rumors', { method: 'GET', mode: 'same-origin', credentials: 'same-origin',
    redirect: 'error', cache: 'no-store', signal });
  if (!res.ok || !/^text\/html\b/i.test(res.headers.get('content-type') || '')) return null;
  const limit = 384 * 1024;
  if (Number(res.headers.get('content-length')) > limit) return null;
  const source = await res.text();
  if (source.length > limit || signal.aborted) return null;
  const tpl = document.createElement('template');
  tpl.innerHTML = source;
  const list = tpl.content.querySelector('#listing');
  if (!list || list.childElementCount > 50) return null;
  const enc = new TextEncoder();
  for (const row of list.children) {
    if (!row.matches('div.rumor[title]') || row.childElementCount) return null;
    const stamp = row.title;
    const parts = /^~(\d{4})\.(\d{1,2})\.(\d{1,2})(?:\.\.(\d\d)\.(\d\d)\.(\d\d))?$/.exec(stamp);
    if (!parts) return null;
    const date = da(stamp);
    const fields = [date.getUTCFullYear(), date.getUTCMonth()+1, date.getUTCDate(),
      date.getUTCHours(), date.getUTCMinutes(), date.getUTCSeconds()];
    if (fields.some((v,i) => v !== Number(parts[i+1] || 0))) return null;
    const timestamp = date.getTime() / 1000;
    if (timestamp <= offer.after || timestamp > offer.now || offer.now - timestamp > 14 * 86400) continue;
    const text = row.textContent;
    if (!text.trim() || enc.encode(text).length > 1024) continue;
    return { text, ack: { kind: 'rumor', day: offer.day, timestamp } };
  }
  return null;
}

async function seenOpening(o) {
  if (!o?.ack || o.sent || document.hidden || !view?.home || D.opening !== o) return;
  o.sent = true;
  const response = await api.post('seen-opening', o.ack);
  if (!response.ok && response.status !== 409) o.sent = false;
  if (response.status === 409 && D.opening === o && !D.dismissed.has(o.kind)) {
    D.opening = o.fallback;
    soon();
  }
}

// The Home card may be below the fold or briefly covered by the loading screen.
function watchOpening(v) {
  let timer, observer, card;
  const stop = () => { clearTimeout(timer); observer?.disconnect(); observer = null; };
  const refresh = () => {
    stop();
    const o = D.opening;
    card = $('#screen .tipcard');
    if (!o?.ack || o.sent || !card || document.hidden || view !== v || !window.IntersectionObserver) return;
    const current = card;
    observer = new IntersectionObserver(entries => {
      if (view !== v || card !== current || !current.isConnected || document.hidden) return;
      clearTimeout(timer);
      if (entries[entries.length - 1].intersectionRatio < 0.5) return;
      timer = setTimeout(() => {
        if (view === v && current.isConnected && !document.hidden) seenOpening(o);
        stop();
      }, 1000);
    }, { threshold: [0.5] });
    observer.observe(current);
  };
  const visibility = () => { if (!document.hidden) requestOpening(); refresh(); };
  document.addEventListener('visibilitychange', visibility);
  v.afterRender = refresh;
  v.leave = () => { stop(); document.removeEventListener('visibilitychange', visibility); };
}

function homeMessage(o) {
  if (!o) return '';
  const title = { verse: 'VERSE', radio: 'ON THE WIRE', rumor: 'RUMOR · %rumors' }[o.kind] || 'TIP';
  let body;
  if (o.kind === 'verse') {
    body = `<img src="${esc(o.source)}" alt="Today's verse" style="width:100%;margin-top:8px;border-radius:8px;background:#fff">`;
  } else if (o.kind === 'rumor') {
    const letters = Array.from(o.text.trim().replace(/\s+/g, ' '));
    const long = letters.length > 100 || o.text.split('\n').length > 3;
    const first = letters.slice(0, 96).join('').replace(/\s+\S{1,18}$/, '');
    const inner = long && !V.fullRumor
      ? `${esc(first)}<span class="greeting-more">…</span>` : esc(o.text);
    body = long
      ? `<button class="tip-text rumor-body" data-a="expandRumor" aria-expanded="${!!V.fullRumor}" dir="auto">${inner}</button>`
      : `<p class="tip-text" dir="auto">${inner}</p>`;
    body += `<div class="rumor-actions mono">${long ? `<button data-a="expandRumor">${V.fullRumor ? 'Show less' : 'Read more'}</button>` : ''}<a href="/rumors" target="_blank" rel="noopener noreferrer">Open Rumors ${ic('out',14)}</a></div>`;
  } else {
    body = `<p class="tip-text">${esc(o.text)}</p>`;
  }
  return `<div class="card tipcard"><div><div class="kicker">${title}</div>${body}</div>
    <button class="x" data-a="dismiss" data-x="${esc(o0id(o))}" aria-label="Dismiss">${ic('x',18)}</button></div>`;
}

let loading = null, lastSig = '', seenIn = null;
let lastNotifiedGreeting = '';
const greetings = (state) => (state.social.greetings || []).filter((g) => g.from !== state.ship);
const greetingId = (g) => g.from + '@' + g.at;
const greetingRoute = (g) => 'greetings/' + encodeURIComponent(greetingId(g));
const hiddenGreeting = (g) => /^\[hash=0x[0-9a-f.]+ size=[\d.]+\]$/.test(g.message || '');
const greetingPreview = (g) => {
  if (hiddenGreeting(g)) return { text: 'Long hello', more: true, end: '' };
  const message = (g.message || '').trim().replace(/\s+/g, ' ');
  if (!message) return { text: 'says hi.', more: false, end: '' };
  const chars = Array.from(message);
  if (chars.length <= 72) return { text: 'says “' + message + '”', more: false, end: '' };
  // About two lines: cut at the last word break past the middle, else mid-word.
  let excerpt = chars.slice(0, 64).join('');
  const space = excerpt.lastIndexOf(' ');
  if (space > 32) excerpt = excerpt.slice(0, space);
  return { text: 'says “' + excerpt.trimEnd(), more: true, end: '”' };
};
const announceGreetings = (state) => {
  if (document.hidden || $('#toast:not([hidden])')) return;
  const items = greetings(state);
  if (!items.length) return;
  const key = 'mb:hello-notified:' + state.ship;
  let seen = lastNotifiedGreeting;
  try { seen = localStorage.getItem(key) || seen; } catch (e) {}
  const first = items[0], newest = greetingId(first);
  const index = items.findIndex((g) => greetingId(g) === seen);
  if (index === 0) return;
  const count = index < 0 ? items.length : index;
  lastNotifiedGreeting = newest;
  try { localStorage.setItem(key, newest); } catch (e) {}
  if (count > 1) {
    toast(count + ' new hellos', 'greetings');
  } else {
    const preview = greetingPreview(first);
    toast(label(first.from) + ' ' + preview.text, greetingRoute(first), preview.more, preview.end);
  }
  MB.sfx('happy', 1.2);
};
// a finished duel this player hasn't seen played back (on any device)
const unwatched = (game, d) => d.status === 'completed' && !!d.result && !(game.watched || []).includes(d.id) && !localSeen(d.id);
const localSeen = (id) => { try { return localStorage.getItem('mb:seen:' + id) === '1'; } catch (e) { return false; } };
// what arrived since the last look: new challenges to you and new hellos
const announce = (state, game) => {
  if (view?.intro) return;
  const ins = game.arena.filter((d) => d.canAccept).map((d) => d.id);
  const fin = game.arena.filter((d) => unwatched(game, d)).map((d) => d.id);
  if (seenIn) {
    const d = game.arena.find((x) => x.canAccept && !seenIn.duels.has(x.id));
    const f = game.arena.find((x) => fin.includes(x.id) && !seenIn.fin.has(x.id));
    if (d && !(view && view.id === d.id)) { toast(label(d.peer) + ' challenges you', 'duel/' + d.id); MB.sfx('lock'); }
    else if (f && !(view && view.id === f.id)) { toast('Your duel with ' + label(f.peer) + ' is done', 'duel/' + f.id); MB.sfx('lock'); }
  }
  seenIn = { duels: new Set(ins), fin: new Set(fin) };
  announceGreetings(state);
};
const load = () => {
  if (loading) return loading;
  loading = (async () => {
    try {
      const [state, game] = await Promise.all([getJSON('/~/scry/mimebit/state.json'), api.get('game')]);
      const sig = JSON.stringify([state, game]);
      if (D.ready) announce(state, game);
      if (sig === lastSig && D.ready) { loading = null; return; }
      lastSig = sig;
      D.state = state; D.game = game; D.err = '';
      if (!D.rules.length) { D.rules = await api.get('rules'); D.rule = new Map(D.rules.map((r) => [r.id, r])); }
      if (!D.me) api.get('profile', { ship: state.ship }).then((p) => { D.me = p; soon(); }).catch(() => {});
      requestOpening();
      if (!D.ready) {
        await window.MB_BOOT;
        D.ready = true;
        announce(state, game);
      }
      enter();
    } catch (e) { await window.MB_BOOT; D.err = e.status === 403 || e.status === 401 ? 'Log in to your ship again.' : 'Your ship did not answer.'; }
    loading = null; soon();
  })();
  return loading;
};
const me = () => (D.state ? D.state.ship : '');
const myGalaxy = () => (D.state ? D.state.creature.galaxy : 0);
const myMark = () => (D.game ? D.game.creature.phase : D.state ? D.state.creature.phase : 1);
const nameOf = (ship) => {
  if (!ship) return '';
  if (!D.names.has(ship)) {
    D.names.set(ship, '');
    fetch('/~/scry/noltbook/api/profile/' + encodeURIComponent(ship) + '.json', { cache: 'no-store', redirect: 'error', credentials: 'same-origin' })
      .then((r) => (r.ok ? r.json() : null)).then((p) => { if (p && p.ship === ship && typeof p.displayName === 'string' && p.displayName.trim()) { D.names.set(ship, p.displayName.trim().slice(0, 48)); soon(); } }).catch(() => {});
  }
  return D.names.get(ship) || '';
};
const label = (ship) => nameOf(ship) || ship;
const ruleText = (id) => {
  const fixed = { 'duel-challenge': 'Started a duel', 'duel-accept': 'Took a challenge', 'duel-win': 'Won a duel', 'first-encounter': 'First duel with a new type', 'first-victory': 'First win over a type', feed: 'Fed',
    hours: 'Hours awake', distribution: 'Serving a desk', 'fleet-available': 'Fleet ships answered', 'fleet-distribution': 'Apps from fleet ships', 'pals-present': 'Has pals', 'route-ack': 'Routing keepalives', 'moons-live': 'Moons that answered',
    'tlon-dm': 'Tlon DMs', 'tlon-post': 'Tlon posts', 'tlon-reply': 'Tlon replies', 'tlon-host': 'Visitors posting on your channels', 'tlon-group': 'Tlon group created', 'tlon-join': 'Members joining your groups',
    'glurff-world': 'First live Glurff', 'glurff-release': 'Glurff update', 'glurff-guest': 'Glurff guests', 'glurff-sign': 'Visitors editing signs', 'glurff-call': 'Glurff calls joined', 'glurff-call-host': 'Glurff calls hosted', 'glurff-post': 'Glurff messages', 'glurff-visit': 'Glurff visits',
    'noltbook-dm': 'Noltbook DMs', 'noltbook-post': 'Noltbook posts', 'noltbook-gossip': 'Noltbook gossip', 'noltbook-group': 'Noltbook groups hosted', 'noltbook-publish': 'Gossip notes hosted', 'noltbook-call': 'Noltbook calls', 'noltbook-call-host': 'Noltbook calls started', 'noltbook-call-stay': 'Ongoing Noltbook call',
    'rumors-received': 'Rumors received', 'rumors-relay': 'Rumors relayed', 'id-ready': 'ID configured', 'id-share': 'New mutual ID exchanges', 'pals-mutual': 'New mutual pals',
    'ur808-publish': 'Ur808 songs published', 'ur808-remix': 'Ur808 remix', 'ursketch-save': 'Ursketch drawings saved', 'ursketch-round': 'Ursketch games', 'ursketch-collab': 'Shared drawing',
    'wopr-round': 'WOPR rounds', 'wopr-finish': 'WOPR game completed', 'wopr-return': 'WOPR comeback',
    'hi-received': 'Hellos received', 'hi-sent': 'Hellos sent', 'desk-verse': 'Verse running today' };
  if (fixed[id]) return fixed[id];
  const r = D.rule.get(id);
  if (!r) { const old = /-live$/.test(id) && D.rule.get(id.slice(0, -5)); return old && old.mode === 'heritage' ? 'Brought back %' + old.app : id; }
  if (r.mode === 'present') return '%' + r.app + ' running';
  if (r.mode === 'heritage') return 'Old %' + r.app + ' kept';
  return r.hint.replace(/\s+(to |can |helps )?(build|builds|earn|earns)\b.*$/, '').replace(/\s+for\s+\w+\.?$/, '').replace(/\.$/, '');
};
const ruleTrait = (id) => { const r = D.rule.get(id); return r ? r.trait : ''; };
const typeOf = (g) => MB.type(g);
const tall = (m) => Math.max(...MB.MOODS.map((k) => m[k].length));

// ---- render ----
let view = null, V = {}, navs = 0, pending = 0, helloShown = false;
const soon = () => { if (!pending) pending = requestAnimationFrame(() => { pending = 0; render(false); }); };
const go = (h) => { location.hash = '#/' + h; };
const later = (fn, ms) => { const t = setTimeout(fn, ms); (V._t || (V._t = [])).push(t); return t; };
const every = (fn, ms) => { const t = setInterval(() => { if (!document.hidden) fn(); }, ms); (V._i || (V._i = [])).push(t); return t; };
function render(fresh) {
  // Keep the original SVG mounted through startup. A redraw would restart it.
  if (!view || (!D.ready && !D.err)) return;
  const scr = $('#screen'), keep = new Map();
  // a redraw replaces an open dropdown and closes it; wait until it lets go
  const open = document.activeElement;
  if (!fresh && open && open.tagName === 'SELECT' && scr.contains(open)) { if (!open.dataset.held) { open.dataset.held = '1'; open.addEventListener('blur', () => soon(), { once: true }); } return; }
  const boot = scr.querySelector('.boot');
  if (!fresh) scr.querySelectorAll('canvas[data-k]').forEach((c) => keep.set(c.dataset.k, c));
  const main = scr.querySelector('main'), top = main ? main.scrollTop : 0;
  const act = document.activeElement, focusId = act && act.id && scr.contains(act) ? act.id : null, sel = focusId && act.selectionStart != null ? [act.selectionStart, act.selectionEnd] : null;
  let html;
  if (!D.ready && !view.bare) html = shell(view.title || '', D.err ? `<div class="empty" style="margin-top:20px">${esc(D.err)}</div>${btn('TRY AGAIN', 'reload', null, 'sec wide', 'style="margin-top:12px"')}` : loader);
  else html = view.html();
  const had = fresh ? null : animKeys(scr);
  scr.innerHTML = html;
  const nextBoot = boot && scr.querySelector('.boot');
  if (nextBoot) nextBoot.replaceWith(boot);
  if (had) animKeys(scr, had);
  scr.querySelectorAll('canvas[data-k]').forEach((c) => { const old = keep.get(c.dataset.k); if (old) c.replaceWith(old); else if (view.lcd) view.lcd(c.dataset.k, c); });
  const m2 = scr.querySelector('main'); if (m2) m2.scrollTop = fresh ? 0 : top;
  if (focusId) { const f = document.getElementById(focusId); if (f) { f.focus({ preventScroll: f.matches('summary') }); if (sel) try { f.setSelectionRange(sel[0], sel[1]); } catch (e) {} } }
  tabs();
  if (view.afterRender && m2) view.afterRender(m2);
}
// entrance animations replay whenever innerHTML is rebuilt; switch them off on anything that was already showing
const ANIMATED = '.award, .panel, ol.calls li, .banner';
function animKeys(root, had) {
  const seen = new Map(), out = new Set();
  root.querySelectorAll(ANIMATED).forEach((el) => {
    const k0 = el.className.replace(/\bnow\b/, '').trim() + '|' + el.textContent, n = (seen.get(k0) || 0) + 1; seen.set(k0, n);
    const k = k0 + '#' + n;
    if (had) { if (had.has(k)) el.style.animation = 'none'; } else out.add(k);
  });
  return out;
}
const tabs = () => {
  const t = $('#tabs');
  if (!view || view.tab == null) { t.hidden = true; return; }
  t.hidden = false;
  t.innerHTML = TABS.map(([k, l, svg]) => `<a href="#/${k}"${k === view.tab ? ' aria-current="page"' : ''}><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">${svg}</svg>${l}</a>`).join('');
};
let toastT = 0;
const toast = (msg, href, hasMore = false, end = '') => {
  let el = $('#toast');
  if (!el) {
    el = document.createElement('a');
    el.id = 'toast';
    el.className = 'toast';
    el.setAttribute('role', 'status');
    $('#app').appendChild(el);
    el.addEventListener('click', () => { el.hidden = true; });
  }
  const text = document.createElement('span');
  text.className = 'toast-text';
  text.textContent = msg;
  if (hasMore) {
    const dots = document.createElement('span');
    dots.className = 'greeting-more';
    dots.textContent = '…';
    text.append(dots, end);
  }
  el.replaceChildren(text);
  if (href != null) {
    el.href = '#/' + href;
    el.dataset.go = '1';
    el.append(Object.assign(document.createElement('b'), { textContent: 'VIEW' }));
  } else {
    el.removeAttribute('href');
    delete el.dataset.go;
  }
  el.hidden = false;
  clearTimeout(toastT);
  toastT = setTimeout(() => { el.hidden = true; }, href != null ? 6000 : 3200);
};

// ---- pieces ----
const top = (title, back, right = '') => `<header class="top${back === null ? ' tab-top' : ''}"><div class="l">${back != null ? `<button class="back" data-a="back" data-x="${esc(back)}" aria-label="Back">${ic('back', 22)}</button>` : ''}<h1>${title}</h1></div>${right}</header>`;
const shell = (title, inner) => `${top(esc(title))}<main>${inner}</main>`;
const sec = (title, inner, right = '') => `<section><div class="sec-h"><h2>${title}</h2>${right}</div>${inner}</section>`;
const loader = $('#screen .boot').outerHTML;
const btn = (lab, a, x, cls = '', extra = '') => `<button class="btn ${cls}" data-a="${a}"${x != null ? ` data-x="${esc(x)}"` : ''} ${extra}>${lab}</button>`;
const lcd = (k, lab, cls = '') => `<div class="lcd ${cls}"><canvas data-k="${esc(k)}" role="img" aria-label="${esc(lab)}"></canvas></div>`;
const chip = (t, kind = '') => `<span class="chip ${kind}">${t}</span>`;
const copyBtn = (text, key, lab = 'Copy') => `<button class="copy${V.copied === key ? ' ok' : ''}" data-a="copy" data-x="${esc(text)}" data-key="${esc(key)}" aria-label="${V.copied === key ? 'Copied' : esc(lab)}">${V.copied === key ? ic('check', 18, 2.5) : ic('copy', 18)}</button>`;
const cord = (t) => "'" + t.replace(/\\/g, '\\\\').replace(/'/g, "\\'") + "'";
const hiText = (msg) => String(msg || '').replace(/[\u0000-\u001f\u007f]/g, '').trim();
const isLongHi = (msg) => new TextEncoder().encode(hiText(msg)).length > 100;
const hiCmd = (ship, msg) => isLongHi(msg)
  ? `:mimebit [%send-hi ${ship} ${cord(hiText(msg))}]`
  : `|hi ${ship} ${cord(hiText(msg) || 'mimebit')}`;
// phone: the screen; desktop: one of two columns beside the sidebar
const width = () => { const w = document.documentElement.clientWidth || 390; return w >= 900 ? Math.min(480, Math.floor((Math.min(w, 1240) - 208 - 64 - 28) / 2) + 32) : Math.min(480, w); };
const kv = (k, v, c = '') => `<div class="kv"><span class="soft">${k}</span><span class="v"${c ? ` style="color:${c}"` : ''}>${v}</span></div>`;
const row = (k, v, sub = '') => `<div class="row"><span>${k}</span><div>${v}${sub ? `<div class="mono" style="margin-top:2px">${sub}</div>` : ''}</div></div>`;
const linkRow = (href, title, sub) => `<a class="link-row" href="#/${href}"><span><b>${title}</b><small>${sub}</small></span><span class="dim" style="display:flex">${ic('chev', 18)}</span></a>`;
// many columns: thin gaps, numbers only on the highlighted and tallest bars, sparse labels
const bars = (pts, labels, hi) => {
  const max = Math.max(1, ...pts), many = pts.length > 10, cols = `repeat(${pts.length},minmax(0,1fr))`, gap = many ? 'gap:2px;' : '';
  const b = pts.map((p, i) => { const n = p ? Math.max(1, Math.round((p / max) * 12)) : 0, c = i === hi ? '#ff6fae' : '#5a5e64';
    return `<div><b style="${i === hi ? 'color:#ff6fae' : ''}">${!many || i === hi || (p && p === max) ? p : ''}</b><i style="height:${n ? n * 6 - 2 : 0}px;background:repeating-linear-gradient(to top,${c} 0 4px,transparent 4px 6px)"></i></div>`; }).join('');
  return `<div class="chart" role="img" aria-label="${esc(pts.join(', '))}" style="${gap}grid-template-columns:${cols}">${b}</div><div class="chart-x" aria-hidden="true" style="${gap}grid-template-columns:${cols}">${labels.map((l, i) => `<span style="${i === hi ? 'color:var(--text);' : ''}${many ? `overflow:visible;display:flex;justify-content:${i === 0 ? 'flex-start' : i === labels.length - 1 ? 'flex-end' : 'center'}` : ''}">${esc(l)}</span>`).join('')}</div>`;
};
const hiPanel = (ship, pals) => {
  const P = pals || [];
  const chips = P.length ? `<div role="group" aria-label="Pick a pal" style="display:flex;flex-wrap:wrap;gap:6px;margin-top:10px">${P.slice(0, V.morePals ? 64 : 5).map((p) => `<button class="pal" data-a="pickPal" data-x="${esc(p)}" aria-pressed="${p === ship}" title="${esc(p)}">${esc(nameOf(p) || p)}</button>`).join('')}${P.length > 5 ? `<button class="pal" data-a="morePals">${V.morePals ? 'LESS' : '+' + (P.length - 5) + ' MORE'}</button>` : ''}</div>` : '';
  return `<div class="panel" style="margin-top:12px"><div class="panel-h"><div><div class="kicker">SAY HI</div><p class="p" style="margin-top:6px">Copy this into Terminal. It pops up on their Mimebit.</p></div><button class="x" data-a="closeHi" aria-label="Close">${ic('x', 18)}</button></div>
    <div style="padding-right:14px">${ship ? `<input id="himsg" class="input" data-in="hiMsg" value="${esc(V.hiMsg || '')}" maxlength="256" placeholder="mimebit" autocomplete="off" aria-label="Greeting" style="margin-top:10px">
      <p id="hilong" class="note" ${isLongHi(V.hiMsg) ? '' : 'hidden'}>Long hellos need an updated Mimebit on both ships.</p>
      <div class="cmd" id="hicmd"><code>${esc(hiCmd(ship, V.hiMsg))}</code>${copyBtn(hiCmd(ship, V.hiMsg), 'hi')}</div>
      <a class="btn sec h44 wide" href="/apps/webterm/" target="_blank" rel="noopener" style="margin-top:10px">OPEN TERMINAL ${ic('out', 16)}</a>` : `<p class="note">Pick a pal.</p>`}${chips}</div></div>`;
};

// ---- creature scenes (ported from the motion reference) ----
function homeScene(L, fa, fg, m) {
  const still = MB.still(), cx = Math.floor(L.gw / 2), ground = L.gh - 3;
  if (L.anim === 'sleep') { const b = L.put(m.sleepy, cx, ground); if (still) return; const z = fg % 12; if (z < 9) L.glyph('z', b.x + b.w + 1 + (z > 4 ? 1 : 0), b.y - 1 - Math.floor(z / 2)); return; }
  if (still && L.anim !== 'idle') {
    if (fa < 16) { const b = L.put(L.anim === 'wake' ? m.oh : m.happy, cx, ground); if (L.anim === 'hi') L.glyph('heart', b.x + b.w + 1, b.y - 2); if (L.anim === 'eat') L.glyph('heart3', b.x + b.w + 1, b.y); return; }
    L.anim = 'idle';
  }
  if (L.anim === 'wake') {
    if (fa < 3) { L.put(m.sleepy, cx, ground); return; }
    if (fa < 6) { const b = L.put(m.oh, cx, ground); L.glyph('plus', b.x + b.w + 1, b.y - 2); return; }
    const hop = [0, -2, -3, -2, 0, 0, -2, -3, -2, 0, 0][fa - 6];
    if (hop !== undefined) { const b = L.put(m.happy, cx, ground, hop); if (fa % 2) { L.glyph('spark', b.x - 4, b.y + 1); L.glyph('spark', b.x + b.w + 1, b.y + 3); } return; }
    L.anim = 'idle';
  }
  if (L.anim === 'hi') {
    const hop = [0, -1, -2, -1, 0, -1, -2, -1, 0, 0, 0, 0, 0, 0][fa];
    if (hop !== undefined) { const b = L.put(m.happy, cx, ground, hop); const hy = b.y - 6 - Math.floor(fa / 3); if (hy > -5) L.glyph('heart', cx - 2, hy); return; }
    L.anim = 'idle';
  }
  // phase up: a wide-eyed blink, a flicker, then a happy hop with sparks
  if (L.anim === 'evolve') {
    if (fa < 6) { const b = L.put(m.oh, cx, ground); L.glyph('plus', b.x + b.w + 1, b.y - 3); return; }
    if (fa < 14) { if (fa % 2) { const b = L.put(m.oh, cx, ground); L.glyph('spark', b.x - 4, b.y + 2); L.glyph('spark', b.x + b.w + 1, b.y + 2); } return; }
    const hop = [0, -2, -3, -2, 0, 0, -2, -3, -2, 0, 0, 0, 0, 0, 0, 0][fa - 14];
    if (hop !== undefined) { const b = L.put(m.happy, cx, ground, hop); if (fa % 2) { L.glyph('spark', b.x - 4, b.y + 1); L.glyph('spark', b.x + b.w + 1, b.y + 3); } L.glyph('heart', cx - 2, Math.max(0, b.y - 6)); return; }
    L.anim = 'idle';
  }
  if (L.anim === 'eat') {
    if (fa < 23) {
      const food = fa < 5 ? 'food0' : fa < 9 ? 'food1' : fa < 13 ? 'food2' : fa < 15 ? 'food3' : '';
      const open = fa < 3 || (fa < 15 && fa % 4 < 2);
      const b = L.put(fa >= 15 ? m.happy : open ? m.oh : m.dot, cx - 3 + (open && fa >= 3 && fa < 15 ? 1 : 0), ground, fa >= 15 ? [0, -2, -3, -2, 0, 0, 0, 0][fa - 15] : 0);
      if (food) L.glyph(food, b.x + b.w + 1, b.y + Math.max(0, b.h - 6) + (fa < 3 ? [-8, -4, 0][fa] : 0));
      if (fa >= 16 && fa % 2) L.glyph('heart3', b.x + b.w + 1, b.y);
      return;
    }
    L.anim = 'idle';
  }
  calm(L, fg, m, cx, ground, { seed: 1, reach: 3 });
}
// awake but at rest: stands still, blinks, glances around, smiles now and then,
// and takes one short stroll about every half minute. Each cycle is seeded, so it never looks looped.
const rnd = (n) => { n = Math.imul((n ^ 0x9e3779b9) >>> 0 ^ ((n >>> 0) >>> 16), 0x45d9f3b) >>> 0; n = Math.imul(n ^ (n >>> 16), 0x45d9f3b) >>> 0; return (n ^ (n >>> 16)) >>> 0; };
function calm(L, fg, m, cx, ground, o) {
  const C = 240, t = fg % C, r = rnd(Math.floor(fg / C) * 7919 + (o.seed || 0)), reach = o.reach || 0;
  let dx = 0, flip = !!o.flip, dy = 0, face = m[o.face || 'dot'];
  const s0 = 60 + (r % 120), out = reach * 3, dir = (r >> 9) & 1 ? 1 : -1;
  if (reach && t >= s0 && t < s0 + out * 2 + 10) {
    const u = t - s0;
    if (u < out) { dx = dir * Math.floor(u / 3); flip = dir > 0; dy = u % 3 === 1 ? -1 : 0; }
    else if (u < out + 10) { dx = dir * reach; flip = u - out < 5 ? dir > 0 : dir < 0; }
    else { const v = u - out - 10; dx = dir * (reach - Math.floor(v / 3)); flip = dir < 0; dy = v % 3 === 1 ? -1 : 0; }
  } else {
    const g0 = 8 + ((r >> 4) % 40), h0 = 150 + ((r >> 12) % 60);
    if (t >= g0 && t < g0 + 10) flip = !flip;
    if (t >= h0 && t < h0 + 8) face = m[o.alt || 'happy'];
  }
  if ((t + (r % 31)) % 31 === 0 || (t + (r % 31)) % 31 === 2 && (r & 64)) face = m.sleepy;
  return L.put(face, cx + dx, ground, dy, flip);
}
const bob = (m, flip, mode, seed) => (L, fa, fg) => {
  // feet on the bottom row when the sprite fills the screen, so a tall one keeps its top
  const g = Math.max(Math.min(L.gh, tall(m)), L.gh - 1 - Math.max(0, Math.floor((L.gh - m.dot.length) / 3))), cx = Math.floor(L.gw / 2);
  if (L.anim === 'hi' && fa < 10) { const b = L.put(m.happy, cx, g, [0, -1, -2, -1, 0, -1, -2, -1, 0, 0][fa], flip); L.glyph('heart', Math.min(L.gw - 5, b.x + b.w + 1), Math.max(0, b.y - 1 - Math.floor(fa / 3))); return; }
  L.anim = 'idle';
  const room = Math.floor((L.gw - m.dot[0].length) / 4);
  calm(L, fg, m, cx, g, { seed: seed || 0, flip, reach: mode ? 0 : Math.max(0, Math.min(2, room)), face: mode === 'proud' ? 'happy' : 'dot', alt: mode === 'rival' ? 'angry' : 'happy' });
};

// ---- routes ----
const ROUTES = [
  [/^$/, () => Home()], [/^hello$/, () => Hello()], [/^traits$/, () => Traits()], [/^arena$/, () => Arena()], [/^code$/, () => Code()], [/^scan$/, () => Scan()],
  [/^duel\/(0x[0-9a-f.]+)$/, (id) => Duel(id)], [/^certificate$/, () => Certificate()], [/^collection$/, () => Collection()], [/^dossier$/, () => Dossier()], [/^p\/(~[a-z-]+)$/, (s) => Visitor(s)],
  [/^fleet$/, () => Fleet()], [/^system$/, () => System()], [/^apps$/, () => Apps()], [/^groups$/, () => Groups()], [/^notes$/, () => Notes()],
  [/^greetings(?:\/([^/]+))?$/, (id) => Greetings(id)]
];
function route() {
  const h = decodeURIComponent(location.hash.replace(/^#\/?/, ''));
  if (h === '' && !seenHello() && !helloShown) { helloShown = true; go('hello'); return; }
  for (const [re, mkView] of ROUTES) {
    const m = h.match(re);
    if (!m) continue;
    const finishedIntro = view?.intro;
    leave();
    V = {}; view = mkView(...m.slice(1)); navs++;
    view.entered = false;
    if (D.ready) enter();
    render(true);
    if (finishedIntro && D.ready) announce(D.state, D.game);
    return;
  }
  go('');
}
const enter = () => { if (view && !view.entered) { view.entered = true; if (view.enter) view.enter(); } };
function leave() {
  if (!view) return;
  if (view.leave) try { view.leave(); } catch (e) {}
  (V._t || []).forEach(clearTimeout); (V._i || []).forEach(clearInterval);
  MB.stopAll();
}
const seenHello = () => { try { return localStorage.getItem('mb:hello') === '1'; } catch (e) { return true; } };

// global actions, available on every screen
const GLOBAL = {
  back: (x) => { if (navs > 1 && history.length > 1) history.back(); else go(x || ''); },
  reload: () => { D.err = ''; load(); },
  copy: (text, el) => {
    const done = () => { V.copied = el.dataset.key || 'x'; soon(); later(() => { V.copied = null; soon(); }, 2400); };
    try { navigator.clipboard.writeText(text).then(done, () => { fallbackCopy(text); done(); }); } catch (e) { fallbackCopy(text); done(); }
  },
  mute: () => { MB.setMuted(!MB.muted()); soon(); },
  morePals: () => { V.morePals = !V.morePals; soon(); },
  pickPal: (p) => { V.hiShip = p; V.copied = null; soon(); },
  closeHi: () => { V.hi = false; soon(); }
};
const fallbackCopy = (t) => { const a = document.createElement('textarea'); a.value = t; a.style.position = 'fixed'; a.style.opacity = '0'; document.body.appendChild(a); a.select(); try { document.execCommand('copy'); } catch (e) {} a.remove(); };

/* ================= Home (the Mebit tab) ================= */
function Home() {
  const v = { tab: '', title: 'MIMEBIT', home: true, enter: requestOpening };
  watchOpening(v);
  V.asleep = !window._mbAwake;
  let feeding = false;
  const look = () => MB.look(myGalaxy(), myMark());
  v.lcd = (k, c) => {
    const [, gw, gh] = k.split('|');
    V.m = look();
    V.L = MB.make(c, +gw, +gh, 8, (L, fa, fg) => homeScene(L, fa, fg, V.m));
    V.L.anim = V.asleep ? 'sleep' : 'idle';
    later(evolve, 500);
  };
  const act = (name, ms) => { if (!V.L || V.busy) return false; V.busy = true; V.L.play(name); later(() => { V.busy = false; }, ms); return true; };
  const voice = () => MB.voice(myGalaxy());
  // Keep the browser's saved growth marker so an update won't replay old growth.
  const evolve = () => {
    const mark = myMark();
    let seen = 1;
    try { seen = +(localStorage.getItem('mb:phase') || 1); } catch (e) {}
    if (mark <= seen || V.asleep || !V.L || V.busy) return;
    try { localStorage.setItem('mb:phase', String(mark)); } catch (e) {}
    act('evolve', 4000);
    MB.sfx('evolve', voice());
    V.growthNote = 'Reached Mark ' + mark + '.';
    soon();
  };
  const wake = () => {
    if (!act('wake', 2200)) return;
    MB.sfx('wake', voice()); later(() => MB.sfx('happy', voice()), 750);
    V.asleep = false; window._mbAwake = true; soon();
    later(evolve, 2400);
  };
  v.a = {
    wake,
    feed: async () => {
      if (V.asleep) return wake();
      if (feeding || !act('eat', 2900)) return;
      if (V.feedError) { V.feedError = false; soon(); }
      [625, 1125, 1625].forEach((ms) => later(() => MB.sfx('chomp', voice()), ms));
      const before = D.state.fedCount || 0;
      if (before >= (D.state.mealsMax || 3)) return;
      feeding = true;
      const ok = await api.act('feed');
      await load();
      feeding = false;
      if (view !== v) return;
      if (!ok) {
        V.feedError = true;
        soon();
      } else if (D.state.fedCount > before) {
        later(() => MB.sfx('ding', voice()), 1875);
      }
    },
    hi: (ship) => {
      if (V.hi && !ship) { V.hi = false; soon(); return; }
      if (V.asleep) wake(false); else if (act('hi', 1800)) MB.sfx('happy', voice());
      V.hi = true; V.hiShip = ship || V.hiShip || (D.game.palList && D.game.palList[0] ? D.game.palList[0].ship : ''); V.copied = null; soon();
      later(() => { const p = $('#hiPanel'); if (p && p.scrollIntoView) p.scrollIntoView({ block: 'nearest', behavior: MB.still() ? 'auto' : 'smooth' }); }, 60);
    },
    dismiss: (id) => {
      const o = D.opening;
      seenOpening(o);
      D.dismissed.add(id); soon();
    },
    expandRumor: () => { seenOpening(D.opening); V.fullRumor = !V.fullRumor; soon(); },
    moreToday: () => { V.allToday = !V.allToday; soon(); }
  };
  v.html = () => {
    const s = D.state, g = D.game, t = typeOf(myGalaxy()), mark = myMark();
    const w = width() - 32 - 24 - 8, gw = Math.max(30, Math.min(40, Math.floor(w / 8))), gh = Math.max(window.innerHeight > 700 ? 28 : 22, tall(look()) + 6);
    const status = V.asleep ? 'Asleep' : s.fedCount ? 'Fed' : 'Awake';
    const owner = (D.me && D.me.displayName) || nameOf(s.ship);
    const note = V.feedError ? 'Your ship did not confirm. Try again.' : V.growthNote;
    const msg = homeMessage(D.opening && !D.dismissed.has(o0id(D.opening)) ? D.opening : null);
    // inbox: challenges waiting on you, then greetings
    const incoming = g.arena.filter((d) => d.canAccept);
    const greets = greetings(s);
    // finished duels not yet watched come first: the fight happened while you were away
    const finished = g.arena.filter((d) => unwatched(g, d)).map((d) => `<div class="msg duel"><div style="min-width:0"><div class="who one">${esc(nameOf(d.peer) || d.peer)}</div>${nameOf(d.peer) ? `<div class="mono one">${esc(d.peer)}</div>` : ''}<div class="say pink">Your duel is done.</div><div class="mono" style="margin-top:2px">${esc(ago(da(d.createdAt)))}</div></div><a class="act fill" href="#/duel/${esc(d.id)}">WATCH</a></div>`);
    const inbox = finished.concat(incoming.map((d) => { const pt = typeOf(d.peerGalaxy); return `<div class="msg duel"><div style="min-width:0"><div class="who one">${esc(nameOf(d.peer) || d.peer)}</div>${nameOf(d.peer) ? `<div class="mono one">${esc(d.peer)}</div>` : ''}<div class="say pink">challenges you with ${esc(pt.bit)} ${esc(pt.serial)}</div><div class="mono" style="margin-top:2px">${esc(left(da(d.expiresAt)))} left</div></div><a class="act fill" href="#/duel/${esc(d.id)}">VIEW</a></div>`; })
      .concat(greets.slice(0, 6).map(greetingRow)));
    const inboxHtml = inbox.length ? `<div class="stack">${inbox.join('')}</div>` : `<div class="empty">${s.social.hearing ? 'Nothing yet. A |hi from anyone shows up here.' : 'Greetings are off. Turn them on in System.'}</div>`;
    // today: the last settled day's awards
    const led = g.ledger[0], checkedAt = da(s.latest && s.latest.at);
    const lines = led ? led.awards.slice().sort((a, b) => b.points - a.points) : [];
    const kept = lines.filter((a) => ['present', 'heritage'].includes((D.rule.get(a.rule) || {}).mode)), did = lines.filter((a) => !kept.includes(a));
    const one = (a) => kv(esc(ruleText(a.rule)), '+' + a.points + ' ' + AB[a.trait]);
    const hidden = Math.max(0, did.length - 5) + kept.length;
    const todayRows = (V.allToday ? did.concat(kept).map(one) : did.slice(0, 5).map(one).concat(kept.length ? [kv('Apps you have', '+' + kept.reduce((n, a) => n + a.points, 0))] : [])).join('')
      + (hidden ? `<button class="link mono pink" data-a="moreToday" style="display:block;padding:8px 0;border:0;background:transparent">${V.allToday ? 'less' : hidden + ' more'}</button>` : '');
    const today = todayRows || `<div class="empty">Your first daily collection is after 00:00 UTC.</div>`;
    const traits = `<div class="traits">${s.powers.map((p) => `<div><div style="display:flex;justify-content:space-between" class="mono"><span>${AB[p.trait]}</span><span style="color:var(--text)">Lv ${esc(p.level)}</span></div><div class="bar"><i style="width:${p.points ? Math.max(4, Math.min(100, p.points)) : 0}%"></i></div></div>`).join('')}</div>`;
    const tiers = `<div class="tiers">${[0, 1, 2, 3].map((tr) => `<div>${[0, 1, 2, 3, 4, 5].map((i) => { const p = tr * 6 + i + 1; return `<span class="${p < mark ? 'on' : p === mark ? 'now' : ''}"></span>`; }).join('')}</div>`).join('')}</div><p class="note" style="margin:8px 4px 0">Marks change the look. Trait levels keep climbing after Mark 24.</p>`;
    const pals = (g.palList || []).map((p) => p.ship);
    const title = `<span class="brand">${LOGO}MIMEBIT</span><span class="mebit-name">MEBIT</span>`;
    const sound = `<button class="tap" data-a="mute" aria-pressed="${MB.muted()}" aria-label="${MB.muted() ? 'Sound is off. Turn sound on' : 'Sound is on. Turn sound off'}" style="width:44px;height:44px;border-radius:12px;border:1px solid var(--line);background:var(--card);display:flex;align-items:center;justify-content:center;color:${MB.muted() ? 'var(--dim)' : 'var(--text)'}">${ic(MB.muted() ? 'mute' : 'sound')}</button>`;
    return `${top(title, null, sound)}
    <main class="flush"><div class="cols home-cols"><div>
      <section class="unit"><span class="mk">${esc(mk(mark))}</span>
        <div class="unit-top"><span class="one">${esc(owner ? owner + ' · ' + s.ship : s.ship)}</span><span style="flex:none;color:var(--text)">${status}</span></div>
        <div class="unit-lcd">${lcd(`home|${gw}|${gh}|${myGalaxy()}|${mark}`, `${t.bit}, ${V.asleep ? 'asleep' : 'awake'}`)}
          ${V.asleep ? `<button class="wake" data-a="wake"><span>TAP TO WAKE</span></button>` : ''}</div>
        <div class="unit-name"><div style="min-width:0"><div class="n">${esc(t.bit.toUpperCase())}</div><div class="mono" style="margin-top:8px">${esc(t.patp)} · Mark ${mark} of 24</div></div>
          <a class="sigil" href="#/certificate" aria-label="Birth certificate" title="Birth certificate">${sigil(myGalaxy(), 32)}</a></div>
      </section>
      <div class="acts">
        <button class="btn" data-a="feed">FEED</button>
        <button class="btn sec" data-a="hi" aria-expanded="${!!V.hi}" style="${V.hi ? 'color:var(--pink);border-color:var(--pink)' : ''}">SAY HI</button>
        <a class="btn sec" href="#/arena">DUEL</a>
      </div>
      <div aria-live="polite">${note ? `<p class="note" style="margin:8px 20px 0">${esc(note)}</p>` : ''}</div>
      ${V.hi ? `<div id="hiPanel" style="margin:0 16px">${hiPanel(V.hiShip, pals)}</div>` : ''}
      ${msg}
      </div><div>
      <div class="home-inbox">${sec('INBOX', inboxHtml + (greets.length > 6 ? linkRow('greetings', 'All hellos', greets.length + ' saved') : ''), `<button class="link" data-a="hi">say hi</button>`)}</div>
      <div class="home-today" style="padding:0 20px">${sec('TODAY', today, checkedAt ? `<span class="mono">collected ${hhmm(checkedAt)} UTC</span>` : '')}
      ${sec('TRAITS', traits, `<a href="#/traits">Private · open</a>`)}
      ${sec('GROWTH', tiers, `<span class="mono">Mark ${mark} / 24</span>`)}</div>
    </div></div></main>`;
  };
  return v;
}
const o0id = (o) => (o ? o.id || o.kind : '');

const greetingSender = (g) => {
  const n = nameOf(g.from);
  return `<div class="who one">${esc(n || g.from)}</div>${n ? `<div class="mono one">${esc(g.from)}</div>` : ''}`;
};
const greetingRow = (g) => {
  const { text, more, end } = greetingPreview(g);
  return `<a class="msg greeting" href="#/${esc(greetingRoute(g))}"><div>
    ${greetingSender(g)}<div class="say">${esc(text)}${more ? '<span class="greeting-more">…</span>' : ''}${esc(end)}</div><div class="mono">${esc(ago(da(g.at)))}</div>
    </div><span class="act">VIEW</span></a>`;
};
function Greetings(id) {
  const v = { tab: '', title: id ? 'HELLO' : 'HELLOS' };
  v.a = {
    reply: (ship) => {
      V.hiShip = ship; V.hi = true; V.copied = null; soon();
    }
  };
  v.html = () => {
    const items = greetings(D.state);
    if (!id) return `${top('HELLOS', '')}<main><div class="stack">${items.length ? items.map(greetingRow).join('') : '<div class="empty">No hellos yet.</div>'}</div></main>`;
    const g = items.find((item) => greetingId(item) === id);
    const message = !g ? '<div class="empty">This hello has left the inbox.</div>'
      : `<div class="card greeting-full">
        ${greetingSender(g)}<div class="mono">${esc(ago(da(g.at)))}</div>
        ${hiddenGreeting(g)
          ? '<p class="p">Terminal replaced this long hello with a hash. Ask the sender to resend it using Mimebit’s Say Hi command.</p>'
          : `<p class="p">${esc(g.message || 'Says hi.')}</p>`}
      </div>
      ${V.hi ? hiPanel(g.from, []) : btn('HI BACK', 'reply', g.from, 'sec h44', 'style="margin-top:12px"')}`;
    return `${top('HELLO', '')}<main>${message}${linkRow('greetings', 'All hellos', items.length + ' saved')}</main>`;
  };
  return v;
}

/* ================= First hatch ================= */
function Hello() {
  const v = { tab: null, title: 'MIMEBIT', intro: true };
  let waiting = !seenHello(), beginning = false, track;
  const quiet = () => { track?.stop(); track = null; };
  const background = () => { if (document.hidden) quiet(); };
  v.leave = () => {
    document.removeEventListener('visibilitychange', background);
    quiet();
  };
  // the first open: a comet falls and cracks open, and the pod is inside. Then it idles in the rock.
  v.lcd = (k, c) => {
    const m = MB.look(myGalaxy(), 1), kk = Math.max(5, Math.min(8, Math.floor((width() - 32) / 40)));
    V.L = MB.make(c, 40, 22, kk, (L, fa, fg) => {
      if (L.anim === 'comet') {
        // The audio clock can start late. Fall back to wall time if it stalls.
        if (track) {
          const frame = track.frame();
          if (fa - frame > 8) quiet();
          else fa = frame;
        }
        if (fa < MB.COMET) { MB.comet(L, Math.max(0, fa)); return; }
        L.anim = 'idle';
      }
      MB.comet(L, MB.COMET);
      const cx = 20, g = 21;
      if (L.anim === 'poke' && fa < 10) { const b = L.put(m.happy, cx, g, [0, -2, -3, -2, 0, -1, -2, -1, 0, 0][fa]); L.glyph('heart3', b.x + b.w + 1, b.y - 3 - Math.floor(fa / 3)); return; }
      L.anim = 'idle';
      const i = fg % 32, hop = [0, -1, -2, -1, 0][i - 6], dx = i >= 14 && i < 22 ? 2 : 0;
      L.put(i % 16 === 11 ? m.sleepy : m.dot, cx + dx, g, hop === undefined ? 0 : hop);
    });
    if (!V.comet && !MB.still()) {
      V.comet = true;
      V.L.play('comet');
      track = MB.sfx('comet');
      if (track) document.addEventListener('visibilitychange', background);
    }
  };
  v.a = {
    begin: async (_, button) => {
      if (!waiting || beginning) return;
      beginning = true;
      button.disabled = true;
      if (!MB.still()) await MB.unlockAudio();
      if (view !== v) return;
      waiting = false;
      render(true);
    },
    poke: () => {
      if (V.L?.anim === 'comet') { quiet(); V.L.play('idle'); return; }
      V.L?.play('poke');
      MB.sfx('happy', MB.voice(myGalaxy()) * 1.2);
    },
    start: () => { try { localStorage.setItem('mb:hello', '1'); } catch (e) {} go(''); }
  };
  v.html = () => {
    if (waiting) return `<main class="boot-screen"><div class="hatch-ready">
      <div aria-hidden="true">${loader}</div>
      <button id="begin" type="button" class="btn" data-a="begin" ${beginning ? 'disabled' : ''}>TAP TO BEGIN</button>
    </div></main>`;
    const t = typeOf(myGalaxy()), who = (D.me && D.me.displayName) || nameOf(me());
    const rules = [['GROWS WITH YOUR SHIP', `Once a day, ${t.bit} reads what your ship did: messages, apps, duels, uptime. That turns into trait points.`],
      ['A LITTLE CARE', 'Tap to wake your Mimebit, then use Feed.'],
      ['WHAT PALS SEE', 'Your pals see which apps you have and your Dossier. Your other data stays yours.']];
    return `<header class="top"><div class="brand">${LOGO}<span>MIMEBIT</span></div></header>
    <main style="display:flex;flex-direction:column">
      <div style="display:flex;justify-content:center"><button class="tap" data-a="poke" aria-label="Poke your new Mimebit">${lcd('hello', 'A tiny new Mimebit, Mark 1')}</button></div>
      <div class="mono" style="text-align:center;margin-top:10px">Mark 1 of 24 · every Mimebit starts like this</div>
      <h1 class="px" style="margin:18px 0 0;text-align:center"><span style="display:block;font-size:18px;line-height:1;color:var(--soft)">HELLO${who ? ', ' + esc(who.toUpperCase()) : ''}</span><span style="display:block;font-size:30px;line-height:1.05;margin-top:8px">I AM ${esc(t.bit.toUpperCase())}</span></h1>
      <div style="display:flex;justify-content:center;gap:8px;margin-top:10px;flex-wrap:wrap">${chip(esc(t.serial), 'pink')}${chip('from galaxy ' + esc(t.patp) + ' · point ' + t.galaxy)}</div>
      <div class="stack" style="margin-top:18px">${rules.map(([h, d], i) => `<div class="card" style="display:grid;grid-template-columns:28px minmax(0,1fr);gap:10px;padding:12px 14px 12px 12px;border-radius:14px"><span class="px pink" style="font-size:16px;line-height:1.2">${i + 1}</span><div><div class="px" style="font-size:14px">${h}</div><p class="p" style="margin-top:6px">${esc(d)}</p></div></div>`).join('')}</div>
      <div style="flex:1"></div>
      ${btn('START', 'start', null, 'wide', 'style="margin:16px 0 8px"')}
    </main>`;
  };
  return v;
}

/* ================= Traits (private) ================= */
function Traits() {
  const v = { tab: 'dossier', title: 'TRAITS' };
  const gains = () => { const out = {}; const led = D.game.ledger[0]; if (led) led.awards.forEach((a) => { out[a.trait] = (out[a.trait] || 0) + a.points; }); return out; };
  v.a = {
    play: () => {
      if (V.busy) return;
      const G = gains(), steps = [];
      const vals = Object.fromEntries(D.state.powers.map((p) => [p.trait, [+p.level, p.points]]));
      // replay from before the gains, so the bars fill to where they are now
      V.gain = {};
      TRAITS.forEach(([k]) => { const [lv, pt] = vals[k], have = (lv - 1) * 100 + pt, n = Math.min(G[k] || 0, have), from = have - n; vals[k] = [1 + Math.floor(from / 100), from % 100]; V.gain[k] = n; for (let i = 0; i < n; i++) steps.push(k); });
      if (!steps.length) { toast('No gains in the last collection.'); return; }
      V.busy = true; V.vals = vals; V.flash = null; soon();
      let n = 0;
      const tick = () => {
        if (n >= steps.length) { V.busy = false; V.vals = null; V.flash = null; V.played = true; soon(); return; }
        const k = steps[n++]; let [lv, pt] = V.vals[k]; pt++; let up = false; if (pt >= 100) { lv++; pt -= 100; up = true; }
        V.vals[k] = [lv, pt]; MB.sfx('tick', 1 + n / 40); if (up) MB.sfx('win', 1); V.flash = up ? k : V.flash === k ? k : null; soon();
        later(tick, up ? 700 : Math.max(40, 1400 / steps.length));
      };
      later(tick, 300);
    }
  };
  v.html = () => {
    const G = gains(), src = {};
    // things you do first; apps you merely keep last
    D.rules.slice().sort((a, b) => ['present', 'heritage'].includes(a.mode) - ['present', 'heritage'].includes(b.mode)).forEach((r) => { (src[r.trait] || (src[r.trait] = [])).push(ruleText(r.id)); });
    const rows = D.state.powers.map((p) => {
      const t = TRAITS.find((x) => x[0] === p.trait), cur = V.vals ? V.vals[p.trait] : [p.level, p.points], pts = cur[1];
      const list = (src[p.trait] || []).slice(0, 3).join(', ');
      return `<div class="card" style="border-radius:14px;padding:12px 14px;${V.flash === p.trait ? 'border-color:var(--pink)' : ''}">
        <div style="display:flex;align-items:baseline;justify-content:space-between;gap:10px"><span class="px" style="font-size:16px">${t[1].toUpperCase()}</span><span style="display:flex;align-items:baseline;gap:10px"><span class="px pink" style="font-size:13px">${V.flash === p.trait ? 'LEVEL UP' : ''}</span><span class="px" style="font-size:18px">LV ${esc(cur[0])}</span></span></div>
        <div class="segs">${Array.from({ length: 20 }, (_, k) => `<span class="${k < Math.ceil(pts / 5) ? 'on' : ''}"></span>`).join('')}</div>
        <div style="display:flex;justify-content:space-between;gap:10px;margin-top:7px" class="mono"><span class="one">${esc(list)}</span><span style="color:var(--text);white-space:nowrap">${V.played && V.gain && V.gain[p.trait] ? '+' + V.gain[p.trait] + ' · ' : ''}${pts}/100</span></div></div>`;
    }).join('');
    // The owner already receives the current day's counts. The ship also
    // provides each rule's rate, so balancing changes need no UI patch.
    const pending = Object.entries(D.game.daily?.totals || {}).flatMap(([id, raw]) => {
      const r = D.rule.get(id), count = Number(raw), weight = Number(r?.weight), per = Number(r?.perPoint) || 1;
      if (!r || !Number.isSafeInteger(count) || count < 1 || !Number.isSafeInteger(weight)) return [];
      const points = Math.floor((count * weight) / per);
      if (!points) return [];
      return [kv(esc(ruleText(id)) + ' × ' + count, '+' + points + ' ' + AB[r.trait])];
    });
    const activity = pending.length ? `<details class="card more" style="padding:0 14px;margin-top:12px"><summary class="mono" style="cursor:pointer;padding:14px 0">TODAY’S ACTIVITY</summary>
      <p class="p" style="margin:0 0 10px">Counted so far. Points settle at midnight UTC.</p>
      <div style="display:grid;gap:6px;padding-bottom:14px">${pending.join('')}</div></details>` : '';
    const log = D.game.ledger.map((l) => {
      const per = {}; l.awards.forEach((a) => { per[a.trait] = (per[a.trait] || 0) + a.points; });
      const txt = Object.entries(per).sort((a, b) => b[1] - a[1]).map(([k, n]) => '+' + n + ' ' + AB[k]).join(' · ') || 'nothing new';
      return { when: da(l.day), what: 'Daily collection', pts: txt };
    }).concat(D.game.arena.filter((d) => d.status === 'completed' && d.awards.length).map((d) => ({ when: da(d.createdAt), what: 'Duel with ' + typeOf(d.peerGalaxy).bit + ' ' + typeOf(d.peerGalaxy).serial, pts: d.awards.map((a) => '+' + a.points + ' ' + AB[a.trait]).join(' · ') })))
      .sort((a, b) => b.when - a.when).slice(0, 20)
      .map((e) => `<div style="padding:10px 0;border-top:1px solid var(--line)"><div style="display:flex;justify-content:space-between;align-items:baseline;gap:12px"><span class="one" style="font-size:14px">${esc(e.what)}</span><span class="mono" style="flex:none">${esc(dm(e.when))}</span></div><div class="mono" style="color:var(--text);margin-top:4px">${esc(e.pts)}</div></div>`).join('');
    return `${top('TRAITS', 'dossier', chip(ic('lock', 14) + 'private'))}<main>
      <p class="p" style="margin:2px 4px 12px">These numbers are private. Duels never show them. Every 100 points is a level, with no top.</p>
      ${btn(V.busy ? 'ADDING…' : V.played ? 'REPLAY LAST GAINS' : 'PLAY LAST GAINS', 'play', null, 'ghost h48 wide', `style="margin-bottom:12px" ${V.busy ? 'disabled' : ''}`)}
      <div class="stack">${rows}</div>
      ${activity}
      <h2 class="px" style="margin:22px 4px 4px;font-size:14px">AWARD LOG</h2><div style="padding:0 4px">${log || '<p class="note">Nothing yet.</p>'}</div>
    </main>`;
  };
  return v;
}

/* ================= Arena ================= */
function Arena() {
  const v = { tab: 'arena', title: 'ARENA' };
  v.lcd = (k, c) => {
    const [, g, ph, ship] = k.split('|');
    // phase not known yet: a quiet "…" until their profile comes back
    if (!+ph) { MB.make(c, 22, 22, 4, (L, fa, fg) => { for (let i = 0; i < 3; i++) if ((fg >> 2) % 4 > i) L.dot(8 + i * 3, 12); }); return; }
    MB.make(c, 22, 22, 4, bob(MB.look(+g, +ph), false, null, +g * 13 + ship.length));
  };
  v.a = {
    find: () => { const s = cleanShip(V.who); if (!s) { V.whoErr = 'That is not an @p.'; soon(); return; } go('p/' + s); },
    withdraw: async (id) => { const r = await api.post('withdraw', { id }); if (!r.ok) toast('Could not cancel.'); load(); }
  };
  // refresh what pals look like: ask ships we have no profile for, or an old one
  v.enter = async () => {
    await load();
    const stale = (D.game.palList || []).filter((p) => !p.cachedAt || Date.now() - da(p.cachedAt) > 12 * 3600000).slice(0, 6);
    if (!stale.length) return;
    await Promise.all(stale.map((p) => api.post('lookup', { ship: p.ship })));
    later(load, 3000); later(load, 8000);
  };
  v.html = () => {
    const g = D.game, arena = g.arena;
    const pals = (g.palList || []).slice(0, 24);
    const palRow = pals.length ? `<div class="pals-row">${pals.map((p) => { const t = typeOf(p.galaxy); return `<a class="pal-card" href="#/p/${esc(p.ship)}" aria-label="${esc(t.bit + ' ' + t.serial + ', ' + label(p.ship))}">${lcd('pal|' + p.galaxy + '|' + (p.phase || 0) + '|' + p.ship, '')}<div class="px" style="font-size:13px;margin-top:8px;white-space:nowrap">${esc(t.bit.toUpperCase())} <span class="pink">${esc(t.serial)}</span></div><div class="mono one" style="margin-top:3px">${esc(label(p.ship))}</div></a>`; }).join('')}</div>` : `<div class="empty">Pals who run Mimebit show up here.</div>`;
    const waiting = arena.filter((d) => d.canAccept);
    const sent = arena.filter((d) => d.status === 'pending' && d.challenger === me());
    const live = arena.filter((d) => d.status === 'committing');
    const recent = arena.filter((d) => !['pending', 'committing'].includes(d.status)).slice(0, 8);
    const dname = (d) => { const t = typeOf(d.peerGalaxy); return `${esc(t.bit.toUpperCase())} <span class="pink">${esc(t.serial)}</span>`; };
    const known = new Set((g.collection.entries || []).map((e) => e.galaxy));
    const res = (d) => d.status === 'completed' && d.result ? (d.result.winner === me() ? ['WON', 'pink'] : ['LOST', 'dim']) : [{ declined: 'NO', withdrawn: 'OFF', expired: 'LATE', interrupted: 'CUT', incompatible: 'OLD', unavailable: 'AWAY' }[d.status] || d.status.toUpperCase(), 'dim'];
    return `${top('ARENA', null, chip('rules v' + esc(g.protocol)))}<main>
      <a class="arena-birth" href="#/certificate"><span class="pink px">${arenaReady() ? 'CERTIFICATE' : 'REGISTRATION PENDING'} ›</span>${arenaHint()}</a>
      ${arenaReady() ? `
      <div class="grid2"><a class="tile pri" href="#/code"><span style="display:flex">${ic('qr', 28)}</span><span><b>SHOW CODE</b><small>They scan you</small></span></a>
        <a class="tile" href="#/scan"><span style="display:flex">${ic('cam', 28)}</span><span><b>SCAN</b><small>You scan them</small></span></a></div>
      <p class="note">Phones face to face. One shows a fight code, the other scans it.</p>` : ''}
      ${sec('PALS', palRow, `<span class="mono">${pals.length || ''}</span>`)}
      <label for="who" class="px" style="display:block;margin:18px 4px 8px;font-size:14px">POKE A PLAYER</label>
      <div class="field"><input id="who" class="input" data-in="who" data-enter="find" value="${esc(V.who || '')}" placeholder="~sampel-palnet" autocomplete="off" autocapitalize="off" spellcheck="false" inputmode="text">${btn('POKE', 'find', null, 'sec h48')}</div>
      ${V.whoErr ? `<p class="note err">${esc(V.whoErr)}</p>` : ''}
      ${waiting.length ? sec('WAITING ON YOU', `<div class="stack">${waiting.map((d) => `<a class="pend hot" href="#/duel/${esc(d.id)}"><span class="px" style="font-size:15px">${dname(d)}</span><span class="px pink" style="font-size:13px">REVIEW</span><span class="soft one" style="font-size:13px">${esc(label(d.peer))} · open for ${esc(left(da(d.expiresAt)))}</span></a>`).join('')}</div>`) : ''}
      ${live.length ? sec('IN PROGRESS', `<div class="stack">${live.map((d) => `<a class="pend" href="#/duel/${esc(d.id)}"><span class="px" style="font-size:15px">${dname(d)}</span><span class="dotlive"></span><span class="soft one" style="font-size:13px">${esc(label(d.peer))} · rolling</span></a>`).join('')}</div>`) : ''}
      ${sent.length ? sec('YOU SENT', `<div class="stack">${sent.map((d) => `<div class="pend"><a href="#/duel/${esc(d.id)}" class="px" style="font-size:15px">${dname(d)} ${known.has(d.peerGalaxy) ? '' : chip('new type', 'pink')}</a>${btn('CANCEL', 'withdraw', d.id, 'sec h44')}<span class="soft one" style="font-size:13px">${esc(label(d.peer))} · waiting · ${esc(left(da(d.expiresAt)))}</span></div>`).join('')}</div>`) : ''}
      ${recent.length ? sec('RECENT', `<div>${recent.map((d) => { const [r, c] = res(d); const t = typeOf(d.peerGalaxy); return `<a class="duel-row" href="#/duel/${esc(d.id)}"><span class="px ${c}" style="font-size:13px">${r}</span><span class="one" style="font-size:14px">${esc(t.bit + ' ' + t.serial)} · ${esc(label(d.peer))} <span class="mono">${esc(dm(da(d.createdAt)))}</span></span><span class="dim" style="display:flex">${ic('chev', 18)}</span></a>`; }).join('')}</div>`) : ''}
    </main>`;
  };
  return v;
}

/* ================= Fight code: show it, and accept anyone who scans while it is on screen ================= */
function Code() {
  if (!arenaReady()) return Certificate();
  const v = { tab: null, title: 'FIGHT CODE' };
  const since = Date.now(), seen = new Set();
  V.png = null;
  v.enter = () => {
    D.game.arena.forEach((d) => seen.add(d.id));
    every(async () => {
      await load();
      const fresh = D.game.arena.filter((d) => d.canAccept && !seen.has(d.id) && (da(d.createdAt) || 0) >= since - 120000);
      fresh.forEach((d) => seen.add(d.id));
      const d = fresh[0];
      if (!d) return;
      V.status = 'Found ' + label(d.peer) + ' · starting'; soon(); MB.sfx('lock');
      const r = await api.post('accept', { id: d.id });
      if (r.ok) go('duel/' + d.id); else { V.status = 'Could not start that duel.'; soon(); }
    }, 2500);
  };
  v.lcd = (k, c) => { const m = MB.look(myGalaxy(), myMark()); MB.make(c, 24, 24, 4, bob(m, false, 'proud')); };
  const payload = () => codeUrl(me());
  v.a = {
    save: () => {
      const q = qrMatrix(payload()); if (!q) return;
      const n = q.length, s = 10, pad = 4, cv = document.createElement('canvas'); cv.width = cv.height = (n + pad * 2) * s;
      const c = cv.getContext('2d'); c.fillStyle = '#eeece6'; c.fillRect(0, 0, cv.width, cv.height); c.fillStyle = '#0f1012';
      q.forEach((r, y) => r.forEach((on, x) => { if (on) c.fillRect((x + pad) * s, (y + pad) * s, s, s); }));
      const url = cv.toDataURL('image/png'), name = 'mimebit-fight-code.png';
      if (matchMedia('(pointer: coarse)').matches) {
        const bin = atob(url.split(',')[1]), u8 = new Uint8Array(bin.length);
        for (let i = 0; i < bin.length; i++) u8[i] = bin.charCodeAt(i);
        const file = new File([u8], name, { type: 'image/png' });
        if (navigator.canShare && navigator.canShare({ files: [file] })) { navigator.share({ files: [file] }).catch((e) => { if (e && e.name !== 'AbortError') { V.png = url; soon(); } }); return; }
        V.png = url; soon(); return;
      }
      const a = document.createElement('a'); a.download = name; a.href = url; a.click();
      V.status = 'Saved ' + name; soon();
    },
    close: () => { V.png = null; soon(); }
  };
  v.html = () => {
    const t = typeOf(myGalaxy()), who = (D.me && D.me.displayName) || nameOf(me());
    return `${top('FIGHT CODE', 'arena')}<main style="display:flex;flex-direction:column">
      <div style="display:flex;align-items:center;gap:12px">${lcd('code', t.bit + ', happy')}<div style="min-width:0"><div class="px" style="font-size:22px;line-height:1">${esc(t.bit.toUpperCase())} <span class="pink">${esc(t.serial)}</span></div><div class="one" style="font-size:14px;margin-top:6px">${esc(who)} <span class="mono">${esc(me())}</span></div></div></div>
      <div class="qr">${qrSvg(payload(), 'Fight code for ' + t.bit)}</div>
      <div aria-live="polite" class="mono" style="display:flex;align-items:center;gap:8px;margin:12px 4px 0;color:var(--text)"><span class="dotlive"></span>${esc(V.status || 'On screen · waiting for a scan')}</div>
      <ul style="margin:12px 0 0;padding:0 4px;list-style:none;display:grid;gap:7px;font-size:14px;line-height:1.4;color:var(--soft)"><li>Anyone who scans it can challenge you.</li><li>While it's on screen, scans start a duel right away.</li><li>Turn your screen brightness up.</li></ul>
      ${btn(ic('down', 18) + 'SAVE IMAGE', 'save', null, 'sec', 'style="margin:16px 0 8px"')}
    </main>${V.png ? `<div class="sheet"><button class="scrim" data-a="close" aria-label="Close"></button><div class="body" role="dialog" aria-label="Save image">
      <div style="display:flex;justify-content:space-between;align-items:center"><span class="mono">Press and hold to save</span><button class="x" data-a="close" aria-label="Close" style="margin:-10px -10px -10px 0">${ic('x', 18)}</button></div>
      <img src="${V.png}" alt="Fight code for ${esc(t.bit)}" style="display:block;width:100%;max-width:300px;margin:12px auto 0;border-radius:12px;-webkit-touch-callout:default"></div></div>` : ''}`;
  };
  return v;
}
const SITE = 'https://mimebit.com', codeUrl = (ship) => SITE + '/' + ship;
const qrMatrix = (text) => { try { const q = qrcode(0, 'M'); q.addData(text); q.make(); const n = q.getModuleCount(), m = []; for (let y = 0; y < n; y++) { const r = []; for (let x = 0; x < n; x++) r.push(q.isDark(y, x)); m.push(r); } return m; } catch (e) { return null; } };
const qrSvg = (text, lab) => {
  const m = qrMatrix(text); if (!m) return '';
  const n = m.length, q = 4; let d = '';
  m.forEach((r, y) => { let x = 0; while (x < n) { if (r[x]) { const s = x; while (x < n && r[x]) x++; d += `M${s} ${y}h${x - s}v1h-${x - s}z`; } else x++; } });
  return `<svg viewBox="-${q} -${q} ${n + 2 * q} ${n + 2 * q}" role="img" aria-label="${esc(lab)}" shape-rendering="crispEdges"><rect x="-${q}" y="-${q}" width="${n + 2 * q}" height="${n + 2 * q}" fill="#eeece6"/><path d="${d}" fill="#0f1012"/></svg>`;
};

/* ================= Scan a fight code ================= */
// A fight code is a link to the Mimebit's Dossier on the web: https://mimebit.com/~ship
let jsqrLoading = null;
const loadJsQR = () => jsqrLoading || (jsqrLoading = new Promise((ok, no) => { const s = document.createElement('script'); s.src = window.MB_ASSETS.jsqr; s.onload = () => ok(window.jsQR); s.onerror = no; document.head.appendChild(s); }));
const parseCode = (t) => {
  t = String(t || '').trim();
  const m = /^MIMEBIT:1:FIGHT:(~[a-z-]+)$/.exec(t); if (m) return cleanShip(m[1]);
  let u; try { u = new URL(t); } catch (e) { return null; }
  if (!/^https?:$/.test(u.protocol) || !/^(www\.)?mimebit\.com$/.test(u.hostname) || u.port || u.username || u.password) return null;
  const p = /^\/(~[a-z-]+)\/?$/.exec(u.pathname); return p ? cleanShip(p[1]) : null;
};
async function detectIn(src, w, h) {
  if ('BarcodeDetector' in window) {
    try { if (!V.det) V.det = new window.BarcodeDetector({ formats: ['qr_code'] }); const r = await V.det.detect(src); if (r.length) return r[0].rawValue; return null; } catch (e) { V.det = null; }
  }
  const jsQR = await loadJsQR();
  const cv = V.cv || (V.cv = document.createElement('canvas')), s = Math.min(1, 640 / Math.max(w, h));
  cv.width = Math.round(w * s); cv.height = Math.round(h * s);
  const c = cv.getContext('2d', { willReadFrequently: true }); c.drawImage(src, 0, 0, cv.width, cv.height);
  const img = c.getImageData(0, 0, cv.width, cv.height), r = jsQR(img.data, img.width, img.height, { inversionAttempts: 'attemptBoth' });
  return r ? r.data : null;
}
function Scan() {
  if (!arenaReady()) return Certificate();
  const v = { tab: null, title: 'SCAN' };
  V.mode = 'starting';
  const stop = () => { if (V.stream) V.stream.getTracks().forEach((t) => t.stop()); V.stream = null; V.scanning = false; };
  v.leave = stop;
  const found = async (text) => {
    const ship = parseCode(text);
    if (!ship) { V.note = 'That code is not a Mimebit fight code.'; soon(); return false; }
    stop(); MB.sfx('lock'); V.mode = 'locked'; V.ship = ship; V.note = ''; soon();
    if (ship === me()) { V.note = 'That is your own code.'; soon(); return true; }
    lookup(ship);
    return true;
  };
  const lookup = async (ship) => {
    await api.post('lookup', { ship });
    for (let i = 0; i < 12 && V.mode === 'locked' && V.ship === ship; i++) {
      try { const r = await api.get('profile', { ship }); D.profiles.set(ship, r); soon(); if (r.status === 'ready' || r.status === 'unavailable') return; } catch (e) {}
      await new Promise((ok) => setTimeout(ok, 1500));
    }
  };
  const loop = async () => {
    const vid = $('#cam'); if (!V.scanning || !vid) return;
    if (vid.readyState >= 2) { try { const t = await detectIn(vid, vid.videoWidth, vid.videoHeight); if (t && (await found(t))) return; } catch (e) {} }
    later(loop, 220);
  };
  v.a = {
    start: async () => {
      V.note = ''; V.mode = 'starting'; V.ship = null; soon();
      try {
        if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) throw Error('no camera api');
        const stream = await navigator.mediaDevices.getUserMedia({ video: { facingMode: 'environment' }, audio: false });
        if (view !== v) { stream.getTracks().forEach((t) => t.stop()); return; }
        V.stream = stream;
        V.mode = 'scanning'; V.scanning = true; render(false);
        const vid = $('#cam'); vid.srcObject = V.stream; await vid.play().catch(() => {}); loop();
      } catch (e) { stop(); V.mode = 'idle'; V.note = !window.isSecureContext ? 'The camera needs HTTPS. Use a photo instead.' : 'No camera access. Use a photo instead, or find them in the Arena.'; soon(); }
    },
    photo: () => { const f = $('#photo'); if (f) f.click(); },
    fight: async () => {
      const ship = V.ship; if (!ship) return;
      V.sending = true; soon();
      const r = await api.post('challenge', { ship });
      await load(); V.sending = false;
      const d = D.game.arena.find((x) => x.peer === ship && x.challenger === me() && ['pending', 'committing'].includes(x.status));
      if (r.ok && d) go('duel/' + d.id); else { toast(r.body && r.body.error ? r.body.error : 'Could not send the challenge.'); soon(); }
    }
  };
  v.enter = () => {
    // the camera starts on its own; the button only comes back if that fails
    later(() => { if (view === v && V.mode === 'starting' && !V.stream) v.a.start(); }, 0);
    document.addEventListener('change', V.onFile = async (e) => {
      if (e.target.id !== 'photo' || !e.target.files[0]) return;
      const img = new Image(), url = URL.createObjectURL(e.target.files[0]);
      img.onload = async () => { const t = await detectIn(img, img.naturalWidth, img.naturalHeight).catch(() => null); URL.revokeObjectURL(url); if (!t || !(await found(t))) { V.note = t ? 'That code is not a Mimebit fight code.' : 'No code found in that photo.'; soon(); } };
      img.src = url; e.target.value = '';
    });
    const prev = v.leave; v.leave = () => { prev(); document.removeEventListener('change', V.onFile); };
  };
  v.html = () => {
    const p = V.ship ? D.profiles.get(V.ship) : null, prof = p && p.profile, t = prof ? typeOf(prof.creature.galaxy) : null;
    const lockCard = V.mode === 'locked' && V.ship && V.ship !== me() ? `<div class="panel" style="margin-top:12px;padding:14px">${chip('FIGHT CODE FOUND', 'pink')}
      ${t ? `<div class="px" style="font-size:22px;margin-top:8px">${esc(t.bit.toUpperCase())} <span class="pink">${esc(t.serial)}</span></div>` : ''}
      <div class="one" style="font-size:14px;margin-top:4px">${esc(prof && prof.displayName ? prof.displayName : '')} <span class="mono">${esc(V.ship)}</span></div>
      <div class="mono" style="margin-top:6px">${!p || p.status === 'waiting' || p.status === 'unknown' ? 'Asking their ship…' : p.status === 'unavailable' && !prof ? 'No answer from their ship yet.' : 'If their code is on screen, it starts right away.'}</div>
      ${V.ship !== me() ? `<div style="display:grid;grid-template-columns:1fr auto;gap:8px;margin-top:12px;padding-right:14px">${btn(V.sending ? 'SENDING…' : 'FIGHT', 'fight', null, 'h48', V.sending ? 'disabled' : '')}${btn('AGAIN', 'start', null, 'sec h48')}</div>` : ''}</div>` : '';
    return `${top('SCAN', 'arena')}<main style="display:flex;flex-direction:column">
      <div class="cam">${V.mode === 'scanning' ? `<video id="cam" playsinline muted></video><div class="brk"><i></i><i></i><i></i><i></i></div><div class="line"></div>` : `<div class="idle">${ic('cam', 36, 1.6)}<span class="mono">${V.mode === 'starting' ? 'Starting camera…' : V.mode === 'locked' ? 'Code found' : 'Camera is off'}</span></div>`}</div>
      ${V.mode === 'idle' ? btn(ic('cam', 20) + 'TRY CAMERA AGAIN', 'start', null, 'sec wide', 'style="margin-top:14px"') : ''}
      ${V.mode === 'scanning' ? `<p class="p" aria-live="polite" style="margin:14px 4px 0">Point at their fight code.</p>` : ''}
      ${V.note ? `<p class="note err" aria-live="polite">${esc(V.note)}</p>` : ''}
      ${lockCard}
      <div style="flex:1"></div>
      <input id="photo" type="file" accept="image/*" hidden>
      ${btn(ic('photo', 18) + 'USE A PHOTO', 'photo', null, 'sec h48', 'style="margin:16px 0 8px"')}
    </main>`;
  };
  return v;
}

/* ================= A duel: challenge review, waiting, playback, result ================= */
function Duel(id) {
  const v = { tab: 'arena', title: 'DUEL', id };
  const find = () => D.game && D.game.arena.find((d) => d.id === id);
  const seenKey = 'mb:seen:' + id;
  // Follow new lines inside the scrollable log. Leave the stage fixed and
  // let the player scroll through earlier rounds between calls.
  let followed = '';
  v.afterRender = (main) => {
    if (!mobile.matches || V.mode !== 'run') { followed = ''; return; }
    const step = V.log.length + '/' + main.clientHeight + '/' + main.clientWidth;
    if (followed === step) return;
    followed = step;
    main.scrollTo({ top: main.scrollHeight, behavior: MB.still() ? 'auto' : 'smooth' });
  };
  const wasSeen = () => (D.game.watched || []).includes(id) || localSeen(id);
  V.hp = null; V.log = []; V.shown = []; V.mode = 'idle';
  v.enter = () => {
    const d0 = find();
    if (!d0) api.get('duel', { id }).then((d) => { V.extra = d; soon(); }).catch(() => { V.missing = true; soon(); });
    // a short wait for the other ship, only while this duel is open on screen
    every(async () => { const d = find(); if (!d || ['pending', 'committing'].includes(d.status)) { await load(); maybePlay(); } }, 2500);
    const pd = d0 || {}; if (pd.peer && !D.profiles.has(pd.peer)) api.get('profile', { ship: pd.peer }).then((r) => { D.profiles.set(pd.peer, r); soon(); }).catch(() => {});
    later(maybePlay, 500);
  };
  const duel = () => find() || V.extra;
  const maybePlay = () => {
    const d = duel(); if (!d || d.status !== 'completed' || V.mode !== 'idle') return;
    if (!wasSeen()) { run(); return; }
    const sc = script(d);
    V.mode = 'done'; V.shown = d.awards; V.sc = sc; V.round = sc.ex.length; V.result = d.result.winner === me() ? 'win' : 'lose';
    V.log = [sc.intro, ...sc.ex.map((e) => e.text), sc.finish];
    if (V.L) V.L.anim = V.result === 'win' ? 'won' : 'lost'; soon();
  };
  const sides = (d) => {
    const mine = { ship: me(), g: myGalaxy(), m: MB.look(myGalaxy(), myMark()) };
    const pp = D.profiles.get(d.peer), ph = pp && pp.profile ? pp.profile.creature.phase : 24;
    return [mine, { ship: d.peer, g: d.peerGalaxy, m: MB.look(d.peerGalaxy, ph) }];
  };
  const script = (d) => callFight(d, typeOf(myGalaxy()).bit, typeOf(d.peerGalaxy).bit);
  v.lcd = (k, c) => {
    const d = duel(); if (!d) return;
    const [A, B] = sides(d), avail = width() - 32 - 20, kk = document.documentElement.clientWidth >= 900 && innerHeight >= 700 ? 10 : Math.max(5, Math.min(7, Math.floor(avail / 48)));
    let peer = B.m, seen = null;
    V.L = MB.make(c, 48, 28, kk, (L, fa, fg) => { const pp = D.profiles.get(d.peer); if (pp !== seen) { seen = pp; peer = sides(d)[1].m; } duelScene(L, fa, fg, A.m, peer, V.sc); });
    V.L.anim = V.mode === 'done' && d.result ? (d.result.winner === me() ? 'won' : 'lost') : 'idle';
  };
  // the fight is called move by move: intro, one line per exchange, then the result
  const run = () => {
    const d = duel(); if (!d || !d.result || !V.L) { later(run, 300); return; }
    const [A, B] = sides(d), sc = script(d), vA = MB.voice(A.g), vB = MB.voice(B.g), T = 125;
    (V._t || []).forEach(clearTimeout); V._t = [];
    followed = ''; V.sc = sc; V.mode = 'run'; V.hp = [sc.hpA, sc.hpB]; V.log = [sc.intro]; V.shown = []; V.result = ''; V.round = 0; soon();
    V.L.play('fight'); MB.sfx('lock');
    const hurt = (side) => { MB.sfx('hit'); V.hp[side === 'A' ? 0 : 1]--; soon(); };
    const H = FIGHT.hit, C = FIGHT.counter;
    sc.ex.forEach((e, i) => {
      const t0 = (FIGHT.intro + i * FIGHT.step) * T, voice = (s) => (s === 'A' ? vA : vB), counter = e.lands && e.lands === e.by;
      const say = (at) => later(() => { V.log.push(e.text); soon(); }, t0 + at * T);
      later(() => { V.round = i + 1; soon(); }, t0);
      later(() => MB.sfx('lunge', voice(e.by)), t0 + (H - 4) * T);
      if (counter) { later(() => MB.sfx('tick', 0.8), t0 + H * T); later(() => MB.sfx('lunge', voice(e.by === 'A' ? 'B' : 'A')), t0 + (C - 3) * T); later(() => hurt(e.lands), t0 + C * T); say(C + 2); }
      else if (e.lands) { later(() => hurt(e.lands), t0 + H * T); say(H + 2); }
      else { later(() => MB.sfx('tick', 0.8), t0 + H * T); say(H + 2); }
    });
    const end = (FIGHT.intro + sc.ex.length * FIGHT.step + FIGHT.rest) * T, won = sc.W === 'A';
    later(() => { MB.sfx(won ? 'win' : 'sad', vA); V.result = won ? 'win' : 'lose'; V.log.push(sc.finish); soon(); }, end);
    later(() => {
      V.mode = 'done'; try { localStorage.setItem(seenKey, '1'); } catch (e) {}
      if (!(D.game.watched || []).includes(id)) api.post('watched', { id }).then(() => load()).catch(() => {});
      d.awards.forEach((a, i) => later(() => { MB.sfx('ding', 1 + i * 0.12); V.shown = d.awards.slice(0, i + 1); soon(); }, 300 + i * 450));
      soon();
    }, end + 16 * T);
  };
  v.a = {
    accept: async () => { V.busy = true; soon(); const r = await api.post('accept', { id }); await load(); V.busy = false; if (!r.ok) toast('That challenge is no longer open.'); soon(); },
    decline: async () => { V.busy = true; soon(); await api.post('decline', { id }); await load(); V.busy = false; MB.sfx('sad', MB.voice((duel() || {}).peerGalaxy)); soon(); },
    withdraw: async () => { await api.post('withdraw', { id }); await load(); soon(); },
    replay: () => { V.mode = 'idle'; V.result = ''; run(); }
  };
  v.html = () => {
    const d = duel();
    if (!d) return shell('DUEL', V.missing ? `<div class="empty">That duel isn't on your ship.</div>` : `<p class="note">Loading…</p>`);
    const pt = typeOf(d.peerGalaxy), mt = typeOf(myGalaxy()), pname = nameOf(d.peer), incoming = d.canAccept;
    const pp = D.profiles.get(d.peer), prof = pp && pp.profile;
    const known = new Set((D.game.collection.entries || []).map((e) => e.galaxy));
    if (d.status === 'pending' && incoming) {
      const before = D.game.arena.filter((x) => x.peer === d.peer && x.status === 'completed').length;
      const facts = [['Mark', prof ? prof.creature.phase + ' of 24' : '—'], ['Collection', prof ? `won ${prof.defeated} · met ${prof.encountered}` : '—'], ['Fleet', prof ? (prof.fleet.length ? prof.fleet.length + ' ship' + (prof.fleet.length > 1 ? 's' : '') : 'none') : '—'], ['You two', before ? before + ' duel' + (before > 1 ? 's' : '') + ' before' : 'never dueled']];
      return `${top('CHALLENGE', 'arena')}<main>
        <div style="display:grid;grid-template-columns:auto minmax(0,1fr);gap:14px;align-items:center">${lcd('rival|' + d.peerGalaxy + '|' + (prof ? prof.creature.phase : pp ? 24 : 0), pt.bit)}
          <div style="min-width:0">${chip('CHALLENGES YOU', 'pink')}<div class="px" style="font-size:24px;line-height:1;margin-top:8px">${esc(pt.bit.toUpperCase())} <span class="pink">${esc(pt.serial)}</span></div><div class="mono" style="margin-top:6px">${esc(pt.patp)}</div>
          ${pname ? `<div style="font-size:14px;margin-top:10px" class="one">${esc(pname)}</div>` : ''}<div class="mono one" style="${pname ? '' : 'margin-top:10px'}">${esc(d.peer)}</div></div></div>
        <div style="margin-top:12px">${facts.map(([k, x]) => `<div style="display:flex;justify-content:space-between;gap:10px;padding:9px 0;border-top:1px solid var(--line);font-size:14px"><span class="dim">${k}</span><span>${esc(x)}</span></div>`).join('')}</div>
        ${!known.has(d.peerGalaxy) && d.peerGalaxy !== myGalaxy() ? `<div style="margin-top:12px;display:grid;grid-template-columns:22px minmax(0,1fr);gap:10px;padding:12px 14px;border-radius:14px;border:1px solid var(--pink)"><span class="pink" style="display:flex;padding-top:1px">${ic('plus', 20)}</span><div><div class="kicker">FIRST ${esc(pt.bit.toUpperCase())}</div><p class="p" style="margin-top:5px;color:var(--text)">Your first duel with this type. Win or lose, it goes in your collection. Win and you collect it.</p></div></div>` : ''}
        <div class="mono" style="margin:12px 4px 0">Open for ${esc(left(da(d.expiresAt)))}</div>
        <div class="grid2" style="margin-top:16px">${btn('DECLINE', 'decline', null, 'sec', V.busy ? 'disabled' : '')}${btn(V.busy ? '…' : 'ACCEPT', 'accept', null, '', V.busy ? 'disabled' : '')}</div>
      </main>`;
    }
    const pips = (n, max) => `<div class="hp">${Array.from({ length: Math.max(1, max) }, (_, i) => `<span class="${i < n ? 'on' : ''}"></span>`).join('')}</div>`;
    const sc = V.sc || (d.result ? script(d) : { hpA: 2, hpB: 2, ex: [] });
    const hp = V.mode === 'done' && d.result ? [sc.W === 'A' ? 1 : 0, sc.W === 'B' ? 1 : 0] : V.hp || [sc.hpA, sc.hpB];
    const side = (t, owner, ship, n, max, right) => `<div style="min-width:0;${right ? 'text-align:right' : ''}"><div class="px" style="font-size:16px;white-space:nowrap">${esc(t.bit.toUpperCase())} <span class="pink">${esc(t.serial)}</span></div><div class="one" style="font-size:13px;margin-top:4px">${esc(owner)} <span class="mono">${esc(owner === ship ? '' : ship)}</span></div><div style="display:flex;${right ? 'justify-content:flex-end' : ''}">${pips(n, max)}</div></div>`;
    const statusLine = { pending: incoming ? '' : 'Waiting for ' + (pname || d.peer), committing: 'Rolling…', declined: 'They said no.', withdrawn: 'Cancelled.', expired: 'Nobody answered in time.', interrupted: 'The exchange stopped partway. Nothing was saved.', incompatible: 'Their Mimebit runs different rules.', unavailable: 'Their ship did not answer.' }[d.status];
    const practice = d.status === 'completed' && !d.awards.length;
    const awardRow = (a) => { const text = a.rule === 'first-encounter' ? 'First duel with a ' + pt.bit : a.rule === 'first-victory' ? 'First win over a ' + pt.bit : ruleText(a.rule); return `<div class="award"><span>${esc(text)}</span><span class="mono" style="color:${/^first/.test(a.rule) ? 'var(--pink)' : 'var(--text)'}">+${a.points} ${AB[a.trait]}</span></div>`; };
    const collected = V.mode === 'done' && d.awards.some((a) => a.rule === 'first-victory');
    const col = D.game.collection;
    return `${top('DUEL', 'arena', d.result ? `<span class="mono">bout ${esc(String(d.result.replaySeed || '').replace(/^0x/, '').slice(0, 4).toUpperCase())} · rules v${esc(D.game.protocol)}</span>` : '')}
      <div class="vs">${side(mt, (D.me && D.me.displayName) || 'You', me(), hp[0], sc.hpA, false)}<span class="px dim" style="font-size:14px">VS</span>${side(pt, pname || d.peer, d.peer, hp[1], sc.hpB, true)}</div>
      <div class="stage"><div class="lcdwrap">${lcd('duel|' + id + '|' + d.peerGalaxy, V.result === 'win' ? 'You won' : V.result === 'lose' ? 'You lost' : 'Two Mimebits face each other')}
          ${V.result ? `<div class="banner ${V.result}" aria-hidden="true">${V.result === 'win' ? 'YOU WON' : 'YOU LOST'}</div>` : ''}</div>
        <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;padding:10px 6px 2px" class="mono"><span aria-live="polite">${esc(V.mode === 'run' && !V.result ? (V.round ? 'Round ' + V.round + ' of ' + sc.ex.length : 'Get ready') : statusLine || '')}</span>
          ${V.result ? `<span class="px" style="font-size:20px;color:${V.result === 'win' ? 'var(--pink)' : 'var(--text)'}">${V.result === 'win' ? 'YOU WON' : 'YOU LOST'}</span>` : ''}</div></div>
      <main style="padding-top:12px">
        ${V.log.length ? `<ol class="calls" aria-live="polite">${V.log.map((l, i) => V.result && i === V.log.length - 1 ? `<li class="final"><div>${esc(l)}</div></li>` : `<li class="${i === V.log.length - 1 ? 'now' : ''}">${esc(l)}</li>`).join('')}</ol>` : ''}
        ${d.status === 'pending' && !incoming ? btn('CANCEL CHALLENGE', 'withdraw', null, 'sec wide', 'style="margin-top:12px"') : ''}
        ${['pending', 'committing'].includes(d.status) && !incoming ? `<p class="note">${d.status === 'pending' ? 'Open for ' + esc(left(da(d.expiresAt))) + '. You can leave this screen.' : 'This takes a few seconds.'}</p>` : ''}
        ${V.mode === 'done' ? `<div style="padding:0 4px;margin-top:10px"><div style="display:flex;justify-content:space-between;align-items:baseline"><h2 class="px" style="margin:0 0 6px;font-size:14px">POINTS FROM YOUR SHIP</h2><span class="mono">saved ${esc(hhmm(da(d.createdAt)))}</span></div>
          ${practice ? `<p class="note" style="margin:4px 0">${(D.state.fleet.members || []).some((m) => m.ship === d.peer) ? 'Practice with your own fleet ship. No points.' : 'No points this time.'}</p>` : V.shown.map(awardRow).join('')}
          ${collected ? `<a href="#/collection" style="margin-top:10px;display:grid;grid-template-columns:44px minmax(0,1fr) auto;gap:12px;align-items:center;padding:10px 12px;border-radius:14px;border:1px solid var(--pink)"><span style="width:44px;height:44px;border-radius:6px;overflow:hidden;background:var(--lcd);display:block"><canvas data-k="thumb|${d.peerGalaxy}" aria-hidden="true"></canvas></span><span><span class="px pink" style="display:block;font-size:14px">COLLECTED · ${esc(pt.serial)}</span><span class="mono" style="display:block;margin-top:3px">Won ${col.defeated} · Met ${col.encountered} of 256</span></span><span class="pink" style="display:flex">${ic('chev', 18)}</span></a>` : ''}
          ${btn(ic('play', 16) + 'REPLAY', 'replay', null, 'ghost h48 wide', 'style="margin-top:14px"')}</div>` : ''}
      </main>`;
  };
  const baseLcd = v.lcd;
  v.lcd = (k, c) => { if (k.startsWith('rival|')) { const [, g, ph] = k.split('|'); if (+ph) MB.make(c, 26, 24, 6, bob(MB.look(+g, +ph), true, 'rival')); else MB.make(c, 26, 24, 6, () => {}); } else if (k.startsWith('thumb|')) { MB.thumb(c, MB.look(+k.split('|')[1], 24).dot, 2, 22); } else baseLcd(k, c); };
  return v;
}
// The fight, called move by move. The result is already decided by the roll; this is only the show.
// Lanes 0-2 are the challenger's attacks and 3-5 the defender's, played in turns (0, 3, 1, 4, 2, 5).
// A lane won by the attacker lands, one won by the defender is a counter, and a tie is blocked.
// The winner always lands the last blow.
const FIGHT = { intro: 16, step: 24, hit: 10, counter: 14, rest: 8 };
const MOVES = {
  strength: ['charges in', 'winds up a big bop', 'goes for a body slam', 'throws its weight around'],
  guard: ['shoves in, shell up', 'plants its feet and pushes', 'bunkers down, then barges', 'walls up and bumps'],
  speed: ['darts in', 'zips round the side', 'tries a quick jab', 'feints left, goes right']
};
const LANDS = ['Hit!', 'It lands.', 'Clean hit.', 'Got it!'];
const COUNTERS = ['counters!', 'reads it and hits back.', 'turns it around.'];
const BLOCKS = ['blocks it.', 'shrugs it off.', 'sidesteps it.', 'holds firm.', 'meets it head on. Even!', 'bops back at once. Nobody budges.', 'matches it move for move.', 'clashes with it. Sparks, no damage.'];
const FINISH = ['lands the finisher.', 'finishes it.', 'ends it with one more bop.'];
const INTROS = ['The two Mimebits square up.', 'Both Mimebits settle into stance.', 'The Mimebits size each other up.', 'A quick shuffle, then the duel begins.'];
function callFight(d, mineBit, theirBit) {
  const r = d.result, chal = d.challenger === me() ? 'A' : 'B', def = chal === 'A' ? 'B' : 'A';
  const W = r.winner === me() ? 'A' : 'B', Lo = W === 'A' ? 'B' : 'A';
  const seed = parseInt(String(r.replaySeed || '0').replace(/[^0-9a-f]/gi, '').slice(-7) || '0', 16);
  const pick = (list, n) => list[rnd(seed + n * 101) % list.length];
  const N = { A: 'Your ' + mineBit, B: (mineBit === theirBit ? 'Their ' : '') + theirBit };
  const lanes = r.lanes || [];
  const ex = [0, 3, 1, 4, 2, 5].filter((i) => i < lanes.length).map((i) => {
    const l = lanes[i], by = i < 3 ? chal : def, to = by === 'A' ? 'B' : 'A';
    const won = l === 'challenger' ? chal : l === 'defender' ? def : null;
    const lands = won === by ? to : won === to ? by : null;
    const move = N[by] + ' ' + pick(MOVES[['strength', 'guard', 'speed'][i % 3]], i) + '. ';
    return { by, lands, text: move + (lands === to ? pick(LANDS, i + 7) : lands === by ? N[to] + ' ' + pick(COUNTERS, i + 13) : N[to] + ' ' + pick(BLOCKS, i + 19)) };
  });
  const last = ex[ex.length - 1];
  const fin = { by: W, lands: Lo, text: r.upset ? N[W] + ' tries one wild move, and it works. Lucky!' : N[W] + ' ' + pick(FINISH, 31) };
  // a blocked last swing by the winner becomes the finisher, so turns still alternate
  if (last && last.by === W && !last.lands) ex[ex.length - 1] = fin; else if (!last || last.lands !== Lo) ex.push(fin);
  while (ex.length > 6) { const t = ex.findIndex((e, i) => !e.lands && i < ex.length - 1); ex.splice(t >= 0 ? t : 0, 1); }
  const on = (x) => ex.filter((e) => e.lands === x).length;
  // how it went: lanes each side took, and whether luck decided it
  const took = (side) => (r.lanes || []).filter((l) => l === (side === chal ? 'challenger' : 'defender')).length, w = took(W), lo = took(Lo);
  const finish = r.upset && w <= lo ? pick([
    `One lucky bounce puts ${N[W]} on top.`,
    `${N[W]} turns a wild last move into a win.`
  ], 37) : w - lo <= 1 ? pick([
    `${N[W]} squeaks it out by a pixel.`,
    `It comes down to the last bop. ${N[W]} takes it.`
  ], 37) : w - lo >= 4 ? pick([
    `${N[W]} sets the pace and bounces away with the win.`,
    `${N[W]} keeps the bops coming all the way to the finish.`
  ], 37) : pick([
    `${N[W]} finds an opening and takes the bout.`,
    `${N[W]} gets the better of the exchange and takes the win.`
  ], 37);
  return { ex, W, finish, intro: pick(INTROS, 41), hpA: on('A') + (W === 'A' ? 1 : 0), hpB: on('B') + (W === 'B' ? 1 : 0) };
}
function duelScene(L, fa, fg, a, b, sc) {
  const g = L.gh - 2, AX = 12, BX = L.gw - 12, P = FIGHT.step, I = FIGHT.intro;
  if (L.anim === 'idle' || !sc) { calm(L, fg, a, AX, g, { seed: 3 }); calm(L, fg, b, BX, g, { seed: 5, flip: true }); return; }
  if (L.anim === 'won' || L.anim === 'lost') { const k = fg % 12, up = k < 4 ? [0, -2, -3, -2][k] : 0, aw = L.anim === 'won'; L.put(aw ? a.happy : a.sad, AX, g, aw ? up : 1); L.put(aw ? b.sad : b.happy, BX, g, aw ? 1 : up, true); return; }
  const f = fa, E = I + sc.ex.length * P;
  if (f < I) { const B = L.put(b.angry, BX, g, 0, true); L.put(a.angry, AX, g); if (f % 2 === 0) L.reticle(B, 3); return; }
  if (f < E) {
    const i = Math.floor((f - I) / P), s = f - I - i * P, e = sc.ex[i], aAtt = e.by === 'A', H = FIGHT.hit, C = FIGHT.counter;
    // a lunge closes the gap, so the blow lands on contact
    const wA = a.dot[0].length, wB = b.dot[0].length, gap = (BX - Math.floor(wB / 2)) - (AX - Math.floor(wA / 2) + wA), R = Math.max(1, Math.min(14, gap - 1));
    // a stare, a lean back, the lunge, the blow at frame c, then a slow walk home
    const lunge = (c) => { const v = { '-6': -1, '-5': -1, '-4': 0.25, '-3': 0.5, '-2': 0.8, '-1': 1, 0: 1, 1: 1, 2: 0.7, 3: 0.4, 4: 0.2 }[s - c]; return v === -1 ? -1 : v ? Math.round(v * R) : 0; };
    const knock = (c) => [2, 3, 3, 2, 1][s - c] || 0;
    const counter = e.lands && e.lands === e.by, hit = e.lands && !counter, block = !e.lands;
    let att = counter ? (s <= H ? lunge(H) : s === H + 1 ? Math.round(0.4 * R) : 0) : lunge(H), dfn = 0, attFace = 'angry', dfnFace = 'angry';
    if (hit && s >= H && s < H + 5) { dfn = -knock(H); dfnFace = 'oh'; }
    if (block && (s === H || s === H + 1)) { dfn = -1; dfnFace = 'dot'; }
    if (counter && s >= H && s < C - 3) dfnFace = 'dot';
    if (counter && s >= C - 3) dfn = lunge(C);
    if (counter && s >= C && s < C + 5) { att = -knock(C); attFace = 'oh'; }
    if ((hit && s === H) || (counter && s === C)) L.ox = f % 2 ? 1 : -1;
    const ax = AX + (aAtt ? att : dfn), bx = BX - (aAtt ? dfn : att);
    const A = L.put(a[aAtt ? attFace : dfnFace], ax, g), B = L.put(b[aAtt ? dfnFace : attFace], bx, g, 0, true);
    const mid = Math.round((A.x + A.w + B.x) / 2);
    if ((hit && s >= H && s <= H + 2) || (counter && s >= C && s <= C + 2)) L.glyph('burst', mid - 2, Math.max(0, g - Math.max(A.h, B.h) - 1));
    if (block && (s === H || s === H + 1)) L.glyph('plus', mid - 1, Math.max(0, g - 9));
    for (let k = 0; k <= i && k < 6; k++) L.dot(L.gw / 2 - 6 + k * 2 | 0, 1);
    return;
  }
  // a held breath before the result
  if (f < E + FIGHT.rest) { L.put(a.angry, AX, g); L.put(b.angry, BX, g, 0, true); return; }
  const k = f - E - FIGHT.rest, aw = sc.W === 'A', h = [0, -2, -3, -2, 0, 0, -2, -3, -2, 0][k - 6];
  if (k < 6) { if (k % 2 === 0) L.put(aw ? b.sad : b.dot, BX, g, 0, true); if (k % 2 === 0 || aw) L.put(aw ? a.dot : a.sad, AX, g); if (!aw && k % 2) L.put(b.dot, BX, g, 0, true); return; }
  if (k >= 16) L.anim = aw ? 'won' : 'lost';
  const Wb = aw ? L.put(a.happy, AX, g, h || 0) : L.put(b.happy, BX, g, h || 0, true), Lb = aw ? L.put(b.sad, BX, g, 1, true) : L.put(a.sad, AX, g, 1);
  if (h !== undefined && k % 2) L.glyph('spark', Wb.x + Wb.w + 1, Wb.y + 2);
  const ty = Lb.y + 4 + ((k - 6) % 6); if (ty < g - 1) L.glyph('tear', aw ? Lb.x - 2 : Lb.x + Lb.w + 1, ty);
}

/* ================= Collection: 256 types ================= */
function Collection() {
  const v = { tab: 'dossier', title: 'COLLECTION' };
  V.f = 'all'; V.sel = null;
  const EMOTES = ['HOP', 'WIGGLE', 'SPIN', 'BOP', 'SNOOZE', 'ZOOM'];
  const cells = () => {
    const by = new Map((D.game.collection.entries || []).map((e) => [e.galaxy, e]));
    return Array.from({ length: 256 }, (_, g) => { const e = by.get(g); return { g, e, st: g === myGalaxy() ? 'you' : e ? (e.defeatedAt ? 'won' : 'met') : 'none' }; });
  };
  v.lcd = (k, c) => {
    const [kind, gs] = k.split('|'), g = +gs;
    if (kind === 'c') { const C = cells()[g]; MB.thumb(c, MB.look(g, 24).dot, 2, 22, C.st === 'met' ? 0.32 : 1); return; }
    const m = MB.look(g, 24), emote = EMOTES[g % 6], kk = width() < 380 ? 7 : 8;
    // tall enough for the biggest sprite (22 rows) plus a hop; still until EMOTE
    V.B = MB.make(c, 40, 28, kk, (L, fa) => {
      const rows = m.dot, cx = 20, gr = L.gh - 2, e = fa;
      if (L.anim !== 'emote' || e >= 16) { L.anim = 'idle'; L.put(rows, cx, gr); return; }
      const b0 = { x: cx - Math.floor(rows[0].length / 2), y: gr - rows.length, w: rows[0].length };
      switch (emote) {
        case 'HOP': { const b = L.put(m.happy, cx, gr, [0, -2, -3, -2, 0, 0, -2, -3, -2, 0, 0, 0, 0, 0, 0, 0][e]); if (e > 1 && e < 14) L.glyph('heart', b.x + b.w + 1, Math.max(0, b.y - 2 - (e >> 2))); break; }
        case 'WIGGLE': { L.put(rows, cx + [1, 0, -1, 0][e % 4], gr); if (e % 4 < 2) { L.glyph('spark', b0.x - 4, b0.y + 2); L.glyph('spark', b0.x + b0.w + 1, b0.y + 2); } break; }
        case 'SPIN': { L.put(rows, cx, gr, e < 12 ? -1 : 0, (e >> 1) % 2 === 1); if (e >= 12) L.glyph('plus', b0.x + b0.w + 1, Math.max(0, b0.y - 3)); break; }
        case 'BOP': { const b = L.put(m.happy, cx, gr, e % 4 < 2 ? -1 : 0); L.glyph('heart3', b.x - 4 - (e % 4 < 2 ? 0 : 1), Math.max(0, b.y - 1 - (e >> 2))); L.glyph('heart3', b.x + b.w + 1 + (e % 4 < 2 ? 1 : 0), Math.max(0, b.y + 1 - (e >> 2))); break; }
        case 'SNOOZE': { L.put(m.sleepy, cx, gr, 1); const z = e % 8; L.glyph('z', b0.x + b0.w + 1 + (z > 3 ? 1 : 0), Math.max(0, b0.y - 1 - (z >> 1))); break; }
        default: { const dx = e < 8 ? [0, 3, 7, 11, 15, 19, 23, 27][e] : [27, 21, 15, 9, 5, 2, 1, 0][e - 8]; L.put(rows, cx + dx, gr, e % 2 ? -1 : 0, e >= 8); }
      }
    });
  };
  const known = () => cells().filter((c) => c.st !== 'none').map((c) => c.g);
  v.a = {
    filter: (f) => { V.f = f; soon(); },
    open: (g) => { V.sel = +g; MB.sfx('happy', MB.voice(+g)); soon(); },
    close: () => { V.sel = null; soon(); },
    emote: () => { if (V.B) V.B.play('emote'); MB.sfx('happy', MB.voice(V.sel)); },
    next: () => { const K = known(); const j = K[(K.indexOf(V.sel) + 1) % K.length]; v.a.open(j); }
  };
  v.html = () => {
    const C = cells(), col = D.game.collection, f = V.f;
    const keep = { all: () => true, won: (c) => c.st === 'won', met: (c) => c.st === 'won' || c.st === 'met', none: (c) => c.st === 'none' }[f];
    const stat = (k, n) => `<div class="stat"><div class="px dim" style="font-size:13px">${k}</div><div class="px" style="font-size:26px;margin-top:6px">${n}<span class="dim" style="font-size:14px"> / 256</span></div><div class="bar" style="margin-top:8px"><i style="width:${(n / 256) * 100}%"></i></div></div>`;
    const cellHtml = C.filter(keep).map((c) => { const t = typeOf(c.g); return `<button class="cell ${c.st}" ${c.st === 'none' ? 'disabled' : `data-a="open" data-x="${c.g}"`} aria-label="${esc((c.st === 'none' ? 'Type ' : t.bit + ' ') + t.serial + ', ' + { won: 'won', met: 'met', you: 'your own type', none: 'not met yet' }[c.st])}">${c.st !== 'none' ? `<canvas data-k="c|${c.g}" aria-hidden="true"></canvas>` : ''}<span>${esc(t.serial)}</span></button>`; }).join('');
    let sheet = '';
    if (V.sel != null) {
      const c = C[V.sel], t = typeOf(V.sel), K = known(), tag = { won: ['WON', 'bone'], met: ['MET', ''], you: ['YOURS', 'fill'] }[c.st] || ['', ''];
      const when = c.e ? [c.e.encounteredAt && 'met ' + dmy(da(c.e.encounteredAt)), c.e.defeatedAt && 'won ' + dmy(da(c.e.defeatedAt))].filter(Boolean).join(' · ') : '';
      sheet = `<div class="sheet"><button class="scrim" data-a="close" aria-label="Close"></button><div class="body" role="dialog" aria-label="${esc(t.bit + ' ' + t.serial)}">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:10px"><span class="mono">${K.indexOf(V.sel) + 1} of ${K.length} you know</span><button class="x" data-a="close" aria-label="Close" style="margin:-10px -10px -10px 0">${ic('x', 18)}</button></div>
        <div style="display:flex;justify-content:center"><button class="tap" data-a="emote" aria-label="Play the emote again">${lcd('big|' + V.sel, t.bit + ', doing its emote')}</button></div>
        <div style="display:flex;justify-content:space-between;align-items:flex-end;gap:12px;margin-top:14px"><div style="min-width:0"><div class="px" style="font-size:28px;line-height:1;white-space:nowrap">${esc(t.bit.toUpperCase())} <span class="pink">${esc(t.serial)}</span></div>
          <div class="mono one" style="margin-top:8px">${esc(t.patp)}</div></div>${chip(tag[0], tag[1])}</div>
        ${when ? `<p class="mono" style="margin:10px 0 0">${esc(when)}</p>` : ''}
        <div class="grid2" style="margin-top:14px">${btn(ic('play', 16) + 'EMOTE', 'emote', null, 'ghost h48')}${btn('NEXT', 'next', null, 'sec h48')}</div></div></div>`;
    }
    return `${top('COLLECTION', 'dossier')}<div style="flex:none;padding:0 16px">
      <div class="grid2">${stat('MET', col.encountered)}${stat('WON', col.defeated)}</div>
      <div class="seg" role="group" aria-label="Filter" style="margin-top:12px">${[['all', 'ALL'], ['won', 'WON'], ['met', 'MET'], ['none', 'NOT YET']].map(([k, l]) => `<button data-a="filter" data-x="${k}" aria-pressed="${f === k}">${l}</button>`).join('')}</div></div>
      <main style="padding-top:12px"><div class="cells">${cellHtml || '<p class="note">None here yet.</p>'}</div><p class="note">Tap one you've met to see it up close.</p></main>${sheet}`;
  };
  return v;
}

/* ================= Dossier (yours, public) ================= */
// Registration numbers come exclusively from the agent's verified records.
const registered = (b) => b?.status === 'registered' && Number.isSafeInteger(b.number) && b.number > 0;
const regNumber = (b) => registered(b) ? '#' + String(b.number).padStart(6, '0') : 'PENDING';
const nth = (n) => { const s = ['th', 'st', 'nd', 'rd'], v = n % 100; return n + (s[(v - 20) % 10] || s[v] || s[0]); };
const birthChip = (b) => chip(registered(b) ? regNumber(b) : b?.status === 'unknown' || !b ? 'UNVERIFIED' : 'PENDING', 'pink');
const arenaReady = () => registered(D.state?.birth);
const arenaHint = () => arenaReady()
  ? 'Duels are mostly luck. Earlier Mimebits, overall and of their type, get a slight edge.'
  : 'Duels unlock when your ship receives its birth certificate.';
function Certificate() {
  const v = { tab: null, title: 'CERTIFICATE' };
  v.html = () => {
    const b = D.state.birth || {}, verified = registered(b), t = typeOf(myGalaxy());
    const d = verified ? da(b.at) : null;
    const stamp = d ? dmy(d) + ' · ' + d.toISOString().slice(11, 19) + ' UTC' : 'Pending';
    const note = verified ? 'Your ship verified the registrar’s signature. This number and birthday belong to your ship.'
      : b.status === 'staged' ? 'This test build is waiting for the registrar’s public key. Your Mimebit can still grow.'
      : b.status === 'failed' ? 'The registrar couldn’t complete registration. Retry in Dojo with <code>:mimebit %request-birth</code>.'
      : 'Waiting for a signed birthday from the registrar. Your ship can receive it while this page is closed.';
    return `${top('CERTIFICATE', '')}<main><div class="birth-wrap">
      <article aria-label="Birth certificate" class="birth-card">
        <div class="birth-strip"><span class="px">MIMEBIT</span><span class="mono">${b.realm === 'test' ? 'TEST REGISTRY' : 'REGISTRY'}</span></div>
        <div class="birth-head"><div><h2 class="px">BIRTH<br>CERTIFICATE</h2>
          <span class="birth-no px">${regNumber(b)}</span>${verified && Number.isSafeInteger(b.typeNumber) && b.typeNumber > 0 ? `<span class="birth-kind px">${esc(nth(b.typeNumber).toUpperCase() + ' ' + t.bit.toUpperCase())}</span>` : ''}</div><div class="birth-seal">${sigil(myGalaxy(), 68)}</div></div>
        <div class="birth-rows">${row('Ship', esc(me()))}${row('Galaxy', esc(t.patp) + ' · point ' + t.galaxy)}
          ${row('Birthday', esc(stamp))}
        </div>
        <div class="birth-stub"><span class="px">${verified ? 'SIGNED BY' : 'AWAITING SIGNATURE'}</span><span class="mono">${esc(b.issuer || '…')}</span></div>
      </article>
      <p class="note">${note}</p>
      <p class="note">${arenaHint()}</p>
    </div></main>`;
  };
  return v;
}

const idCard = (lcdHtml, t, mark, owner, ship, rows, birth) => `<div class="card" style="border-radius:22px;padding:14px">
  <div style="display:grid;grid-template-columns:auto minmax(0,1fr);gap:14px;align-items:start">${lcdHtml}
    <div style="min-width:0"><div class="px" style="font-size:26px;line-height:1;overflow-wrap:anywhere">${esc(t.bit.toUpperCase())}</div>
      <div style="display:flex;flex-wrap:wrap;gap:6px;margin-top:10px">${birthChip(birth)}${chip(esc(mk(mark)))}</div>
      ${owner ? `<div class="one" style="font-size:14px;margin-top:12px">${esc(owner)}</div>` : ''}
      <div style="display:flex;align-items:center;gap:2px;margin-right:-10px;${owner ? '' : 'margin-top:12px'}"><span class="mono one">${esc(ship)}</span><button class="tap" data-a="copy" data-x="${esc(ship)}" data-key="ship" aria-label="Copy ${esc(ship)}" style="flex:none;width:36px;height:36px;display:flex;align-items:center;justify-content:center;color:${V.copied === 'ship' ? 'var(--pink)' : 'var(--dim)'}">${ic(V.copied === 'ship' ? 'check' : 'copy', 15)}</button></div></div></div>
  <div style="margin-top:12px">${rows}</div></div>`;
const recs = (items) => `<div style="display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:8px;margin-top:12px">${items.map(([n, k]) => `<div class="card" style="border-radius:12px;padding:10px"><div class="px" style="font-size:20px">${esc(n)}</div><div class="mono" style="margin-top:4px">${k}</div></div>`).join('')}</div>`;
const hatched = (s) => { const d = da(s); if (!d) return '—'; const n = Math.max(0, Math.floor((Date.now() - d) / 86400000)); return dmy(d) + ' · ' + n + ' day' + (n === 1 ? '' : 's'); };
const weekBars = (week) => { const pts = week.map((w) => w.points), lab = week.map((w) => WD[da(w.day).getUTCDay()]); return bars(pts, lab, pts.length - 1); };
function Dossier() {
  const v = { tab: 'dossier', title: 'DOSSIER' };
  v.enter = () => { api.get('profile', { ship: me() }).then((p) => { D.me = p; soon(); }).catch(() => {}); };
  v.lcd = (k, c) => { const m = MB.look(myGalaxy(), myMark()); MB.make(c, 24, 24, 6, (L, fa, fg) => L.put(fg % 30 < 2 ? m.sleepy : m.dot, 12, 22 - Math.max(0, Math.floor((24 - m.dot.length) / 3)))); };
  v.a = {
    range: (r) => { V.all = r === 'all'; soon(); },
    hear: async () => { await api.act('hear-on'); load(); }
  };
  v.html = () => {
    const g = D.game, t = typeOf(myGalaxy()), mark = myMark(), p = D.me;
    const today = Math.floor(Date.now() / 86400000);
    const daily = new Map((g.pointsDaily || []).map((x) => [Math.floor(da(x.day) / 86400000), x.points]));
    const week = Array.from({ length: 7 }, (_, i) => { const dd = today - 6 + i; return { day: '~' + new Date(dd * 86400000).toISOString().slice(0, 10).replace(/-/g, '.'), points: daily.get(dd) || 0 }; });
    // all: every day while the history is under four weeks, then every week; gaps are zeros
    const wk = (g.pointsWeekly || []).map((w) => [Math.floor(da(w.weekStart) / 86400000), w.points]);
    const w0 = wk.length ? wk[0][0] : today, byDay = V.all && today - w0 < 28;
    const lab = (dd, i, n, step) => ((n - 1 - i) % step === 0 ? dm(new Date(dd * 86400000)) : '');
    let chart;
    if (!V.all) chart = weekBars(week);
    else if (byDay) {
      const d0 = Math.min(w0, ...daily.keys()), n = Math.max(14, Math.min(31, today - d0 + 1)), dd = Array.from({ length: n }, (_, i) => today - n + 1 + i);
      chart = bars(dd.map((d) => daily.get(d) || 0), dd.map((d, i) => lab(d, i, n, 7)), n - 1);
    } else {
      const wm = new Map(wk), cur = w0 + Math.floor((today - w0) / 7) * 7, n = Math.max(8, Math.min(26, Math.floor((cur - w0) / 7) + 1)), ws = Array.from({ length: n }, (_, i) => cur - (n - 1 - i) * 7);
      chart = bars(ws.map((w) => wm.get(w) || 0), ws.map((w, i) => lab(w, i, n, 4)), n - 1);
    }
    const sum = V.all ? wk.reduce((s, w) => s + w[1], 0) : week.reduce((s, w) => s + w.points, 0);
    const seg = (k, l, on) => `<button data-a="range" data-x="${k}" aria-pressed="${on}" style="height:44px;padding:0 2px;border:0;background:transparent"><span class="mono" style="display:block;line-height:1;padding:6px 8px;border-radius:6px;border:1px solid ${on ? 'var(--pink)' : 'var(--line2)'};background:${on ? 'var(--pink)' : 'transparent'};color:${on ? 'var(--ink)' : 'var(--soft)'}">${l}</span></button>`;
    const fleetN = D.state.fleet.members.length;
    return `${top('DOSSIER', null, !arenaReady() ? '' : `<a class="btn ghost h44" href="#/code">${ic('qr', 18)}CODE</a>`)}<main><div class="cols"><div>
      <div class="sec-h" style="margin-top:0"><h2>PUBLIC</h2><span class="dim" style="display:flex">${ic('eye', 16)}</span></div>
      ${idCard(lcd('dossier', t.bit + ' portrait'), t, mark, (p && p.displayName) || nameOf(me()), me(),
        row('Galaxy', esc(t.patp) + ' · point ' + t.galaxy) + row('Mark', mark + ' of 24') + row('Hatched', esc(hatched(D.state.birth?.at || (p && p.hatchedAt)))), D.state.birth)}
      ${recs([[g.duelsPlayed, 'Duels'], [g.duelsWon, 'Won'], [g.collection.encountered, 'Types met'], [g.collection.defeated, 'Types won']])}
      <div class="card" style="margin-top:12px;overflow:hidden">
        ${linkRow('collection', 'COLLECTION', 'Browse all 256 types')}${linkRow('apps', '%HITS', 'Your pals’ favorite apps')}${linkRow('groups', 'GROUPS', 'Where your pals post')}${linkRow('notes', 'NOTES', 'Where your pals post in Noltbook')}${fleetN ? '' : linkRow('fleet', 'FLEET', 'Add the other ships you run')}
      </div>
      ${fleetN ? sec('FLEET', `<div class="card" style="overflow:hidden">${D.state.fleet.members.map((m) => `<a class="link-row" href="#/fleet"><span><span class="one" style="display:block;font-size:16px;font-weight:600">${esc(m.ship)}</span>${m.label ? `<small class="one">${esc(m.label)}</small>` : ''}</span><span class="mono">${esc((KINDS[m.kind] || m.kind).toLowerCase())}</span></a>`).join('')}</div>`, '<a href="#/fleet">EDIT</a>') : ''}
      </div><div>
      <section class="pts" style="padding:0 4px"><div style="display:flex;justify-content:space-between;align-items:center;gap:10px;min-height:24px"><h2 class="px" style="margin:0;font-size:14px">${V.all && !byDay ? 'POINTS PER WEEK' : 'POINTS PER DAY'}</h2><div role="group" aria-label="How far back" style="display:flex;margin:-10px -2px">${seg('week', '7 days', !V.all)}${seg('all', 'All', !!V.all)}</div></div>
        ${chart}<div style="display:flex;justify-content:space-between;gap:10px;margin-top:10px" class="mono"><span style="color:var(--text)">${sum}${V.all ? ' in all' : ' in 7 days'}</span><span>${V.all ? 'private' : 'public'}</span></div></section>
      ${sec('PRIVATE', `<div class="card" style="overflow:hidden">${linkRow('traits', 'TRAITS', D.state.powers.map((x) => AB[x.trait] + ' ' + x.level).join(' · '))}</div>
        ${D.state.social.hearing ? '' : `<div class="card" style="display:flex;justify-content:space-between;align-items:center;gap:10px;margin-top:10px;padding:10px 14px"><span style="font-size:14px">Hellos paused</span>${btn('TURN ON', 'hear', null, 'sec h44', 'style="height:36px"')}</div>`}`, `<span class="dim" style="display:flex">${ic('lock', 16)}</span>`)}
    </div></div></main>`;
  };
  return v;
}

/* ================= Someone else's Dossier ================= */
const TAGS = [['LINKED', 'bone', 'that ship confirmed'], ['SERVES', 'pink', 'it publishes the desk'], ['SEEN', 'dash', 'it answered, at that time']];
// open: SERVES chips open that desk's app card (in the app; the site has no ship to install on)
const fleetPublic = (list, open) => list.length ? list.map((f) => {
  const seen = f.lastOkay ? (f.status === 'ok' ? 'ok' : f.status) + ' · ' + ago(da(f.lastOkay)) : f.status;
  return `<div style="padding:12px 0;border-top:1px solid var(--line)"><div style="display:flex;justify-content:space-between;gap:10px;align-items:baseline"><span class="one" style="font-size:16px;font-weight:600;color:var(--text)">${esc(f.ship)}</span><span class="mono" style="flex:none">${esc((KINDS[f.kind] || f.kind).toLowerCase())}</span></div>
    ${f.label ? `<div class="one soft" style="font-size:14px;margin-top:3px">${esc(f.label)}</div>` : ''}
    <div style="display:flex;flex-wrap:wrap;gap:6px;margin-top:8px">${chip('LINKED ' + ic('check', 13, 2.5), 'bone')}${(f.serves || []).slice(0, 6).map((d) => open ? `<button type="button" class="tap" data-a="open" data-x="${esc(d)} ${esc(f.ship)}" aria-label="%${esc(d)} from ${esc(f.ship)}" style="display:inline-flex">${chip('SERVES %' + esc(d), 'pink')}</button>` : chip('SERVES %' + esc(d), 'pink')).join('')}${chip('SEEN ' + esc(seen), 'dash')}</div></div>`;
}).join('') : '<p class="note">No fleet ships.</p>';
function Visitor(ship) {
  const v = { tab: 'arena', title: 'DOSSIER' };
  if (ship === me()) { later(() => go('dossier'), 0); }
  // While they're missing, the screen shows all 256 types, fully grown, in a shuffled order.
  const order = Array.from({ length: 256 }, (_, i) => i);
  for (let i = order.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [order[i], order[j]] = [order[j], order[i]]; }
  const cyc = { at: 0, look: MB.look(order[0], 24) };
  const ask = async () => {
    V.asking = true; soon();
    await api.post('lookup', { ship });
    for (let i = 0; i < 14; i++) {
      // missing: their Gall told ours it runs no Mimebit, so no answer will come
      try { const r = await api.get('profile', { ship }); D.profiles.set(ship, r); soon(); if (r.status === 'ready' || r.status === 'unavailable' || r.missing) break; } catch (e) {}
      await new Promise((ok) => setTimeout(ok, 1500));
      if (view !== v) return;
    }
    V.asking = false; V.asked = true; soon();
  };
  v.enter = () => {
    ask();
    every(() => { if (!(D.profiles.get(ship) || {}).profile) { cyc.at = (cyc.at + 1) % 256; cyc.look = MB.look(order[cyc.at], 24); } }, 2500);
  };
  v.lcd = (k, c) => {
    if (k === 'missing') { MB.make(c, 24, 24, 8, (L, fa, fg) => bob(cyc.look, false, null, order[cyc.at])(L, fa, fg)); return; }
    const p = D.profiles.get(ship).profile, m = MB.look(p.creature.galaxy, p.creature.phase);
    V.L = MB.make(c, 24, 24, 6, bob(m, true));
  };
  v.a = {
    challenge: async () => {
      V.sending = true; soon();
      const r = await api.post('challenge', { ship }); await load(); V.sending = false;
      if (r.ok) { MB.sfx('lock'); const d = D.game.arena.find((x) => x.peer === ship && x.challenger === me() && x.status === 'pending'); if (d) { go('duel/' + d.id); return; } }
      else toast(r.status === 409 ? 'You already have an open duel with them, or too many open.' : 'Could not send the challenge.');
      soon();
    },
    sayhi: () => { V.hi = !V.hi; V.hiShip = ship; V.copied = null; if (V.hi && V.L) { V.L.play('hi'); MB.sfx('happy', MB.voice((D.profiles.get(ship).profile || {}).creature?.galaxy)); } soon(); },
    retry: () => ask(),
    tell: () => {
      const url = 'https://mimebit.com/' + ship, text = ship + ', where’s your Mimebit?', all = text + ' ' + url;
      const copied = () => { V.told = true; soon(); later(() => { V.told = false; soon(); }, 1600); };
      const copy = () => { try { navigator.clipboard.writeText(all).then(copied, () => { fallbackCopy(all); copied(); }); } catch (e) { fallbackCopy(all); copied(); } };
      if (navigator.share) navigator.share({ text, url }).catch((e) => { if (!e || e.name !== 'AbortError') copy(); });
      else copy();
    },
    ...appActs
  };
  // No Mimebit there, or no answer at all. Either way, it's missing.
  const missing = (retry) => `${top('DOSSIER', 'arena')}<main>
      <section class="missing">
        <h2 class="px">MISSING</h2>
        ${lcd('missing', 'A Mimebit')}
        <p class="p">It looks like <span class="missing-ship">${esc(ship)}</span> doesn’t have a Mimebit.<br>It would be a lot cooler if they did.</p>
      </section>
      ${btn(ic('share', 18, 2.2) + (V.told ? 'LINK COPIED' : 'TELL THEM'), 'tell', null, 'wide missing-tell')}
      ${retry ? btn('ASK AGAIN', 'retry', null, 'sec h48 wide', 'style="margin-top:10px"') : ''}
    </main>`;
  v.html = () => {
    const r = D.profiles.get(ship), p = r && r.profile;
    if (!p && ((r && r.missing) || (V.asked && !V.asking))) return missing(!(r && r.missing));
    if (!p) return `${top('DOSSIER', 'arena')}<main><div class="card" style="padding:14px;border-radius:16px"><div class="px" style="font-size:18px">${esc(nameOf(ship) || ship)}</div><div class="mono" style="margin-top:4px">${esc(ship)}</div>
      <p class="p" style="margin-top:12px">Asking their ship…</p></div>
      <p class="note">You can still say hi: <code class="mono">${esc(hiCmd(ship))}</code></p></main>`;
    const t = typeOf(p.creature.galaxy), open = D.game.arena.find((d) => d.peer === ship && ['pending', 'committing'].includes(d.status));
    return `${top('DOSSIER', 'arena')}<main>
      ${idCard(lcd('visitor|' + p.creature.galaxy + '|' + p.creature.phase, t.bit), t, p.creature.phase, p.displayName, ship,
        row('Galaxy', esc(t.patp) + ' · point ' + t.galaxy) + row('Mark', p.creature.phase + ' of 24') + row('Hatched', esc(hatched(r.birth?.at || p.hatchedAt))), r.birth)}
      ${r.status === 'unavailable' || r.missing ? `<p class="note">Saved ${esc(ago(da(r.cachedAt)))}. Their ship didn't answer just now.</p>` : ''}
      <div style="display:grid;grid-template-columns:1.4fr 1fr;gap:10px;margin-top:12px">
        ${open ? `<a class="btn" href="#/duel/${esc(open.id)}">${open.canAccept ? 'REVIEW' : 'OPEN DUEL'}</a>` : btn(!arenaReady() || !registered(r.birth) ? 'PENDING' : V.sending ? 'SENDING…' : 'CHALLENGE', 'challenge', null, '', !arenaReady() || !registered(r.birth) || V.sending ? 'disabled' : '')}
        <button class="btn sec" data-a="sayhi" aria-expanded="${!!V.hi}" style="${V.hi ? 'color:var(--pink);border-color:var(--pink)' : ''}">SAY HI</button></div>
      ${open || (arenaReady() && registered(r.birth)) ? '' : `<p class="note">${arenaReady() ? 'Their registration hasn’t been verified yet.' : arenaHint()}</p>`}
      ${V.hi ? hiPanel(ship) : ''}
      ${recs([[p.duelsPlayed, 'Duels'], [p.duelsWon, 'Won'], [p.encountered, 'Types met'], [p.defeated, 'Types won']])}
      ${sec('FLEET', fleetPublic(p.fleet || [], true), `<span class="mono">${(p.fleet || []).length || ''}</span>`)}
      ${(p.fleet || []).length ? `<details style="margin-top:6px;font-size:13px;color:var(--soft)"><summary class="mono" style="cursor:pointer;padding:10px 0">What the tags mean</summary><div class="stack" style="padding:4px 0 8px"><div style="display:flex;align-items:center;gap:8px"><span class="mono">kind, note</span><span>the owner says so</span></div>${TAGS.map(([k, c, d]) => `<div style="display:flex;align-items:center;gap:8px">${chip(k, c)}<span>${d}</span></div>`).join('')}</div></details>` : ''}
      <section style="margin-top:18px;padding:0 4px"><h2 class="px" style="margin:0;font-size:14px">POINTS PER DAY</h2>${weekBars(p.pointsWeek || [])}<div class="mono" style="margin-top:10px;color:var(--text)">${(p.pointsWeek || []).reduce((s, w) => s + w.points, 0)} in 7 days</div></section>
    </main>${appSheet()}`;
  };
  return v;
}

/* ================= Fleet ================= */
function Fleet() {
  const v = { tab: 'dossier', title: 'FLEET' };
  V.edit = null; V.ask = null;
  v.enter = () => {
    // only while a link code is waiting or a check is out
    every(() => { const f = D.state.fleet; if (f.codes.length || f.members.some((m) => m.status === 'checking' || m.pendingReply)) { const before = new Set(f.members.map((m) => m.ship)); load().then(() => { const n = D.state.fleet.members.find((m) => !before.has(m.ship)); if (n) { toast('Linked ' + n.ship); MB.sfx('happy', 1); } }); } else soon(); }, 3000);
    every(() => { const f = D.state.fleet; if (f.codes.length || f.members.some((m) => da(m.nextCheck) > Date.now() - 1500)) soon(); }, 1000);
  };
  v.a = {
    code: async () => { const ok = await api.act('fleet-code'); if (!ok) toast('Your ship did not make a code.'); await load(); },
    check: async (ship) => { const ok = await api.act('fleet-check', { ship }); if (!ok) toast('Checked less than a minute ago.'); await load(); },
    unlink: async (ship) => { if (V.ask !== ship) { V.ask = ship; soon(); later(() => { if (V.ask === ship) { V.ask = null; soon(); } }, 3000); return; } V.ask = null; await api.act('fleet-forget', { ship }); await load(); },
    edit: (ship) => { const m = D.state.fleet.members.find((x) => x.ship === ship); V.edit = V.edit === ship ? null : ship; V.kind = m.kind; V.label = m.label; soon(); },
    kind: (k) => { V.kind = k; },
    save: async (ship) => {
      const r = await api.post('fleet-describe', { ship, kind: V.kind, label: (V.label || '').trim() });
      if (!r.ok) { toast(r.body && r.body.error ? r.body.error : 'Not saved.'); return; }
      V.edit = null; await load(); toast('Saved.');
    }
  };
  v.html = () => {
    const f = D.state.fleet, code = f.codes[f.codes.length - 1], until = code && da(code.until);
    const live = code && until > Date.now();
    const members = f.members.map((m) => {
      const checking = m.status === 'checking' || m.pendingReply, wait = m.nextCheck ? Math.max(0, (da(m.nextCheck) - Date.now()) / 1000) : m.canCheck ? 0 : 60;
      const seen = m.status === 'ok' ? 'answered ' + ago(da(m.lastOkay)) : m.status === 'no-reply' ? 'no answer in time' + (m.lastOkay ? ' · last ok ' + ago(da(m.lastOkay)) : '') : m.status === 'checking' ? 'asked just now' : m.status;
      const serves = served(m) ? 'serves ' + served(m) : m.servesSeenAt ? 'publishes no apps' : '';
      const editing = V.edit === m.ship;
      return `<div class="member"><div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px"><span class="px one" style="font-size:15px">${esc((m.label || KINDS[m.kind] || m.kind).toUpperCase())}</span><span class="mono">${esc((KINDS[m.kind] || m.kind).toLowerCase())}</span></div>
        <div class="one" style="font-family:var(--mono);font-size:14px;margin-top:4px">${esc(m.ship)}</div>
        <div style="display:flex;align-items:center;gap:8px;margin-top:8px;font-size:13px"><span class="sq ${esc(m.status)}"></span><span class="mono" style="color:var(--text)">${esc(m.status)}</span><span class="dim one">${esc(seen)}</span></div>
        ${serves ? `<div class="mono" style="margin-top:6px">${esc(serves)}</div>` : ''}
        ${editing ? `<div style="display:grid;grid-template-columns:auto minmax(0,1fr);gap:8px;margin-top:10px"><select class="input" data-ch="kind" aria-label="Kind" style="width:auto">${f.kinds.map((k) => `<option value="${esc(k)}"${k === V.kind ? ' selected' : ''}>${esc(KINDS[k] || k)}</option>`).join('')}</select><input id="lab-${esc(m.ship)}" class="input" data-in="label" value="${esc(V.label || '')}" maxlength="80" placeholder="Label" autocomplete="off"></div>
          <div class="grid2" style="margin-top:8px">${btn('CANCEL', 'edit', m.ship, 'sec h44')}${btn('SAVE', 'save', m.ship, 'h44')}</div>` : `<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:8px;margin-top:10px">
          ${btn(checking ? 'CHECKING' : wait ? mmss(wait) : 'CHECK', 'check', m.ship, 'sec h44', checking || wait ? 'disabled' : '')}${btn('EDIT', 'edit', m.ship, 'sec h44')}${btn(V.ask === m.ship ? 'SURE?' : 'UNLINK', 'unlink', m.ship, 'sec h44', V.ask === m.ship ? 'style="color:var(--pink);border-color:var(--pink)"' : '')}</div>`}</div>`;
    }).join('');
    const add = `<div class="card" style="border-color:var(--line2);padding:14px"><div class="px" style="font-size:14px">ADD A SHIP</div>
      <p class="p" style="margin:6px 0 12px;font-size:13px">You'll get a one-time command to run in that ship's Terminal. That ship doesn't need Mimebit.</p>
      ${btn(live ? 'NEW CODE' : 'GET CODE', 'code', null, 'h48 wide')}
      ${live ? `<div style="margin-top:12px;animation:mbin .25s steps(3) both"><div class="mono">Run this on the other ship:</div><div class="cmd" style="margin-top:6px"><code style="font-size:13px">${esc(code.command)}</code>${copyBtn(code.command, 'code', 'Copy command')}</div>
        <div style="display:flex;justify-content:space-between;gap:10px;margin-top:8px" class="mono"><span style="display:flex;align-items:center;gap:7px;color:var(--text)"><span class="dotlive"></span>${V.copied === 'code' ? 'copied · ' : ''}waiting for that ship</span><span>works for <span style="color:var(--text)">${esc(mmss(Math.max(0, (until - Date.now()) / 1000)))}</span></span></div>
        <p class="note" style="margin:8px 0 0">Keep it to yourself. It links one ship, then stops working.</p></div>` : ''}</div>`;
    return `${top('FLEET', 'dossier', `<span class="mono">${f.members.length} of ${f.maxFleet}</span>`)}<main>
      <p class="p" style="margin:0 4px 12px">Other ships you run. They all show on your Dossier.</p>
      ${members ? `<div class="stack" style="gap:10px">${members}</div>` : ''}
      <div style="margin-top:12px">${add}</div>
      <p class="note" style="margin-top:12px">A missed check means no reply in time, not that the ship is down.</p>
    </main>`;
  };
  return v;
}

/* ================= System: the ship inspector ================= */
/* ================= System ================= */
// Live readings from the ship itself (lib/mimebit-diag), plus the runtime's
// own streams: /~_~/spin (what Arvo is doing) and /~_~/slog (its log).
const DIAG = ['identity', 'runtime', 'network', 'apps', 'agents', 'web', 'moons', 'time'];
const QUIET = 7 * 864e5;
const knot = (t) => String(t || '').replace(/^~\./, '');
const n0 = (n) => Number(n || 0).toLocaleString('en');
const plural = (n, w) => n0(n) + ' ' + w + (n === 1 ? '' : 's');
const heard = (p) => (!p ? '' : p.qos === 'live' ? 'answering' : p.last ? 'last heard ' + ago(da(p.last)) : 'never heard');
// which apps a stuck queue comes from: "%document → %document"
const breachedMoon = (x) => !!x.known && x.qos === 'unborn' && x.rift > 0;
const unbreached = (mo) => (mo && mo.list ? { ...mo, list: mo.list.filter((x) => !breachedMoon(x)) } : mo);
const moonCount = (mo) => (mo.list.length ? mo.list.filter((m) => m.qos === 'live').length + ' of ' + mo.list.length + ' live' : 'none');
const via = (x) => (x.apps || []).map((f) => (f.from === 'updates' ? 'updates' : f.to ? `%${f.from} → %${f.to}` : '%' + f.from) + ' ' + n0(f.count)).join(' · ');
const NOISY = /crash|fail|error|bail|nack|mote|deny|bad|!!/i;
// what deserves the owner's attention, worst first
const checkup = (g, skew, busy) => {
  const out = [], bad = (t, d) => out.push(['bad', t, d]), warn = (t, d) => out.push(['warn', t, d]), fine = (t, d) => out.push(['ok', t, d]);
  const Cap = (w) => w[0].toUpperCase() + w.slice(1);
  const id = g.identity, rt = g.runtime, nw = g.network, ap = g.apps, ag = g.agents, wb = g.web, tm = g.time, mo = g.moons;
  if (id) {
    if (id.keysOnChain === false) bad('Keys not on Azimuth', `Azimuth has no key for life ${id.life}. Other ships can't verify you.`);
    if (id.newerKeys) bad('Newer keys on Azimuth', `Azimuth is past life ${id.life}. This pier needs the new keys.`);
    if (id.chainRift != null && id.chainRift > id.rift) bad('Reset on Azimuth', `Azimuth has rift ${id.chainRift}, this pier ${id.rift}. Boot from the new keyfile.`);
    const chain = id.sponsors || [], sp = chain[0];
    const az = id.azimuthChain || [], off = (id.sponsors || []).findIndex((p, i) => az[i] && az[i] !== p.ship);
    if (off >= 0) bad('Sponsor out of date', `Azimuth says ${az[off]}, but this ship still uses ${id.sponsors[off].ship}.`);
    if (id.escape) warn('Sponsor move waiting', `${id.escape} hasn't accepted yet. Until it does, ${id.chainSponsor || (sp && sp.ship)} stays your sponsor.`);
    // one line per sponsor: a dead one is only a heads-up while one above it answers
    chain.forEach((p, i) => { if (p.qos === 'live') return; const up = chain.slice(i + 1).find((q) => q.qos === 'live'); (up ? warn : bad)(`${Cap(p.rank)} sponsor not answering`, `${p.ship}, ${heard(p)}.` + (up ? '' : ' Ships find you through it.')); });
    const quiet = chain.findIndex((p) => p.qos !== 'live'), above = quiet < 0 ? null : chain.slice(quiet + 1).find((q) => q.qos === 'live');
    if (above) fine(`${Cap(above.rank)} sponsor answering`, `${above.ship}. Ships can still reach you.`);
    if (id.pki && !id.pki.watching) bad('Not following Azimuth', "Other ships' key changes won't reach you.");
  }
  if (rt) {
    if (rt.lag) bad('Runtime too old', `Vere ${knot(rt.vere)} can't run the next kernel.`);
    if (rt.blockers.length) bad('Kernel update blocked', `[%zuse ${rt.next}] waits on ${rt.blockers.map((d) => '%' + d).join(' ')}.`);
    if (!rt.base.source) warn('No OTA source', 'Kernel updates come from nowhere. Pick a source in Landscape.');
    else if (rt.base.contact && rt.base.contact.qos !== 'live') warn('OTA source not answering', `${rt.base.source}, ${heard(rt.base.contact)}. Kernel updates can't arrive. Pick another source in Landscape.`);
  }
  if (tm && tm.late) bad('Timers running late', `${plural(tm.late, 'timer')} overdue. The ship is falling behind.`);
  if (ap) (ap.charges || []).filter((c) => c.state === 'hung').forEach((c) => bad('Install stuck: %' + c.desk, c.error || ''));
  if (nw) {
    if (nw.queued > 1000) warn(`${n0(nw.queued)} messages stuck`, `To ${plural(nw.queuedShips, 'ship')}. Most: ` + nw.stuck.slice(0, 2).map((x) => `${x.ship} (${x.apps && x.apps[0] ? via({ apps: x.apps.slice(0, 1) }) : n0(x.queued)})`).join(', ') + '.');
    if (nw.waitingKeys) warn('Waiting for keys', `${plural(nw.waitingKeys, 'ship')} with messages but no keys yet.`);
    if (nw.known > 5 && !nw.direct) warn('No direct routes', 'Every peer goes through a relay. Check that UDP gets through.');
  }
  if (ap) {
    const bl = (ap.blocked || []).filter((x) => x.count);
    if (bl.length) warn(`${n0(bl.reduce((n, x) => n + x.count, 0))} messages for stopped apps`, bl.map((x) => '%' + x.agent + ' ' + n0(x.count)).join(' · ') + '. They wait until it runs.');
    const cut = ap.desks.filter((d) => d.status === 'live' && d.source && d.sourceQos && !['live', 'self'].includes(d.sourceQos));
    if (cut.length) warn("Updates can't arrive", cut.slice(0, 5).map((d) => '%' + d.desk).join(' ') + (cut.length > 5 ? ` and ${cut.length - 5} more` : '') + '. Publisher not answering.');
  }
  if (mo) {
    const gone = (mo.list || []).filter((x) => x.qos !== 'live' && (!x.last || Date.now() - da(x.last) > QUIET));
    if (gone.length) warn(`${plural(gone.length, 'moon')} gone quiet`, gone.slice(0, 4).map((x) => x.ship).join(' ') + (gone.length > 4 ? ` and ${gone.length - 4} more` : '') + '. Breach the ones you no longer run.');
  }
  if (ag && ag.waiting) warn(`${plural(ag.waiting, 'subscription')} unconfirmed`, 'Usually the other ship is offline.');
  if (wb) {
    if (wb.sessions > 100) warn(`${n0(wb.sessions)} browser logins`, `${n0(wb.guests)} are guests. They expire on their own.`);
    if (wb.maxQueue > 500) warn('A browser tab is backed up', `${n0(wb.maxQueue)} events queued on one channel.`);
  }
  if (Math.abs(skew) > 120000) warn('Clock is off', `Ship and this device differ by ${mmss(Math.abs(skew) / 1000)}.`);
  if (busy > 0.8) warn('Busy', `Arvo was working ${Math.round(busy * 100)}% of the last minute.`);
  return out;
};
// plain text for a support chat; no addresses, codes or message text
const report = (g, found, busy, skew) => {
  const L = [], id = g.identity, rt = g.runtime, nw = g.network, ap = g.apps, ag = g.agents, wb = g.web, tm = g.time, mo = g.moons, pad = (k) => (k + '          ').slice(0, 10);
  const line = (k, v) => L.push(pad(k) + v);
  L.push('Mimebit system report · ' + new Date().toISOString().slice(0, 16).replace('T', ' ') + ' UTC');
  if (id) {
    line('ship', `${id.ship} (${id.rank})${id.fake ? ' fake' : ''} · life ${id.life} · rift ${id.rift}${id.chainRift != null ? ' (azimuth ' + id.chainRift + ')' : ''} · keys ${id.keysOnChain === false ? 'NOT ON AZIMUTH' : id.newerKeys ? 'OUT OF DATE' : 'ok'}`);
    line('sponsors', ((id.azimuthChain || []).length ? `azimuth ${id.azimuthChain.join(' → ')}${id.escape ? ' (moving to ' + id.escape + ')' : ''} · ` : '') + (id.sponsors || []).map((p) => `${p.ship} ${p.rank} ${p.qos}${p.route !== 'none' ? ' ' + p.route : ''}${p.qos !== 'live' && p.last ? ' since ' + p.last.slice(0, 11) : ''}`).join(' → ') || 'none');
    line('azimuth', id.pki && id.pki.watching ? `${id.pki.node} · block ${id.pki.block} · every ${id.pki.refresh}s` : 'NOT FOLLOWING');
  }
  if (rt) {
    line('runtime', `vere ${knot(rt.vere)} (${rt.track}, ${rt.build})${rt.lag ? ' LAGGING' : ''} · [%zuse ${rt.kelvin}]`);
    line('ota', `${rt.base.source || 'NONE'}${rt.base.contact ? ' (' + rt.base.contact.qos + ')' : ''}`);
    line('%base', `${rt.base.hash} · aeon ${rt.base.aeon} · ${rt.base.changed.slice(0, 11)}`);
    line('update', rt.next ? `[%zuse ${rt.next}] ${rt.blockers.length ? 'BLOCKED by ' + rt.blockers.map((d) => '%' + d).join(' ') : 'ready'}` : 'none waiting');
  }
  if (nw) {
    line('network', `${nw.peers} peers (${nw.mesa} directed) · ${nw.live} live · ${nw.dead} dead · ${nw.direct} direct · ${nw.relay} relay`);
    line('queue', `${nw.queued} msgs to ${nw.queuedShips} ships · ${nw.nacks} nacks · ${nw.closing} closing · ${nw.corked} corked · ${nw.halted || 0} halted · blocklist ${nw.snub.mode} ${nw.snub.count}`);
    (nw.byApp || []).slice(0, 6).forEach((f) => L.push(`  ${f.from === 'updates' ? 'updates' : f.to ? `%${f.from} → %${f.to}` : '%' + f.from} ${f.count} to ${f.ships} ships`));
    nw.stuck.slice(0, 5).forEach((x) => L.push(`  ${x.ship} ${x.rank} ${x.queued} ${x.qos} ${x.route}${x.last ? ' ' + x.last.slice(0, 11) : ''}${x.apps && x.apps.length ? ' · ' + via(x) : ''}`));
  }
  if (ap) {
    const run = ap.desks.filter((d) => d.status === 'live').length;
    line('desks', `${ap.desks.length} · ${run} running · ${ap.desks.length - run} suspended · threads ${ap.threads} · halts ${ap.halts} · flubs ${ap.flubs}`);
    ap.desks.filter((d) => d.status === 'live').forEach((d) => L.push(`  %${d.desk} ${d.hash} aeon ${d.aeon} [%zuse ${d.kelvin == null ? '?' : d.kelvin}] ${d.source ? d.source + ' (' + d.sourceQos + ')' : 'local'}${d.blocks ? ' BLOCKS' : ''}`));
    const bl = (ap.blocked || []).filter((x) => x.count);
    if (bl.length) line('blocked', bl.map((x) => '%' + x.agent + ' ' + x.count).join(' · '));
    (ap.charges || []).filter((c) => c.state === 'hung').forEach((c) => line('hung', '%' + c.desk + ' ' + (c.error || '')));
  }
  if (mo && mo.list.length) line('moons', mo.list.map((x) => `${x.ship} ${x.qos}${x.queued ? ' ' + x.queued + ' queued' : ''}`).join(' · '));
  if (ag) line('agents', `${ag.running} running · subs in ${ag.in} · out ${ag.out} (${ag.waiting} unconfirmed)`);
  if (wb) line('web', `${wb.https ? 'https' : 'http'} :${wb.port} · ${wb.channels} channels (${wb.queued} queued) · ${wb.sessions} logins (${wb.guests} guests) · ${wb.corsWaiting} cors waiting`);
  if (tm) {
    line('timers', `${tm.timers} · ${tm.late} late · top ${tm.owners.slice(0, 3).map((o) => o.who + ' ' + o.count).join(', ')}`);
    line('awake', `today ${tm.awake.hours.filter(Boolean).length}/24h · days ${tm.awake.days.map((d) => d.hours).join(' ') || '—'}`);
    line('clock', Math.abs(skew) > 120000 ? `off by ${Math.round(skew / 1000)}s vs browser` : 'ok');
  }
  if (busy != null) line('busy', Math.round(busy * 100) + '% of the last minute');
  const issues = found.filter((f) => f[0] !== 'ok');
  line('checkup', issues.length ? issues.map((f) => (f[0] === 'bad' ? '!! ' : '! ') + f[1]).join(' · ') : 'nothing found');
  return L.join('\n');
};
function System() {
  const v = { tab: 'system', title: 'SYSTEM' };
  const expanded = new Set();
  const live = { samples: [], cur: '/root', log: [], es: [] };
  V.dg = {}; V.dgErr = {}; V.dgAt = 0; V.ping = {}; V.breach = null; V.breached = {};
  const read = () => {
    V.dg = {}; V.dgErr = {}; V.dgAt = Date.now(); soon();
    DIAG.forEach((k) => getJSON('/~/scry/mimebit/diag/' + k + '.json').then((r) => { V.dg[k] = k === 'moons' ? unbreached(r) : r; soon(); }).catch(() => { V.dgErr[k] = 1; soon(); }));
  };
  const busy = () => (live.samples.length > 20 ? live.samples.reduce((n, x) => n + x, 0) / live.samples.length : null);
  // the live strip and log update in place; a full render 10 times a second would be silly
  const paint = () => {
    const b = busy(), el = $('#busy');
    const pct = b == null ? '…' : Math.round(b * 100) + '%';
    const arvo = $('#sys-arvo .summary-value');
    if (arvo) arvo.textContent = pct;
    if (el) {
      el.querySelector('b').textContent = pct;
      el.querySelector('.strip').innerHTML = live.samples.slice(-60).map((x) => `<i class="${x ? 'on' : ''}"></i>`).join('');
      el.querySelector('.what').textContent = live.cur && live.cur !== '/root' ? live.cur : 'idle';
    }
    const lg = $('#slog');
    if (lg && lg.dataset.n !== String(live.log.length)) { lg.dataset.n = live.log.length; lg.innerHTML = live.log.slice(-80).map((l) => `<div class="${NOISY.test(l) ? 'hot' : ''}">${esc(l)}</div>`).join('') || '<div class="dim">Quiet.</div>'; lg.scrollTop = lg.scrollHeight; }
  };
  v.afterRender = paint;
  v.enter = () => {
    read();
    try {
      const sp = new EventSource('/~_~/spin');
      sp.onmessage = (e) => { live.cur = e.data; live.samples.push(e.data && e.data !== '/root' ? 1 : 0); if (live.samples.length > 600) live.samples.splice(0, live.samples.length - 600); };
      const lg = new EventSource('/~_~/slog');
      lg.onmessage = (e) => { live.log.push(e.data); if (live.log.length > 300) live.log.splice(0, live.log.length - 300); };
      live.es.push(sp, lg);
    } catch (e) {}
    every(paint, 1000);
    every(() => { const a = da(D.state.manualCheckAfter); if (a && a > Date.now() - 1500) soon(); }, 1000);
  };
  v.leave = () => live.es.forEach((e) => e.close());
  v.lcd = (k, c) => {
    const m = MB.look(myGalaxy(), myMark());
    MB.make(c, 30, 24, 4, (L, fa, fg) => {
      const i = fg % 40, b = L.put(i >= 20 && i < 23 ? m.oh : m.dot, 11, 23 - Math.max(0, Math.floor((24 - m.dot.length) / 3)), 0, true);
      for (let y = 0; y < 4; y++) for (let x = 0; x < 4; x++) if ((x + y + Math.floor(fg / 2)) % 3) L.dot(24 + x, 5 + y * 3);
      if (i >= 20 && i < 23) L.glyph('plus', Math.min(L.gw - 3, b.x + b.w), Math.max(0, b.y - 2));
    });
  };
  v.a = {
    again: () => read(),
    log: () => { V.log = !V.log; soon(); later(paint, 0); },
    report: (x, el) => {
      const g = V.dg, skew = g.time ? da(g.time.now) - V.dgAt : 0;
      GLOBAL.copy(report(g, checkup(g, skew, busy()), busy(), skew), el);
    },
    collect: async () => { const ok = await api.act('collect'); toast(ok ? 'Read again.' : 'Wait a minute between reads.'); load(); },
    // a fleet check, timed from here: the answer is a fresh "ok"
    ping: async (ship) => {
      if (V.ping[ship] && V.ping[ship].wait) return;
      const find = (f) => ((f && f.members) || []).find((m) => m.ship === ship);
      const cur = find(D.state.fleet) || {}, before = cur.lastOkay, t0 = performance.now();
      V.ping[ship] = { wait: true }; soon();
      if (cur.canCheck === false || !(await api.act('fleet-check', { ship }))) { V.ping[ship] = { text: 'wait a minute', st: 'dim' }; soon(); return; }
      let m = null;
      for (let i = 0; i < 90 && !m; i++) {
        await new Promise((ok) => setTimeout(ok, 250));
        const f = await getJSON('/~/scry/mimebit/fleet.json').catch(() => null), x = find(f);
        if (x && x.status === 'ok' && x.lastOkay !== before) m = { text: 'answered · ' + ((performance.now() - t0) / 1000).toFixed(1) + 's' };
        else if (x && ['no-reply', 'rejected'].includes(x.status)) m = { text: x.status === 'rejected' ? 'refused' : 'no answer', st: 'bad' };
      }
      V.ping[ship] = m || { text: 'no answer', st: 'bad' }; soon(); load();
    },
    breach: (ship) => { V.breach = V.breach === ship ? null : ship; soon(); },
    breachGo: async (ship) => {
      V.breach = null; V.breached[ship] = 'wait'; soon();
      const was = ((V.dg.moons || {}).list || []).find((x) => x.ship === ship), rift = was ? was.rift : null;
      let done = false;
      if (await api.act('moon-breach', { ship })) {
        for (let i = 0; i < 10 && !done; i++) {
          await new Promise((ok) => setTimeout(ok, 800));
          const mo = await getJSON('/~/scry/mimebit/diag/moons.json').catch(() => null), x = mo && (mo.list || []).find((m) => m.ship === ship);
          if (mo) V.dg.moons = unbreached(mo);
          done = !!x && x.rift != null && (rift == null ? breachedMoon(x) : x.rift > rift);
        }
      }
      delete V.breached[ship]; if (!done) toast('Could not breach.'); soon();
    }
  };
  v.html = () => {
    const s = D.state, g = V.dg, skew = g.time ? da(g.time.now) - V.dgAt : 0;
    const got = DIAG.filter((k) => g[k] || V.dgErr[k]).length, done = got === DIAG.length;
    if (!done && !V.sysShown) return `${top('SYSTEM', null, `<span class="mono one">${esc(s.ship)}</span>`)}<main>${loader}</main>`;
    V.sysShown = true;
    const found = checkup(g, skew, busy()), nb = found.filter((f) => f[0] === 'bad').length, nw = found.filter((f) => f[0] === 'warn').length;
    const R = (k, val, sub, st) => `<div class="reading"><div class="rl"><span>${k}</span><span class="rv ${st || ''}">${val}</span></div>${sub ? `<div class="mono rs">${sub}</div>` : ''}</div>`;
    // a reading with a button on the right
    const Rb = (k, val, sub, st, b) => `<div class="reading"><div class="rl"><span class="one" style="min-width:0">${k}${val ? ` <span class="rv ${st || ''}" style="font-size:13px">${val}</span>` : ''}</span>${b}</div>${sub ? `<div class="mono rs">${sub}</div>` : ''}</div>`;
    // A diagnostic refresh rebuilds the markup. Remember each disclosure,
    // including the nested lists, for as long as this screen is open.
    document.querySelectorAll('#screen details[data-diag]').forEach((d) => {
      if (d.open) expanded.add(d.dataset.diag);
      else expanded.delete(d.dataset.diag);
    });
    const keep = (key) => `data-diag="${esc(key)}"${expanded.has(key) ? ' open' : ''}`;
    const more = (label, inner) => `<details class="more" ${keep(label)}><summary class="mono">${label}</summary>${inner}</details>`;
    const compact = mobile.matches;
    const section = (key, title, body, right = '') => {
      if (!compact) return sec(title, body, right);
      const value = V.dgErr[key] ? 'Unavailable' : brief[key] ?? '…';
      return `<details class="sys-folder" ${keep(key)}>
        <summary id="sys-${key}"><span class="px">${title}</span><span class="summary-value mono one">${esc(value)}</span>${ic('chev', 17)}</summary>
        <div class="sys-content">${key === 'fleet' ? '<div class="sys-edit">' + right + '</div>' : ''}${body}</div>
      </details>`;
    };
    const box = (key, title, body, right) => section(key, title, `<div class="card" style="padding:0 14px;overflow:hidden">${g[key] ? body(g[key]) : `<p class="note" style="margin:12px 0">${V.dgErr[key] ? "Your ship didn't answer this one." : 'Reading…'}</p>`}</div>`, right);
    const verdict = !done ? 'CHECKING…' : !nb && !nw ? 'ALL GOOD' : [nb && plural(nb, 'PROBLEM').toUpperCase(), nw && (nw + ' HEADS-UP')].filter(Boolean).join(' · ');
    const lat = s.latest || {}, at = da(lat.at), next = da(s.nextWake), after = da(s.manualCheckAfter), wait = after && after > Date.now() ? (after - Date.now()) / 1000 : 0;
    const brief = compact ? {
      findings: n0(found.length),
      identity: g.identity?.rank,
      runtime: g.runtime && 'vere ' + knot(g.runtime.vere),
      network: g.network && plural(g.network.peers, 'peer'),
      apps: g.apps && plural(g.apps.desks.length, 'desk'),
      agents: g.agents && n0(g.agents.running) + ' running',
      web: g.web && (g.web.https ? 'HTTPS' : 'HTTP'),
      time: g.time && hhmm(da(g.time.now)) + ' UTC',
      fleet: plural(s.fleet.members.length, 'ship'),
      moons: g.moons && moonCount(g.moons),
      daily: at ? dm(at) : '—'
    } : {};
    const findings = found.length ? `<ul class="finds">${found.map(([lv, t, d]) => `<li class="${lv}"><span class="sq"></span><div><b>${esc(t)}</b><div class="soft">${esc(d)}</div></div></li>`).join('')}</ul>` : '';
    const arvo = `<div class="card live" id="busy"><div class="rl"><span class="px" style="font-size:14px">ARVO <span class="mono">busy</span> <b>…</b></span>${btn(V.log ? 'HIDE LOG' : 'LOG', 'log', null, 'sec h44', 'style="height:34px"')}</div>
        <div class="strip"></div><div class="mono what one">idle</div>${V.log ? `<div id="slog" class="slog"></div>` : ''}</div>`;
    return `${top('SYSTEM', null, `<span class="mono one">${esc(s.ship)}</span>`)}<main>
      <div class="card checkup"><div class="ck-h">${lcd('sys', 'Your Mimebit checking the ship')}<div style="min-width:0"><div class="px ${nb ? 'pink' : ''}" style="font-size:16px">${verdict}</div>
        <div style="display:flex;gap:8px;margin-top:10px;flex-wrap:wrap">${btn(V.copied === 'report' ? 'COPIED' : 'COPY REPORT', 'report', null, 'sec h44', 'data-key="report"')}${btn('CHECK AGAIN', 'again', null, 'ghost h44')}</div></div></div>
        ${compact ? '' : findings}</div>
      ${compact ? '' : arvo}
      <div class="cols${compact ? ' sys-folders' : ''}">
      ${compact && findings ? section('findings', 'CHECKUP', findings) : ''}
      ${compact ? section('arvo', 'ARVO', arvo) : ''}
      ${box('identity', 'SHIP AND KEYS', (id) => R('Point', esc(id.rank) + (id.fake ? ' · fake' : ''), esc(id.ship))
        + (id.sponsors || []).map((p, i, all) => { const gal = i === all.length - 1 && p.rank === 'galaxy', top = all[all.length - 1];
          const tags = [p.rank, (id.azimuthChain || [])[i] === p.ship ? 'on Azimuth' : '', i === 0 && id.defaultSponsor && id.defaultSponsor !== p.ship ? 'default ' + id.defaultSponsor : '', p.qos === 'live' ? (p.route === 'direct' ? 'direct' : p.route === 'relay' ? 'via relay' : 'no route') : '', heard(p)];
          return R(esc(p.rank[0].toUpperCase() + p.rank.slice(1)) + ' sponsor', esc(p.ship), esc(tags.filter(Boolean).join(' · ')), p.qos === 'live' ? '' : gal || !top || top.qos !== 'live' ? 'bad' : 'dim'); }).join('')
        + (id.escape ? R('Moving to', esc(id.escape), 'waiting for it to accept', 'bad') : '')
        + R('Keys', id.keysOnChain === false || id.newerKeys || (id.chainRift != null && id.chainRift > id.rift) ? 'mismatch' : id.keysOnChain == null ? '—' : 'match Azimuth', `life ${id.life} · rift ${id.rift}`, id.keysOnChain === false || id.newerKeys ? 'bad' : '')
        + R('Azimuth', id.pki.watching ? 'following' : 'not following', id.pki.watching ? `${esc(id.pki.node || '')} · block ${n0(id.pki.block)}${id.pki.refresh ? ' · every ' + Math.round(id.pki.refresh / 60) + ' min' : ''}` : '', id.pki.watching ? '' : 'bad'))}
      ${box('runtime', 'RUNTIME AND KERNEL', (rt) => R('OTA source', esc(rt.base.source || 'none'), [rt.base.contact ? heard(rt.base.contact) : '', 'set in Landscape'].filter(Boolean).map(esc).join(' · '), !rt.base.source || (rt.base.contact && rt.base.contact.qos !== 'live') ? 'bad' : '')
        + R('Runtime', 'vere ' + esc(knot(rt.vere)), esc(rt.track + ' · ' + rt.build) + (rt.lag ? ' · too old for the next kernel' : ''), rt.lag ? 'bad' : '')
        + R('Kernel', '[%zuse ' + rt.kelvin + ']', '')
        + R('%base', esc(rt.base.hash), `aeon ${rt.base.aeon} · updated ${esc(dmy(da(rt.base.changed)))}`)
        + R('Next kernel', rt.next ? '[%zuse ' + rt.next + ']' : 'none waiting', rt.blockers.length ? 'blocked by ' + esc(rt.blockers.map((d) => '%' + d).join(' ')) : rt.base.waiting ? 'downloaded, waiting' : '', rt.blockers.length ? 'bad' : ''))}
      ${box('network', 'NETWORK', (n) => R('Peers', n0(n.peers), `${n0(n.live)} answering · ${n0(n.dead)} gone quiet${n.mesa ? ' · ' + n0(n.mesa) + ' directed' : ''}`)
        + R('Routes', n0(n.direct) + ' direct', n0(n.relay) + ' through a relay')
        + R('Messages waiting', n0(n.queued), `to ${plural(n.queuedShips, 'ship')} · ${n0(n.nacks)} nacks${n.halted ? ' · ' + n0(n.halted) + ' refused' : ''} · ${n0(n.corked)} closed flows`, n.queued > 1000 ? 'bad' : '')
        + R('Blocklist', n.snub.mode === 'deny' ? (n.snub.count ? n0(n.snub.count) + ' blocked' : 'nobody') : 'allow only ' + n0(n.snub.count), '')
        + ((n.byApp || []).length ? more('Stuck, by app', n.byApp.map((f) => R(esc(f.from === 'updates' ? 'updates' : f.to ? `%${f.from} → %${f.to}` : '%' + f.from), n0(f.count), 'to ' + plural(f.ships, 'ship'))).join('')) : '')
        + (n.stuck.length ? more('Most stuck', n.stuck.map((x) => R(esc(x.ship), n0(x.queued), esc([x.rank, heard(x), via(x)].filter(Boolean).join(' · ')), x.qos === 'live' ? '' : 'dim')).join('')) : ''))}
      ${box('apps', 'DESKS', (ap) => {
        const run = ap.desks.filter((d) => d.status === 'live'), off = ap.desks.length - run.length, pubs = (lat.distributions || []);
        const bl = (ap.blocked || []).filter((x) => x.count), stuck = (ap.charges || []).filter((c) => c.state !== 'suspend');
        return R('Desks', n0(ap.desks.length), `${run.length} running · ${off} suspended`)
          + pubs.map((d) => R('Subscribers to %' + esc(d.desk), d.available ? n0(d.subscribers) : '—', '')).join('')
          + (bl.length ? R('Waiting for stopped apps', n0(bl.reduce((n, x) => n + x.count, 0)), esc(bl.map((x) => '%' + x.agent + ' ' + n0(x.count)).join(' · ')), 'bad') : '')
          + (stuck.length ? R('Installs', stuck.map((c) => '%' + esc(c.desk)).join(' '), esc(stuck.map((c) => c.state + (c.error ? ': ' + c.error : '')).join(' · ')), stuck.some((c) => c.state === 'hung') ? 'bad' : '') : '')
          + R('Threads', n0(ap.threads), `${n0(ap.halts)} halted · ${n0(ap.flubs)} refused flows`)
          + more('All desks', ap.desks.map((d) => R('%' + esc(d.desk), d.status === 'live' ? 'running' : d.status === 'held' ? 'held' : 'suspended', esc([d.source || 'local', d.kelvin != null ? '[%zuse ' + d.kelvin + ']' : '', d.hash, 'updated ' + dm(da(d.changed))].filter(Boolean).join(' · ')) + (d.blocks ? ' · blocks next kernel' : ''), d.blocks ? 'bad' : d.status === 'live' ? '' : 'dim')).join(''));
      })}
      ${box('agents', 'AGENTS', (ag) => {
        const busiest = ag.list.slice().sort((a, b) => b.moves - a.moves).slice(0, 8);
        return R('Running', n0(ag.running), '')
          + R('Subscribers', n0(ag.in), 'ships and apps watching yours')
          + R('Subscriptions', n0(ag.out), ag.waiting ? n0(ag.waiting) + ' never confirmed' : 'all confirmed', ag.waiting ? 'bad' : '')
          + more('Busiest', busiest.map((x) => R('%' + esc(x.agent), n0(x.moves), `in ${x.in} · out ${x.out}${x.waiting ? ' (' + x.waiting + ' unconfirmed)' : ''} · last ${esc(ago(da(x.last)) || 'just now')}`)).join(''));
      })}
      ${box('web', 'WEB', (w) => R('Address', `${w.https ? 'https' : 'http'}://${esc(w.host)}:${w.securePort || w.port}`, w.https ? '' : 'no HTTPS')
        + R('Channels', n0(w.channels), `${n0(w.connected)} connected · ${n0(w.queued)} queued · ${n0(w.unacked)} unacked`, w.maxQueue > 500 ? 'bad' : '')
        + R('Logins', n0(w.sessions), `${n0(w.guests)} guests`, w.sessions > 100 ? 'bad' : '')
        + R('Endpoints', n0(w.bindings), `${n0(w.requests)} requests open`)
        + (w.corsWaiting || w.corsApproved ? R('Other sites asking', n0(w.corsWaiting), 'none get in unless approved' + (w.corsApproved ? ' · ' + n0(w.corsApproved) + ' approved' : '')) : '')
        + ((w.corsOrigins || []).length ? more('Which sites', w.corsOrigins.map((o) => `<div class="mono one" style="padding:6px 0;border-top:1px solid var(--line)">${esc(o)}</div>`).join('')) : ''))}
      ${box('time', 'TIME', (t) => {
        const nx = da(t.next), hrs = t.awake.hours, days = t.awake.days.slice().reverse();
        return R('Ship clock', hhmm(da(t.now)) + ' UTC', Math.abs(skew) > 120000 ? 'off by ' + mmss(Math.abs(skew) / 1000) + ' from this device' : 'matches this device', Math.abs(skew) > 120000 ? 'bad' : '')
          + R('Timers', n0(t.timers), `${n0(t.late)} late${nx ? ' · next ' + hhmm(nx) + ' UTC' : ''}`, t.late ? 'bad' : '')
          + more('Who set them', t.owners.map((o) => R(esc(o.who), n0(o.count), '')).join(''))
          + `<div class="reading"><div class="rl"><span>Awake today</span><span class="rv">${hrs.filter(Boolean).length}h</span></div><div class="hours">${hrs.map((h, i) => `<i class="${h ? 'on' : ''}" title="${i}:00"></i>`).join('')}</div>
            ${days.length ? `<div class="mono rs">earlier: ${days.map((d) => dm(da(d.day)) + ' ' + d.hours + 'h').join(' · ')}</div>` : ''}</div>`;
      })}
      ${section('fleet', 'FLEET', s.fleet.members.length ? `<div class="card" style="padding:0 14px;overflow:hidden">${s.fleet.members.map((m) => { const p = V.ping[m.ship] || {};
          return Rb(esc(m.label || KINDS[m.kind] || m.kind), p.wait ? 'pinging…' : esc(p.text || m.status), esc(m.ship + (m.lastOkay ? ' · ok ' + ago(da(m.lastOkay)) : '') + (served(m) ? ' · serves ' + served(m) : '')), p.text ? p.st || '' : m.status === 'ok' ? '' : 'bad', btn('PING', 'ping', m.ship, 'sec h44', `style="height:34px;min-width:72px" ${p.wait ? 'disabled' : ''}`)); }).join('')}</div>` : '<p class="note">No fleet ships.</p>', '<a href="#/fleet">EDIT</a>')}
      ${box('moons', 'MOONS', (mo) => !mo.canHave ? `<p class="note" style="margin:12px 0">A ${esc((g.identity || {}).rank || 'ship')} can't have moons.</p>` : !mo.list.length ? '<p class="note" style="margin:12px 0">No moons.</p>' : mo.list.map((x) => {
          const fm = s.fleet.members.find((m) => m.ship === x.ship), b = V.breached[x.ship], quiet = x.qos !== 'live';
          const act = b === 'wait' ? '<span class="mono">…</span>' : V.breach === x.ship
            ? `<span style="display:flex;gap:6px">${btn('SURE?', 'breachGo', x.ship, 'h44', 'style="height:34px"')}${btn('NO', 'breach', x.ship, 'ghost h44', 'style="height:34px"')}</span>`
            : btn('BREACH', 'breach', x.ship, 'ghost h44', 'style="height:34px;min-width:84px"');
          return Rb(esc(x.ship), esc(fm ? 'fleet · ' + (fm.label || KINDS[fm.kind] || fm.kind) : ''), esc([heard(x), x.queued ? n0(x.queued) + ' waiting' + (via(x) ? ' (' + via(x) + ')' : '') : '', x.life != null ? `life ${x.life} · rift ${x.rift}` : ''].filter(Boolean).join(' · ')), quiet ? 'dim' : '', act)
            + (V.breach === x.ship ? '<p class="soft" style="margin:0 0 12px;font-size:13px">Every ship forgets this moon. It boots fresh after. No undo.</p>' : '');
        }).join(''), g.moons && g.moons.list.length ? `<span class="mono">${moonCount(g.moons)}</span>` : '')}
      ${section('daily', 'DAILY READ', `<div class="card" style="padding:0 14px;overflow:hidden">${R('Last', at ? dm(at) + ' ' + hhmm(at) + ' UTC' : '—', (lat.reads || 0) + ' of ' + s.budget.maxReads + ' reads' + (next ? ' · next ' + dm(next) + ' ' + hhmm(next) + ' UTC' : ''))}
        <div class="reading"><div class="rl"><span>Read again</span>${btn(wait ? mmss(wait) : 'READ', 'collect', null, 'sec h44', `style="height:36px;margin:-6px 0;min-width:84px" ${wait ? 'disabled' : ''}`)}</div></div></div>`)}
      </div>
    </main>`;
  };
  return v;
}

/* ================= %hits: pals' favorite apps ================= */
/* ---- app card: a desk from %hits, or one a pal's fleet ship serves (V.from) ---- */
const appQ = (desk) => (V.from ? { desk, from: V.from } : { desk });
const appDetail = async (desk) => {
  V.card = null; soon();
  try { V.card = await api.get('app', appQ(desk)); soon(); } catch (e) {}
  if (V.card && !V.card.metadata && V.card.app && V.card.app.provider) {
    await api.post('app-info', appQ(desk));
    for (let i = 0; i < 8 && V.sel === desk; i++) { await new Promise((ok) => setTimeout(ok, 1500)); try { V.card = await api.get('app', appQ(desk)); soon(); if (V.card.metadata) break; } catch (e) {} }
  }
};
// data-x is "desk" or "desk ~ship"
const appActs = {
  open: (x) => { const [desk, from] = String(x).split(' '); V.sel = desk; V.from = from || null; V.doing = ''; appDetail(desk); soon(); },
  close: () => { V.sel = null; soon(); },
  go: async () => {
    const c = V.card; if (!c) return;
    if (c.installed) { const site = c.metadata && c.metadata.site; location.href = site || '/apps/' + V.sel + '/'; return; }
    V.doing = 'INSTALLING…'; soon();
    const r = await api.post('install', { ...appQ(V.sel), ship: c.app.provider });
    V.doing = r.ok ? 'ASKED YOUR SHIP' : ''; if (!r.ok) toast(r.body && r.body.error ? r.body.error : 'Could not install.'); soon();
  }
};
const appSheet = () => {
  if (!V.sel) return '';
  const c = V.card, md = c && c.metadata, ref = c && c.app, rule = (D.rules || []).find((r) => r.app === V.sel);
  return `<div class="sheet"><button class="scrim" data-a="close" aria-label="Close"></button><div class="body" role="dialog" aria-label="%${esc(V.sel)}">
        <div style="display:flex;justify-content:space-between;align-items:start;gap:10px"><div><div class="px" style="font-size:20px">${esc(md ? md.title : '%' + V.sel)}</div><div class="mono" style="margin-top:4px">%${esc(V.sel)}${md && md.version ? ' · v' + md.version.join('.') : ''}</div></div><button class="x" data-a="close" aria-label="Close app card" style="margin:-10px -10px 0 0">${ic('x', 18)}</button></div>
        <p class="p" style="margin-top:10px">${c ? esc(md ? md.description : ref && ref.provider ? 'Asking the distributor…' : 'No distributor known.') : 'Loading…'}</p>
        ${ref && ref.provider ? `<div class="mono" style="margin-top:8px">from ${esc(ref.provider)}</div>` : ''}
        <div class="mono pink" style="margin-top:4px">${rule ? 'Power-up: ' + esc(ruleText(rule.id)) + ' → ' + AB[rule.trait] : 'No power-up yet'}</div>
        ${c && (c.installed || c.canInstall) ? btn(V.doing || (c.installed ? 'OPEN' : 'INSTALL'), 'go', null, 'wide', `style="margin-top:12px" ${V.doing ? 'disabled' : ''}`) : ''}</div></div>`;
};

function Apps() {
  const v = { tab: 'dossier', title: '%HITS' };
  V.list = null; V.sel = null; V.from = null;
  v.enter = () => { api.get('apps').then((r) => { V.list = (r.apps || []).filter((a) => a.desk !== 'mimebit'); soon(); }).catch(() => { V.list = []; soon(); }); };
  v.a = appActs;
  v.html = () => {
    const L = V.list;
    const list = L == null ? '<p class="note">Loading…</p>' : !L.length ? `<div class="empty">Nothing yet.</div>` :
      `<ol style="list-style:none;margin:0;padding:0" class="card">${L.map((a, i) => `<li style="border-top:1px solid ${i ? 'var(--line)' : 'transparent'}"><button data-a="open" data-x="${esc(a.desk)}" style="width:100%;min-height:52px;display:grid;grid-template-columns:28px minmax(0,1fr) auto 18px;align-items:center;gap:10px;padding:6px 14px;border:0;background:transparent;text-align:left">
        <span class="px dim" style="font-size:14px">${i + 1}</span><span style="min-width:0"><span class="one" style="display:block;font-size:15px">%${esc(a.desk)}</span><span class="mono one" style="display:block">${esc(a.provider || '')}</span></span><span class="mono">${a.desk === 'mimebit' ? 'pinned' : ''}</span><span class="px pink" style="font-size:18px" ${a.powerRule ? 'role="img" aria-label="Mimebit power-ups"' : 'aria-hidden="true"'}>${a.powerRule ? '%' : ''}</span></button></li>`).join('')}</ol>`;
    const sheet = appSheet();
    return `${top('%HITS', 'dossier')}<main><p class="p" style="margin:0 4px 12px;line-height:1.6">Your pals’ favorite apps. Apps with <span class="px pink">%</span> have Mimebit power-ups.</p>${list}</main>${sheet}`;
  };
  return v;
}

// Where pals post this week, most posts first. Each opens in Tlon.
function Groups() {
  const v = { tab: 'dossier', title: 'GROUPS' };
  V.list = null;
  v.enter = () => { api.get('groups').then((r) => { V.list = r.groups || []; soon(); }).catch(() => { V.list = []; soon(); }); };
  v.html = () => {
    const L = V.list;
    const list = L == null ? '<p class="note">Loading…</p>' : !L.length ? '<div class="empty">Nothing yet.</div>' :
      `<ol style="list-style:none;margin:0;padding:0" class="card">${L.map((g, i) => `<li style="border-top:1px solid ${i ? 'var(--line)' : 'transparent'}"><a href="/apps/groups/group/${encodeURIComponent(g.host + '/' + g.name)}" target="_blank" rel="noopener noreferrer" style="min-height:52px;display:grid;grid-template-columns:28px minmax(0,1fr) auto 18px;align-items:center;gap:10px;padding:6px 14px;text-decoration:none;color:inherit">
        <span class="px dim" style="font-size:14px">${i + 1}</span><span style="min-width:0"><span class="one" style="display:block;font-size:15px">${esc(g.title)}</span><span class="mono one" style="display:block">${esc(g.host + '/' + g.name)}</span></span><span class="mono">${g.pals > 1 ? esc(g.pals) + ' pals' : ''}</span><span class="pink" style="display:flex">${ic('out', 16)}</span></a></li>`).join('')}</ol>`;
    return `${top('GROUPS', 'dossier')}<main><p class="p" style="margin:0 4px 12px;line-height:1.6">Where your pals post this week.</p>${list}</main>`;
  };
  return v;
}

// Where pals post in Noltbook this week, most posts first. A note you're in
// opens in Noltbook; JOIN asks through Noltbook (a public note lets you in).
function Notes() {
  const v = { tab: 'dossier', title: 'NOTES' };
  V.list = null; V.nb = true; V.asked = {};
  const load = () => api.get('notes').then((r) => { V.list = r.notes || []; V.nb = r.noltbook !== false; soon(); }).catch(() => { V.list = []; soon(); });
  v.enter = load;
  v.a = {
    join: async (i) => {
      const n = V.list && V.list[+i]; if (!n) return;
      const key = n.host + '/' + n.id;
      V.asked[key] = 'sending'; soon();
      const r = await api.post('join-note', { host: n.host, id: n.id });
      V.asked[key] = r.ok ? 'asked' : null; soon();
      if (r.ok) setTimeout(() => { if (view === v) load(); }, 4000);
    }
  };
  const grid = 'min-height:52px;display:grid;grid-template-columns:28px minmax(0,1fr) auto auto;align-items:center;gap:10px;padding:6px 14px';
  const row = (n, i) => {
    const st = V.asked[n.host + '/' + n.id];
    const inner = `<span class="px dim" style="font-size:14px">${i + 1}</span><span style="min-width:0"><span class="one" style="display:block;font-size:15px">${esc(n.name)}</span><span class="mono one" style="display:block">${esc(n.host)}</span></span><span class="mono">${n.pals > 1 ? esc(n.pals) + ' pals' : ''}</span>`;
    if (n.in) return `<a href="/apps/noltbook/?note=${encodeURIComponent(n.id)}" target="_blank" rel="noopener noreferrer" style="${grid};text-decoration:none;color:inherit">${inner}<span class="pink" style="display:flex">${ic('out', 16)}</span></a>`;
    const act = !V.nb ? '' : st === 'asked' ? '<span class="mono pink">ASKED</span>' : btn(st === 'sending' ? '…' : 'JOIN', 'join', i, 'ghost h44', st === 'sending' ? 'disabled' : '');
    return `<div style="${grid}">${inner}${act}</div>`;
  };
  v.html = () => {
    const L = V.list;
    const list = L == null ? '<p class="note">Loading…</p>' : !L.length ? '<div class="empty">Nothing yet.</div>' :
      `<ol style="list-style:none;margin:0;padding:0" class="card">${L.map((n, i) => `<li style="border-top:1px solid ${i ? 'var(--line)' : 'transparent'}">${row(n, i)}</li>`).join('')}</ol>`;
    return `${top('NOTES', 'dossier')}<main><p class="p" style="margin:0 4px 12px;line-height:1.6">Where your pals post in Noltbook this week.</p>${list}</main>`;
  };
  return v;
}

// ---- galaxy sigils (from @urbit/sigil-js, MIT), loaded when first needed ----
let sigilsLoading = null;
const sigil = (g, size) => {
  const S = window.MB_SIGILS;
  if (!S) { if (!sigilsLoading) { sigilsLoading = true; const s = document.createElement('script'); s.src = window.MB_ASSETS.sigils; s.onload = soon; document.head.appendChild(s); } return `<svg width="${size}" height="${size}" aria-hidden="true"></svg>`; }
  const raw = S.g[g & 255].replace(/~(\d)/g, (_, i) => S.t[+i]), sw = size < 64 ? 256 / size : 4;
  const inner = raw.replace(/@FG/g, '#ff6fae').replace(/@BG/g, '#0f1012').replace(/@SW/g, String(sw)).replace(/ transform='@TR'/g, '');
  return `<svg role="img" aria-label="Sigil" width="${size}" height="${size}" viewBox="0 0 ${size} ${size}" style="display:block"><rect width="${size}" height="${size}" fill="#0f1012"/><g transform="scale(${size / 128})">${inner}</g></svg>`;
};

// ---- events ----
document.addEventListener('click', (e) => {
  const el = e.target.closest('[data-a]');
  if (!el || el.disabled || !view) return;
  const name = el.dataset.a, fn = (view.a && view.a[name]) || GLOBAL[name];
  if (!fn) return;
  e.preventDefault();
  fn(el.dataset.x, el);
});
document.addEventListener('input', (e) => {
  const el = e.target; if (!el.dataset || !el.dataset.in) return;
  V[el.dataset.in] = el.value; if (el.dataset.in === 'who') V.whoErr = '';
  if (el.dataset.in === 'hiMsg' && V.hiShip) {
    const c = $('#hicmd'), cmd = hiCmd(V.hiShip, V.hiMsg);
    c.querySelector('code').textContent = cmd;
    c.querySelector('.copy').dataset.x = cmd;
    $('#hilong').hidden = !isLongHi(V.hiMsg);
  }
});
// a quiet look every few seconds while the page is open, so challenges and hellos arrive without a refresh
setInterval(() => { if (!document.hidden && D.ready) load(); }, 8000);
document.addEventListener('change', (e) => { const el = e.target; if (el.dataset && el.dataset.ch && view && view.a && view.a[el.dataset.ch]) view.a[el.dataset.ch](el.value, el); });
document.addEventListener('keydown', (e) => { const el = e.target; if (e.key === 'Enter' && el.dataset && el.dataset.enter && view && view.a && view.a[el.dataset.enter]) { e.preventDefault(); view.a[el.dataset.enter](el.value, el); } });
document.addEventListener('visibilitychange', () => { if (!document.hidden && D.ready) load(); });
window.addEventListener('hashchange', route);
mobile.addEventListener('change', soon);
let lastW = width();
window.addEventListener('resize', () => { clearTimeout(window._rz); window._rz = setTimeout(() => { if (width() !== lastW) { lastW = width(); render(false); } }, 250); });
route();
load();

})();
