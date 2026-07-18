# Design: Pure Haxe Math Inference Engine

## Context
The existing project has a correct frontend shell (retained-DOM renderer, reducer state machine, dark-theme CSS) but delegates math to a Python FastAPI sidecar at port 8100. The user rejected this architecture — they want a single Haxe codebase that compiles to a self-contained JS bundle. No server.

The core challenge: symbolic math is non-trivial in any language. Python has SymPy (40k+ commits, decades of academic use). We don't need to replicate all of SymPy — we need investor-demo scope: polynomial arithmetic, equation solving through quadratics, introductory calculus, and expression verification.

The key insight from haxe-ipod's inference pattern: pure functions over immutable data, fully testable, target-independent core. The same math engine that runs in the browser can compile to HashLink or native — the "compile-everywhere" claim holds.

## Goals / Non-Goals
- **Goal:** Self-contained browser demo: open `index.html`, type `solve x^2 + 3x + 2 = 0`, see verified steps with no server call.
- **Goal:** Expression simplification and evaluation for polynomial, rational, and basic transcendental expressions.
- **Goal:** solve linear and quadratic equations; factor polynomials; differentiate (power rule, sum, product); integrate (power rule, sum, substitution basics).
- **Goal:** Verification engine: given a set of steps, symbolically verify that each step follows from the previous (within the engine's capability).
- **Non-goal:** Full SymPy parity. No support for: differential equations, matrix operations, number theory, series expansions, or special functions beyond sin/cos/tan/log/exp/sqrt.
- **Non-goal:** Performance optimization for large expressions. Target input: homework-scale expressions (< 50 nodes in the expression tree).

## Decisions

### D1 — Term-rewriting engine over CAS framework
Build a minimal term-rewriting system: a set of rewrite rules (pattern matching on the Expr ADT) applied exhaustively until no rule matches. Rationale: ADT + pattern matching is Haxe's superpower. A rewrite rule is a pure function `Expr -> Option<Expr>` — testable, composable, understandable. Avoid building a full computer algebra system internals; rules are declarative and ordered.

### D2 — Three-layer engine architecture
```
layer 1: Core Rewriting   — normalize, simplify, expand, factor (pattern-based)
layer 2: Solving          — isolate variable, apply inverse operations
layer 3: Calculus         — diff via rules, integrate via table + reverse-diff
```
Each layer is independent and only depends on `Expr.hx`. Upper layers call lower layers.

### D3 — Verification as step replay
The verification engine takes a `problem` (Expr or equation) and a list of `Step`s (each with a before/after expression). It replays the transformation using its own engine and checks if the output matches. A step is "verified" if the engine can reproduce the same result; otherwise it's "pending" (may still be correct but beyond the engine's capability). This matches the existing `Step.verified` field in the model.

### D4 — No parser in v1; use Haxe string matching
Parsing raw math input (e.g. `"x^2 + 3x + 2 = 0"`) is parser-combinator work. For v1, use Haxe's `haxe.Json` or a simple tokenizer to support structured input. Demo flow: user types a problem string → a lightweight tokenizer/parser builds the Expr ADT. Use operator-precedence parsing (Dijkstra shunting-yard) — a well-understood ~100 LOC algorithm. This replaces the Python/SymPy parsing step.

### D5 — Testing via golden expression trees
Every operation has a golden test: `simplify(Add(Mul(Num(2), Var("x")), Mul(Num(3), Var("x")))) == Mul(Num(5), Var("x"))`. These are Haxe expression equality tests, not string comparison. This catches regressions in the rewrite engine at compile-check time.

## Risks / Trade-offs
- **Symbolic engine correctness** is the biggest risk. Mitigate: golden test suite that captures every rule, property-based tests for expression tree invariants.
- **Input parsing** is a common failure point. Mitigate: keep the parser simple (shunting-yard), cover with edge-case tests (malformed input, unbound variables, etc.).
- **Integral table** will be limited. Mitigate: document the supported integral forms clearly; unsupported integrals show "pending" badge with a clear message.
- **Expression equality** in Haxe: structural equality works for ADTs (`a == b` compares structure), but we may need alpha-equivalence (rename vars). Mitigate: normalize variable names before comparison.

## File Plan
```
src/core/math/
  Expr.hx           — ADT (extend with more constructors if needed)
  Parser.hx         — string → Expr (shunting-yard)
  Rewrite.hx        — rewrite engine + rule definitions
  Simplify.hx       — simplification rules (normalize, combine like terms)
  Solve.hx          — equation solving (isolate, inverse ops, quadratic formula)
  Calculus.hx       — diff and integrate
  Verify.hx         — step-by-step verification engine
  Print.hx          — Expr → LaTeX string

src/web/
  Api.hx            — rewritten: calls Inference directly instead of XHR

Remove:
  backend/           — entire Python/SymPy directory
```
