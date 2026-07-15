---
name: test-review
description: Review changed integration spec files against MUST/SHOULD/MAY standards. Use when reviewing PRs that touch apps/tests/**/*.integration.spec.ts or when asked to review integration tests.
---

# Integration Test Review

Review only changed `*.integration.spec.ts` files vs `main`. Apply rules from [.cursor/rules/tests.mdc](../../rules/tests.mdc) and the canonical docs at [/docs/tests/best-practices](/docs/tests/best-practices).

## Scope

1. Diff changed integration specs only - not harness lib files unless they changed too.
2. Read each changed spec in full plus its `beforeAll` / `afterAll` teardown.
3. Cross-check setup order, config path, and assertion style against the [writing scaffold](/docs/tests/writing-a-test).

## Severity

| Keyword | Review label | Action |
|---------|-------------|--------|
| **MUST** / **MUST NOT** violation | Blocking | Must fix before merge |
| **SHOULD** / **SHOULD NOT** violation | Should-fix | Fix unless justified |
| **MAY** suggestion | Optional | Note only |

## Review checklist

Run through these for each changed spec:

- **Isolation** - one endpoint per file, own cleanup in `afterAll`, unique test data.
- **Setup order** - `ApiMockServer` before `createTestApp`; env-dependent init inside `beforeAll`.
- **Config** - `buildTestConfig`/DI, mock URLs match constants.
- **Scope** - black-box externals, no implementation details.
- **Assertions** - explicit fields, `getUnmatchedRequests()` checked, deterministic.
- **Naming** - endpoint-shaped `describe`, behavior-stating `it`.

## Output format

Lead with findings. Lucid voice. Critique the code, not the author. End with the ask.

```
## Findings

Blocking
- <file>:<line> - <MUST violation>. <fix>.

Should-fix
- <file>:<line> - <SHOULD violation>. <fix>.

Optional
- <file>:<line> - <MAY suggestion>. <fix>.

## Ask
<one concrete next step for the author>
```

Drop empty sections. If no blocking findings, say so.
