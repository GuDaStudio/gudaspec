# GudaSpec: Implementation

Execute the approved plan phase by phase. Each phase is a self-contained execution unit that includes multi-model approach consultation, user alignment, TDD, and multi-model review. After each phase: stop, update plan, prompt user to /new.

## Interaction Rules

- User IS involved in: model selection (approach + review), implementation approach discussion, acceptance criteria approval, manual verification
- User is NOT involved in: code-level implementation details, test case design, review finding triage
- Multi-model workflows: user selects which models participate; the consultation and review loops themselves are internal
- Do not ask user about code-level decisions (variable names, internal refactors, style choices)
- Do ask user about approach-level decisions (architecture patterns, interface design direction, scope trade-offs)

## Decision Boundary (Per Phase)

| User decides | Agent decides |
|---|---|
| Which models to consult/review with | How to synthesize model proposals |
| Implementation approach (through discussion) | Specific code implementation |
| Acceptance criteria | Which tests to write, what they test |
| Manual verification results | Review finding triage and fixes |
| Go/no-go after review | Code style, patterns, optimization |

## Workflow

### Step 0: Load Plan and Determine Phase

```bash
cat gudaspec/plans/$ARGUMENTS/plan.md
```

Determine starting phase:
- If specific phase given in arguments → start there
- If no phase specified → find first phase not marked complete
- If all phases complete → report completion

Verify pre-conditions for the target phase:
- Previous phase marked complete (if not Phase 1)
- Referenced source files exist at expected locations

If pre-conditions fail, report the issue and stop. Do not attempt to fix pre-condition failures.

### Step 1: Multi-Model Approach Consultation

Read plan.md's phase goal, scope, context summary, and technical context. Read relevant source files to build codebase context.

Follow [multi-model.md](./multi-model.md) Pattern A:

1. Discover available models (read `~/.pi/agent/models.json`, group by vendor)
2. Ask user which models to consult (multiSelect)
3. Launch `planner` subagents with selected models in parallel, each proposing an implementation approach
4. Synthesize all proposals into a recommended approach

If user opts out of multi-model: design the approach internally, still present to user in Step 2.

### Step 2: Research-Question Loop

Present the synthesized approach to the user. Conduct an exhaustive discussion:

- Explain the recommended approach and the rationale
- Highlight where models diverged and why the synthesis chose one direction
- Ask targeted questions about any open design decisions
- Traverse each branch of the design tree until consensus is reached
- If new information surfaces that requires codebase research, do it before
  continuing the discussion

Termination condition: the user has explicitly confirmed the implementation approach, no assumptions remain about what the user intended, and all design decisions have been validated.

After consensus, save the agreed approach to `gudaspec/plans/$ARGUMENTS/phase-N-spec.md` with:
- Phase goal (from plan.md)
- Agreed implementation approach (file creates/modifies, interfaces, behaviors)
- Design decisions and rationale
- Risk areas and mitigations

### Step 3: Define Acceptance Criteria

Convert the agreed approach into a quantifiable acceptance criteria table. Each criterion must be:
- Specific and measurable (test command, behavior check, or user-observable outcome)
- Binary pass/fail (no subjective criteria)

Present the table to the user for approval. Do not proceed until the user explicitly approves.

Append the approved table to `phase-N-spec.md`.

### Step 4: Generate Test Files and Verify RED

If test_level < 1: skip to Step 5.

Design and write test files based on the acceptance criteria. Follow the guidelines in [test-writer-prompt.md](./test-writer-prompt.md).

After writing each test file:
- Verify it follows project test conventions (from plan.md technical context)
- Verify all acceptance criteria with automated checks are covered
- Verify no implementation code is included
- Run the test file to confirm all tests fail (RED state)

If test_level == 2, additionally write property-based tests.

Update `phase-N-spec.md` with test file paths and test case list.

### Step 5: Implement

Read the implementation approach from `phase-N-spec.md`. Implement exactly as agreed:
- CREATE files with defined interfaces and behaviors
- MODIFY files at specified locations with specified changes
- Follow reference patterns cited in the spec
- Respect all constraint reminders

### Step 6: Run Tests

If test_level < 1: skip to Step 7.

Run the phase tests:
- If GREEN → proceed to Step 7
- If tests fail → diagnose from error output, fix, re-run
- If unable to reach GREEN after 3 attempts: report the specific test, error message, and diagnosis. Ask user: provide more context / skip test and mark as tech debt / return to approach discussion.

### Step 7: Multi-Model Review

Follow [multi-model.md](./multi-model.md) Pattern B:

1. Discover available models (read `~/.pi/agent/models.json`, group by vendor)
2. Ask user which models to review with (multiSelect)
3. Launch `reviewer` subagents with selected models in parallel, each with a distinct review angle
4. Synthesize findings, classify by severity
5. Fix critical and minor issues, re-run tests to confirm GREEN
6. If significant fixes were made, re-submit for review (max 3 rounds)
7. Accept remaining nit items, note them in phase completion record

If user opts out of multi-model: do a self-review of the diff, still proceed to verification.

### Step 8: Automated Verification

Run all automated checks from the phase's acceptance criteria. All must pass. If any fail, diagnose and fix, then re-run the full suite.

### Step 9: Manual Verification (if applicable)

If acceptance criteria include manual verification items:
- Present them to the user as a checklist of user-observable behaviors
- Ask user: 全部通过 / 发现问题（请描述）
- If user reports a problem: diagnose, fix, re-run automated tests, ask user to re-verify

If no manual items: skip this step.

### Step 10: Phase Completion

After all verification passes (automated + manual if applicable + multi-model review converged):

1. Update plan.md with the phase completion record:
   - Timestamp
   - Commit hash
   - Models used for consultation and review
   - Review rounds
   - Notes on any deviations or deferred items

2. Ask user whether to commit changes following the project's existing commit message conventions. Include the requirement ID and phase number.

### Step 11: Determine Next

- If more phases remain: report progress (completed vs remaining phases), prompt user to `/new` then re-enter `/skill:gudaspec implementation $ARGUMENTS`. Stop here.
- If all phases complete: report completion summary (per-phase stats, total tests, review status), direct user to create PR or archive.

## Exit Criteria (Per Phase)
Before completing all the following acceptance conditions, do not automatically exit the current task:
- Plan loaded and target phase determined
- Multi-model approach consultation completed (or user opted out)
- Research-Question Loop reached consensus with user
- Acceptance criteria table approved by user
- Test files generated and verified RED (if test_level >= 1)
- Implementation completed per agreed approach
- Tests GREEN (if test_level >= 1)
- Multi-model review converged or max rounds reached (or user opted out)
- All automated verification passed
- Manual verification passed (if applicable)
- Phase completion record saved to plan.md
- User prompted to /new for next phase (or completion reported)
