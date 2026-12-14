All seven Foundry tug rooms are animated, with **20 hand-drawn props** and no new game code.

- Engine coils, pressure gauge and drifting stars respond to flight.
- Galley steam, reading lamps and small equipment details bring the quieter rooms to life.
- Engine, hall and helm alarm lamps pulse together on the shared `alert` clock.
- The live helm scope remains untouched.

All seven atlases built cleanly. Godot verified the state changes and alert synchronization. Each room has its own `astra_out.md`.

[Watch the 18-second motion preview](docs/art/motion/foundry_tug.gif) — docked, underway, then red alert. The preview uses the actual motion timings, without crew or the live scope overlay.