---
name: bug-properties
description: Turns each bug that the repo fixed into a property-based test. It reads the fix commits, writes the general rule that each bug broke, and tests the rule with generated inputs. Use it to stop old bugs from coming back. For a new bug, use the fix skill.
---

# Bug properties

The argument is a path, a date, or a commit range. An empty argument uses the full git history.

## Steps

1. Find the fix commits. Search the commit subjects and bodies for `fix`, `bug`, and issue numbers. Read the linked issues and PRs. If you find more than 30, use the 30 newest. Tell the user.
2. For each fix, read the diff. Write the bug in one line: the input, the wrong result, and the correct result.
3. Group the bugs that break the same rule. Write the rule as a property, such as "parse(format(x)) equals x" or "the total is never negative".
4. Select the property-based test library of the language, such as Hypothesis, fast-check, proptest, or QuickCheck. Use the library that the repo already has.
5. Write one property test for each rule. Write a generator that can produce the input of the original bug.
6. Prove that each test can find its bug. Check out the parent of the fix commit in a temporary worktree. Run the test there. It must fail. If it does not fail, make the generator better.
7. Run all the new tests on the current code. They must pass. A failure is a new bug. Report it. Do not fix it.

## Hard stops

- Do not keep a test that passes on the code with the bug.
- Do not write a test that only repeats the one example from the bug. Each test must generate inputs.

## Output

A table with each fix commit, its property, its test, and the result on the code with the bug and on the current code. List the bugs that no property covers, and why.
