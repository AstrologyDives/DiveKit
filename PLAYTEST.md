# Studio playtest checklist

- [ ] In a blank place, all source files sync/import without errors.
- [ ] Demo water, spawn and deck generate; no baseplate blocks the lane.
- [ ] Use the proximity prompt, then release with Space; try touch and gamepad.
- [ ] Test low and high timing values; perfect runs generally go farther.
- [ ] See the distance and session best after each run.
- [ ] Leave charge untouched for eight seconds; character should recover.
- [ ] Reset the character during charge and during a glide.
- [ ] Start a two-player test, including simultaneous attempts.
- [ ] Simulate network lag and widen the timing window if needed.
- [ ] Run the provided math assertions and check Studio Output.

Before production: replace the demo world with your own lane, add animation,
decide how to handle multiplayer collisions, test all devices, and assess
server security and persistence for any actual rewards.
