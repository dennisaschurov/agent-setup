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
4. If the user approves, proceed to implementation. Implement the feature on a separate, fresh worktree off the default branch. Create a PR for that feature.
5. Once implementation is complete, respond with the worktree path and the PR URL.
