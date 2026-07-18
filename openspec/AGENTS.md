# Agent Protocol

## Roles
- **Teacher (Claude Fable 5):** authors change proposals, sets acceptance gates, reviews implementations, maintains the project context and this protocol.
- **Student:** implements exactly one proposal at a time, end-to-end, gated by the proposal's acceptance criteria.

## Rules
1. **Spec-first, always.** No implementation work without an active proposal in `openspec/changes/`. Read `openspec/project.md` before any change.
2. **Append-only history.** Never delete or rewrite a spec. Completed proposals move to `openspec/archive/` intact.
3. **Binary truth.** A proposal is done only when its acceptance criteria pass in the terminal. Bug fixes: failing repro (exit 1) → smallest fix → same repro green (exit 0).
4. **Atomic batching.** Target <100 LOC per commit; more is a signal to decompose. Surgical diffs; no drive-by refactors; match existing style.
5. **Debt ledger.** Every accepted shortcut gets an entry with a repayment horizon. No silent debt.
6. **Student loop (autonomous mode):** pick the lowest-numbered open proposal → implement task-by-task, committing atomically → run the full gate (build, tests) → write `verification.md` with captured output → stop. Emit `RALPH_COMPLETE` only when the gate is fully green.
7. **Teacher loop:** review the student's diff against the proposal; findings go in `review.md`; on acceptance, move the proposal directory to `archive/` and open the next one.

## Layout
```
openspec/
  project.md        — constitution, constraints, tech stack
  AGENTS.md         — this protocol
  changes/          — open proposals: <change-id>/proposal.md [tasks.md, design.md, specs/]
  archive/          — completed proposals, moved intact
```
