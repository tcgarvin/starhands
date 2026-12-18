# Trim 3 review — conditional sign-off

**Yes to the design, not yet to the build.** Hold deserves the default. Winding a follower home, freezing it and unwinding its driver is a genuinely satisfying discovery. Clutch is worth keeping as a comparison.

Six changes before building:

1. **Make Hold freeze what I see.** Currently, switching off mid-swing freezes the needle but preserves its unfinished target. On release it resumes travelling, potentially ruining a perfectly timed catch. On hold, add `needle[i] - target[i]` to `h[i]`, including the current drift contribution in the target calculation. Freeze drift phase too. A needle caught in green should stay caught.

2. **Correct the Hold example and necessity test.** The best all-on compromise is `24 / 1.8 = 13.33` on both B and D. The proposed +30/−30 solution works exactly. But 13.33 fails the specified ±8 plus 6 margin. Make the tutorial an explicit exception. For generated slips, test `abs(n · hAfter) / sum(abs(n))` against the margin, accounting for accumulated offsets. This bounds the **worst** gauge, not necessarily the slipped one.

3. **Fix Hold’s travel check.** Maximum pseudoinverse entry times 30 only covers a single isolated error. Solve against the actual residual vector and check every resulting tick against ±50. Teach the useful escape hatch from Fable’s original proposal — switch everything off to recenter ticks without disturbing needles.

4. **Fix Clutch’s tutorial acceptance.** Its arithmetic checks out. A starts at −20, B at −16, C at +16. Half-correction produces kicks of −8 and +8. But with four columns the least-squares residual is 20, giving RMS 10, below Grade 6’s green-plus-drift threshold. Use a per-gauge impossibility check alongside RMS, or explicitly exempt this script.

5. **Protect the discovery from the universal recipe.** Clutch currently rewards releasing everything, correcting every tick and re-engaging. Give a small clean-settle bonus for releasing only the necessary bank, with no penalty for experimentation. Include an early shared-destination puzzle where opening the wrong bank exposes a cancellation.

6. **Specify a terminating generator.** Reserve the opener plus two subsequent essential settles, exempt slips from Trim 2’s two-needles-out rule, and guarantee a late ordinary knock. Bound retries and fall back to validated machines. Run the bot across all 30 grades, both modes and Help overrides before playtesting.

**The playtest question:** By settle six, does Tim deliberately leave a switch alone because he understands what it would disturb? That would be the strongest evidence we’ve fixed Reverse.