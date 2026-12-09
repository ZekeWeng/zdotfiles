---
name: distill
description: Cuts code to the smallest form that keeps its behavior. It questions each abstraction and cuts the branches and the lines by 2 to 4 times. It makes the types strict with discriminated unions. Use it when code is too large or too abstract. For a small cleanup of changed code, use the simplify skill. For a bug, use the fix skill.
---

# Distill

The argument is a path, a diff, or `staged`. An empty argument uses the files in `git status --short`. The external behavior must not change. Internal APIs can change.

## Steps

1. Count the lines and the branches in the target. Branches are `if`, `else`, `case`, `?:`, `&&`/`||` guards, and `try`. Set the goal: 2 to 4 times fewer of each.
2. Run the tests that cover the target. If no test covers it, write a check that gives the same result each time. Stop if no check can show the behavior before and after.
3. Find the lint rules. Read the lint config of the repo. If the config is not strict, search the web for the current strict lint rules for AI code in that language. Examples are `typescript-eslint` `strict-type-checked`, `switch-exhaustiveness-check`, `no-explicit-any`, Ruff with all rules, and `mypy --strict`. Write the rules that you will apply.
4. Question each abstraction from the top down. For each class, interface, layer, wrapper, factory, option, and helper, ask: "Does a second real caller use this?" If not, put its code inline. Delete it.
5. Cut the branches:
   - Replace flags, optional fields, and type checks with a discriminated union and one exhaustive `switch` or `match`.
   - Make invalid states impossible to write in the types. Delete the checks that the types now make unnecessary.
   - Delete defensive checks for states that no caller can make. Validate data once, at the boundary.
6. Make the types strict. Remove `any`, unsafe casts, and unchecked `None` or `null`. Give each function explicit parameter and return types.
7. Run the tests, the type checker, and the linter with the rules from step 3. All must pass.
8. Count the lines and the branches again. If the goal is not met, go back to step 4 once. Then report the real numbers.

## Hard stops

- If a test fails, revert that cut. Do not change the test to make it pass.
- Do not cut lines with denser code, such as long one-line expressions or clever tricks. The code must be easier to read.
- Do not change a public API, a file format, or a wire format without approval from the user.
- Do not add a lint rule to the repo config without approval from the user.

## Output

- A table with the lines and the branches before and after.
- The deleted abstractions.
- The lint rules that you applied, with their sources.
- The check results.
