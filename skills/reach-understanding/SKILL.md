---
name: reach-understanding
description: Interview the user until agent and user share an understanding of a goal, its requirements, and its open decisions. Use before planning, writing tickets, or building, when a skill says to reach understanding, or when the user says /reach-understanding or wants to be grilled on a goal.
---

# Reach Understanding

Interview the user about one goal until only low-stakes assumptions remain. Do not edit code, write files, or run tests. Run in the main chat: subagents cannot interview the user.

```
/reach-understanding <goal>
```

## Interview

1. Start from any shared understanding already established in this session. Read applicable repository guidance, e.g. AGENTS.md, CONTEXT.md, or agent rule directories.
2. Restate the goal and derive its requirements. Look up facts in the environment instead of asking.
3. List unresolved decisions, ambiguities, assumptions, dependencies, and constraints. For each mechanism the goal adds, extends, or changes, look for a version that removes or narrows it. Treat extend versus remove-or-narrow as a decision.
4. Ask the user. Batch independent questions in one response, grouped by decision-tree branch. Ask a dependent question only after its parent is answered. Give each question a plain explanation and your recommended answer.
5. Repeat until only low-stakes assumptions remain. Summarize the shared understanding, including those assumptions, and wait for confirmation.

If an answer changes the goal itself, restart from step 2. If the user declines to answer, adopt your recommended answer and record it as an assumption.

## Result

The confirmed summary is the shared understanding. It covers:

- goal
- requirements
- decisions and their answers, including rejected remove-or-narrow versions
- dependencies and constraints
- accepted assumptions

When another skill invoked this one, continue with that skill's next step and treat the summary as settled. Otherwise stop after confirmation.
