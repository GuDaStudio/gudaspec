# GudaSpec: Implementation

Execute the approved plan phase by phase. After each phase: stop, update plan, prompt user to /clear.

## Interaction Rules

- Do not ask user about code-level decisions.
- Multi-model review is an internal iterative loop — user is not involved.
- User interaction limited to: manual verification results (when plan specifies), plan-reality conflicts that affect scope.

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
- Pre-generated test files exist (if test_level >= 1)
- Referenced source files exist at expected locations

If pre-conditions fail, report the issue and stop. Do not attempt to fix pre-condition failures.

### Step 1: Run Pre-generated Tests (if test_level >= 1)

If test_level < 1: skip this step.

Run the test command from plan's success criteria. Confirm RED status — all tests should fail because implementation doesn't exist yet.

If tests unexpectedly pass: the feature may already exist or tests are wrong. Stop and report.

### Step 2: Implement

Read the implementation spec for each file change. Implement exactly as specified:
- CREATE files with defined interfaces and behaviors
- MODIFY files at specified locations with specified changes
- Follow reference patterns cited in the spec
- Respect all constraint reminders

### Step 3: Run Tests again(if test_level >= 1)

If test_level < 1: skip this step.

After implementation, run the phase tests and enter a specific branch: 
- If GREEN → proceed to review(Step 4). 
- If tests fail → diagnose from error output, fix(Step 2). 
- If unable to reach GREEN after 3 implementation attempts: report the specific test, error message, and diagnosis. Present options via `AskUserQuestions`: provide more context to continue / skip test and mark as tech debt / return to plan phase.

### Step 4: Multi-Model Review Loop

This is an internal iterative process. The user is not involved.

Send the complete diff of this phase's changes to both review models(Codex mcp__codex__codex, Gemini mcp__gemini__gemini) in parallel, using the prompt templates from the file above.

After receiving both reviews:
- Both LGTM → proceed to verification.
- Issues found → classify by severity (critical / minor / nit). Fix critical and minor issues, re-run tests to confirm still GREEN, re-submit for review.
- Models disagree → evaluate the flagged issue on its merits. If valid: fix. If false positive: note reasoning, proceed.
- Maximum 3 review rounds. If not converging, accept remaining minor/nit items and note them in the phase completion record.

### Step 5: Automated Verification

Run all automated checks listed in the phase's Success Criteria. All must pass. If any fail, diagnose and fix, then re-run the full suite.

After all automated checks pass, check whether the phase has manual verification items.

### Step 6: Manual Verification (if applicable)

If no manual items in Success Criteria, skip this step.

If manual items exist: present them to the user as a checklist of user-observable behaviors.

Use `AskUserQuestions` with options: 全部通过 / 发现问题（请描述）.

If user reports a problem: diagnose, fix, re-run automated tests, then ask user to re-verify.

### Step 7: Phase Completion

After all verification passes (automated + manual if applicable + dual LGTM), update plan.md with the phase completion record (timestamp, commit hash, review rounds, notes on any deviations).

Use `AskUserQuestions` ask user whether Commit changes following the project's existing commit message conventions. Include the requirement ID and phase number.

### Step 8: Determine next
Enter a specific brach:

- If more phases remain: report progress, list completed and remaining phases, prompt user to `/clear` then re-enter `/gudaspec implementation $ARGUMENTS`. Stop here — do not proceed to the next phase.

- If all phases complete, report completion summary (per-phase stats, total tests, review status) and direct user to create PR or archive.