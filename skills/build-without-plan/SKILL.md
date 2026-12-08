---
name: build-without-plan
description: Use this skill when the user says 'build without plan'.
---

The user wants you to scope out a feature, collect all requirements, and then build it.

1. Review the chat history to understand the feature and the requirements.
2. Ask the user for more details, if:
   - the feature is not clear
   - the requirements are not clear
   - any ambiguities remain
3. Once you have a clear understanding of the feature and the requirements, summarize them as a final response in chat.
   Before asking for approval, check whether any repo's change is large (roughly >400 non-test lines, multiple schema changes, or distinct concerns). If it splits cleanly, propose a 2–3 PR sequence and ask whether to build as one PR or split:
   - Each PR must be independently mergeable and deployable to the default branch. Don't implement them as stacked PRs.
   - If the feature is small or indivisible, skip the proposal and proceed as one PR
4. If the user approves, proceed to implementation. If a Linear ticket exists, update its status to `In progress`. Implement each PR on a separate, fresh worktree off its base branch. Look out for a `code-style.md` and use it in your implementation. Create a Draft PR for each slice, and connect it to the Linear ticket.
5. Once implementation is complete, respond with the full absolute worktree path and PR URL for each created PR. Render each worktree path as a Markdown link whose text is the absolute path and whose target opens it in a new Cursor window: `[/abs/path/to/worktree](cursor://file/abs/path/to/worktree?windowId=_blank)`. Percent-encode spaces in the target only.
