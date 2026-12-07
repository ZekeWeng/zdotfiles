---
name: improve
description: Reviews a diff or a PR, then makes it better. It chains the critique, fix, distill, invariants, bug-properties, and speedup skills on the changed code, then reviews the result again. Use it when you want the defects fixed and the code made smaller and stricter, not only a list of findings. For findings only, use the critique skill.
---

# Improve

The argument is a PR number, a path, or no text for the staged diff. Add `deep` to use the deep mode of critique. Change only the code in the diff and the tests for it.

## Steps

1. Get the target. For a PR, check it out in a new worktree. If the PR author is not the user, ask before you run its code.
2. Run the tests, the type checker, and the linter. Record the results as the baseline.
3. Review the diff with the critique skill. Show the findings and the plan for the next steps. Wait for approval.
4. For each blocking finding, use the fix skill. Each fix needs a test that fails before the fix.
5. Use the distill skill on the changed code only. Do not distill code outside the diff.
6. If the diff changes state, data shapes, or concurrency, use the invariants skill on that code. Make each invariant a type where possible.
7. If the diff fixes a bug, use the bug-properties skill on that fix only.
8. If the diff touches a hot path, or a finding is about speed, use the speedup skill. Skip this step if no benchmark can measure the path.
9. Run the checks from step 2. All must pass. A test that passed in the baseline must still pass.
10. Review the new diff with the critique skill. If it finds a blocking defect, go back to step 4 once.

## Hard stops

- Do not change behavior that the diff did not change, unless a finding shows that the behavior is a bug.
- Do not comment on the PR.
- Skip a step that does not apply. Write the reason in one line.

## Output

- The first and the second verdict.
- The fixed findings and the open findings.
- The line and branch counts before and after.
- The new tests and invariants, and the speed results if measured.
- The skipped steps, with the reasons.
- For a PR, the worktree path. The changes stay there, not committed.
