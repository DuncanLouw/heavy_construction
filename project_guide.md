# Heavy Construction: project guide

A 3D building game in Godot where gravity comes from what you build. You start on a tiny planet and keep building until the construction itself is a planet or a spaceship.

**Plan:** one small step at a time. First a flat world with normal gravity, then a round planet, then layers with their own gravity.

**About this guide:** this is my reference for the project: setup, conventions, 3D basics, the design, decisions and progress. I read it to pick up where I left off. Claude keeps it up to date, so it stays complete and consistent. Notes for AI assistants are in the last section.

---

## Setup

|               |                                                                                         |
| ------------- | --------------------------------------------------------------------------------------- |
| Engine        | Godot 4.7, **Compatibility** renderer (runs on weaker hardware; can be changed later)   |
| Language      | GDScript                                                                                |
| 3D physics    | Jolt Physics                                                                            |
| Window        | Stretch mode `canvas_items` / `expand`                                                  |
| Art           | None yet: only simple shapes (cubes, beams, platforms)                                  |

---

## Folders

```
heavy_construction/
├── README.md            ← the repo's front page on GitHub
├── LICENSE.md           ← Prosperity Public License 3.0.0
├── PERMISSIONS.md       ← what I allow on top of the license
├── project_guide.md     ← this file
├── main.tscn            ← the main scene
├── scenes/              ← other scenes, such as the player
├── scripts/             ← all .gd scripts
└── debug/               ← test scenes and scripts, kept apart from the game (planned)
```

---

## Naming conventions

Godot's official style, the same as in my chess project.

| What                                                  | Style                                 | Example                            |
| ----------------------------------------------------- | ------------------------------------- | ---------------------------------- |
| Files and folders                                     | snake_case, all lowercase             | `player.gd`, `main.tscn`           |
| Nodes in the scene tree                               | PascalCase                            | `Platform`, `Player`               |
| `class_name`                                          | PascalCase                            | `class_name Player`                |
| Variables and functions                               | snake_case                            | `move_speed`, `get_gravity_at()`   |
| Constants                                             | CONSTANT_CASE                         | `JUMP_VELOCITY`                    |
| Enums                                                 | PascalCase name, CONSTANT_CASE values | `enum Shape { CUBE, BEAM }`        |
| Signals                                               | snake_case, past tense                | `piece_placed`                     |
| Private (only used inside its own script)             | starts with `_`                       | `_is_falling`                      |

- **Rename and move files inside Godot's FileSystem dock**, not Windows Explorer, so references update.
- A script and its scene share a name: `player.gd` + `player.tscn`, root node `Player`.
- Indent with tabs (Godot's default). Write `not`, `and`, `or`.

---

## 3D basics

**Directions and sizes**

- 1 unit = 1 metre. Build at real sizes, because Godot's physics is tuned for that.
- **X** (red) is left/right, **Y** (green) is up/down, **Z** (blue) is front/back. "Forward" is **minus Z**.
- In 2D, Y points down. In 3D, **Y points up**.

**Anything solid has three parts**

| Part        | Node                                                         | What it does                        |
| ----------- | ------------------------------------------------------------ | ----------------------------------- |
| The body    | `StaticBody3D` (doesn't move), `CharacterBody3D` (player), `RigidBody3D` (physics moves it) | How it behaves |
| The look    | `MeshInstance3D`                                             | What you see. It isn't solid        |
| The shape   | `CollisionShape3D`                                           | What you bump into. It's invisible  |

- Change sizes on the mesh and the shape (their **Size**), not with the node's Scale.
- A `SpringArm3D` is like a selfie stick for the camera: it sweeps the camera's shape backwards from its own position, and if something is in the way, it puts the camera just in front of it, so the camera never ends up inside a wall. It positions the camera itself, so you set its **Spring Length** instead of moving the camera.
- A `Marker3D` is an empty point that only shows up in the editor, for marking places like spawn points.
- Menus go on a `CanvasLayer`, which draws 2D on top of the 3D view. `get_tree().paused = true` stops physics and every node whose **Process Mode** (under **Node → Process**) isn't set to keep running.
- **Signals: "call down, signal up".** A parent calls functions on its children (the pause menu calls `show()` on the settings). A child sends a signal to say something happened (the settings emit `closed`), and whoever uses it decides what to do. `emit()` only does something if a function is connected to the signal.
- `get_viewport().set_input_as_handled()` uses up an input event, so nodes further up the tree don't get it too. Children get `_unhandled_input` before their parents.
- Multiplying two `Vector3`s multiplies each part separately: `Vector3(1, -1, 1) * v` flips only the Y part.
- A 3D scene also needs a `Camera3D` and a light, or you see nothing when you run it. The light and sky in the editor are only a preview until you add them to the scene.

**Simple shapes**

- `MeshInstance3D` has ready-made meshes: box, sphere, cylinder, capsule, plane and more.
- `CSGBox3D` and the other CSG nodes are quick for trying things out: one node with the look and (with **Use Collision**) the solid shape, and they can cut holes in each other. Godot's docs say they're only meant for prototyping, because they cost a lot of CPU time. Building pieces in the game should use the three parts above.

**Moving around in the 3D editor**

- Hold the **right mouse button** to look around, and fly with **W A S D** (**E** up, **Q** down).
- Hold the **middle mouse button** to turn around the centre of the view.
- **F** centres the view on the selected node.

**Gravity**

- Gravity is an acceleration: 9.8 metres per second, every second (m/s²). It's 1 g, and it's Godot's default.
- A body's `get_gravity()` returns the gravity at that body as a direction and strength. Using it instead of a fixed "down" means the player's code can stay mostly the same when gravity changes later.

**Turning the player with gravity (for the round planet, later)**

- Turn the player a little each frame, so its up points away from gravity, and set `up_direction` to match, or `is_on_floor()` won't work.
- The basic movement template assumes up is always world Y (`velocity.y`, `velocity.x`, `velocity.z`). On a planet, velocity has to be split into a part along "up" and a part along the ground.
- Avoid functions that take a fixed `Vector3.UP`, such as `look_at()` without its up argument.
- A sudden flip (gravity reversing under a platform) needs a chosen way to turn, such as rolling forward. A design question for later.

**Godot's physics or my own?** (decided 20 Dec)

| Part                          | Who does it | Why |
| ----------------------------- | ----------- | --- |
| Gravity (strength, direction) | Mine, later | Godot only has the same gravity everywhere, or gravity towards one point. It can't work out layers with gaps |
| Player movement               | Mine        | `CharacterBody3D` only moves how my script tells it to |
| Collisions                    | Godot (Jolt) | Finding contacts, sliding, stacking and friction in 3D is a big project of its own |

- Loose objects (`RigidBody3D`) can use my gravity too: switch Godot's off with `gravity_scale = 0` and add mine.
- For a plain round planet, Godot's point gravity and mine should give the same answer, so it's a good test for my function.

---

## Design

### The idea

- Start on a tiny planet, run out of space, build up, and keep going until the construction is a planet or a spaceship.
- The joy of building is the motivation for now. More ideas can come with space travel.
- How the player customizes their planet is a core feature. Lopsided gravity is a feature, not a bug.

### Words

- **Core:** the small starter planet in the middle.
- **Layer:** a round shell wrapped around the core.
- **Height:** distance from the middle of the core. Not from the centre of gravity, because that moves when a build is lopsided.
- **Dense material:** the made-up material that has gravity. It's about 90,000 times denser than steel, so normal materials need no gravity calculation.

### How gravity works

- **Real physics in the main game.** Other rules (such as gravity that fades faster) are only for debugging and experiments.
- **A complete, even layer doesn't pull on anything inside it** (the shell theorem). The close part is strong but small, the far part weak but huge, and they cancel out.
- **A layer with gaps does pull.** That's how players can get upside-down floors.
- **Cutting a repeating pattern into a layer** makes the ceiling pull only when you're near it. The effect reaches roughly as far as one square of the pattern is wide.

### Building

- **Layers** for building big: one section is built, and a tool repeats it around the whole layer.
- **Custom building** for anything else.
- **Layers are stretched cubes:** six square grids, like an inflated cube. Squares near the eight corners come out a bit squashed.

### Calculating gravity fast

- Everything belongs to one **container** (each object, room and container stores its container's id). Containers hold smaller containers.
- Each container stores its total mass, its centre of mass and its size.
- **Far away, a container counts as one point.** Closer than twice its own width, it's opened and its contents are used instead.
- Containers split into 8, meeting at a corner, so there are 7 others around the one you're in (27 would mean 26).
- Adding or removing something only updates the containers it's in.
- A **debug button** recalculates everything from scratch. If the result differs, one of the "adding part" functions has a bug.
- All gravity goes through one function, so it can be replaced or made faster later without changing the rest of the game.

---

## Status

- [x] Project created: Godot 4.7, Compatibility renderer, Git repository with a first commit (19 Dec 2026).
- [x] License, permissions, README and this guide (19 Dec, written by Claude).
- **First playable: a flat world**
  - [x] 1. A platform with light, sky and a camera that stays still (19 Dec)
    - [x] Changed `Main` from Node2D to Node3D (20 Dec)
    - [x] Set the platform's size on its mesh instead of scaling the node (20 Dec)
  - [x] 2. A player that falls, lands, walks and jumps with 1 g everywhere (21 Dec)
    - `scenes/player.tscn` (CharacterBody3D, capsule, origin at its feet) and `scripts/player.gd` (Godot's basic movement template), WASD + Space in the Input Map, a few CSG cubes to jump on
    - [x] Go back to the start after falling off the edge (21 Dec, my own solution: `main.gd` checks the player's height and resets its position and velocity)
    - [x] Start and respawn at a `Marker3D` called `SpawnPoint` (21 Dec)
  - [x] 3. A camera that follows the player (21 Dec)
    - [x] First version: `Camera3D` as a child of the player (21 Dec)
    - [x] Turn the camera with the mouse (21 Dec): `CameraYaw` → `CameraPitch` → `SpringArm3D` → `Camera3D` inside `player.tscn`; WASD moves relative to the camera
  - [x] Pause menu (22 Dec): an `escape` input action (Esc) pauses and frees the mouse; `scenes/pause_menu.tscn` is a CanvasLayer with Process Mode **Always**, and Continue and Quit are connected straight to `resume()` and `quit()`
  - [x] Settings (22 Dec): sliders for mouse sensitivity and camera tilt limit, saved between runs. Esc in the settings goes back to the pause menu (my design) and uses up the key press, so the game doesn't resume too.
    - `scenes/settings_menu.tscn` with a Control root (not its own CanvasLayer), placed inside the pause menu, so a main menu can reuse it later. It sends a `closed` signal instead of knowing who opened it.
    - `GameSettings` autoload (`scripts/game_settings.gd`) holds the values and saves them with a ConfigFile to `user://settings.cfg` (on Windows: `%APPDATA%\Godot\app_userdata\heavy_construction\`).
    - Sensitivity 1.0 = 0.002 radians per mouse movement, the value that felt right for me.
    - A **Save** button saves (23 Dec, my change); Back no longer saves.
    - [ ] Settings only change when Save is pressed (my idea, 23 Dec): the sliders hold the unsaved values, `open()` refreshes them each time the menu opens, and Back just closes. A "save before leaving?" pop-up maybe later.
    - Plan: the camera is a child of the player and only uses rotations relative to the player, so it tilts along with the player when gravity changes direction later
  - [x] Movement options (23 Dec): `has_air_control` switches between control in the air (true, the old movement) and keeping your momentum (false). `is_jetpack_active` flies where the camera points (looking far enough down flies backwards, on purpose) and hovers when no key is held; holding jump flies up. Holding jump also jumps again each time you land. Both are `@export` for now.
    - [ ] Air control as a setting (a CheckBox, saved in `GameSettings`)
    - [ ] A key to switch the jetpack on and off
- **Then**
  - [ ] 4. A round planet, 100 m wide, that you can walk all the way around
    - Turn the player towards the new "up" gradually, at a maximum number of degrees per second (a setting), instead of snapping, which would be disorienting where gravity swaps (my idea, 23 Dec). Maybe don't turn at all when gravity is very weak, because its direction jumps around there.
    - Exactly opposite gravity (a full flip) just picks a way to turn (my idea, 23 Dec). The code has to choose a fixed turning axis then, such as the player's sideways axis, because the usual way of finding one gives a zero-length axis.
    - Copy the spawn marker's rotation too, so the player starts upright on the curved surface. Falling off becomes "too far from the centre".
  - [ ] 5. One layer you can adjust, our own gravity function, and arrows that show gravity
  - [ ] 6. The repeating pattern tool with cut-outs
  - [ ] 7. Gravity containers and the debug recalculation button
  - [ ] 8. Custom building
- **Later:** space travel, air, hexagon layers as an idea

---

## Publishing (GitHub)

- **Repo = the `heavy_construction` folder** (the one with `project.godot`). Public.
- **Commits:** start with a verb (Add, Fix, Move, Rename, Remove, Update), keep the summary around 50 characters, one change per commit. Say in the description who wrote what.
- **Before every commit:** save the scene in Godot (Ctrl+S), or the change isn't in the file yet.
- **Forgot something in the last commit?** If it isn't pushed yet, use GitHub Desktop → History → right-click the newest commit → Amend commit.
- **Before every push:** check the file list. Anything pushed stays in the history, even if it's deleted later.
- **Commit** `.import` and `.uid` files (Godot needs them). `.godot/` is ignored.
- **License: Prosperity Public License 3.0.0,** the same as chess, with commercial licences by agreement. It can't be taken back for versions that are already public, but I own the game and can still sell any version.
- The extra permissions are in their own file, so they travel with the license. The license text itself stays unchanged.
- It's "source-available", not "open source".
- **Assets and other people's code:** nothing marked noncommercial, and code only under a permissive license such as MIT. Otherwise I couldn't sell a commercial licence that includes it. Add a `CREDITS.md` when there's something to credit.

---

## Decisions

- **Name: Heavy Construction** (19 Dec): a real term, a pun on the dense material, and not limited to planets.
- **Godot and GDScript first** (19 Dec). If the gravity calculation gets too slow, only that part moves to C++ or C#.
- **Start with a flat platform and 1 g everywhere** (19 Dec), before the round planet, because this is my first 3D game.
- **Only simple shapes for now** (19 Dec), no outside assets.
- **Start with all of Godot's physics, then swap out only the gravity** (20 Dec). Collisions stay Godot's, unless they turn out not to be good enough.
- **The player's origin is at its feet** (20 Dec): its mesh and collision shape sit 1 m above it. On a round planet, the player turns around its feet, so they stay on the ground, and putting it on a surface only means setting its position to that point.
- **Public repository from the start** (19 Dec).
- **Camera tilt limit 100°, not below 90°** (22 Dec): you can look a bit past straight down or up, to see things from more angles. It works because yaw and pitch are separate nodes. The view only starts to look upside down past about 140°.
- **Air control is a choice** (23 Dec, replaces "no moving in the air" from 22 Dec): keeping only your momentum in the air turned out hard to control, so players can choose between momentum and control. A jetpack adds flying on top of either.
- **A pause menu with settings before more gameplay** (21 Dec): mouse sensitivity needs to be adjustable, because it depends on the mouse's DPI.

## Open questions

- If the game is sold later: is the newest version free somewhere too, or only older versions?
- Should the license files also say that players own what they build?
- What pushes the player to keep growing, besides the joy of building?
- Should players get a "show gravity" view?

---

## For AI assistants

- I'm still fairly new to Godot, and this is my first 3D game. Explain 3D ideas when they first come up.
- **How we work on code:** you may write code here, but first say what you want to write and make sure I agree, or put it in a test script in `debug/` and tell me what to look for. For "how does Godot do X", give me the code and say exactly which file and where. **Stop and let me try** when a part needs real problem solving. When reviewing, tell me _why_, not just what.
- **Keep the documentation up to date without asking:** README.md, LICENSE.md, PERMISSIONS.md and this guide. Ask me when something is unclear.
- Keep each step small and testable: run the game (F5), see that it works, then commit. Give me a summary and description for each commit.
- Make scene changes in the Godot editor, not by editing the `.tscn` text.
- Ignore `.godot/` (Godot's cache).
