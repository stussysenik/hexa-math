# Tasks: pure-haxe-inference

## 1. Remove Python backend
- [ ] 1.1 Delete `backend/` directory entirely
- [ ] 1.2 Remove any references to backend setup from `Makefile` and `README`

## 2. Expression parser
- [ ] 2.1 Write `src/core/math/Parser.hx` — tokenizer (numbers, vars, operators, parens, function names)
- [ ] 2.2 Implement shunting-yard algorithm for infix → RPN → Expr ADT
- [ ] 2.3 Handle function calls: `sin(x)`, `cos(x)`, `sqrt(x)`, etc.
- [ ] 2.4 Handle equations: `=` operator produces `Eq(lhs, rhs)`
- [ ] 2.5 Error recovery: malformed input returns clear error message
- [ ] 2.6 Unit tests: parse → Expr round-trip for all supported forms

## 3. Rewrite engine
- [ ] 3.1 Write `src/core/math/Rewrite.hx` — apply rules exhaustively (fixed-point iteration)
- [ ] 3.2 Define rule type: `(Expr) -> Null<Expr>` (null = no match)
- [ ] 3.3 Write `src/core/math/Simplify.hx` with rules: constant folding, identity elimination, combining like terms, distribution
- [ ] 3.4 Write `src/core/math/ExprUtil.hx` — expression traversal helpers (map, fold, vars, depth)
- [ ] 3.5 Golden tests for every simplification rule

## 4. Equation solving
- [ ] 4.1 Write `src/core/math/Solve.hx` — isolate variable strategy
- [ ] 4.2 Implement linear solver (`ax + b = 0` → `x = -b/a`)
- [ ] 4.3 Implement quadratic solver (discriminant + quadratic formula)
- [ ] 4.4 Handle special cases (no variable, no solution, infinite solutions)
- [ ] 4.5 Golden tests for linear, quadratic, and edge cases

## 5. Calculus
- [ ] 5.1 Write `src/core/math/Calculus.hx` — differentiate method
- [ ] 5.2 Implement differentiation rules: power, sum, product, quotient, chain
- [ ] 5.3 Implement basic integration (power rule, sin, cos, exp, sum)
- [ ] 5.4 Golden tests for all differentiation and integration rules

## 6. Verification engine
- [ ] 6.1 Write `src/core/math/Verify.hx` — given problem + step sequence, replay and compare
- [ ] 6.2 Handle transformation types the engine can verify directly
- [ ] 6.3 Mark unknown transformations as `verified: false`
- [ ] 6.4 Unit tests for verification pass/fail scenarios

## 7. Expression printer
- [ ] 7.1 Write `src/core/math/Print.hx` — Expr → LaTeX string
- [ ] 7.2 Handle infix operators with correct precedence-parenthesization
- [ ] 7.3 Handle fractions, powers, function calls in LaTeX
- [ ] 7.4 Tests: Expr → LaTeX → parse back (round-trip where possible)

## 8. Web shell integration
- [ ] 8.1 Rewrite `src/web/Api.hx` — remove XHR, call inference engine directly
- [ ] 8.2 Wire up the solve flow: submit → parse → solve → steps → render
- [ ] 8.3 Remove `backend/` from project tree
- [ ] 8.4 Verify `make validate` green (build + all tests)

## 9. Validation
- [ ] 9.1 `haxe build/web.hxml` compiles without errors
- [ ] 9.2 Manual smoke test: open `www/index.html`, type a problem, see verified steps
- [ ] 9.3 Run all core tests via `utest` on `interp` target
- [ ] 9.4 `openspec validate pure-haxe-inference --strict --no-interactive` passes
