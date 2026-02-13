## Purpose

Write a complete, runnable test file that serves as the TDD contract for an
implementation phase. All tests are designed to FAIL initially — the
implementation agent will make them pass.

## Rules

- Write only tests. Do not write any implementation code.
- All tests should fail when run before implementation (RED state).
- Follow the project's existing test conventions exactly.
- Cover all behavior specifications for the phase.
- Include descriptive docstrings on each test.
- Add clear failure messages in assertions.

## Required Inputs

Before writing, gather these from the plan context:

1. **Phase goal**: Brief description of what is being built.

2. **Interface definitions**: Exact function/class signatures with type hints
   and docstrings. These are the interfaces the implementation will create.

3. **Behavior specifications**: For each interface, the expected behaviors:
   - Normal input → expected output
   - Invalid input → expected error and reason
   - Edge cases → expected behavior

4. **Project test conventions** (extracted during Step 1):
   - Framework (pytest/unittest/jest/...)
   - Directory structure and file naming
   - Function/method naming pattern
   - Common fixtures and setup patterns
   - Assert style and patterns
   - Mocking library and patterns

5. **Style reference**: 1 complete existing test file from the project
   to match style.

## Output Structure

Write to the exact file path specified by the plan agent.

- Group tests logically (by class or by feature).
- Use project fixtures and patterns.
- Cover all behavior specs — verify coverage before finishing.

## Property Tests (Level 2 only)

If test_level == 2, additionally write property-based tests:

- Use the project's property testing library (hypothesis/fast-check/...).
- For each invariant:
  - Define input generation strategy
  - Assert what must always hold
- Write to a separate property test file path specified by the plan agent.