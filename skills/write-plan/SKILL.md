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

Follow [reach-understanding](../reach-understanding/SKILL.md) for `<goal>`. Write the plan once the user confirms the summary.

## Write plan

Derive a kebab-case `{slug}` and write `.cursor/plans/{slug}.md` with:

- title, followed by the required cost estimate
- goal
- approach: mechanisms added, changed, or removed, plus rejected alternatives and why
- PR split: one PR, or a sequence of independently mergeable PRs (no stacked PRs) when any repo's change is large
- ordered tasks with likely files
- risks and accepted assumptions
- measurable completion criteria

Specify what the interview decided. Mark anything left open as the implementer's choice.

## Review plan

1. Delegate to a fresh `generalPurpose` subagent on the reviewer model:

```
Read .cursor/plans/{slug}.md and the repository code it references. Review it step by step for ambiguities, contradictions, unclear sections, and missing or unmeasurable completion criteria. For each mechanism, judge whether its complexity is warranted and name a simpler alternative if one exists. If any repo's change is large (roughly >400 non-test lines, multiple schema changes, or distinct concerns), flag whether it splits cleanly into independently mergeable PRs with no dead schema or horizontal layer splits.
Return only location | problem | simpler alternative (if any), then
clarification questions. Do not rewrite or paste the plan.
```

2. Fix unambiguous findings directly. Put clarification questions and every simpler-alternative finding to the user in one response, each with a plain explanation and your recommended answer. Skip when none exist.
3. Fold accepted answers into the plan. Record rejected alternatives under approach.
4. Reply with a short summary of the plan and ask whether to continue with [implement-plan](../implement-plan/SKILL.md). A yes starts it immediately with `.cursor/plans/{slug}.md`.
