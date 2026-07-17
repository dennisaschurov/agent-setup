---
name: write-plan
description: Write an implementation plan, grill the user to establish shared understanding, review it, and fix it. Use when the user says /write-plan or wants a plan written for a feature or fix.
---

# Write Plan

Write one reviewed plan in the current checkout. Do not create a worktree, edit code, or run tests.

```
/write-plan <goal>
```

## Workflow

1. Verify that the `grilling` skill is available in this session. If it is unavailable, stop before creating a plan and direct the user to the [external prerequisites](../../README.md#external-prerequisites). Do not substitute another workflow.

2. Evaluate the user's goal and relevant prior context. Look up available facts, identify unresolved decisions, ambiguities, assumptions, dependencies, and constraints.

3. Apply the attached `grilling` skill in the main chat. Scale the grilling to the remaining uncertainty: ask every material decision one at a time with a recommendation; when no material decision remains, still ask one confirmation that the agent's interpretation is correct. Continue only after shared understanding.

4. Follow [select-model](../select-model/SKILL.md):

   - **(1) writer** - flagship recommended.
   - **(2) reviewer/fixer** - flagship recommended.

5. Derive a kebab-case `<slug>`. Delegate to a `generalPurpose` subagent on model (1):

```
Goal: {goal}
Decisions: {grilling outcome and user instructions}
Read applicable repository guidance, e.g. AGENTS.md, CONTEXT.md, or other agent rule directories.
Write .cursor/plans/{slug}.md with title, required cost estimate, goal, approach,
ordered tasks, likely files, risks, and measurable completion criteria.
Do not implement code. Do not echo this prompt back.
```

6. Delegate to a fresh `generalPurpose` subagent on model (2). Apply the exact `/review-plan` contract inline because subagents cannot invoke slash commands:

```
Read .cursor/plans/{slug}.md. Review it step-by-step for ambiguities,
contradictions, and unclear sections. Return only location + problem for each
finding, then specific clarification questions. Do not rewrite or paste the plan.
```

7. Relay clarification questions with `AskQuestion`. Skip when none exist.

8. Delegate one fix pass to `generalPurpose` on model (2):

```
Findings: {from review}
Answers: {from user, or none}
Edit .cursor/plans/{slug}.md to resolve every finding and fold in the answers.
Preserve the cost estimate. Return only a one-line edit summary.
```

9. Ask whether to continue with [implement-plan](../implement-plan/SKILL.md). A yes starts it immediately with `.cursor/plans/{slug}.md`.
