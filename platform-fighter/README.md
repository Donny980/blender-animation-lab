# Platform Fighter

A 2D anime-inspired platform fighter prototype built with Godot 4.

## Mechanics foundation
- Responsive ground acceleration, braking and air steering
- Coyote-time jumps and buffered jump input
- Variable jump height and one air jump
- Fast-fall
- Ground dash and one air dash before landing, with cooldown
- Light and heavy attacks with separate active windows, damage and launch force
- Damage percentage and knockback scaling
- Hold-to-block defense with reduced movement, damage and knockback
- Short invulnerability window at the start of a dash
- Training arena and reactive practice dummy
- Multitouch mobile overlay for movement, jump, dash, light, heavy and block
- Initial gamepad mappings for movement, jump, dash, attacks and block

## Keyboard controls
- A / Left Arrow: move left
- D / Right Arrow: move right
- Space: jump / double-jump (release early for a shorter jump)
- S: fast-fall
- Shift: dash / dodge
- L: block
- J: light attack
- K: heavy attack

## Gamepad controls
- Left stick: move
- A: jump
- B: dash / dodge
- X: light attack
- Y: heavy attack
- Right bumper: block
- Left bumper: fast-fall

## Mobile controls
- Left side: touch-and-drag movement
- Right side: jump, dash, light, heavy and block
- Supports simultaneous touch inputs

## Next mechanics milestones
- Directional attacks and aerial variants
- Reliable hitbox/hurtbox timing and attack recovery
- Hitstun, landing lag and combo scaling
- Dodge, block, parry and recovery options
- Stocks, knockout boundaries and respawn loop

## Open
Open the `platform-fighter/` folder in Godot 4.

## Target platforms
- Mobile-first release target: iOS and Android.
- Planned console targets: Xbox Series X|S and PlayStation 5.
- Shared Godot 4 project with touchscreen and gamepad input.
