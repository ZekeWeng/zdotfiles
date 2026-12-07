---
name: halve
description: Deletes half of a codebase, or as much as possible, with no change in behavior. It finds dead code, unused dependencies, duplicate modules, and features that no caller uses. Use it for a whole repo or a large folder. For one file or one module, use the distill skill.
---

# Halve

The argument is a path. An empty argument uses the whole repo. Set the goal to 50% fewer lines. The behavior that users and callers see must not change.

## Steps

1. Count the lines of code for each folder and each dependency. Exclude generated files and vendored files.
2. Run the full test suite and the build. Record the results. If the coverage is low, write tests for the public entry points first.
3. Find the candidates:
   - Dead code: files, exports, and functions that no entry point reaches. Use a dead-code tool for the language.
   - Unused dependencies, and dependencies that do a task that the standard library can do.
   - Duplicate modules and copied code. Keep one copy.
   - Features, flags, and config options that no caller or user uses. Search the logs, the configs, and the call sites.
   - Abstractions with only one implementation.
4. Sort the candidates by the number of lines that each deletes.
5. Delete one candidate at a time. Run the build and the tests after each deletion. Revert a deletion that breaks a check.
6. Count the lines again.

## Hard stops

- Ask the user before you delete a public API, a CLI flag, a config option, or a feature that users can see.
- Do not delete tests to make the count smaller.
- If no test covers a candidate, and you cannot prove that nothing uses it, list it for the user. Do not delete it.

## Output

The line counts before and after for each folder, the deletions with their line counts, the candidates that need approval, and the check results.
