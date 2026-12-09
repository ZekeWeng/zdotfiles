---
name: improve
description: Reviews a diff or a PR, then makes it better. It uses the code-review skill, then the fix, distill, invariants, bug-properties, and speedup skills where they apply. It ends with a check of its own changes. Use it when you want the defects fixed and the code made smaller and stricter, not only a list of findings. For findings only, use the code-review skill.
---

# Improve

The argument is a PR number, a path, or no text for the staged diff. Add a level, such as `high`, to pass to the code-review skill. If the harness has no code-review skill, review the diff for correctness, security, and tests yourself. Change only the code in the diff and the tests for it.

## Steps

1. Get the target. For a PR, check it out in a new worktree. If the PR author is not the user, ask before you run its code.
2. Run the tests, the type checker, and the linter. Record the results as the baseline.
3. Review the diff with the code-review skill. Show the findings and the plan for the next steps. Wait for approval.
4. Make the approved changes. Use each skill below only when its condition is true:
   - **fix:** a blocking finding. Each fix needs a test that fails before the fix.
   - **distill:** the changed code has abstractions or branches that it does not need.
   - **invariants:** the diff changes state, data shapes, or concurrency.
   - **bug-properties:** the diff fixes a bug.
   - **speedup:** a finding is about speed, and a benchmark can measure the path.
5. The work is complete when the checks from step 2 pass, and a review of only your changes finds no blocking defect. If it finds one, fix it once. Then report.

## Hard stops

- Do not change behavior that the diff did not change, unless a finding shows that the behavior is a bug.
- Do not comment on the PR.

## Output

- The verdict before and after your changes.
- The fixed findings and the open findings.
- The line and branch counts before and after.
- The new tests and invariants, and the speed results if measured.
- The skills that you used, and why.
- For a PR, the worktree path. The changes stay there, not committed.
