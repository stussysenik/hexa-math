# hexa-math — Project Context

## Purpose
hexa-math is a definitive, investor-demo-ready math verification application in Haxe. It solves and verifies math expressions step-by-step using purely Haxe-compiled JS — no Python, no LLMs in the verification path. Symbolic math inference runs entirely in-browser from a single statically-typed codebase.

## Tech Stack
- Haxe 4.3.x (stable; Haxe-5-preview clean — no APIs flagged for removal)
- Build via `.hxml` files + project-local `.haxelib/`
- Web target: `js` — retained-DOM renderer via `js.html` externs (no framework)
- Math inference: Haxe native symbolic engine (ported expression types, simplification, solving, differentiation, integration — all in pure Haxe)
- Testing: `utest` for core; Playwright for web E2E
- No runtime dependencies on external servers or services

## Project Conventions

### Code Style
- Data-oriented: core state is plain immutable data (enums/ADTs + anonymous structures/typedefs); logic is pure functions `(State, Intent) -> State`. No hidden state in objects.
- Pattern matching over conditionals; exhaustive `switch` on enums (no `default` unless justified).
- `final` by default. No `Dynamic` except at FFI/extern boundaries. No `untyped` in `src/core`.
- No `#if js` in `src/core` — keep it target-clean.

### Architecture Patterns
- `src/core/` — platform-agnostic math engine: expression ADT, symbolic manipulation, simplification rules, equation solving, calculus operations. Zero platform imports.
- `src/web/` — the web shell: retained-DOM renderer, input handling, XHR-free API dispatch (everything runs in-process).
- UI = f(state): renderer consumes an immutable `AppModel`; it never mutates core state directly — it dispatches `Intent`s.
- **LLMs never in the verification path.** Symbolic engine is the sole ground truth.

### Testing Strategy
- Core: `utest` suites run on `interp`, node-`js`, and `hl` in CI — same tests, three targets.
- Golden tests for symbolic simplification (known inputs → expected expression tree outputs).
- Web: Playwright E2E for solve flow, error states, result display.

### Git Workflow
- Trunk-based on `main`; conventional commits (`feat:`, `fix:`, `spec:`).
- OpenSpec proposal approved before implementation; archive changes after deployment.

## Important Constraints
- **No Python backend.** Zero server-side computation. Everything must run in compiled Haxe JS in the browser.
- Browser-only deployment: static files served from any CDN.
- No runtime JS dependencies. The shipped bundle is a single Haxe-compiled `.js` file.
- Match the precision of SymPy for common high-school / undergraduate operations (polynomial arithmetic, differentiation, integration, equation solving).

## Known Prior Art
- `/data/hexa-math/backend/` — the Python/SymPy backend being replaced.
- `/data/hexa-math/src/core/math/Expr.hx` — existing expression ADT (starting point for the symbolic engine).
- SymPy (Python) — reference for symbolic math behavior. The Haxe engine aims to produce equivalent results for the supported operation set.
