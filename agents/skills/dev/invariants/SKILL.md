---
name: invariants
description: Finds the implicit invariants of a codebase, the rules that the code needs but does not state. It proves each one with a type, a formal tool, or bounded checks, or finds a counterexample. Use it to find hidden assumptions. To verify one property in depth and keep a project check, use the create-formal-verification-skill skill.
---

# Invariants

The argument is a path or a module. An empty argument uses the core data and state code of the repo.

## Steps

1. Find the candidates. Read the code for these signs:
   - Asserts, comments such as "must", "never", or "always", and checks that throw.
   - Fields that change together, ordered steps, locks, retries, and state changes.
   - Values that callers expect: not null, sorted, unique, in a range, or equal to a sum.
2. Write each invariant as one exact rule that a machine can check. Record the code that depends on it.
3. Select the strongest check that fits each invariant:
   - **Type:** make the bad state impossible to write, for example with a discriminated union or a branded type.
   - **Proof or model check:** use TLA+, Alloy, Dafny, Kani, CBMC, or an SMT solver for state, concurrency, and arithmetic.
   - **Bounded check:** use property-based tests or fuzzing with a stated bound.
4. Run each check. Record the result as proved, checked to a bound, or a counterexample.
5. For each counterexample, write the shortest input or step order that breaks the rule. Write a test that fails with it.

## Hard stops

- Do not call a bounded check a proof. State the bound.
- Do not fix a counterexample. Report it. The user decides if the code or the invariant is wrong.
- Write each assumption of a model, such as a fair scheduler or a bounded queue.

## Output

A table with each invariant, its code locations, the check type, and the result. Give each counterexample with its failing test.
