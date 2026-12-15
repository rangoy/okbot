# OK-bot i det glemte huset

A browser 3D first-person game made by a parent with their kids (a boy, 8, and a girl, 10). Reply in Norwegian unless the user writes in English.

## Files
- `index.html`: the whole game in one file. Three.js r128 (cdnjs), PeerJS 1.5.4 (jsdelivr) and Google Fonts Lilita One and Nunito. There is no build step.

## Gameplay
- Find green crystals hidden around a house with several floors: basement ("kjeller"), 1st floor ("huset") and 2nd floor ("etasje2"). By default you need 5 crystals, up to 20, split roughly evenly between floors. The last crystal drops when the last scary robot is destroyed for good.
- Scary robots have 3, then 5, then 7 lives (`robotStartLiv` / `robotRunder`). They can't use stairs or pass locked doors.
- Ok-bot is a friendly helper that follows you and glows when danger is near. If a robot hits it 3 times, it turns evil (10 lives, steals your crystals). In multiplayer it never turns evil.
- Hearts: 1–7, default 5. A Christmas tree on the 1st floor has presents (food = +1 heart, a stronger flashlight, or power cans). When presents have been taken, a new one appears every `CFG.gaveTid` seconds (default 180, slider 0–600, 0 = never) until there are `CFG.gaver` again. The host decides and sends `gave` (`gaverOppdater`).
- Upper floors (level 2 and up) have dangerous ghosts that vanish in the flashlight beam (this can be switched off). A friendly crowned ghost, "Spøkelseskongen", lives on the 1st floor.
- End fight (`CFG.bossKamp`, on by default, menu checkbox; off in konkurranse): with all crystals you must find the hidden chest (`BOSS.kiste`, in a dead end or corner, not on the map, glows green once you have them all). Using it (pick-up key) gives the pink boss key and wakes the boss. The boss lives in a basement room behind one pink locked door with ☠ (`bossOppsett` picks a room sealed by a single door, about 24 cells, with no stairs inside). It has `CFG.bossLiv` lives, is bigger and faster, and drops the golden key. Walking into the front door with that key wins. Start and exit are the same spot: `finnInngang` picks the cell nearest S that lies against an OUTER wall (not behind a locked door, not in a doorway or next to stairs). `vedInngang` puts players there with their backs to the wall, and `lagUtgang` puts the front door in that wall. If a map has no room for the chest, door and boss, `bossLag` turns the mode off and the old ending applies. The `#malChip` HUD chip shows the current goal.
- Winning (`vinn` → `gaUt`) takes you outside into the victory world `UTE`, far from the house coordinates (offset 1000,1000): a snowy garden at night with stars, a Milky Way band, the moon, fireworks, falling snow, a snowman, pine trees (InstancedMesh) and the house with lit windows. You can walk around (`uteOppdater`), and Ok-bot dances. Esc/❚❚ (`pause` in state `seier`) shows the win text with «Spill igjen». `reset` calls `forlatUte`. In multiplayer the floor key is `'ute'`, so the players see each other.
- Doors open by themselves when someone is near. Locked doors (`laasteDorer` per floor) need a key of the same color. `velgLaaser()` places keys only on cells you can reach from the floor's entrance with ALL locked doors closed, so a key is never behind its own door.

## Controls
WASD to move, mouse to look (pointer lock), Space to jump, Shift to run. Left click throws a can, right click (or F) picks things up. Keys 1/2/3 choose the can type (red 1 / silver 2 / gold 3 damage). E opens the inventory, R the map (crystals and keys are hidden on it), Esc pauses.
- Touch screens (`TOUCH`, the `#touch` buttons): left thumb is a floating joystick (drag far = run), right thumb drags to look and a short tap throws. Buttons: Kast, Hopp, Plukk, Boks (cycles can type), 🎒 inventory, 🗺 map, ❚❚ pause. Starting a game asks for fullscreen and landscape. Touch mode turns on at the first touch or on a coarse pointer, and graphics then default to «Lav».

## Menu
Map generator (maps stored in localStorage), map size, settings sliders (`INNST`), graphics quality Lav/Middels/Høy with an FPS display, colors for Ok-bot and the robot, and «Slett alt» (two clicks, resets maps and settings).

## Multiplayer (two computers, PeerJS)
- Both modes can be chosen in the menu: samarbeid (co-op) and konkurranse (competition). The host clicks «Lag spill» and gets a 5-character code (peer id `okbot-XXXXX`). The guest enters it and clicks «Bli med».
- The host starts every game for both: a `start` message starts the guest's game at once (`gaInn`), with no click needed. After a game, and from the pause menu, the host has «Nytt spill for begge» and «Tilbake til menyen (for begge)» (`meny` message). The guest waits. A guest that reconnects (for example after a reload) replaces the old connection.
- The host is authoritative: it runs the robots and hit detection, and sends `verden` 20 times a second. The guest sends `pos` and shows the robots as puppets.
- Shared random seed: `reset(fro)`. Messages: start, meny, pos, verden, kast, plukk (krystall/boks/gave/nokkel/kiste/utnokkel), skade, dropp (`hva:'ut'` = the golden key), msg, laasOpp, ut. The boss is the last robot in its floor's `roboter`, so the indices in `verden` match on both machines.
- In samarbeid the map (`drawMap`) shows the other player as an arrow in their color, and cells they have seen are marked on your map too (`markSeen` runs on `andre`'s position in `nettOppdater`). Not in konkurranse.
- It does not work inside the claude.ai artifact view, because the sandbox blocks WebRTC and pointer lock. It does work from a downloaded file or a real website.

## Code notes
- Maps are ASCII grids, with cell size `C`=2 and wall height `H`=3. `#` wall, `.` floor, `S` start, `K` crystal spot, `B` can, `R` robot, `N`/`O` stairs down/up. `T H Y U P L X J` are furniture; the lowercase versions may hide a crystal.
- Code identifiers are in Norwegian (`buildLevel`, `reset`, `update`, `updateRobot`, `dorerOppdater`, `velgLaaser`, `motta`, `nettOppdater`, ...).
- Performance: static meshes are merged per material (`slaaSammen`), materials are shared through `M()` / `MCACHE`, and walls and floors use InstancedMesh. Doors are created after merging because they move.
- Cheat codes for testing: `window.juks` (defined just before `reset();`). The list is printed to the console at load and by `juks.hjelp()`. `JUKS.udodelig` makes `skade` a no-op.
- Testing: run a headless Playwright Chromium with swiftshader. Use a local three.js and inject `window.__t={...}` hooks before `reset();`.

## Deploy
Live at https://okbot.rangoy.com/. Run `./deploy.sh` to upload `index.html`. The site is a static-web-server site on the rangoya.no server (`/srv/hosting/sites/okbot.rangoy.com/docs/`, Caddy config `caddy/sites/okbot.rangoy.com.caddy`); `/srv/hosting/CLAUDE.md` has the hosting conventions. Any static host works too, for example Netlify Drop.
