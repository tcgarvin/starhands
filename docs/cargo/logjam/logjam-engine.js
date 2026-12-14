// Logjam engine, version 1. Pure rules, no DOM. Runs in Node (simulation) and in the page.
// The river is 8 wide and 10 deep. Logs lie flat and are 1 to 4 long.
// A move slides one log sideways as far as you like through open water. Anything left with nothing
// under it falls. A row that is full from bank to bank floats away, what was above it falls, and
// that can fill another row (a chain).
// After every move a new row comes up from below, pushing the jam up. The row is shown before it
// arrives, and logs hanging over its gaps fall into them. If the jam is pushed past the top, the run is over.
// The player may also pass: the next row comes up at once and nothing is slid.
// Each level has a number of key logs (gold). One is in the jam when the level starts and the rest
// come up one a row. Clear a key log's row to free it. Free them all and the jam breaks: everything
// above the lowest few rows washes away, and the next level's key logs start to arrive.
// Chains: when one move clears more than once, the second clear also frees the lowest key log
// outright, the third frees two more, the fourth three more. A clear set off by the new row coming
// up counts as part of the same chain.
// Powder kegs take the rows above and below with them when their row clears. Snags cannot be slid.
(function (root, factory) {
  if (typeof module === 'object' && module.exports) module.exports = factory();
  else root.Logjam = factory();
})(typeof self !== 'undefined' ? self : this, function () {
  'use strict';

  const LOG = 0, KEY = 1, KEG = 2, SNAG = 3;
  const CFG = {
    w: 8, h: 10,
    holdFrom: 99,       // (not used: a chain this long would hold the river, so no new row came up after the move)
    strikeFrom: 2,      // from this clear of a chain on, each clear also frees key logs: one on the second clear, two on the third...
    rowPts: 100,        // points per row cleared, doubled for each clear before it in the chain
    keyPts: 150,        // per key log freed, times the level
    levelPts: 400,      // level bonus, times the level
    roomPts: 50,        // level bonus per empty row when the jam breaks, times the level
    sweepPts: 500,      // for emptying the river outright
    kegFrom: 2, snagFrom: 4,   // the level each special first appears on
    kegChance: 0.16, kegRate: 0.01, kegFloor: 0.04, kegMax: 2,   // kegs: chance per new row, falling as levels rise
    snagChance: 0.12, snagRate: 0.03, snagChanceMax: 0.4, snagCap: 4, snagEvery: 3,   // snags: chance per new row, and how many may be in the river at once
    oneFloor: 0.3, fourMax: 5, lenRate: 0.15, gapRate: 0.12,           // short logs get rarer and long ones commoner as levels rise
    startLevel: 1,
    startRows: 4,                                       // rows in the jam at the start of a run
    relief: 'cut',                                      // when the jam breaks: 'cut' leaves the lowest `keep` rows, 'top' takes `keep` rows off the top
    keep: 3, keepMax: 6, keepEvery: 3,                  // rows left when the jam breaks: 3, one more every 3 levels, up to 6
    top: 4, topMin: 2, topEvery: 4,                     // ('top' relief) rows taken off the top: 4, one fewer every 4 levels, down to 2
    keys: 4, keysMax: 9, keysEvery: 2,                  // key logs: 4, one more every 2 levels, up to 9
    think: 20, thinkFloor: 7, thinkRate: 0.93,          // seconds before the river brings the next row by itself
    keyLenMax: 3,       // key logs are 2 or 3 long when the deal allows
  };

  function spec(L) {
    const one = Math.max(CFG.oneFloor, 3 - CFG.lenRate * (L - 1)), four = Math.min(CFG.fourMax, 1 + CFG.lenRate * (L - 1));
    return {
      keep: Math.min(CFG.keepMax, CFG.keep + Math.floor((L - 1) / CFG.keepEvery)),
      top: Math.max(CFG.topMin, CFG.top - Math.floor((L - 1) / CFG.topEvery)),
      keys: Math.min(CFG.keysMax, CFG.keys + Math.floor(L / CFG.keysEvery)),
      think: Math.max(CFG.thinkFloor, CFG.think * Math.pow(CFG.thinkRate, L - 1)),
      lenW: { 1: one, 2: 4, 3: 3, 4: four },
      keg: L >= CFG.kegFrom ? Math.max(CFG.kegFloor, CFG.kegChance - CFG.kegRate * (L - CFG.kegFrom)) : 0,
      gapW: { 1: 2 + CFG.gapRate * (L - 1), 2: 4, 3: Math.max(1, 3 - CFG.gapRate * (L - 1)) },
      snag: L >= CFG.snagFrom ? Math.min(CFG.snagChanceMax, CFG.snagChance + CFG.snagRate * (L - CFG.snagFrom)) : 0,
      snagMax: L >= CFG.snagFrom ? Math.min(CFG.snagCap, 1 + Math.floor((L - CFG.snagFrom) / CFG.snagEvery)) : 0,
    };
  }

  function rnd(st) {
    let t = (st.seed = (st.seed + 0x6D2B79F5) | 0);
    t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  }
  function pick(st, weights, max) {
    let tot = 0; const ks = [];
    for (const k in weights) if (max == null || +k <= max) { tot += weights[k]; ks.push(+k); }
    let r = rnd(st) * tot;
    for (const k of ks) { r -= weights[k]; if (r < 0) return k; }
    return ks[ks.length - 1];
  }
  function shuffle(st, a) { for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(rnd(st) * (i + 1)); const t = a[i]; a[i] = a[j]; a[j] = t; } return a; }

  // Occupancy, with two spare rows above the top so an overflowing jam can be held and judged.
  const PAD = 2;
  function grid(st) {
    const W = st.w, g = new Int32Array(W * (st.h + PAD));
    for (const b of st.bars) { const o = (b.y + PAD) * W + b.x; for (let i = 0; i < b.len; i++) g[o + i] = b.id; }
    return g;
  }
  function count(st, k) { let n = 0; for (const b of st.bars) if (b.k === k) n++; for (const u of st.next || []) if (u.k === k) n++; return n; }

  function genRow(st, force, noKey) {
    if (st.script && st.script.length) return st.script.shift().map(u => ({ x: u.x, len: u.len, k: u.k || 0 }));
    if (st.script) return [];
    const sp = spec(st.level), W = st.w;
    let cells = W - pick(st, sp.gapW); const units = [];
    if (force === KEG || (sp.keg && rnd(st) < sp.keg && count(st, KEG) < CFG.kegMax)) { units.push({ len: 1, k: KEG }); cells--; }
    if (force === SNAG || (sp.snag && rnd(st) < sp.snag && count(st, SNAG) < sp.snagMax)) { units.push({ len: 1, k: SNAG }); cells--; }
    while (cells > 0) { const l = pick(st, sp.lenW, Math.min(4, cells)); units.push({ len: l, k: LOG }); cells -= l; }
    let used = 0; for (const u of units) used += u.len;
    for (let i = used; i < W; i++) units.push(null);
    shuffle(st, units);
    const row = []; let x = 0;
    for (const u of units) { if (!u) x++; else { row.push({ x, len: u.len, k: u.k }); x += u.len; } }
    if (!noKey) markKey(st, row);
    return row;
  }
  // One of the level's key logs that has not arrived yet goes into this row, if a log suits.
  function markKey(st, row) {
    if (!(st.keysToCome > 0)) return null;
    let c = row.filter(u => u.k === LOG && u.len >= 2 && u.len <= CFG.keyLenMax);
    if (!c.length) c = row.filter(u => u.k === LOG);
    if (!c.length) return null;
    const u = c[Math.floor(rnd(st) * c.length)]; u.k = KEY; st.keysToCome--; return u;
  }

  function settle(st, ev) {
    const W = st.w, H = st.h, g = grid(st), m = [];
    const bars = st.bars.slice().sort((a, b) => b.y - a.y);
    for (const b of bars) {
      let y = b.y;
      for (;;) {
        if (y + 1 >= H) break;
        const o = (y + 1 + PAD) * W + b.x; let free = true;
        for (let i = 0; i < b.len; i++) if (g[o + i]) { free = false; break; }
        if (!free) break; y++;
      }
      if (y !== b.y) {
        const o0 = (b.y + PAD) * W + b.x, o1 = (y + PAD) * W + b.x;
        for (let i = 0; i < b.len; i++) g[o0 + i] = 0;
        for (let i = 0; i < b.len; i++) g[o1 + i] = b.id;
        m.push([b.id, b.y, y]); b.y = y;
      }
    }
    if (m.length && ev) ev.push({ t: 'fall', m });
    return g;
  }
  // Rows that are full, and the rows that go with them (a keg takes the row above and the row below).
  function fullRows(st, g) {
    const W = st.w, H = st.h, full = [];
    for (let y = -PAD; y < H; y++) { let ok = true; const o = (y + PAD) * W; for (let x = 0; x < W; x++) if (!g[o + x]) { ok = false; break; } if (ok) full.push(y); }
    if (!full.length) return null;
    const rows = new Set(full);
    for (let ch = true; ch;) { ch = false; for (const b of st.bars) if (b.k === KEG && rows.has(b.y)) for (const d of [-1, 1]) { const y = b.y + d; if (y >= -PAD && y < H && !rows.has(y)) { rows.add(y); ch = true; } } }
    return { full, rows };
  }
  function hasGoal(st) { return st.keysTotal > 0; }
  function done(st) { return hasGoal(st) && st.keysLeft <= 0; }

  function resolve(st, ev, wave) {
    for (;;) {
      const g = settle(st, ev), f = fullRows(st, g);
      if (!f) break;
      wave++;
      const gone = [], keep = [];
      for (const b of st.bars) (f.rows.has(b.y) ? gone : keep).push(b);
      st.bars = keep;
      const keyIds = gone.filter(b => b.k === KEY).map(b => b.id), kegIds = gone.filter(b => b.k === KEG).map(b => b.id);
      st.keysLeft -= keyIds.length;
      const pts = CFG.rowPts * f.rows.size * Math.pow(2, wave - 1) + CFG.keyPts * st.level * keyIds.length;
      st.score += pts;
      ev.push({ t: 'clear', wave, rows: [...f.rows].sort((a, b) => a - b), full: f.full, ids: gone.map(b => b.id), keyIds, kegIds, pts });
      if (wave >= CFG.strikeFrom && hasGoal(st)) {
        const ids = [];
        for (let n = wave - CFG.strikeFrom + 1; n > 0; n--) {
          let k = null;
          for (const b of st.bars) if (b.k === KEY && (!k || b.y > k.y || (b.y === k.y && b.x < k.x))) k = b;
          if (!k) break;
          st.bars = st.bars.filter(b => b !== k); st.keysLeft--; ids.push(k.id);
        }
        if (ids.length) { const p = CFG.keyPts * st.level * ids.length; st.score += p; ev.push({ t: 'strike', ids, wave, pts: p }); }
      }
      if (done(st)) break;
    }
    return wave;
  }

  function rise(st, ev, wave) {
    for (;;) {
      if (st.noRise) return wave;
      for (const b of st.bars) b.y--;
      const add = st.next.map(u => ({ id: st.nextId++, x: u.x, y: st.h - 1, len: u.len, k: u.k }));
      for (const b of add) st.bars.push(b);
      st.next = []; st.next = genRow(st, st.intro === st.level ? null : (st.intro = st.level, st.level === CFG.kegFrom ? KEG : st.level === CFG.snagFrom ? SNAG : null));
      ev.push({ t: 'rise', add: add.map(b => ({ ...b })), next: st.next.map(u => ({ ...u })) });
      wave = resolve(st, ev, wave);   // what the new row sets off is part of the same chain
      if (done(st)) return wave;
      if (st.bars.length === 0 && !st.script) { st.score += CFG.sweepPts; ev.push({ t: 'sweep', pts: CFG.sweepPts }); continue; }
      return wave;
    }
  }
  // After anything has happened: a finished level, a jam past the top, or a river with nothing in it
  // that can be slid (then the next row comes up at once, so there is always a move to make).
  function finish(st, ev) {
    for (let guard = 0; guard < 20; guard++) {
      if (done(st)) { levelDone(st, ev); if (st.script) return; resolve(st, ev, 0); continue; }
      for (const b of st.bars) if (b.y < 0) { st.over = true; ev.push({ t: 'over' }); return; }
      if (st.noRise || st.script || legal(st).length) return;
      rise(st, ev, 0);
    }
  }
  function levelDone(st, ev) {
    settle(st, ev);   // the clear that freed the last key log left logs in mid-air
    const used = new Set(); for (const b of st.bars) used.add(b.y);
    let empty = 0; for (let y = 0; y < st.h; y++) if (!used.has(y)) empty++;
    const L = st.level, bonus = CFG.levelPts * L + CFG.roomPts * empty * L;
    st.score += bonus; st.cleared = (st.cleared || 0) + 1;
    ev.push({ t: 'levelDone', level: L, bonus, empty });
    if (st.script) { const ids = st.bars.map(b => b.id); st.bars = []; ev.push({ t: 'level', level: L, washed: ids, keyIds: [], next: [] }); return; }
    // The jam breaks.
    const sp = spec(L); let cut;
    if (CFG.relief === 'top') { let top = st.h; for (const b of st.bars) if (b.y < top) top = b.y; cut = top + sp.top; } else cut = st.h - sp.keep;
    const washed = st.bars.filter(b => b.y < cut).map(b => b.id);
    st.bars = st.bars.filter(b => b.y >= cut);
    st.level++;
    const keyIds = startLevel(st);
    ev.push({ t: 'level', level: st.level, washed, keyIds, next: st.next.map(u => ({ ...u })) });
  }
  // The level's key logs: one in the lowest row of the jam, one in the row that is waiting, the rest to come.
  function startLevel(st) {
    const sp = spec(st.level), keyIds = [];
    st.keysTotal = st.keysLeft = sp.keys; st.keysToCome = sp.keys;
    let c = st.bars.filter(b => b.k === LOG && b.y === st.h - 1 && b.len >= 2 && b.len <= CFG.keyLenMax);
    if (!c.length) c = st.bars.filter(b => b.k === LOG && b.y === st.h - 1);
    if (c.length) { const b = c[Math.floor(rnd(st) * c.length)]; b.k = KEY; st.keysToCome--; keyIds.push(b.id); }
    markKey(st, st.next);
    st.fresh = true;   // the clock waits for the first move of a level
    return keyIds;
  }

  function deal(st) {
    const H = st.h;
    st.bars = []; st.next = [];
    for (let r = 0; r < CFG.startRows; r++)
      for (const u of genRow(st, null, true)) st.bars.push({ id: st.nextId++, x: u.x, y: H - 1 - r, len: u.len, k: u.k });
    for (let guard = 0; guard < 50; guard++) {
      const f = fullRows(st, settle(st, null)); if (!f) break;
      for (const y of f.full) { const c = st.bars.filter(b => b.y === y); const b = c[Math.floor(rnd(st) * c.length)]; st.bars = st.bars.filter(q => q !== b); }
    }
    st.next = genRow(st, null, true);
    startLevel(st);
  }

  function newRun(seed) {
    const st = { v: 1, w: CFG.w, h: CFG.h, seed: seed | 0, level: CFG.startLevel, score: 0, bars: [], next: [], nextId: 1, keysTotal: 0, keysLeft: 0, keysToCome: 0, moves: 0, cleared: 0, over: false, fresh: true };
    deal(st); return st;
  }
  function clone(st) { const c = Object.assign({}, st); c.bars = st.bars.map(b => ({ id: b.id, x: b.x, y: b.y, len: b.len, k: b.k })); c.next = st.next.map(u => ({ x: u.x, len: u.len, k: u.k })); if (st.script) c.script = st.script.map(r => r.slice()); return c; }

  // How far a log can slide: [lowest x, highest x].
  function range(st, b, g) {
    g = g || grid(st); const W = st.w, o = (b.y + PAD) * W;
    if (b.k === SNAG) return [b.x, b.x];
    let lo = b.x, hi = b.x;
    while (lo - 1 >= 0 && !g[o + lo - 1]) lo--;
    while (hi + b.len < W && !g[o + hi + b.len]) hi++;
    return [lo, hi];
  }
  function legal(st) {
    const g = grid(st), out = [];
    for (const b of st.bars) { if (b.y < 0) continue; const [lo, hi] = range(st, b, g); for (let x = lo; x <= hi; x++) if (x !== b.x) out.push({ id: b.id, x }); }
    return out;
  }
  function move(st, id, x) {
    if (st.over) return null;
    const b = st.bars.find(q => q.id === id); if (!b) return null;
    const [lo, hi] = range(st, b); if (x === b.x || x < lo || x > hi) return null;
    const ev = [{ t: 'slide', id, from: b.x, to: x }];
    b.x = x; st.moves++; st.fresh = false;
    let wave = resolve(st, ev, 0);
    if (!done(st)) {
      if (wave < CFG.holdFrom || st.bars.length === 0) {
        if (st.bars.length === 0 && !st.script) { st.score += CFG.sweepPts; ev.push({ t: 'sweep', pts: CFG.sweepPts }); }
        wave = rise(st, ev, wave);
      } else ev.push({ t: 'hold', wave });
    }
    finish(st, ev); return ev;
  }
  // The river brings the next row by itself.
  function tick(st) { if (st.over) return null; const ev = []; rise(st, ev, 0); finish(st, ev); return ev; }
  // The player passes: the next row comes up now, with no slide. It counts as the first move of a level for the clock.
  function pass(st) { if (st.over) return null; st.fresh = false; st.passes = (st.passes || 0) + 1; const ev = []; rise(st, ev, 0); finish(st, ev); return ev; }
  // Where a slide would leave the log, and which rows would go first. First wave only.
  function preview(st, id, x) {
    const c = clone(st), b = c.bars.find(q => q.id === id); if (!b) return null;
    b.x = x; const f = fullRows(c, settle(c, null));
    return { y: b.y, rows: f ? [...f.rows] : [], keys: f ? c.bars.filter(q => q.k === KEY && f.rows.has(q.y)).length : 0 };
  }

  return { CFG, LOG, KEY, KEG, SNAG, spec, newRun, clone, grid, range, legal, move, tick, pass, preview, deal, PAD };
});
