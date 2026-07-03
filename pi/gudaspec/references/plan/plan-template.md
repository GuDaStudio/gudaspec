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

<Distilled from requirement.md and codebase verification — constraints,
integration points, tech selections, test conventions that the implementation
agent follows across all phases>

### Constraints

| ID | Constraint | Source | Impact |
|----|-----------|--------|--------|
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

### Test Conventions

<If test_level >= 1: framework, directory structure, naming, fixtures, assert
style, style reference files. Extracted during Step 1 codebase verification.>

## Test Strategy

Level: <0|1|2>

<If Level 0:>
Run existing test suite after each phase. No new test files.

<If Level 1+:>
TDD workflow per phase (during implementation):
1. Multi-model approach consultation → user-aligned approach
2. Define acceptance criteria → user-approved
3. Generate test files based on acceptance criteria → verify RED
4. Implement → make tests pass
5. Multi-model review → fix → verify GREEN

## Phases Overview

| Phase | Goal | Depends On | Scope |
|-------|------|------------|-------|
| 1 | <goal> | — | <rough scope> |
| 2 | <goal> | Phase 1 | <rough scope> |

---

## Phase 1: <Phase Name>

### Goal
<What this phase achieves, in one sentence>

### Pre-conditions
- <What must be true before starting>
- <For Phase 1: usually "clean codebase, dependencies installed">

### Context Summary
<Everything the implementation agent needs to have a meaningful approach
discussion WITHOUT reading any other document. Include:
- Relevant architectural decisions from global design
- Integration points and constraints specific to this phase
- Existing code patterns the phase builds on or interacts with
- What this phase produces that later phases depend on>

### Scope
- Included: <what this phase covers, at behavior/feature level>
- Excluded: <what is explicitly deferred to later phases>

### Success Criteria
<Business-level outcomes, not file-level. What must be true for this phase
to be considered done. Detailed acceptance criteria are defined during
implementation after approach discussion.>

- [ ] <criterion 1: user-observable behavior or testable outcome>
- [ ] <criterion 2>

### Post-conditions
After this phase completes:
- <State description: what exists, what works, what next phase can rely on>

---

## Phase 2: <Phase Name>

### Pre-conditions
- Phase 1 success criteria all met
- <Phase 1 post-conditions>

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
3. Re-attempt the phase with adjusted approach consultation
4. If structural issue: return to plan phase for revision

## Completion

When all phases are complete:
- All phase acceptance criteria met
- Full test suite GREEN (if test_level >= 1)
- Implementation matches requirement scope
- All phase-N-spec.md documents archived under gudaspec/plans/$ARGUMENTS/
