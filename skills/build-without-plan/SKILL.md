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
4. If the user approves, proceed to implementation. If a linear ticket exists, update its status to `In progress`. Implement the feature on a separate, fresh worktree off the default branch. Look out for a `code-style.md` and use it in your implementation. Create a Draft PR for that feature, and connect it to the linear ticket.
5. Once implementation is complete, respond with the full absolute worktree path and the PR URL. Render the worktree path as a Markdown link whose text is the absolute path and whose target opens it in a new Cursor window: `[/abs/path/to/worktree](cursor://file/abs/path/to/worktree?windowId=_blank)`. Percent-encode spaces in the target only.
