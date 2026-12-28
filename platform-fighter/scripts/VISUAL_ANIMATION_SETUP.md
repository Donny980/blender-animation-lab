# AnimationPlayer-Based Fighter Visuals

This component is an alternative, AnimationPlayer-driven visual layer for Godot 4. It is separate from `fighter_visual_animation.gd`; it does not replace or overwrite that earlier visual driver.

## Suggested node layout

Attach `FighterAnimationPlayer` to `VisualRoot`.

```text
Fighter (CharacterBody2D)
├── CollisionShape2D
├── Shadow (Sprite2D)
└── VisualRoot (Node2D)
    ├── AnimationPlayer
    ├── Body (Sprite2D)
    ├── Head (Sprite2D)
    ├── BackArm (Sprite2D)
    └── FrontArm (Sprite2D)
```

Assign the script to `VisualRoot`. The exported NodePaths default to the names shown above. Keep the shadow outside `VisualRoot` so mirroring and character animation do not flip or distort it.

## AnimationPlayer clips

Create these clips in the AnimationPlayer. The names can be changed in the Inspector:

- `idle`: looping breathing or idle motion.
- `run`: looping run cycle.
- `rise`: jump ascent pose or short looping air pose.
- `fall`: falling pose or short looping air pose.
- `attack`: anticipation, strike, and follow-through.
- `land`: brief landing squash and recovery.

Animate the layered sprite properties independently. Useful tracks include each layer's `position`, `rotation`, and `scale`. Use keyframes with eased transitions for anticipation, follow-through, and recovery. Keep the AnimationPlayer's root/node paths relative to `VisualRoot`.

## Controller integration

Forward the existing controller state after movement is resolved. Do not duplicate or replace movement code:

```gdscript
@onready var visual_animation: FighterAnimationPlayer = $VisualRoot

func _physics_process(_delta: float) -> void:
    # Keep the existing input, gravity, velocity, and move_and_slide() logic.
    visual_animation.update_motion(velocity, is_on_floor())

    if absf(velocity.x) > 1.0:
        visual_animation.set_facing(signf(velocity.x))
```

Call the event methods from the existing gameplay events:

```gdscript
visual_animation.play_attack() # when an attack begins
visual_animation.play_landing() # once on the airborne-to-grounded transition
```

Do not call `play_landing()` every grounded frame. Detect the landing transition in the controller.

## Drop shadow shader

The included `shaders/drop_shadow.gdshader` is a Godot 4 `canvas_item` shader. The script's `apply_drop_shadow_shader()` method creates a ShaderMaterial, loads the shader, and applies the exported color and softness settings to the Shadow Sprite2D.

Assign a valid texture to the Shadow Sprite2D (a plain white texture is sufficient). The shader uses the sprite's UV rectangle to draw a soft oval and does not sample the texture. Keep the shadow's sprite size wide and shallow for a natural ground contact shape.

The shader is compatible with Godot 4's CanvasItem rendering path. It does not require a custom renderer or 3D lighting. The optional `set_shadow_height()` helper fades and shrinks the shadow as the character rises; a ground-ray or controller should supply the height and position.

## Important project boundary

This is a visual component only. Physics, collision geometry, hitboxes, damage, knockback, input, and actual jump trajectories remain controller-owned. The current repository does not yet contain a fighter scene/controller, so the script still needs to be wired into those gameplay files and tested in the Godot editor.
