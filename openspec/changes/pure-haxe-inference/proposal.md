# Change: Pure Haxe Math Inference Engine

## Why
The current hexa-math architecture delegates all computation to a Python/SymPy backend via XHR. This contradicts the project's thesis — a single sovereign Haxe codebase — and introduces a hard server dependency. For investor demo, the app must work entirely from static files: open `index.html` from any CDN or local file, type a problem, get a verified solution. No server, no Python, no XHR.

## What Changes
- **Remove** the `backend/` Python/SymPy directory and all XHR wiring.
- **Extend** `src/core/math/` from a bare expression ADT (`Expr.hx`) to a full symbolic inference engine: rewriting/simplification, equation solving, differentiation, integration, and verification — all in pure Haxe.
- **Rewrite** `src/web/Api.hx` to call the Haxe engine directly in-process instead of XHR.
- **Update** `build/web.hxml` to include the new core modules (no `.hxml` changes needed if they stay under `src/core/math/`).
- **Add** `utest` golden suites for every engine operation.

## Impact
- Removes: `backend/` (Python), all XHR/fetch code
- Affected specs (new): `math-inference`
- Affected code: `src/core/math/Expr.hx` (extended), new files under `src/core/math/`, `src/web/Api.hx` (rewritten), `build/web.hxml` (verify)
- No change to: `www/`, `src/web/Renderer.hx`, `src/web/App.hx`, `src/core/math/Reducer.hx`
