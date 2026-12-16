# v1 validation

The Xogot editor and xo CLI were used to assemble and run the saved scenes. The Web preset uses single-threaded WebAssembly. Serve the entire export directory together.

- Tested both routes with repeated timed jumps, pickups, increasing speed and a bounded six-world pool.
- Tested travel to all three shops, the plaza and dock. Deck limits and building footprints constrain walking. Decorative props are passable.
- Tested all four purchases, insufficient funds, relocation, hull changes, launch, engine shutoff, discovery and docking.
- Tested lighting adjustment and reset. See evidence for pilot pose, sky, HUD, surface contrast, builder and camera framing.
- Xogot reported resource UID fallback warnings in the active session. The scene paths resolved. Physical mobile devices and recording performance under OBS were not tested.

## Same-version playtest

The individual Skipper, Comet, Kestrel and Eclipse scenes preview exhaust in the editor. Starship controls emission in play. Showroom contains the shop deck, fixtures, models and lights. Shop controls walk-up previews. The runway is an instance of Skybridge in main.

Verified all three shop entrances, preview selection and purchases, automatic travel across Iris, a missed jump and the return crossing. Verified the Opaline and Tethys discoveries, cinematic skip and docking.
