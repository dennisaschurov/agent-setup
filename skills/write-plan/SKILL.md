---
name: write-plan
description: Write an implementation plan, review it, and fix it. Optionally grill the user first. Use when the user says /write-plan, wants a plan written for a feature or fix, or wants to be interviewed before planning.
---

# Write Plan

Write one reviewed plan in the current checkout. Do not create a worktree, edit code, or run tests.

```
/write-plan <goal>            regular plan
/write-plan <goal> /grill-me  interview first, then plan
```

## Workflow

1. Follow [select-model](../select-model/SKILL.md):

   - **(1) writer** - flagship recommended.
   - **(2) reviewer/fixer** - flagship recommended.

2. If the request includes `/grill-me`, `/grilling`, "grill me", or equivalent intent, apply the attached `grilling` skill in the main chat. Ask one decision at a time with a recommendation; look up facts. Continue only after shared understanding. Otherwise use the user's instructions directly.

3. Derive a kebab-case `<slug>`. Delegate to a `generalPurpose` subagent on model (1):

```
Goal: {goal}
Decisions: {grilling outcome, or user instructions}
Read applicable repository guidance, e.g. AGENTS.md, CONTEXT.md, or other agent rule directories.
Write .cursor/plans/{slug}.md with title, required cost estimate, goal, approach,
ordered tasks, likely files, risks, and measurable completion criteria.
Do not implement code. Do not echo this prompt back.
```

4. Delegate to a fresh `generalPurpose` subagent on model (2). Apply the exact `/review-plan` contract inline because subagents cannot invoke slash commands:

```
Read .cursor/plans/{slug}.md. Review it step-by-step for ambiguities,
contradictions, and unclear sections. Return only location + problem for each
finding, then specific clarification questions. Do not rewrite or paste the plan.
```

5. Relay clarification questions with `AskQuestion`. Skip when none exist.

6. Delegate one fix pass to `generalPurpose` on model (2):

```
Findings: {from review}
Answers: {from user, or none}
Edit .cursor/plans/{slug}.md to resolve every finding and fold in the answers.
Preserve the cost estimate. Return only a one-line edit summary.
```

7. Ask whether to continue with [implement-plan](../implement-plan/SKILL.md). A yes starts it immediately with `.cursor/plans/{slug}.md`.
