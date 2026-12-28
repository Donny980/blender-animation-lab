# Layered Fighter Visual Animation Setup

The script `scripts/fighter_visual_animation.gd` is a visual-only component for Godot 4. It does not replace the fighter's CharacterBody2D controller, movement, hitboxes, damage, knockback, or input handling.

## Suggested node layout

Attach `FighterVisualAnimation` to `VisualRoot`.

```text
Fighter (CharacterBody2D)  # Keep your existing controller here
├── CollisionShape2D
├── GroundRay (RayCast2D)
├── Shadow (Sprite2D)
└── VisualRoot (Node2D)   # Attach fighter_visual_animation.gd here
    ├── BackEffects (Node2D)   # optional
    ├── BackArm (Sprite2D)
    ├── Body (Sprite2D)
    ├── Head (Sprite2D)
    ├── FrontArm (Sprite2D)
    └── FrontEffects (Node2D)  # optional
```

The four sprite layers and the GroundRay/Shadow are optional references in the script. Keep the node names or update the exported NodePaths in the Inspector.

## Ground ray setup

- Make `GroundRay` a child of the physics fighter, not VisualRoot.
- Enable it and set `target_position` downward (for example, `Vector2(0, 900)`).
- Set its collision mask to match the arena platforms.
- Position the ray's origin near the fighter's feet/centerline so it can find the platform directly below.
- Use a soft oval texture for `Shadow`; keep it outside VisualRoot so character squash/flip does not distort the shadow.

## Connect it to the existing controller

From the existing fighter controller, get the visual component and forward state. Do not duplicate movement logic:

```gdscript
@onready var visual_animation: FighterVisualAnimation = $VisualRoot

func _physics_process(delta: float) -> void:
    # Keep your existing gravity, input, movement and move_and_slide() code.
    # After movement has been resolved:
    visual_animation.set_motion_state(velocity, is_on_floor())
    if absf(velocity.x) > 1.0:
        visual_animation.set_facing(signf(velocity.x))
```

Call these from the existing combat/landing events:
- `visual_animation.play_landing()` when a landing transition occurs.
- `visual_animation.play_attack_anticipation()` when an attack starts.
- `visual_animation.recover_from_attack()` after the attack's active frames.

Do not call `play_landing()` every physics frame while grounded. Detect the transition from airborne to grounded first.

## Animation principles

- **Anticipation:** a brief squash/stretch pulse before the attack.
- **Follow-through/recovery:** a smooth eased return to neutral after the active frames.
- **Arcs:** small torso/head offsets and a subtle body tilt communicate rise, fall, idle, and run motion. Actual jump trajectories remain controlled by physics.
- **Layering:** separate arm, body, and head sprites allow independent offsets and future frame/skeletal animation.

## Shadow and depth

The raycast finds the actual platform surface below the fighter. The shadow is placed at that world-space contact point, then becomes smaller and more transparent as the fighter rises. Optional height scaling is disabled by default. If enabled, it is only a subtle visual cue; it never changes collision geometry or the fighter's world position.

This is a clean integration starting point, not a finished character animation set. Tune sprite pivots, offsets, ray length, and animation values against the actual character artwork and arena.
