# IDLProject

![Godot Engine](https://img.shields.io/badge/Godot-4.7.2-478CBF?style=flat-square&logo=godot-engine&logoColor=white)
![Language](https://img.shields.io/badge/Language-GDScript-355570?style=flat-square&logo=godot-engine&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)

A 2D pixel-art platformer built with **Godot 4.7.2** and **GDScript** (repository: `pixelbounce2d`). Move across a tile-based level with double-jumping, tweened moving platforms, animated sprites, and a quick-restart overlay when leaving the screen.

---

## Features

- **Double-Jump Movement (`scripts/player.gd`):** `CharacterBody2D` controller with `SPEED = 400.0`, `JUMP_VELOCITY = -800.0`, `DOUBLE_JUMP_VELOCITY = -700.0`, `MAX_JUMPS = 2`, and 2D gravity set to `3000.0`.
- **Animated Sprite & Audio (`scenes/player.tscn`):** `AnimatedSprite2D` configured with `idle`, `run`, `jump`, `double_jump`, and `hit` animations (`Pink Man` 32x32 sheets), horizontal facing flip (`flip_h`), and a jump sound effect (`assets/sounds/jump.wav`).
- **Follow Camera:** `Camera2D` with position smoothing (`position_smoothing_speed = 7.0`), drag enabled on both axes, and level boundaries (`0, 0` to `3456, 672`).
- **Moving Platforms (`scenes/moving_platform.tscn`, `scripts/moving_platform.gd`):** Reusable `AnimatableBody2D` platforms using looping `Tween` animation (`TRANS_SINE`, `EASE_IN_OUT`) with exported `move_offset`, `duration`, `wait_time`, and `start_delay` parameters.
- **TileMap Level (`scenes/levels/level_1.tscn`):** Scaled 3x `TileMapLayer` with physics collision polygons sourced from `Terrain (16x16).png` and three staggered moving platforms (horizontal and vertical paths).
- **Out-of-Bounds Restart UI (`scenes/main.tscn`, `scripts/main.gd`):** `VisibleOnScreenNotifier2D` emits `player_exited` on screen exit, pausing the tree and displaying a `CanvasLayer` `RestartPanel` with a `RESTART` button (`Square-Black.ttf`) to reload the scene.

---

## Controls

Configured in `project.godot` under `[input]`:

| Action | Keys |
| :--- | :--- |
| **Move Left** (`left`) | `A` or `Left Arrow` |
| **Move Right** (`right`) | `D` or `Right Arrow` |
| **Jump / Double Jump** (`jump`) | `Space`, `W`, or `Up Arrow` |

---

## Project Structure

```text
.
├── .editorconfig
├── .gitattributes
├── .gitignore
├── LICENSE
├── README.md
├── icon.svg
├── icon.svg.import
├── project.godot
├── assets/
│   ├── fonts/
│   │   ├── Square-Black.ttf
│   │   └── Square-Black.ttf.import
│   ├── images/
│   │   ├── Pink Man/
│   │   │   ├── Double Jump (32x32).png
│   │   │   ├── Double Jump (32x32).png.import
│   │   │   ├── Idle (32x32).png
│   │   │   ├── Idle (32x32).png.import
│   │   │   ├── Jump (32x32).png
│   │   │   ├── Jump (32x32).png.import
│   │   │   ├── Run (32x32).png
│   │   │   └── Run (32x32).png.import
│   │   └── Tilemap/
│   │       └── Terrain (16x16).png
│   └── sounds/
│       ├── jump.wav
│       └── jump.wav.import
├── scenes/
│   ├── levels/
│   │   └── level_1.tscn
│   ├── main.tscn
│   ├── moving_platform.tscn
│   └── player.tscn
└── scripts/
    ├── main.gd
    ├── main.gd.uid
    ├── moving_platform.gd
    ├── moving_platform.gd.uid
    ├── player.gd
    └── player.gd.uid
```

---

## Scene Flow

```mermaid
flowchart TD
    Main["main (Node2D / main.gd)"] --> Level["LevelRoot (level_1.tscn)"]
    Main --> UI["UI (CanvasLayer)"]
    UI --> Panel["RestartPanel (ColorRect)"]
    Panel --> Button["RestartButton (Button)"]

    Level --> Tiles["TileMapLayer"]
    Level --> Player["player (CharacterBody2D / player.gd)"]
    Level --> Plat["MovingPlatform x3 (AnimatableBody2D)"]

    Player --> Sprite["AnimatedSprite2D"]
    Player --> Col["CollisionShape2D"]
    Player --> JumpSfx["jump (AudioStreamPlayer2D)"]
    Player --> Notifier["VisibleOnScreenNotifier2D"]
    Player --> Cam["Camera2D"]

    Notifier -- "player_exited signal" --> Main
    Button -- "pressed (reload scene)" --> Main
```

---

## How to Run Locally

1. Clone this repository:
   ```bash
   git clone https://github.com/syatharth753-rgb/pixelbounce2d.git
   ```
2. Open **Godot 4.7.2** and click **Import**.
3. Select the `project.godot` file inside the cloned folder and click **Import & Edit**.
4. Press **`F5`** to run the project.

---

## Downloadable Builds

Pre-built executables are published on the repository's **[Releases](https://github.com/syatharth753-rgb/pixelbounce2d/releases)** tab rather than stored in the source tree.

---

## Team Credits

**B.Tech CSE — Hi-Tech Institute of Engineering and Technology**

- Yatharth Singh
- Aditya Raj
- Hanshika Verma
- Ambika

---

## License

This project is licensed under the [MIT License](LICENSE).
