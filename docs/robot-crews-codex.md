## 1. Holes in the model

- **Robot takeover needs separating from station output.** A hand leaving should return control to the robot immediately, while their good work continues to decay. Otherwise teleporting away destroys the value of a shift.
- **Seats need identities.** `world.gd` already gives Hearthstone two Electrical seats. Does each get independent output? I'd average seats within a station type, then apply stat weights. Otherwise adding a second electrician accidentally changes the ship's engineering balance.
- **Electrical is the only playable station.** Under the draft, Molly's Folly currently tops out at 3.7×. I'd normalize over playable stations during development so we can actually test the full speed range.
- **Dockside incentives are backwards.** `best_work()` favors the longest remaining dwell, and dockside pays 1.3×. A shift completed 15 minutes before departure retains only 12.5% of its boost. Freeze dockside charge until departure.
- **Fare-by-distance rewards passengers.** That's fine for an idler, but an inactive passenger occupying the only Electrical seat can prevent everyone else from helping. Separate passage entitlement from active station occupancy.

## 2. Tuning risks

**The draft achieves 10× mathematically, but probably never in play.**

Using `shift_rules.gd`'s implied two-minute shift cadence, five-minute half-life and 0.13 gain, sustained output looks like this (holding restedness constant):

| Hand | Average output | Immediately after shift |
|---|---:|---:|
| Grade 1, rested, clear | 57% | 64% |
| Grade 1, tired, clear | 33% | 37% |
| Grade 6, rested, maximum spare bonus | 89% | 100% |

Even the last case averages 8.9× with identical hands everywhere. Restedness starts declining after roughly five shifts, before steady state.

- **Cadence dominates quality.** A mediocre 60-second clear beats an excellent 120-second clear. Measure real completion distributions by grade before locking gain. Watch for deliberately fast partial submissions.
- **Half-life controls both persistence and sustained power.** Doubling it roughly doubles uncapped sustained boost. Derive gain from a target sustained output and expected cadence.
- **Define 10× as a sustained crew benchmark.** Give peak speed some headroom. Tune robot crossing time independently. At today's leg durations, Paper Dart at 10× crosses in one minute, shorter than a typical shift and below `MIN_JOIN_LEFT`.

## 3. Simpler alternatives worth considering

I'd keep additive decay, but express each station as **human boost from 0 to 1**, with robots providing baseline propulsion separately.

`speed = robot_speed × (1 + boost_range × weighted_boost)`

That decouples robot speed, maximum multiplier and station tuning.

Also prototype **linear decay**. It's easier to explain, reaches exactly zero, and makes offline catch-up straightforward. Exponential decay is worth keeping only if its long tail feels better.

## 4. MMO/server pitfalls

- `World.ship_at()`, `voyage_times()`, port traffic, offers and settlement all assume immutable schedules. Make one authoritative voyage record serve every caller. Persist actual arrivals.
- **Don't step the curve.** Exponential speed integrates exactly between events. Store distance traveled, timestamp and station outputs. Solve remaining arrival time numerically. Snapshot tuning parameters per voyage so balance patches don't rewrite history.
- Bind shifts to voyage and seat at start. Serialize submissions, deduplicate retries and validate elapsed time server-side. `submit_shift()` currently trusts client duration and can log against the player's current ship.
- If another hand causes arrival mid-puzzle, honor the player's shift pay and progression. Never retroactively move an arrived ship.
- Record boarding distance for partial fares. Avoid rounding exploits from repeated teleporting.

## 5. What the chit should show

**Lead with the shared accomplishment**, above personal rewards.

> **YOU BROUGHT HER IN ~2 MIN SOONER**  
> Electrical 12% → 25%  
> Ship speed 1.3× → 1.7×  
> Kettle Reach ETA 14 min

Compare ETAs immediately before and after submission, assuming no further work. Label it an estimate. Show actual capped gains. The draft's 12% → 71% example is impossible under its proposed grade-1 gain.

For dockside, show projected departure speed. At saturation, explicitly acknowledge that the station is running at capacity. Never make a successful puzzle look like a failed contribution.