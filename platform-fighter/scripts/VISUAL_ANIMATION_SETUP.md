# Layered Fighter Visual Animation Setup

The script `scripts/fighter_visual_animation.gd` is a visual-only component for Godot 4. It does not replace the fighter's CharacterBody2D controller, movement, hitboxes, damage, knockback, or input handling.

## Suggested node layout

Attach `FighterVisualAnimation` to `VisualRoot`.

```text
Fighter (CharacterBody2D)  # Keep the existing controller here
├── CollisionShape2D
├── GroundRay (RayCast2D)
├── Shadow (Sprite2D)
└── VisualRoot (Node2D)   # Attach fighter_visual_animation.gd here
    └── PoseRoot (Node2D) # Squash/stretch is isolated here
        ├── BackEffects (Node2D)   # optional
        ├── BackArm (Sprite2D)
        ├── Body (Sprite2D)
        ├── Head (Sprite2D)
        ├── FrontArm (Sprite2D)
        └── FrontEffects (Node2D)  # optional
```

The `PoseRoot` is important: facing and optional height scaling happen on `VisualRoot`, while anticipation and landing squash/stretch happen on `PoseRoot`. This prevents those transforms from overwriting one another. The sprite layers and shadow are optional references; keep the node names or update the exported NodePaths in the Inspector.

## Ground ray setup

- Make `GroundRay` a child of the physics fighter, not `VisualRoot`.
- Enable it and set `target_position` downward (for example, `Vector2(0, 900)`).
- Set its collision mask to match the arena platforms.
- Position the ray's origin near the fighter's feet/centerline so it can find the platform directly below.
- Use a soft oval texture for `Shadow`; keep it outside `VisualRoot` so character squash/flip does not distort the shadow.

## Connect it to the existing controller

From the existing fighter controller, get the visual component and forward state. Do not duplicate movement logic:

```gdscript
@onready var visual_animation: FighterVisualAnimation = $VisualRoot

func _physics_process(delta: float) -> void:
    # Keep the existing gravity, input, movement and move_and_slide() code.
    # After movement has been resolved:
    visual_animation.set_motion_state(velocity, is_on_floor())
    if absf(velocity.x) > 1.0:
        visual_animation.set_facing(signf(velocity.x))
```

Call these from the existing combat/landing events:
- `visual_animation.play_landing()` once when the fighter transitions from airborne to grounded.
- `visual_animation.play_attack_anticipation()` when an attack starts.
- `visual_animation.play_attack_follow_through()` after the active attack frames or impact.
- `visual_animation.recover_from_attack()` when the attack sequence is fully complete.

Do not call `play_landing()` every physics frame while grounded. Detect the airborne-to-grounded transition first.

## Animation principles

- **Anticipation:** a brief squash/stretch pulse before the attack.
- **Follow-through:** the front arm overshoots its target, then settles back to its authored rotation.
- **Recovery:** the pose eases back to its neutral scale and arm rotation.
- **Arcs:** small torso/head offsets, arm swing, and subtle body tilt communicate idle, run, rise, and fall. Actual jump trajectories remain controlled by physics.
- **Layering:** separate arm, body, and head sprites allow independent offsets and future frame-by-frame or skeletal animation.

## Shadow and depth

The raycast finds the actual platform surface below the fighter. The shadow is placed at that world-space contact point, then becomes smaller and more transparent as the fighter rises. Optional height scaling is disabled by default. If enabled, it is a subtle presentation cue on `VisualRoot`; it never changes collision geometry or the fighter's world position.

This is a visual component and setup guide, not a finished character animation set. Tune sprite pivots, offsets, ray length, and animation values against the actual character artwork and arena. The current repository does not yet contain a fighter scene/controller to wire these calls into, so integration must happen when those gameplay files are added.
