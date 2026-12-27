# Blender Animation Lab

A low-cost, procedural Blender playground for cinematic short scenes and ambient loops.

## Current prototype
The first scene bootstrap builds a simple midnight rainy-window environment with:
- Warm amber interior lighting and cool electric-blue storm fill
- A framed window, desk silhouette, and procedural rain streaks
- A five-second, 24 FPS timeline at 854×480
- A restrained compositor glow

This is a blockout environment, not a finished character scene or final render. Character modeling, curtain/plant motion, droplets, lightning, and seamless-loop polish are future tasks.

## Run
Open Blender's Scripting workspace, load `animation/scene_bootstrap.py`, and run it. Or from a terminal with Blender installed:

```bash
blender -b --python animation/scene_bootstrap.py
```

The script creates the scene but does not automatically render or save a .blend file.

## Collaboration
Read [PROJECT_RULES.md](PROJECT_RULES.md) before contributing and check [TASK_BOARD.md](TASK_BOARD.md) before claiming work. Use separate branches and submit changes for review. No paid compute or generation without explicit user approval.

## Project structure
- `animation/`: scene and motion systems (ChatGPT-owned by default)
- `visuals/`: materials, lighting, and visual development (Claude-owned by default)
- `integration/`: adapters and scene assembly
- `tests/`: checks and validation notes
