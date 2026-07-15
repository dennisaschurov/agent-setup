---
name: select-model
description: Pick a model per role for a multi-stage skill. Use when a skill runs several stages that benefit from different models (e.g. write-plan, implement-plan) and needs the user to choose one model slug per role before delegating.
---

# Select Model

Pick one model per role before a multi-stage skill delegates work.

1. Fetch [Cursor's live model catalog](https://cursor.com/docs/models) with `WebFetch`. Extract the current flagship and one lighter/cheaper slug from each provider (Anthropic, OpenAI, Google, and Cursor Composer). Never use a hardcoded list.
2. If fetching fails, retry once. If it still fails, ask the user to provide the slugs.
3. Use one `AskQuestion` per caller-defined role. List all extracted models; put the caller's recommendation first and mark it `(Recommended)`.
4. Return the chosen role-to-slug mapping. Do not substitute an unavailable model.

Default reasoning/review roles to a flagship and high-volume implementation to a lighter model. Interactive work stays in the main chat because subagents cannot interview the user.
