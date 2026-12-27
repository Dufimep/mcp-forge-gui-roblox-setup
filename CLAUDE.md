# Guardian Rising: handover for Claude

Roblox anime-ninja "+1 every second" game, live. Place 99504201291197, universe 10793158529, owned by a Roblox user. Live version when this was written: 42 (update 4.7), 27 Dec 2026. `src/` is the live game's source.

## Start on a new machine

`bash tools/setup/setup.sh` (about 5 minutes; add `blender` for the 3D tools). Then:

- `bash tools/check.sh` compiles everything
- `python3 tools/sim/sim.py export` after every change of the source, then `tools/sim/off.sh <test> [args]` (`touch` = phone screen, `T=` seconds). Tests are in `tools/sim/tests/`; `tools/sim/all.sh` runs all of them (about 22 minutes, in the background)
- `tools/sim/off.sh bot <minutes> <skill> noclient nocode|x <seed>` plays as a newcomer
- `python3 tools/place.py` builds `GuardianRising.rbxl`
- The scratch folder's `lean/g.sh` draws the screens of the new UI example

The 3D models are in `assets/models/models.tar.xz` (one JSON per model, made by `tools/forge/*.py`); setup unpacks them. `tools/forge/pack.py` turns them into `src/ServerStorage/Tools/ModelData.luau`.

## Working with the user

- Writes casual Indonesian, plays and works on an Android phone. Answer in Indonesian, short, plain words, no jargon.
- Big changes: show a picture or video first, build after a yes. Ask separately before publishing, before uploading meshes, pictures or sounds, and before changing product prices.
- Say what was not tested. Never claim something works without a test.
- Keep changes small: the least new code that fully solves the task, reuse what exists.
- Dislikes: looks that feel AI-made or too complex, dark/gold UI, boxy effects, "ting ting" sounds, blurry pictures, icons that are all white.

## Rules of the game

- The server decides all rewards, damage, meters, technique hits, cooldowns and admin actions. Never trust the client: clamp aim points, rate-limit remotes.
- Never overwrite a real save with defaults; protect the owner's save in every Studio test. Saves: `src/ServerScriptService/Server/Services/DataService.luau`.
- Everything original: no names, art or quotes from existing anime or games, in the game, trailer or page. References from the user give a direction only.
- Text in the game is English; other languages come through Roblox's translation (own Indonesian texts exist).
- No fake buttons. No bots, fake visits or bought likes.
- Tuning is in `src/ReplicatedStorage/Shared/Config.luau`; news and gift codes in `Shared/Updates.luau` (guide: `CARA_UPDATE.md`).

## Sending to Studio (RuStudio)

RuStudio is a Studio for Android with its own MCP server. Edit mode only: check `session_info` first and never disturb the user's Play.
`tools/studio/quick.sh <base file> <ModuleNames…>` sends only the named scripts, and only onto the known base; it must end with "same True". Current base: `tools/studio/base_50f.txt` (version 42). `check_live.py live` compares. `go50.py` is the pattern for saving and publishing after a yes.
The senders read `RUSTUDIO_URL` and `RUSTUDIO_TOKEN`; the Roblox Open Cloud key goes to `apis.roblox.com` as `x-api-key`. Keep both as network secrets of the environment, never in this repo or in chat.

## Open work

1. **New look: UI, world and press sounds (example done, waits for the user's yes).** Colourful and painted with a brush: strokes, blots, bright icons, page sweeps; the UI takes its colours and sky from the island. Example: `preview/ui-animasi.mp4` (with sound), `preview/ui-gaya-baru-*.png`, `preview/grafik-sebelum-sesudah.png`. **Not in the game**: `src/` is untouched.
   - UI: `tools/ui48/g/*.luau`, put into a copy of the game (scratch folder `lean/`) by `proto_g.py`; `g.sh` makes the pictures, `reel.sh` + `reelcut.py` the film. Sheets: `assets/sprites/vfx_gicons.png`, `vfx_brushes.png`, `vfx_cuts.png`, `vfx_cel.png` (`brush.py`, `cel.py`).
   - World: `tools/ui48/world.py` patches the copy (less bleaching light, stronger colours, painted plaza `assets/floors/plaza.png`, grass and flowers `w/meadow.py`, sun shafts and leaf shade `w/scenery.luau`). `LEAN=<scratch>/lean bash tools/map.sh out.png <spots>` draws it, `fly.sh` films it. `tools/render/map.html` was set by eye against real screenshots; still only close to the real game.
   - Sounds: `assets/ui_sounds/*.wav`, made by `presses.py` from free (CC0) recordings (`snd/SOURCES.md`): wood, brush, paper. Only measured, never heard by Claude.
   - After a yes: the remaining windows (29 in all), PC layout, hide Roblox's touch controls while a window is open, a lighter version for weak phones, a way to Admin for the owner, one message at a time, the direction of the plaza picture checked in Studio, all tests. Ask before uploading: the sheets, plaza, shade, 2 meshes, 11 sounds.
   - Rejected before: jade cloud, dark metal, thin gold lines, flat dark app look, cream and slate, emoji-like pictures on the fight buttons (sword, shield, fox).
2. **Pacing (proposed, no answer).** Newcomers wait too long: islands 3 / 4 / 5 at about minute 10 / 16 / 26. Trial numbers: `tools/ui48/config-percobaan.diff` (about 5 / 7 / 9 in the simulator).
3. **Choose 1 of 3 powers after each wave (proposed, no answer).** The server rolls, checks and applies; a party must not stall.
4. Page description for 4.5: `assets/page/deskripsi-4.5.txt`, only when asked. Wide release banner `assets/page/rilis_lebar.jpg`: not uploaded, ask.
5. Never seen on a real phone: resetting a player from Admin, 4.7 with real players, a purchase at the new prices, the tutorial's item part, the Indonesian texts.
6. Later: lobby lag, server-wide goals.

## Pitfalls

- Weak tables keyed by Instances get collected in Roblox: keep such values as attributes.
- The tools use fixed folders: `/home/user/guardian-rising` (link to this repo) and the scratch folder named in `tools/setup/setup.sh`.
- Older helpers in `tools/forge`, `tools/trailer` and `tools/rilis` read pictures from the old scratch folder that are not in the repo; expect a small repair. The `blender` option of setup has not been tried on an empty machine.
