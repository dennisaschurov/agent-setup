---
name: write-plan
description: Write an implementation plan, grill the user to establish shared understanding, review it, and fix it. Use when the user says /write-plan or wants a plan written for a feature or fix.
---

# Write Plan

Write one reviewed plan in the current checkout. Do not create a worktree, edit code, or run tests.

```
/write-plan <goal>
```

## Select models

Follow [select-model](../select-model/SKILL.md) for one role: **reviewer** - flagship recommended. The main agent interviews and writes the plan.

## Interview

1. Start from any shared understanding already established in this session. Read applicable repository guidance, e.g. AGENTS.md, CONTEXT.md, or agent rule directories.
2. Restate the goal and derive its requirements. Look up facts in the environment instead of asking.
3. List unresolved decisions, ambiguities, assumptions, dependencies, and constraints. For each mechanism the goal adds, extends, or changes, look for a version that removes or narrows it. Treat extend versus remove-or-narrow as a decision.
4. Ask the user. Batch independent questions in one response, grouped by decision-tree branch. Ask a dependent question only after its parent is answered. Give each question a plain explanation and your recommended answer.
5. Repeat until only low-stakes assumptions remain. Summarize the shared understanding, including those assumptions, and wait for confirmation.

## Write plan

Derive a kebab-case `{slug}` and write `.cursor/plans/{slug}.md` with:

- title, followed by the required cost estimate
- goal
- approach: mechanisms added, changed, or removed, plus rejected alternatives and why
- ordered tasks with likely files
- risks and accepted assumptions
- measurable completion criteria

Specify what the interview decided. Mark anything left open as the implementer's choice.

## Review plan

1. Delegate to a fresh `generalPurpose` subagent on the reviewer model:

```
Read .cursor/plans/{slug}.md and the repository code it references. Review it step by step for ambiguities, contradictions, unclear sections, and missing or unmeasurable completion criteria. For each mechanism, judge whether its complexity is warranted and name a simpler alternative if one exists.
Return only location | problem | simpler alternative (if any), then
clarification questions. Do not rewrite or paste the plan.
```

2. Fix unambiguous findings directly. Put clarification questions and every simpler-alternative finding to the user in one response, each with a plain explanation and your recommended answer. Skip when none exist.
3. Fold accepted answers into the plan. Record rejected alternatives under approach.
4. Reply with a short summary of the plan and ask whether to continue with [implement-plan](../implement-plan/SKILL.md). A yes starts it immediately with `.cursor/plans/{slug}.md`.
