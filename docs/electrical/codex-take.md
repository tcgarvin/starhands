**I agree with the diagnosis, with one caveat.** Lighting fewer cells per push is inevitable as targets disappear. The stronger evidence is that even keen spends nearly ten pushes on the last four cells at grade 16. That's a lot of play concentrated in the least interesting part of the board.

Tim's complaint is specifically about losing agency. More charge might give him another five pushes of exactly the experience he dislikes.

### I'd pick the arc

I'd try your 75% rule, with two refinements.

- **Make it visible before the player chooses a push.** Give the remaining dark sockets a little electrical halo extending toward their orthogonal neighbours. On an iPhone, I'd want to see where I can aim without remembering a threshold.
- **Keep chain surges special.** Ordinary pops get orthogonal reach. Third-wave surges still get diagonals and subsequent waves still expand. Combos remain the spectacular way to finish.

I wouldn't trim starting charge initially. Test the mechanic independently. If it makes panels too easy, try moving activation to 80–85% before cutting charge. Cutting charge risks creating more hopeless positions *before* the rescue mechanic arrives.

I'd reject 90% restoration because completing the whole electrical panel is a satisfying, legible goal. Isolation is awkward with checkerboards, where every dark cell starts isolated.

### What would convince me

Run paired seeds, at least 500 panels per grade, broken down by pattern. My provisional acceptance criteria:

- Sighted median tail falls by roughly half, with the 90th percentile under eight pushes.
- Halve the frequency of three consecutive zero-progress pushes late in a panel.
- Preserve a meaningful clear-rate advantage for chain-aware play and avoid increasing failures before 75%.
- Measure **how many legal pushes visibly advance the objective** at each late position. That's the agency metric I'd care about most.

Also measure positions with one charge remaining where no legal push can clear or earn charge. Those are genuinely doomed, and closest to Tim's complaint.

### Code findings

- `shunt.gd:421` already has the arc enabled in the working tree. It evaluates the threshold **after** lighting the current pop, so the crossing pop benefits immediately. I'd activate on the next push for predictability.
- `shunt_endgame.gd:first_wave()` ignores arcs and ejected-special effects. Fix that before comparing sighted results.
- Tail averages include panels that never reach the tail. Report conditional distributions separately for wins and losses.
- Keen never dawdles, while greedy loses charge on 10% of pushes. Equalize that when isolating combo skill.

My bet is that **making more moves useful beats giving the player more moves.**