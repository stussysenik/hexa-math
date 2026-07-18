## ADDED Requirements

### Requirement: Symbolic Expression Parsing
The system SHALL parse a string of math input into an `Expr` ADT using operator-precedence parsing (shunting-yard algorithm).

#### Scenario: Parse polynomial
- **WHEN** the input is `"x^2 + 3*x + 2"`
- **THEN** the output SHALL be `Add(Add(Pow(Var("x"), Num(2)), Mul(Num(3), Var("x"))), Num(2))`

#### Scenario: Parse equation
- **WHEN** the input is `"x^2 + 3x + 2 = 0"`
- **THEN** the output SHALL be `Eq(Add(Add(Pow(Var("x"), Num(2)), Mul(Num(3), Var("x"))), Num(2)), Num(0))`

#### Scenario: Reject malformed input
- **WHEN** the input is `"x + * y"`
- **THEN** the system SHALL return an error result

### Requirement: Expression Simplification
The system SHALL simplify expressions using algebraic rewrite rules, including combining like terms, constant folding, and basic identities.

#### Scenario: Combine like terms
- **WHEN** the expression is `2x + 3x`
- **THEN** the simplified form SHALL be `5x`

#### Scenario: Constant folding
- **WHEN** the expression is `2 + 3`
- **THEN** the simplified form SHALL be `5`

#### Scenario: Identity elimination
- **WHEN** the expression is `x * 1`
- **THEN** the simplified form SHALL be `x`

#### Scenario: Multiply by zero
- **WHEN** the expression is `x * 0`
- **THEN** the simplified form SHALL be `0`

### Requirement: Equation Solving
The system SHALL solve linear and quadratic equations by isolating the variable and applying inverse operations.

#### Scenario: Solve linear equation
- **WHEN** solving `2x + 3 = 7`
- **THEN** the solution SHALL be `x = 2`

#### Scenario: Solve quadratic equation
- **WHEN** solving `x^2 - 5x + 6 = 0`
- **THEN** the solutions SHALL be `x = 2` and `x = 3`

#### Scenario: No solution
- **WHEN** solving `0x = 5`
- **THEN** the result SHALL indicate no solution

### Requirement: Differentiation
The system SHALL compute derivatives using standard calculus rules (power rule, sum rule, product rule, chain rule).

#### Scenario: Power rule
- **WHEN** differentiating `x^3`
- **THEN** the result SHALL be `3 * x^2`

#### Scenario: Sum rule
- **WHEN** differentiating `x^2 + sin(x)`
- **THEN** the result SHALL be `2*x + cos(x)`

### Requirement: Integration
The system SHALL integrate expressions using a table of known integrals and reverse differentiation.

#### Scenario: Power rule integration
- **WHEN** integrating `x^2`
- **THEN** the result SHALL be `x^3 / 3`

#### Scenario: Known integral
- **WHEN** integrating `cos(x)`
- **THEN** the result SHALL be `sin(x)`

### Requirement: Step-by-Step Verification
The system SHALL verify each step of a solution by replaying the transformation through its own inference engine.

#### Scenario: Verified step
- **WHEN** a step claims `2x + 3x` simplifies to `5x`
- **THEN** the step SHALL be marked as `verified: true`

#### Scenario: Unverifiable step
- **WHEN** a step performs a transformation beyond the engine's capability
- **THEN** the step SHALL be marked as `verified: false` (pending)

### Requirement: Direct Inference (no XHR)
The web shell SHALL call the math engine directly as an in-process Haxe function, not via XHR or any network request.

#### Scenario: Solve via direct call
- **WHEN** the user submits a problem
- **THEN** `Api.hx` SHALL invoke the core math engine directly and return the result synchronously

#### Scenario: Zero network requests
- **WHEN** the app loads and a problem is solved
- **THEN** there SHALL be zero XMLHttpRequest or fetch calls to any backend
