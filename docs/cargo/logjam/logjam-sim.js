// Logjam bots and simulator.  node logjam-sim.js <bot> <runs> [json CFG overrides] [slow share]
// bots: random | mix (30% random, else one) | first (60% random) | one | two
const E = require('./logjam-engine.js');
const [bot = 'one', runsArg = '200', over = '{}', slowArg = '0'] = process.argv.slice(2);
Object.assign(E.CFG, JSON.parse(over));
const runs = +runsArg, slow = +slowArg;

function evalState(st) {
  if (st.over) return -1e7;
  const W = st.w, H = st.h, g = E.grid(st);
  let top = H, cells = 0, holes = 0;
  for (const b of st.bars) { if (b.y < top) top = b.y; cells += b.len; }
  for (let x = 0; x < W; x++) { let seen = false; for (let y = 0; y < H; y++) { const v = g[(y + E.PAD) * W + x]; if (v) seen = true; else if (seen) holes++; } }
  let keyFill = 0;
  for (const b of st.bars) if (b.k === E.KEY) { let n = 0; for (let x = 0; x < W; x++) if (g[(b.y + E.PAD) * W + x]) n++; keyFill += n; }
  const h = H - top;
  return st.cleared * 3000 - st.keysLeft * 260 - h * 14 - (h >= H - 2 ? 400 : 0) - (h >= H - 1 ? 2000 : 0) - cells * 1.5 - holes * 2.5 + keyFill * 5 + st.score * 0.004;
}
function scramble(c) { c.seed = (Math.imul(c.seed, 7919) + 13) | 0; return c; }
function best1(st, n) {
  const out = [];
  for (const mv of E.legal(st)) { const c = scramble(E.clone(st)); E.move(c, mv.id, mv.x); out.push({ mv, c, v: evalState(c) }); }
  out.sort((a, b) => b.v - a.v); return n ? out.slice(0, n) : out;
}
function choose(st, kind) {
  const moves = E.legal(st); if (!moves.length) return null;
  const rand = () => moves[Math.floor(Math.random() * moves.length)];
  if (kind === 'random') return rand();
  if (kind === 'mix' && Math.random() < 0.3) return rand();
  if (kind === 'first' && Math.random() < 0.6) return rand();
  if (kind === 'two') {
    let bestV = -Infinity, bestM = null;
    for (const a of best1(st, 8)) {
      let v = a.v;
      if (!a.c.over) { const b = best1(a.c, 1)[0]; if (b) v = b.v; }
      if (v > bestV) { bestV = v; bestM = a.mv; }
    }
    return bestM;
  }
  return best1(st, 1)[0].mv;
}
const pct = (a, p) => { const s = a.slice().sort((x, y) => x - y); return s[Math.min(s.length - 1, Math.floor(p * s.length))]; };
const R = { levels: [], score: [], moves: [], clearMoves: 0, chain2: 0, chain3: 0, allMoves: 0, strikes: 0, kegs: 0, perLevel: {}, holds: 0 };
for (let r = 0; r < runs; r++) {
  const st = E.newRun((Math.random() * 2 ** 31) | 0);
  let lvlMoves = 0, guard = 0;
  while (!st.over && guard++ < 4000) {
    if (slow && !st.fresh && Math.random() < slow) { const ev = E.tick(st); if (st.over) break; if (ev.some(e => e.t === 'levelDone')) { lvlMoves = 0; } }
    const mv = choose(st, bot);
    if (!mv) { E.tick(st); continue; }
    const L = st.level, ev = E.move(st, mv.id, mv.x);
    R.allMoves++; lvlMoves++;
    let w = 0; for (const e of ev) { if (e.t === 'clear') { w = Math.max(w, e.wave); R.kegs += e.kegIds.length; } if (e.t === "strike") R.strikes += e.ids.length; if (e.t === 'hold') R.holds++; }
    if (w >= 1) R.clearMoves++; if (w >= 2) R.chain2++; if (w >= 3) R.chain3++;
    if (st.level !== L) { (R.perLevel[L] = R.perLevel[L] || []).push(lvlMoves); lvlMoves = 0; }
  }
  R.levels.push(st.cleared); R.score.push(st.score); R.moves.push(st.moves);
}
const f = x => (100 * x / R.allMoves).toFixed(1) + '%';
console.log(`${bot} x${runs} slow=${slow} ${over}`);
console.log(`levels ${pct(R.levels, .1)} / ${pct(R.levels, .5)} / ${pct(R.levels, .9)}   score med ${pct(R.score, .5)}   moves med ${pct(R.moves, .5)}`);
console.log(`clears ${f(R.clearMoves)}  chain2+ ${f(R.chain2)}  chain3+ ${f(R.chain3)}  holds ${f(R.holds)}  strikes/run ${(R.strikes / runs).toFixed(2)}  kegs/run ${(R.kegs / runs).toFixed(2)}`);
console.log('moves per level: ' + Object.keys(R.perLevel).slice(0, 12).map(L => `${L}:${pct(R.perLevel[L], .5)}`).join(' '));
