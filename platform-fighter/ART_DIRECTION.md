> **Direction update (2026-12-28):** This project is now a **2.5D platform fighter with stylized 3D characters and 3D presentation**, hybrid depth-aware combat, and a side-facing camera. The original 2D sprite direction below is superseded wherever it conflicts with this update. Keep gameplay readable and constrained like a platform fighter; do not turn it into a free-roaming 3D arena fighter. UI is built with responsive 2D Godot Control nodes, with optional 3D backgrounds / character showcases. See [UI_DIRECTION.md](UI_DIRECTION.md) for the current main-menu and character-select direction.
>
> ## Current 2.5D production rules
> - Characters are stylized 3D models with skeletal animation, authored materials, and dimensional lighting.
> - Stages and presentation may use 3D geometry, layered atmosphere, and controlled perspective.
> - Combat remains a side-view platform-fighter experience with deliberate, limited depth movement; keep hitboxes and gameplay rules authoritative and readable.
> - Use PBR-informed materials with a controlled toon / cel-shaded response where appropriate.
> - Keep visual animation separate from movement, physics, collision, damage, knockback, and hitbox logic.
> - Design and profile for mobile first; advanced lighting effects must have lower-cost fallbacks.
> - Do not copy Brawlhalla assets or any other game's characters, UI, logos, or proprietary designs. Use broad quality principles only.
>
> ---
>
# Platform Fighter - Art Direction

## Chosen visual identity

**Direction A: hand-drawn 2D cartoon fighter presentation.**

The game is a 2D side-view platform fighter. Character gameplay and collision remain 2D. The presentation can use layered backgrounds, lighting, particles, and parallax to create a restrained 2.5D sense of depth.

The target is an original, polished cartoon-fighting-game look inspired by broad principles found in games such as Brawlhalla: readable silhouettes, bold contour lines, expressive poses, clean color separation, and animation with strong timing. Do not copy Brawlhalla characters, weapon designs, stages, UI, logos, proprietary effects, or exact art assets.

## Character art rules

- Use a strong, readable outer silhouette that remains clear at normal gameplay scale.
- Use confident, consistent dark outlines. Avoid overly thin interior details that disappear on a phone screen.
- Use clean cel-shaded color groups: base color, deliberate shadow shapes, and selective highlights.
- Keep anatomy and costume details stylized and purposeful. Avoid noisy texture that competes with gameplay readability.
- Design each fighter with a distinct shape language, palette, stance, and movement personality.
- Preserve character identity across idle, movement, attack, hit, recovery, and victory poses.
- Keep hands, feet, weapons, and important accessories readable during fast attacks.
- Prefer hand-drawn sprite frames or carefully authored layered 2D rigs. Choose the method that produces the best consistent animation for each character; do not force every character into one rigging technique.

## Animation principles

Every animation should communicate intent and impact clearly.

1. **Anticipation:** a readable wind-up before a strong attack or movement.
2. **Action:** a fast, decisive strike with a clear silhouette and direction.
3. **Follow-through:** limbs, hair, clothing, and accessories continue moving after the main action.
4. **Recovery:** return to a controllable pose without unnecessary delay.
5. **Arcs:** head, hands, feet, and weapons travel along intentional curved paths where appropriate.
6. **Weight:** landings, heavy attacks, and hit reactions use timing and pose changes to communicate force.
7. **Squash and stretch:** use sparingly to emphasize impact, acceleration, and landing without distorting character identity.
8. **Hit readability:** use brief impact frames, hit sparks, and hit-stop selectively. Effects must not obscure the fighter or hitbox intent.

Avoid floaty motion, constant bobbing, excessive camera shake, and effects that make combat difficult to read. Animation polish must never change authoritative gameplay collision or physics.

## Stage and depth treatment

- Keep the playable arena and collision surfaces clearly readable.
- Use separate background planes for distant scenery, midground architecture, and foreground accents.
- Use subtle parallax rather than strong perspective shifts that could confuse the side-view gameplay.
- Use atmospheric gradients, controlled highlights, soft environmental motion, and selective particles to add depth.
- Keep foreground decoration away from fighters and important combat space.
- Maintain strong contrast between fighters, platforms, and the background.
- Use lighting and color grading consistently across a stage, without relying on expensive real-time effects for core readability.

## Shadows and effects

- Use a soft ground-contact shadow to anchor each fighter.
- Keep the shadow on the ground plane; do not let character mirroring flip it.
- Fade and shrink the shadow as the fighter rises, then restore it on landing.
- Use attack trails, dust, sparks, and impact flashes as short-lived visual cues.
- Effects should be lightweight and scalable for mobile devices.
- Do not make visual effects responsible for damage, collision, or hit detection.

## Godot 4 implementation principles

- Keep the fighter controller authoritative for movement, physics, collision, hitboxes, damage, and knockback.
- Keep visual animation in separate components and AnimationPlayer clips.
- Use layered Sprite2D nodes or sprite-sheet animation according to the character's art needs.
- Use AnimationPlayer for authored idle, run, rise, fall, attack, hit, landing, and recovery clips where appropriate.
- Keep animation track paths explicit and verify them against the actual scene tree.
- Keep the drop shadow separate from the mirrored character visual root.
- Prefer CanvasItem-compatible shaders and lightweight particles for the 2D renderer.
- Support mobile aspect ratios and safe UI margins. Test at the target device resolution and with reduced effects.
- Never assume a visual script is integrated or tested until the actual Godot scene has been opened and run.

## Production order

1. Finish one fighter's approved character reference sheet.
2. Build that fighter's layered sprite or animation source.
3. Create and review idle, run, jump-rise, fall, landing, and basic attack clips.
4. Integrate the visual component into the actual fighter scene without replacing controller logic.
5. Test animation transitions and facing direction in Godot.
6. Add hit reactions, effects, and polish.
7. Apply the approved style to the next fighter.
8. Extend the same art rules to the stage and UI.

## Quality checklist

- Is the fighter recognizable at small mobile-screen size?
- Is the silhouette readable against every stage background?
- Are outlines and cel-shading consistent across animation frames?
- Does each attack clearly show anticipation, contact, follow-through, and recovery?
- Do feet and shadows feel grounded during movement and landing?
- Are effects brief, legible, and performance-conscious?
- Do visual animations leave gameplay physics and hitboxes untouched?
- Has the result been opened and tested in the actual Godot 4 project?

## Review boundary for Claude

Review this direction and the existing visual scripts for Godot 4 compatibility, scene-tree assumptions, animation track paths, rendering behavior, mobile performance, and maintainability. Report findings before making broad changes. Preserve existing gameplay/controller systems and the separate visual animation implementations. Do not claim runtime verification unless the project has actually been run in Godot.


## First animation pass - timing blueprint

These are starting targets for the first playable fighter, not hard rules. Adjust timing after reviewing the actual character artwork and game feel.

| Clip | Starting duration | Loop | Pose and timing notes |
|---|---:|---|---|
| Idle | 0.9-1.2 s | Yes | Small breathing cycle, slight weight shift, occasional secondary motion. Avoid large constant bobbing. |
| Run | 0.42-0.56 s | Yes | Clear contact, compression, passing, and push-off poses. Keep the torso readable and feet close to the ground plane. |
| Jump rise | 0.18-0.28 s | No | Brief anticipation/compression, then decisive extension and upward pose. |
| Fall | 0.25-0.4 s | Yes or held | Distinct falling silhouette; secondary parts trail behind the torso. |
| Landing | 0.16-0.24 s | No | Fast compression on contact, then controlled recovery. Trigger once per landing event. |
| Light attack | 0.22-0.34 s | No | Short anticipation, fast active pose, readable follow-through, then recovery. |
| Heavy attack | 0.38-0.58 s | No | More pronounced anticipation and follow-through, with clear weight and commitment. |
| Hit reaction | 0.16-0.28 s | No | Sharp directional reaction followed by a return or transition to the gameplay-owned knockback pose. |

For a first animation pass, prioritize clear key poses over a large number of frames. Use eased transitions for anticipation and recovery, but keep the strike and impact visually crisp. Gameplay attack windows and hitboxes must be timed by the combat system, not inferred from sprite poses.

### First-pass review criteria

- Idle and run should remain readable when the character is scaled down for mobile.
- The run cycle must not look like the character is skating.
- Jump rise, fall, and landing must transition without a visible pose pop.
- Attack anticipation must not delay or alter the gameplay attack startup unless the combat design explicitly says so.
- The active hitbox timing must remain independent of animation playback speed.
- Repeated animation events must not restart a clip every frame.
