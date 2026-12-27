# Engine selection — Ultimate Frisbee Mobile

**Decision: Godot 4.x** (recommended). Alternatives: Defold, Cocos Creator. Unity only if the project pivots earlier to 3D + online at scale. Unreal: excluded.

## Requirements (from the locked scope in `gdd.md`)

- 2D top-down; 14 athletes + disc at 60 fps on mid-range mobile
- Android + iOS export
- Solo vs AI in v1 → no backend needed now; a credible online path later is a plus
- Small/indie budget → free, no royalties
- Fast iteration for game-feel tuning (throw curves, AI behavior)

## Comparison

| Criterion | **Godot 4** | Defold | Cocos Creator | Unity 6 | Unreal |
|---|---|---|---|---|---|
| 2D workflow | Excellent (dedicated 2D engine) | Excellent | Good | Good (2D via modules) | Poor (3D-first) |
| Mobile export | Solid (Android/iOS) | Excellent (tiny builds) | Excellent | Solid | Heavy |
| Cost / license | Free, MIT, no royalties | Free | Free | Free tier with terms; royalty history | Free + 5% royalty over $1M |
| Language | GDScript (+ C#) | Lua | TypeScript | C# | C++ / Blueprints |
| Online path (future) | High-level multiplayer API | Colosse backend | Built-in networking | Most mature (NGO/UGS) | Best but heavy |
| Ecosystem / hiring | Growing fast | Small | Medium (strong in Asia) | Largest | AAA |
| Fit for this project | **Best** | Good (smallest builds) | Good | Overkill now | No |

## Why Godot 4

1. **Best-in-class 2D tooling** — the whole game is 2D top-down; Godot's 2D pipeline (sprites, TileMap, 2D lights, animations) covers everything needed.
2. **GDScript iterates fast** for game-feel tuning (throw curves, AI decision cadence) — hot-reload friendly.
3. **MIT license, no royalties, no account/telemetry friction** — fits an indie budget and keeps the repo clean.
4. **Lightweight builds** fit the low-end device target (< 150 MB install).
5. **High-level multiplayer API** leaves a credible path to online v2 without a rewrite.
6. **C# available** if the project later needs it.

## When to reconsider

- **Unity 6** — if the team already knows C#/Unity, or commits early to 3D + online at scale (Unity Gaming Services is the most mature online stack).
- **Defold** — if build size and battery drain become the top priority and Lua is acceptable.
- **Cocos Creator** — if targeting the Asian market with a TypeScript team.

## Next steps

Install Godot 4.x stable and scaffold the project (roadmap Phase 0).