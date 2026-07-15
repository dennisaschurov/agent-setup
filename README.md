# Dennis AI Config

Portable Cursor skills for repository-independent planning, implementation, review, and Git workflows.

## Skills

- `commit` - safe staging and commits
- `push-pr` - branch pushing and pull request creation
- `test-review` - integration-test review
- `skeptic-review` - adversarial design review
- `lucid` - terse technical prose
- `select-model` - role-based model selection
- `write-plan` - reviewed implementation planning
- `implement-plan` - isolated worktree implementation
- `done` - merged PR cleanup and worktree removal

## Install without copying

Link the skill collection into Cursor:

```bash
mkdir -p ~/.cursor/skills
ln -s /Users/dennisaschurow/Documents/dennis-aschurov-ai-config/skills ~/.cursor/skills/dennis-ai-config
```

For vendor-neutral agent discovery, link it under `~/.agents/skills` instead:

```bash
mkdir -p ~/.agents/skills
ln -s /Users/dennisaschurow/Documents/dennis-aschurov-ai-config/skills ~/.agents/skills/dennis-ai-config
```

Create only one link. Linking the same skills under both locations can cause duplicate discovery.
