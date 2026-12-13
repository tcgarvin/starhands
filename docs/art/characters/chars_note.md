# Spacehands crew scale

**Pick B, 12×20 art pixels with an 8×8 head.** The goggles, brows, two eyes and mouth fit above a jacket with a visible closure and belt. At 9×12 the same worker reads mainly through colour and silhouette. At 16×28 the extra space buys a clearer beard and hands, but the pair dominates the pool of light and leaves little space to stage work beside the cabinet.

Use Terraria’s roughly 10×21 art-pixel collision footprint as a proportion check. Starbound’s 43×43 layer frame includes space around the figure. Neither measurement defines our collision box. Keep a separate foot anchor and movement footprint.

## Rooms

The top row uses the original 180×64 workshop. The bottom row aligns the floors of the original and two rough redraws. All views use the same pixel scale.

- B takes 31% of the existing workshop height and 42% of a 48 px deck. Try **180×88** for the workshop and **72 px** for ordinary decks. The figure then takes 23% and 28% respectively. Reserve 17 px for floor and underfloor services, set the bench surface 10–12 px above the floor, and put cabinet controls at chest height. Keep thin highlights and seams at 1 px. Redraw fittings individually and preserve the 180–216 px camera width.
- C takes 44% of the original workshop. Budget 112 px for the workshop and 96 px for ordinary decks. At fixed width allow fewer workstations or widen the camera. Test stacked decks before committing to the extra vertical scrolling.

## Assembly

Use a shared 16×24 transparent cell for B with the 12×20 pose centred horizontally and bottom aligned. Anchor at (8,24) on the bottom edge. The margin allows taller hats and reaching hands. Draw back hair, body, pants, shoes, shirt, head, eyes/brows, facial hair, front hair, then hat or goggles. Let hats select a cropped fringe. For console work split off the near sleeve and hand to draw above the controls.

Store each opaque texel as a material slot and shade index 0/1/2 for shadow, base and light. Reserve transparency separately. Look up the exact Spacehands 40 index in a three-entry table per slot. For example, skin [17,18,19] gives Sienna, Peach, Apricot. Swap to [15,16,17] for Espresso, Chestnut, Sienna. Hair and beard can share [15,16,17] while the jacket uses [10,11,29]. Lock outlines to VOID. Use nearest sampling and cache by appearance and pose.

The custom sheet runs from goggles and flight jacket through a bearded coat, capped overalls, long hair and coat, bald vest, hard-hat apron, ponytail and flight jacket, then swept hair and overalls.

## Motion plan

- Idle 0–1, open eyes for about 2 s then a 100 ms blink with a 1 px upper-body dip. Keep feet planted.
- Walk 2–5, near foot back, near foot passing, near foot forward, far foot passing. Start at 110 ms each with opposing arm swing.
- Console 6–8, reach, press, release. Hold the head steady and move the cuff and hand 1–2 px.
- Sit 9–10, seated and seated blink. Lower the hips 4 px, bend the knees forward and align the seat contact to the chair.

Only idle and walk are illustrated. Run python3 chars.py to rebuild all four PNGs with the standard library.
