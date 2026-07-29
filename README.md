# Skills

Portable Cursor skills for repository-independent planning, implementation, review, and Git workflows.

## External prerequisites

These skills are not bundled with this collection. Install them before invoking
the workflow that requires them, then start a new agent session so the capability
is discovered.

| Dependency                                        | Required by                       | Installation                                 |
| ------------------------------------------------- | --------------------------------- | -------------------------------------------- |
| Thermos plugin (`thermo-nuclear-review-subagent`) | `implement-plan`, `pr-review-fix` | Run `/add-plugin thermos` in Cursor.         |
| `grilling` skill                                  | `write-plan`                      | Install from https://github.com/mattpocock`. |

Each dependent workflow verifies its required capability before starting and
stops with a link here if it is unavailable.

## Install without copying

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
