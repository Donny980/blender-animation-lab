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

## Mobile application lifecycle
- `scripts/platform_lifecycle.gd` is registered as the `PlatformLifecycle` autoload.
- The project requests landscape orientation for handheld devices.
- When the application is paused or loses focus, gameplay inputs are released and the game tree is paused if it was not already paused.
- When the application resumes, only a pause introduced by the lifecycle manager is cleared.
- The mobile touch overlay clears its internal finger/action tracking on suspension to prevent stuck touch inputs.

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
- Primary mobile release target: native iOS / App Store.
- Additional mobile target: Android.
- Planned console targets: Xbox One, Xbox Series X|S and PlayStation 5, subject to platform approval and porting support.
- Shared Godot 4 project with touchscreen and gamepad input.

## Testing status
The lifecycle manager and project settings have been added to the repository, but this change has not yet been run in the Godot editor or tested on a physical iPhone. Verify the project in Godot before treating the mobile lifecycle behavior as validated.
