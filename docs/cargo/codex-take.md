# Cargo — The Transfer Lift

**Make Cargo the station where you can actually finish the ship’s work.** I want to come aboard Molly’s Folly, see 37 crates left, work two good shifts, and watch her cast off because I was there. That’s a lovely distinction from the three flying stations. Keep Cargo entirely outside ShipStats.

## 1. The fiction

You’re operating the transfer lift between the dock and the hold. It’s an old piece of machinery that needs a balanced load before its clamps will engage.

- **Logs** are freight cases of different lengths, sliding sideways on rollers. Unsupported cases drop onto the deck below.
- **A full row** is a complete lift load. The clamps bite, the whole row travels away into the painting, and everything above settles.
- **Rising rows** come from the feeder underneath. The next consignment is visible through the grille. Every move admits another row.
- **Gold cases** carry brass destination tags. These are your assigned manifest crates. The ordinary cases are reusable packing frames and ballast belonging to the lift.
- **Kegs** become powered clamps that take the decks immediately above and below with them.
- **Snags** are heavy, locked dollies. They drop and travel with a completed load but won’t slide.

Keep Logjam’s chain rule. A second consecutive dispatch frees the lowest tagged case directly with the overhead grab, a third frees two more. Actually animate the grab fetching them. That makes an otherwise mysterious bonus physically intelligible.

Loading and unloading are the **same puzzle, with the machinery running in opposite directions**. Unload deliveries and goods for sale first, then load supplies and outbound contracts. A shift can cross that boundary. Change the destination plate and reverse the trolley in the room painting. Never interrupt a good board to explain it.

## 2. The manifest

I’d start with these numbers, preserving every existing robot-only dwell.

| Hull | Crates per turnaround | Robot dwell |
|---|---:|---:|
| Hauler | 36 | 15 min |
| Freighter | 45 | 15 min |
| Salvager | 45 | 15 min |
| Tug | 60 | 20 min |
| Barge | 96 | 20 min |
| Miner | 120 | 20 min |

The four hulls without Cargo seats retain their existing dwell. These counts measure handling jobs across both directions, including replenishment. A tug might need forty cases of replacement machinery and stores despite having no commercial hold.

Robots collectively move `manifest size / dwell` crates per second, accumulating fractional progress. They keep working alongside you. **One freed gold case removes exactly one manifest crate.** No grade multiplier, rested penalty or conversion from score.

On Molly, robots move three crates a minute. A hand clearing twelve in ninety seconds saves four minutes. Working continuously at that pace together gets her away in roughly four minutes instead of fifteen.

Replace SHIP’s mocked port refill with actual manifest entries carrying a commodity, quantity and direction. A fuel case might contain four tonnes. Watch the fuel gauge climb as cases arrive. Keep distance-based consumption underway.

Publish departure as an estimate assuming robots finish everything remaining. Each accepted delivery revises it. At zero, cast off immediately, record the actual departure against the voyage, and calculate arrival and subsequent timetables from there. Existing signed-on hands sail with her, vacant flying berths remain joinable underway, and Cargo hands can change posts or ride along. Preserve the distance-based fare.

## 3. One shift

One continuous 8×10 board, three batches of tagged freight. Start at four tags per batch. Completing a batch sweeps away everything above the bottom three rows and feeds the next batch. That little moment of relief is essential.

Finish on the last tag, overflow, 150 seconds, or departure. Partial credit is tags freed divided by assigned tags. Spare is the fraction of shift time remaining on completion. A ship departing underneath you settles the work already done without penalising your rating.

Keep the per-row clock, visible feeder, tap or drag, and half-second **HOLD TO PASS**. Replay seeded fixed steps, slides and passes. Commit validated clears incrementally against the voyage so two hands and the robots can finish together without double counting.

Straight into the lift, brass book for unlocks, declarative trolley and clamp motion above. The chit leads with **12 CRATES MOVED · CASTING OFF 4 MIN SOONER**, then NEXT SHIFT / LEAVE POST.

## 4. Grades

| Grade | Tags per batch | Row clock | Development |
|---|---:|---:|---|
| 1–3 | 4 | 20s | Generous singles, clamps at 2 |
| 4–9 | 4–5 | 19–17s | First locked dolly |
| 10–19 | 5–6 | 17–14s | Keep four rows, more long cases |
| 20–29 | 6–7 | 14–11s | Two dollies, fewer clamps |
| 30–40 | 7–8 | 11–9s | Keep five rows, three dollies, scarce singles |

Interpolate gently through StationSkill’s fractional progression. These are playtest targets.

## 5. Biggest risk

**Accidental chains become accidental economic rewards.** Tim already enjoys the surprise. Preserve that delight, but preview the second dispatch in a softer colour and show which tagged case the grab will take. I want the moment a hand first deliberately passes to bring up a perfect feeder row, watches three loads go, and hears the departure bell.