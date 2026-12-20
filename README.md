# DiveKit
A small original Roblox/Luau starter toolkit for timing-based diving challenges. Hit a timing window, launch into water, glide underwater and record your best forward distance.

**Status:** early prototype. Source files are provided for review and Studio playtesting; not yet verified in a live Roblox place.

## What is included
- Shared timing, quality, launch-speed and glide functions.
- Central configuration module.
- Server-authoritative demo lane and scoring; no client-supplied score or launch power.
- Responsive timing UI with keyboard, touch and gamepad release.
- Studio math test script and playtest checklist.
- Rojo project mapping and manual installation instructions.

## Quick start (Rojo)
Open a **new blank place** in Roblox Studio. Install Rojo from its official project if desired. Serve this directory with `rojo serve`, connect using the Studio plugin, then press Play. The demo creates a new platform, spawn and water lane at the world origin. Do not run the demo in a valuable existing map because it writes terrain.

## Quick start (manual)
1. Create a Folder named `DiveKit` in ReplicatedStorage.
2. Add ModuleScripts named `Config` and `DiveMath` in the folder; paste the corresponding root-level source files.
3. Add a Script in ServerScriptService named `DiveServer` and paste `DiveServer.server.luau`.
4. Add a LocalScript in StarterPlayer > StarterPlayerScripts named `DiveClient` and paste `DiveClient.client.luau`.
5. Start Play. Walk to the platform, use the interaction prompt, and time your release with the green zone.

If using a Baseplate template, remove the large flat baseplate from underneath the demo water lane first. The demo does not remove or clear existing objects or terrain.

## How it works
The server starts an attempt and shares its start time. The client draws the same oscillating timing marker, but the server calculates quality from the time it receives the release request. Better timing makes a higher launch speed. Once the player crosses the demo water surface, the glide controller pushes them forward and toward the target depth, decelerating until the run ends. Scores are integer studs along the lane.

The server temporarily owns the character assembly and validates proximity, phase, release rate, range and timeout. This is a starting point, not a complete production anti-cheat system. Network latency can affect timing, so test and adjust the perfect-window width. Best scores are session-only; no DataStore setup is needed.

## Customize
Edit `Config.luau`: meter period, ideal target and tolerance; launch speed; glide duration; depth; lane dimensions. The fixed demo is oriented along negative Z. If changing the direction or water surface, adapt the demo's terrain layout and lateral-boundary logic as well. Integrate the pure math functions separately into your own movement controller if you already have a map.

## Tests / known limitations
Copy `DiveMath.spec.luau` into a temporary Studio server Script and run Play to check timing/scoring math. It is not automatically synced by Rojo. See [PLAYTEST.md](PLAYTEST.md) for integration checks.
- Uses a scripted glide rather than full free-swimming controls or authored dive animations.
- Demo assumes a flat unobstructed lane; player collisions and terrain can affect results.
- No persistence, shop, NPCs or collection systems. These belong in the consuming game.
- No live Roblox Studio verification has been performed yet.

## Contributions
Issues, documentation improvements, accessibility improvements, additional test coverage and alternative swimming controllers are welcome through this repository. Include a short Studio reproduction for any bug.
