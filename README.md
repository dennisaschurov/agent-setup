# Skills

Portable Cursor skills for repository-independent planning, implementation, review, and Git workflows.

## External prerequisites

These skills are not bundled with this collection. Install them before invoking
the workflow that requires them, then start a new agent session so the capability
is discovered.

| Dependency                                        | Required by                                      | Installation                         |
| ------------------------------------------------- | ------------------------------------------------ | ------------------------------------ |
| Thermos plugin (`thermo-nuclear-review-subagent`) | `implement-plan`, `pr-review-fix`, `review-loop` | Run `/add-plugin thermos` in Cursor. |

## Installation

From the repo root, link the skill collection into Cursor:

```bash
mkdir -p ~/.cursor/skills
ln -s "$(pwd)/skills" ~/.cursor/skills/Skills
```

For vendor-neutral agent discovery, link it under `~/.agents/skills` instead:

```bash
mkdir -p ~/.agents/skills
ln -s "$(pwd)/skills" ~/.agents/skills/Skills
```

Create only one link. Linking the same skills under both locations can cause duplicate discovery.

## When to use what skill

| Skill            | When to use                                                                                                    |
| ---------------- | -------------------------------------------------------------------------------------------------------------- |
| `write-plan`     | For planning of complex features (e.g. 20+ files or across multiple repos).                                    |
| `implement-plan` | For implementing a plan including a full review + fix cycle. Recommended for first iteration of a new feature. |
| `pr-review-fix`  | Recommended for follow-up iterations of a new feature. Waits for Bugbot and CI.                                |
| `review-loop`    | Fast review + fix rounds on a PR without waiting for Bugbot or CI; uses their results if already present.      |
