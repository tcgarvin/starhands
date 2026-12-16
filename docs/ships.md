# Ship models

14 Dec 2026. Tim: every base ship type has its own art, and nothing on the SHIP tab is mocked. Ships are
grouped in **families** that share a design sensibility; each **model** in a family has its own
hand-drawn hull (Astra, `docs/ship-art-protocol.md`). Data: `ShipInfo.MODELS` (game/core/ship_info.gd);
a ship's `hull` in `World.SHIPS` names her model.

## The Foundry family (Brassmoor's yards)

Riveted orange-brass hulls with swollen curves, a white trim stripe, green enamel engine housings over
bare iron drive gear, round portholes, a raised bridge cabin with raked warm glass, and a tail aerial
with a red wind sock. Unarmed, maintained rather than replaced. The family shares its DECK room
paintings (`art/ships/dray/deck_*`): a Courser's galley is the same kind of room as a Dray's.

| Model | Role | Art | Manifest | Bonus (live) |
|---|---|---|---|---|
| **Dray** | light freighter, the patient workhorse (was "Foundry tug") | `ships/dray/`, 144 long | 60 crates | Cargo shifts pay x1.20 |
| **Courser** | fast packet: post, parcels and a few crates; always leaving | `ships/courser/`, 112 long | 30 crates | Helm shifts pay x1.20 |
| **Cob** | ore tender: a grapple at the bow, a hopper on the roof; comes home scuffed | `ships/cob/`, 136 long | 20 crates (10 of ore home) | Mining shifts pay x1.20 |

Names (Tim asked for a cooler name than "light freighter"; Astra agreed): a dray hauls goods from the
docks, a courser is a swift horse. Later Foundry models keep the working-horse naming.

A cob is a short, stout horse (Astra's pick to keep). The Cob's Mining seats are worked from the
ore hold under the hopper. The miners Little Ember and Moth are Cobs (`docs/mining/README.md`).

The fleet: one Courser and one Dray per lane. Coursers: Molly's Folly, Thimble, Paper Dart, Grey Tern, Lantern.
Drays: Hearthstone, Magpie, Long Auger, Slow Wick, Bucket of Bolts. Pace, fare, pay rate and seats stay
per ship (her age and her owner), the model sets art, hold, economy size and the bonus.

## What the SHIP tab shows (all real)
- Plate: her name, "Foundry Dray · light freighter".
- Papers: owner, robot captain (the captain's tag, also on NAV's orders), home port, seats.
- Hold: this voyage's freight from the economy (or what she's unloading), against her hold.
- Bonuses: what her owner pays (`pay`, 14 to 22 CR for a good rested grade 1 shift) and her model's station bonus, which multiplies it
  (`ShipInfo.pay_rate`), in the station sheet's estimate and in settlement.
- Removed 14 Dec: flags (not a thing for now), registry marks, fuel/rations/spares/passenger stores.

## Adding a model
Astra draws top, side, front, rear, plan, plan_bridge, nav, far (and the motion layers); export the
`preview/*_1x.png` files to `game/art/ships/<model>/`; add a `MODELS` entry with its corridor (room
order, aft to fore, a subset of the family's room paintings) and plan spots from Astra's notes.
`test_ship_info.gd` checks every ship's model has its art and every corridor room has a painting.
