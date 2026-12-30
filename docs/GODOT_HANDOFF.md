# PELAGIC — Godot handoff and vertical-slice checklist

## Source of truth
- Browser reference: `index.html` / GitHub Pages.
- New engine project: `godot/`.
- Target: Godot 4, initially desktop editor and desktop playtest; mobile export and touch controls follow after the core loop is stable.

## Systems mapped from the browser prototype
| System | Browser reference | Godot scaffold |
|---|---|---|
| Player swim / look | Three.js camera update loop | `scripts/player_controller.gd` |
| Oxygen | 45 s base, drain 1/s, refill 12/s at surface | player controller |
| Resources | crystals and biofiber | `scripts/ocean_world.gd` resource Areas |
| Inventory | crystal + biofiber counts | `scripts/hud.gd` |
| Crafting | one reinforced tank and one beacon per run | HUD recipe handlers |
| Ocean | terrain, rocks, kelp, light/fog | `scripts/ocean_world.gd` |

## Work order
1. Open and run the starter in Godot 4; fix parser/runtime errors from the actual editor output.
2. Replace primitive player proxy with a Blender diver rig (GLB): torso, arms, hands, legs, fins/boots, tank and hose; author swim, idle, rise and dive animations.
3. Make the first-person camera and visible body rig agree: no helmet geometry blocking the view; hands and forearms should enter view naturally during strokes.
4. Replace placeholder seabed and vegetation with reusable scenes and material sets; add LOD and simplified collision.
5. Add fauna with simple steering, avoidance and swim cycles; then soundscape and spatial audio.
6. Complete interaction feedback, inventory layout, recipe unlock rules and persistence.
7. Add mobile touch UI and test Android/iOS builds on actual hardware.
8. Profile and tune quality presets for older phones and desktop.

## Acceptance checks for the first polished vertical slice
- Movement is smooth in all axes and collides reliably with terrain and large rocks.
- Oxygen drains only underwater and refills at the surface; UI reflects the exact value.
- Resource collection requires aiming at a visible node and pressing interact; each node can be collected once.
- Crafting checks costs, subtracts materials exactly once, and prevents duplicate one-per-expedition crafts.
- Player can see enough of the suit without the body clipping into the camera.
- The underwater scene has layered depth, readable silhouettes, restrained glow, and no distracting flat placeholder look.
- No claims of performance or device compatibility until tested on those devices.
