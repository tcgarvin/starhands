# Trim: banks brief (18 Dec 2026)

Tim has played Trim 2 (proto/trim2.html, spec in trim2-spec.md). His feedback on the Reverse button, verbatim:

> For trim, I wonder if the buttons could do something slightly different. Instead of just reversing the effect, I wonder if they could enable or disable a random set, a random bank. Or even a set of banks. There's almost a second layer of the game where you need them all to be on and in the right spot. And while they're off, the side effects that happen don't apply to them, perhaps. I'm not completely sure, but just reversing the effect doesn't seem very interesting, especially because the puzzles seem to be solvable regardless of the effect.

Read his diagnosis carefully: Reverse is uninteresting because the player can steer every needle home without ever caring what the button does. A button only matters if the win condition or the path to it depends on it.

## His idea, as we read it
- Buttons (switches) enable or disable a **bank**: a set of hidden links in the wiring map. Maybe one switch controls several banks, or banks overlap.
- While a bank is off, its links do nothing: moving a tick no longer drags those other needles. Off is a way to isolate.
- The machine is only trimmed when **every switch is on and every needle is green**. That is a second layer: you can't just leave things off.
- He's unsure of the details. You are free to bend it, as long as the switches become something the solve has to reason about.

## What to keep from Trim 2
Hidden wiring learned by wiggling, the flash reveal, two marks per column (needle + thin tick), drift and the real-time feel, phone width (360 px, max 5 columns), no round timer, safe experimentation. The fun is discovering how the machine is wired.

## Questions to answer
1. Exactly what is a bank and what does a switch do? (Links grouped how? Are a control's own response ever in a bank? Do switches toggle one bank or several? Do banks overlap?)
2. Why must the player use the switches rather than ignore them? Is "all on at the end" enough, or does the solve need off-states on the way (e.g. some targets unreachable or strain-tripping with everything on, so you trim in stages)? Show a small worked example where the switches are necessary and satisfying.
3. What happens to needles when a bank flips back on? (Targets jump by the links' contribution: that's a knock you cause yourself. Is that the puzzle? Can it strain/trip?)
4. Does the reveal change? Does flipping a switch flash the gauges its bank touches? Can a switch be the main discovery tool?
5. How does it grow over grades: when do switches appear, how many, how many banks, any "set of banks" layering?
6. Phone layout: where do 1-3 switches go at 360 px without crowding 5 columns?
7. What should the first scripted shift with switches teach, in three coach lines?
8. Numbers and generation rules the builder can implement directly (including any solvability checks).
9. Should Reverse stay as a Help toggle, or go entirely?

Aim for the fun first. Be concrete. Under 1,200 words. Write markdown.
