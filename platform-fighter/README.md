# Platform Fighter

A 2D anime-inspired platform fighter prototype built with Godot 4.

## Current foundation
- Side-view 2D arena with floating platforms
- Player movement and directional control
- Ground jump and one air jump
- Dash
- Starter attack input hook
- Damage percentage and knockback receiver for future combat testing

## Controls
- A / Left Arrow: move left
- D / Right Arrow: move right
- Space: jump / double-jump
- Shift: dash
- J: attack

The current fighter is a placeholder drawn with simple shapes. It will be replaced by illustrated character art and hybrid skeletal/frame-by-frame animation as the project develops.

## Mobile support
- Landscape orientation
- Multitouch virtual movement pad, jump, dash, and attack buttons
- Touch controls share the same InputMap actions as keyboard controls
- Open the project in Godot 4 and configure Android/iOS export templates and signing before device builds

Touch controls appear automatically on mobile platforms. Set `force_visible` on `MobileHUD/TouchControls` to test them in the editor.

## Open
Open the `platform-fighter/` folder in Godot 4.
