# Main Menu and Character Select UI Direction

## Purpose

Create two polished, mobile-first screens for the original 2.5D platform fighter:

1. Main Menu
2. Character Select

Use the supplied purple anime-fantasy image as mood and visual-language inspiration only. Do not reproduce its character, likeness, logos, or exact composition. The Neighborhood Queen must be an original character with her own approved design. Do not use Frieren or any other existing copyrighted character.

## Shared visual identity

- Deep violet and near-black foundation.
- Electric magenta / violet highlights.
- Restrained gold accents for premium / royal details.
- Clear white typography with strong hierarchy.
- Dark translucent panels, fine borders, subtle gradients, and controlled glow.
- Elegant angular framing and crown-inspired motifs where appropriate.
- Readable at phone size; avoid tiny labels, over-detailed backgrounds, and excessive bloom.
- Use the actual game title: **A Hood YN Gets Reincarnationed**.

## Main Menu layout

- Full-screen composition with a cinematic fantasy-city or stylized isometric-diorama backdrop.
- Main title / logo area with strong visual hierarchy.
- Featured original character artwork or a properly licensed / project-owned character model.
- Large vertical or stacked menu actions:
  - Story Mode
  - Versus
  - Online (show disabled / coming soon if not implemented)
  - Training
  - Options
  - Extras (only if implemented)
  - Quit (desktop only; handle mobile platform conventions appropriately)
- A short contextual description for the selected menu item.
- Small controller hints on controller-capable platforms, without making them the only way to navigate.

## Character Select layout

- A responsive grid of fighter portrait cards.
- Clear empty / locked / unavailable states.
- Strong selected-card frame and subtle idle / focus animation.
- Large character preview area using the actual project character when available.
- Character name, short description, archetype, and grounded stats only when those values exist.
- Player indicator (P1 initially; design can scale to P2-P4 later).
- Touch actions: Select / Confirm, Back, Random, Character Details.
- Do not invent a full roster. Populate only characters that exist or clearly mark placeholders.
- The Neighborhood Queen must be an original Black woman character; do not use Frieren or copy another character's design. Her exact model and costume should follow the user's approved reference when supplied.

## Touch-first interaction requirements

- Use Godot Control nodes and a responsive container-based layout, not hard-coded screen coordinates.
- All primary actions must be real touch targets with clear pressed feedback.
- Aim for at least 48-56 logical pixels of touch target height/width where layout permits.
- Provide distinct Normal, Hover/Focus, Pressed, Selected, Disabled, and Loading states as relevant.
- Use generous spacing, safe-area margins, and anchors / containers for portrait and landscape layouts.
- Buttons should have custom visual styling: angular or softly clipped panel shape, subtle inner gradient, thin border, icon, readable label, selected glow, and short press animation.
- Do not rely on hover because phones do not have hover.
- Support keyboard/controller navigation as well as touch.
- Add focus order and visible focus state for accessibility.
- Prevent accidental double activation during transitions.

## Motion and camera

- Use restrained UI transitions: short fades, slides, scale easing, and controlled glow pulses.
- Use camera movement only for a deliberate scene reveal, menu transition, or character-preview presentation.
- Camera shake is an optional, brief accent for confirmation / impactful transitions only; never shake continuously and never reduce text readability.
- Do not add gameplay camera shake to ordinary menu navigation.

## 2.5D presentation and rendering treatment

The interface remains a 2D Control-based UI layer. Use a separate 3D scene or viewport for the background / character showcase only where it adds value.

Desired visual vocabulary:
- Stylized future-facing lighting and atmospheric composition.
- Global illumination where supported and affordable.
- Ambient occlusion (the likely intended term, not "ambient collision") for contact depth.
- Subsurface scattering only for close-up character materials and only if supported by the selected renderer.
- PBR-informed material response with controlled roughness / metallic values.
- Cel-shaded or toon-style character shading; preserve readable light and shadow bands.
- Volumetric fog only for the 3D backdrop if renderer and target hardware support it.
- Isometric-diorama framing for menu scenery / character showcase only; do not change the core side-view fighting camera.
- Clay-render mode as an optional modeling / lighting review mode, not the final player-facing material style.
- Rim lighting to separate the character from dark backgrounds.
- Bloom / glow kept subtle and clamped so text and button edges remain crisp.
- Atmospheric depth from layered silhouettes, haze, parallax, and controlled lighting.

## Performance and renderer constraints

The current project configuration uses the Godot GL Compatibility renderer. Do not assume it supports the requested advanced 3D effects.

Before enabling effects, inspect the actual Godot version, renderer, target devices, and current project settings. Recommend a renderer strategy that preserves the mobile-first target. Prefer the Mobile renderer for a mobile-first 3D backdrop if it meets the required feature set. Use Forward+ only if a required feature genuinely depends on it and the user accepts the compatibility / performance trade-off. Keep a graceful fallback for lower-end devices.

Do not enable every effect simultaneously by default. Build a tiered visual-quality plan:
- Low: baked / static lighting, simple toon shader, no volumetric fog, no real-time GI, minimal glow.
- Medium: selective ambient occlusion, rim lighting, modest bloom, limited particles.
- High: additional supported lighting / atmosphere features for capable devices.

Profile before and after visual effects. A stable frame rate and legible interface take priority over expensive effects.

## Godot implementation architecture

- Build reusable scenes / components for the main menu, menu button, character card, player indicator, info panel, and transition layer.
- Keep UI logic separate from character combat / movement code.
- Use signals for menu actions and selection changes.
- Use theme resources / reusable StyleBox resources for consistent button states.
- Use anchors, containers, and size flags for responsive layouts.
- Keep touch input, keyboard input, and controller input routed through a consistent navigation layer.
- Do not rewrite the fighter controller, physics, collision, hitboxes, damage, or knockback to implement UI.
- Avoid hard-coded paths until the existing project structure is inspected.
- Do not create fake functional destinations. If a mode is not implemented, show it as disabled or a clearly labeled placeholder.

## Suggested implementation order

1. Inspect the project tree, current main scene, input actions, renderer, and existing UI.
2. Report what exists and propose a minimal file / scene plan.
3. Implement a reusable theme and one touch-friendly button component.
4. Build the Main Menu with responsive layout and working navigation.
5. Build the Character Select layout using only available fighter data and explicit placeholders.
6. Connect selection / confirmation / back actions through signals.
7. Add a 3D background or character-preview viewport only after the 2D UI works.
8. Add lighting, atmosphere, transitions, and optional camera accents in performance tiers.
9. Test touch, keyboard, controller, portrait / landscape layouts, and the actual target device.
10. Document how to add another fighter without rebuilding the UI.

## Acceptance checklist

- Main Menu opens and every implemented button performs its advertised action.
- Character Select opens and supports touch, keyboard, and controller navigation.
- Selected / pressed / disabled states are visually distinct.
- UI scales cleanly to mobile screens and respects safe areas.
- Text remains readable against all backgrounds.
- The Neighborhood Queen is represented only by original approved artwork / model.
- No copyrighted reference character has been copied into the project.
- Advanced effects have tested fallbacks and do not compromise mobile performance.
- Existing gameplay architecture remains unchanged.
- Runtime testing is reported honestly, with device / renderer details.
