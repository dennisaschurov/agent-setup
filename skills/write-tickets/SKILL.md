---
name: write-tickets
description: Write tickets for a feature or fix. Use when the user says /write-tickets or wants tickets written for a feature or fix.
---

# Write Tickets

Reach shared understanding of a goal, then create Linear tickets for it in one project. Do not edit code or run tests.

```
/write-tickets <goal>
```

## Select models

Follow [select-model](../select-model/SKILL.md) for one role: **reviewer** - flagship recommended. The main agent interviews and writes the plan.

## Prerequisites

Collect these in the first interview batch, together with the first goal questions:

1. **Project:** require a Linear project link. Do not create tickets without one. Fetch it with `get_project` to confirm it exists and to read its team; ask if it has several teams.
2. **Assignee:** require an answer: a Linear user, `me`, or unassigned. Unassigned is a valid answer. Resolve a named user to exactly one Linear user and ask if the match is ambiguous.
3. **Milestones:** list the project's milestones with `list_milestones`. Do not invent milestones; if the project has none, tickets get no milestone.

## Interview

Follow [reach-understanding](../reach-understanding/SKILL.md) for `<goal>`. Treat the ticket split, the dependencies between tickets, and each ticket's milestone as decisions, and recommend one existing milestone or none per ticket. The confirmed summary includes the proposed tickets with title and milestone.

## Create tickets

1. Search the project with `list_issues` for existing tickets that cover the same work. Ask before creating a likely duplicate.
2. For each ticket, write a concise outcome-oriented title and a short specification. Include all decisions made in the interview and collected via the shared understanding.
3. Create each ticket with `save_issue`, setting team, project, state, milestone (if any), and assignee (omit when unassigned). Set `state` to `Backlog` unless the interview chose another. Create blockers first and link dependents with `blockedBy`.

## Response

Reply in chat with the project link, the assignee, and one row per created ticket:

| Ticket                            | Title | Milestone         |
| --------------------------------- | ----- | ----------------- |
| [ENG-123](https://linear.app/...) | Title | Milestone or none |

Use the real identifiers and Linear URLs. List any ticket that failed to create, with the error.
