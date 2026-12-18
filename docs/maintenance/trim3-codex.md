# Trim 3 — Banks

**The moment to design for:** I switch off Brass. Two needles relax. I adjust the tick that was pulling them out of place, then switch Brass back on. Both needles swing into green together. I knew they would.

## 1. Give the switches a mechanical purpose

A bank is a group of outgoing links from one control. Its switch is a **clutch**.

- **ON:** The control is engaged. Its hidden links are live, and its tick is locked in position.
- **OFF:** The control is released. Its tick can be dragged, its own needle still responds, and its outgoing links contribute nothing.
- Other controls can still move that needle through their own live links.

An ordinary control is always adjustable. Its links are always live.

Initially, one switch owns one control and all its outgoing links. Later, one switch can release two controls together. Banks never share a control or link, but they can pull on the same destination needle.

Start every shift with everything engaged. Keep the wiring and bank membership for all six settles.

## 2. Why the switches matter

With Trim 2’s equation, every switch configuration shares the solution `u = s`. Simply requiring everything on at the end leaves an easy strategy of ignoring the switches completely.

**Locking engaged ticks changes that.** Some knocks cannot be corrected until the player identifies and releases the right bank.

### A three-column example

Green is ±8. Ignore drift for this example.

- A raises A, raises B by 80%, and lowers C by 80%.
- B and C move only themselves.
- Brass controls A.
- Hidden balance is `[20, 0, 0]`. All ticks start at zero.

| Action | A needle | B needle | C needle |
|---|---:|---:|---:|
| Brass on | −20 | −16 | +16 |
| Brass off | −20 | 0 | 0 |
| Lift A by 20 | 0 | 0 | 0 |
| Brass on | 0 | 0 | 0 |

No amount of dragging B or C can fix A while Brass is engaged.

Now imagine the player lifts A by only 10. Re-engaging Brass pulls B down 8 and C up 8. That kick tells them how much error is still hiding in A.

Later, let two banks pull on B in opposite directions. B can look perfect until one bank is released. That's where remembering the wiring pays off.

## 3. Re-engagement is the test

Keep Trim 2’s model.

```js
error = u - s
target[i] = own[i] * error[i] + drift[i]
          + sum(live[j] * link[i][j] * error[j]) // j != i
```

Switching changes targets immediately. Needles follow with their usual inertia. Nothing snaps, and switching never changes a tick or the hidden balance.

Re-engaging a badly adjusted bank can cause strain. Keep the existing ±42 threshold, five seconds to trip and normal recovery. A quick test is safe. A trip restores the last settled ticks with all switches on, retaining the knock.

Only all-on, all-green fills the next lamp. Opening any bank clears its partial fill. Completed lamps stay lit.

## 4. Make switching a way to investigate

On either switch transition:

- Give the released or engaged tick a brief amber pulse.
- Flash every destination gauge in that bank for 220 ms, even if its current contribution is zero.
- Play a mechanical clunk, pitched lower for OFF and higher for ON.

Keep drag flashes at 4 units, then every 8, for live links only. A released tick produces no side-effect flashes.

Trying to drag a locked tick makes its switch pulse. No warning dialog.

The switch becomes a particularly good probe. You can see which needles belong together without disturbing a setting. Their movement reveals the current load. The flash gives away neither sign nor strength.

## 5. Progression

| Grade | Switches | Banks | What changes |
|---|---:|---:|---|
| 1–5 | 0 | 0 | Learn ordinary wiring |
| 6–11 | 1 | 1 | Release one control |
| 12–17 | 2 | 2 | Identify which bank owns the knock |
| 18–23 | 2 | 2 | Require a shared destination |
| 24–27 | 3 | 3 | Three independently adjustable banks |
| 28–30 | 3 | 4 | One switch releases two controls |

Keep at least one ordinary control. Give each bank a permanent identity by switch number. Never randomize what a press does within a shift.

At higher grades, leave some knocks solvable without switching. Recognizing that nothing needs releasing is a learned skill too.

## 6. Phone layout

Use one dedicated row below the gauges, replacing Reverse.

At 300 px usable width, three **96 × 48 px** rockers fit with two 6 px gaps. Center one or two rockers at the same size.

Each rocker shows `1 ON` or `1 OFF`, with a visibly changing lever position. Engaged is warm brass, released is dark with an amber rim. Put a small matching number above each owned column, outside the gauge.

Keep five contiguous 60 px columns, at least 300 px playable height, and exactly two marks per gauge. Test at 360 × 640 with coaching visible.

## 7. First bank shift

Use the worked example with a fourth ordinary column D. Give D a permanent link to C. Start with the same A error.

Three coach lines, triggered by the initial state, first release and first correction respectively:

1. “The first tick is locked. Switch Brass off and watch the other needles.”
2. “Those two were being pulled by the first tick. Lift it into green.”
3. “Switch Brass back on. If they stay green, you've got it.”

Second knock affects D alone. Third affects A again. Leave the remaining settles uncoached.

## 8. Generation and checks

Retain Trim 2’s implemented grade curves, drift, travel, knock sizes, scoring and six-settle structure.

- Select bank owners from controls with outgoing links. Require the first owner to have at least two. Raise the link budget to at least `bankCount + 1`.
- From G18, require two owners to share a destination with opposite signs.
- Retain connectedness, a one-way pair and a skip link. Reject condition number above 6 in **every** switch configuration, at most eight matrices.
- Generate knocks with all switches engaged. Keep the existing ±38 target cap and two-needles-out requirement.
- Require at least three bank-essential settles per shift, including the first. Include one ordinary-control knock and one late single-bank knock.

**Test necessity directly.** Freeze bank-owned ticks at their actual pre-knock positions. Solve the linear feasibility problem for ordinary ticks within ±50, requiring every all-on target without drift to fall within `±(green + driftAmplitude)`. If infeasible, switching is genuinely necessary, even with favorable drift.

For solvability, simulate releasing all banks, moving ticks to `s`, then engaging them together. Reject knocks that trip along that route. At `u = s`, drift alone remains inside green. Resample failed candidates rather than accepting the last attempt.

## 9. Retire Reverse

Remove it entirely. Replace its Help setting with **Banks: by grade / always / never**.

The playtest question is whether, by settle six, Tim can name the switch he needs before touching anything, and predict which needles will move when he puts it back on.