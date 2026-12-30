# Bonk Bird

The repository, web address and save folder keep the first name, The Bird of Doom and Despair. Do not change `config/name` in `project.godot`: it names the save folder, so players would lose their progress.

A one-button, survivors-style roguelite for phones and browsers. Hold to fly; the bird's weapons fire on their own. Built with Godot 4.8 (Compatibility renderer, 2D only, portrait 720x1280).

## Run it

Open the folder in Godot 4.8 and press F5. Hold Space, W, Up, the left mouse button, or touch to fly.

## How the code is laid out

| Folder | What lives there |
| --- | --- |
| `data/enemies`, `data/upgrades`, `data/stages` | Content as `.tres` files. Add an enemy or upgrade by adding a file and listing it in `scripts/data/catalog.gd`. |
| `scripts/data` | The resource types (`EnemyData`, `UpgradeData`, `StageData`) and the `Catalog`. |
| `scripts/autoload` | Always-loaded systems: `Events` (signals), `RunState` (hearts, XP, upgrades, stats), `Juice` (shake, hitstop, popups), `Platform` (the only code that talks to itch.io or CrazyGames). |
| `scripts/game` | The bird, enemies, pooled bullets, XP gems, wave director, effects, and `main.gd`, which wires it all together. |
| `scripts/ui` | HUD and the level-up cards. |

## Art

- Everything is smooth cartoon art, drawn as code in `tools/cartoon`. `python3 tools/cartoon/build.py [names]` renders the sheets to `assets/cartoon` (needs Node with Playwright). For new sheets, import once, run `python3 tools/cartoon/import_settings.py`, then import again.
- `enemies.py` holds the first map's enemies and bosses, `maps.py` the other three maps, `props.py` effects, obstacles and the first sky, `icons.py` the power-up icons.
- `scripts/autoload/pix.gd` lists every sheet and draws it. `scripts/ui/look.gd` holds the menu colours. The font is Fredoka (`assets/fonts`).

## Dev tools

- `godot --headless --path . --fixed-fps 60 --quit-after 18000 -- --autoplay` plays a run with a test pilot and prints the result.
- Add `--shots /some/folder` (with a display) to save a screenshot every 3 seconds.
- Web build: `godot --headless --path . --export-release "Web" build/web/index.html`.

## Progression

- **Birds** (`scripts/autoload/meta.gd`): GRIT (free), BOOMER, ZIP. Unlock with feathers; each bird has its own POWER / FIRE RATE / MAGNET track (5 levels, small bonuses). Saved to `user://save.cfg`.
- **Weapons**: Rocket Pod, Gravity Well, Beamer (`scripts/game/weapons.gd`), max 3 new weapons per run.
- **Evolutions**: max both listed upgrades and an evolution takes one side of the next gate (Bullet Storm, Doom Hammer, Napalm Pods, Black Hole, Death Ray).
- **Rarity**: each gate side rolls common / rare (x1.5) / legendary (x2).
- Dev flags: `-- --autoplay --bird zip --give black_hole,beamer --boss` (--boss jumps straight to the stage 1 boss).

## Web build size

`templates/web_slim_release.zip` is a custom Godot 4.8 web template (2D only, no physics/3D/unused modules, optimized for size). The export preset uses it, so the page downloads about 5.6 MB of engine instead of about 9.5 MB. Rebuild it with `tools/build_web_template.sh` (settings in `tools/web_template_custom.py`). Note it is built with `deprecated=no`, so use current APIs (e.g. `Image.create_empty`, not `Image.create`).
