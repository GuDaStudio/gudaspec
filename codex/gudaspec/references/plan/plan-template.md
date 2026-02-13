---
requirement_id: <$ARGUMENTS>
created: <ISO timestamp>
status: approved
test_level: <0|1|2>
total_phases: <N>
requirement_ref: gudaspec/research/<$ARGUMENTS>/requirement.md
git_commit: <current commit hash>
branch: <current branch>
---

# Implementation Plan: <Requirement Title>

## Requirement Summary

<Distilled from requirement.md — enough for implementation agent to understand
WHAT is being built and WHY, without needing to read requirement.md>

### Scope
- <feature 1>: <behavior>
- <feature 2>: <behavior>

### Key Business Rules
- <rule 1>
- <rule 2>

### Boundary
- Included: <items>
- Excluded: <items>

## Technical Context

<Distilled from requirement.md — constraints, integration points, tech
selections that the implementation agent follows>

### Constraints

| ID | Constraint | Source | Impact on Implementation |
|----|-----------|--------|--------------------------|
| HC-1 | <constraint> | `file:line` | <what to do/avoid> |

### Integration Points

| Location | Method | Purpose |
|----------|--------|---------|
| <file> | <call/extend/implement> | <what for> |

### Tech Selections

| Decision | Choice | Key Implication |
|----------|--------|-----------------|
| <topic> | <selection> | <what impl agent needs to know> |

### External Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| <pkg> | <ver> | <why needed> |

## Test Strategy

Level: <0|1|2>

<If Level 0:>
Run existing test suite after each phase. No new test files.

<If Level 1+:>
TDD workflow for implementation agent:
1. Run phase test file → observe RED (all tests fail)
2. Implement according to spec → make tests pass one by one
3. When all tests GREEN → phase complete

Generated test files:

| Phase | Test File | Tests | Status |
|-------|-----------|-------|--------|
| 1 | `<path>` | <N> | RED (pre-implementation) |
| 2 | `<path>` | <N> | RED (pre-implementation) |

## Phases Overview

| Phase | Goal | Depends On | Files | Tests |
|-------|------|------------|-------|-------|
| 1 | <goal> | — | <N> | <M> |
| 2 | <goal> | Phase 1 | <N> | <M> |

---

## Phase 1: <Phase Name>

### Goal
<What this phase achieves, in one sentence>

### Pre-conditions
- <What must be true before starting>
- <For Phase 1: usually "clean codebase, dependencies installed">

### Context Summary
<Everything the implementation agent needs to execute this phase WITHOUT
reading any other document. Include relevant architectural decisions,
patterns to follow, and relationships to existing code.>

### Implementation Spec

#### File: `<path>` (CREATE)

Purpose: <why this file exists>

```
<Interface definition: class/function signatures with docstrings>
<Behavior spec: bullet list of expected behaviors>
<Error handling: what errors to raise and when>
```

Reference pattern: `<existing file:lines>` — follow this style for <aspect>.

#### File: `<path>` (MODIFY)

Purpose: <what change and why>

```
<What to add/change>
<Where in the file (after function X, in class Y)>
<Expected interaction with existing code>
```

Constraint reminder: HC-1 — <what it means for this change>

### Tests

Test file: `<path>` (generated during planning, currently RED)

| Test | Scenario | Verifies |
|------|----------|----------|
| `test_<name>` | <one-line scenario> | <what behavior> |
| `test_<name>` | <one-line scenario> | <what behavior> |

<If Level 2, add:>
Property test file: `<path>`

| Property | Invariant |
|----------|-----------|
| `test_<name>` | <what must always hold> |

<If final phase and integration tests needed:>
Integration tests: to be written by implementation agent during this phase.
Scope: <what to integration-test, which cross-phase flows>

### Success Criteria

Automated:
- [ ] `<test command for this phase>` — all GREEN
- [ ] `<full test suite command>` — no regressions
- [ ] `<lint/type check command>` — no new issues

Manual (if any):
- [ ] <user-observable behavior: what to do, what to expect>
- [ ] <user-observable behavior: what to do, what to expect>

If no manual verification needed, omit the Manual section entirely.

### Post-conditions

After this phase completes:
- <File X exists with interface Y>
- <Module Z is importable and passes tests>
- <State description for next phase's agent>

### Estimated Scope
- Files: <N> (create: <A>, modify: <B>)
- Tests: <M> cases
- Approx. lines: <range>

---

## Phase 2: <Phase Name>

### Pre-conditions
- Phase 1 success criteria all passing
- `<Phase 1 test file>` — all GREEN

### Context Summary
<Include what Phase 1 produced that this phase builds on.
The implementation agent does NOT read Phase 1's spec — it reads this
context summary instead.>

<... same structure as Phase 1 ...>

---

## Rollback Strategy

If any phase fails and cannot be fixed within the session:
1. `git stash` or `git checkout .` to revert uncommitted changes
2. Re-read plan.md, identify the failure point
3. Re-attempt the phase with adjusted approach
4. If structural issue: return to plan phase for revision

## Completion

When all phases are complete:
- All phase test files GREEN
- Full test suite GREEN
- Implementation matches requirement scope