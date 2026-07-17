# Skills

Portable Cursor skills for repository-independent planning, implementation, review, and Git workflows.

## Skills

- `commit` - safe staging and commits
- `push-pr` - branch pushing and pull request creation
- `skeptic-review` - adversarial design review
- `lucid` - terse technical prose
- `select-model` - role-based model selection
- `write-plan` - reviewed implementation planning
- `implement-plan` - isolated worktree implementation
- `pr-review-fix` - PR review, fix, and CI cycle
- `done` - merged PR cleanup and worktree removal
- `prune-branches` - delete stale local branches and worktrees whose work has landed or whose PR was closed

## External prerequisites

These skills are not bundled with this collection. Install them before invoking
the workflow that requires them, then start a new agent session so the capability
is discovered.

| Dependency | Required by | Installation |
| --- | --- | --- |
| Thermos plugin (`thermo-nuclear-review-subagent`) | `implement-plan`, `pr-review-fix` | Run `/add-plugin thermos` in Cursor. |
| `grilling` skill | `write-plan` only when using `/grill-me` or another grilling trigger | Install a skill named `grilling` from the upstream source your team uses, under either `~/.cursor/skills/` or `~/.agents/skills/`. |

Each dependent workflow verifies its required capability before starting and
stops with a link here if it is unavailable.

## Install without copying

Link the skill collection into Cursor:

```bash
mkdir -p ~/.cursor/skills
ln -s /Users/dennisaschurow/Documents/Skills/skills ~/.cursor/skills/Skills
```

For vendor-neutral agent discovery, link it under `~/.agents/skills` instead:

```bash
mkdir -p ~/.agents/skills
ln -s /Users/dennisaschurow/Documents/Skills/skills ~/.agents/skills/Skills
```

Create only one link. Linking the same skills under both locations can cause duplicate discovery.
