---
name: ablate
description: Audits the agent text of a repo, such as AGENTS.md, skills, rules, and spec docs. It converts each rule that a machine can enforce into a lint, a type, or a test. Then it runs a blinded ablation eval to find which text helps, and deletes the text that fails. Use it to make agent instructions smaller and to prove their value. For one new rule, use the learn skill.
---

# Ablate

The argument is a repo path. An empty argument uses the current repo. Replace text with checks first. Keep text only when the eval proves its value.

## Steps

1. Make the inventory. List each doc, rule, and skill file with its byte size. Put each claim in one class:
   - **Restates code:** the code or the types already say it. Mark it for deletion.
   - **Enforceable:** a lint, a compiler check, a typed API, or a test can catch it.
   - **Judgment:** no check can catch it. Keep it only if it is short.
2. Convert each enforceable claim into a check in CI. Make the check fail on a bad example. Then delete the prose.
3. Delete the restated claims. Make the root instructions contain only the judgment claims.
4. Write the eval plan in a file. Commit it before the first run:
   - 1 or 2 real tasks from this repo, each with a rubric of objective scores and stress tests.
   - The prune rule, for example: "Drop the larger text set unless its median beats the smaller set by 2 points or more."
   - Conditions: A is the full text. B is the domain text only. C is the minimal root text, with no skills or extra docs.
5. Make one clean commit for each condition. The commits must differ only in the text under test.
6. Run 3 fresh, isolated agents for each condition. Give each agent the same model and the same task prompt. Use a new worktree for each run.
7. Audit each transcript. Record which files the agent opened. Record which text was only in the system prompt.
8. Strip the branch names, the SHAs, and the notes from each diff and its built output. Give the outputs random labels.
9. Grade the outputs with a separate judge model and with automated probe tests. Unblind only after all grades exist.
10. Apply the prune rule from step 4. Show the scorecard and the text that fails. Wait for approval.
11. Delete the approved text.
12. For each failure mode that occurs in 2 or more runs, add a test or a lint. Do not add prose.

## Hard stops

- Do not change the prune rule after the first run.
- Do not grade an output when you know its condition.
- Give the eval agents no secrets, no push access, and no access to shared resources.
- Do not delete a limit from the Security rules, the approval rule, or the push rule.

## Output

The inventory table, the checks that replaced prose, the scorecard for each condition, the files that no agent opened, where text helped or hurt, and the deleted text.
