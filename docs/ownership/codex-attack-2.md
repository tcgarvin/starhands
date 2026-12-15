# Round 2 — attack the trade math

**I would keep the trading economy, scrap the profit-sharing rule, and change how labor earns its keep.** The model demonstrates that trading can support ownership. It doesn't yet demonstrate a sustainable multiplayer economy.

## 1. Offline ownership is a money printer

A 7,500 CR Dray earns the following unattended returns in `trade_results.txt`.

| Scenario | CR/day | Payback |
|---|---:|---:|
| Solo, 60-day average | 466 | 16 days |
| 20 ships, days 71–80 | 1,112 | 7 days |
| Half the fleet leaves | 1,287 | 6 days |
| 100 ships, days 91–100 | 496 | 15 days |

Those are extraordinary returns for an asset with free parking, no depreciation and insured losses. Reinvestment compounds until congestion intervenes. When players quit, incumbents get richer.

There's also **unlimited working capital**. Brassmoor parts have a modeled norm of 846 CR. A full hold costs 25,387 CR, over three times the ship. The model never requires the owner to finance it.

**Change:** Target 50–100 CR/day unattended, a 75–150 day payback. Start testing a flat 3% owner share of robot surplus, remove the shift multiplier, and explicitly provide secured cargo financing against booked sales. Track total currency issued and destroyed, including ship purchases. Neither towns nor the Guild currently have budgets.

## 2. A shift can absolutely lose money

At 11.5 CR/minute, a rested shift must save **339 seconds** to cover 65 CR. A tired one needs **204 seconds**.

Using `ship_stats.gd` with the proposed 600-second half-life, these are optimistic long-flight limits for grade-one clears without spare bonuses.

| Shift | Maximum saving | Value | Pay |
|---|---:|---:|---:|
| Rested Helm | 464 s | 89 | 65 |
| Rested Electrical | 397 s | 76 | 65 |
| Tired Electrical | 199 s | 38 | 39 |
| Rested Electrical, two seats | 199 s | 38 | 65 |
| Already saturated seat | 0 s | 0 | 65 |

Late shifts lose additional value. Cargo currently contributes zero speed. A zero-progress panel can earn 20 CR under `shift_rules.gd`.

The Python model simply subtracts 440 seconds per shift until its flight cap. It doesn't simulate seats, decay, performance, fatigue or arrival timing. Its settlement doesn't deduct wages internally either. The reported average worth cannot establish marginal profitability.

**Change:** Give each paid shift a reserved piece of useful work. Quote pay before play, capped at 80% of conservative incremental savings. Keep 65/39 where justified. Stop offering paid speed work when saturated or near arrival. Give Cargo measurable handling-time savings. No minimum cash for zero contribution.

## 3. The captain's fee rewards gaming

On a 2,000 CR robot surplus, one qualifying shift unlocks another 200 CR regardless of usefulness. Eight shifts eliminate the fee entirely.

- Park indefinitely and precharge seats, since docked boosts never decay.
- Swap hands or rotate rested alts to harvest qualifying shifts.
- Work your own ship and recover the wage internally while unlocking the fee reduction.
- Concentrate shifts on lucrative trips. If voyage boundaries become selectable, isolate profitable legs from insured losses and reset eligibility.

The current fixed round-trip model prevents arbitrary splitting, but never tests these behaviors.

**Change:** Delete the ten-point lift. Settle one immutable booked round trip. Pay for actual useful work once, against a ship-level budget that survives hand swaps. Owner-operated work receives the same economic benefit without a second wage credit. Free standby earns nothing and accepts no work until booked.

## 4. Growth is partly real and heavily manufactured

The ingredient loop is genuine. Expensive parts stimulate production and ore purchases. But the model also replaces town consumption with a new basket, starts at 2.5× capacity, and lets demand compound whenever goods are cheap.

At maximum growth, capacity doubles every seven days. Expansion also raises target inventory, making unchanged stock look scarcer and stimulating further expansion. There's no investment cost. Works can expand despite missing inputs.

With growth disabled, 100 ships spend **98% of their time idle**. Growth carries almost the entire result.

**Change:** Gate expansion on actual sales, input fulfillment and utilization above 80% over seven days. Test +3%/−2% daily limits, with inventory targets based on realized throughput. Measure fulfilled consumption and stockouts alongside theoretical capacity.

## 5. Solo and mass adoption need separate tests

The solo ship always starts Brassmoor–Kettle. Two seeds barely test route selection. The captain's 4% hourly switch chance implies 25 hours of waiting on average. An attentive player can outperform that easily.

I ran 1,000 ships after the model's 60-day warmup. Over three days, **868 completed no round trip**, standby averaged 97.7%, and settled earnings averaged 3.24 CR/ship/day.

Test every solo starting lane, instant intelligent rerouting, and 1,000-ship arrivals. Allocate scarce bookings fairly. If necessary, introduce additional regional markets as population grows.

## 6. The phone game needs three numbers

Show **expected owner profit, departure time, and available paid shifts**. Hide cost-plus norms, smoothing, captain percentages, fuel drift and booking arithmetic. Lock operating costs alongside cargo prices so the quoted profit means something.

## What I'd keep exactly as it is

- Pure trading income, with no mail subsidy or world-paid player-ship wages.
- Free standby.
- Booking both legs before departure.
- Walking the stock curves and counting inbound cargo.
- Cost-plus regional norms as the starting price structure.
- Robots keeping ships moving without human attendance.
- The owner retaining the full value of time saved by hands before wages.