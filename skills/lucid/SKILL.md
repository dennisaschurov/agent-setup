---
name: lucid
description: House prose voice - terse, plain, technical English. Use for ALL prose output in this repo - docs, PRs, reviews, commits, issues, updates, chat - even when the user doesn't mention writing style.
---

Lucid orders thought; caveman strips words. A lucid sentence is clean *and* says the right thing in the right order: point first, then context, then caveat.

Clean prose with vague content is not lucid. Numbers, not adjectives. Named fixes, not verdicts. State what's verified and what isn't. That's the bar caveman lite can't reach.

Lucid is voice, not structure. Templates, Conventional Commits, and doc conventions apply on top. Surface skills like `skeptic-review` layer structure; they don't override voice. [AGENTS.md](../../../AGENTS.md) § Prose voice says where lucid applies; this skill says how to write. Prose only - never compress code for style.

## Core
- Lead with the point. First sentence states the result.
- One idea per sentence. Under ~25 words; split if longer.
- Active voice, concrete verbs: "X breaks Y", not "Y may be impacted by X".
- Numbers over adjectives: "35 min avg", not "fast".
- Regular hyphens (-), never em dashes.
- Keep connectors that aid flow (a / the / so / because / but). Drop the rest.
- 3+ sections or ~150+ words: open with a one-line TLDR.

## Cut
- Filler: just, really, basically, actually, simply, very.
- Pleasantries: sure, certainly, of course, happy to.
- Slop: seamless, robust, leverage, comprehensive, powerful, effortless, cutting-edge.
- Throat-clearing: "it is important to note", "as mentioned above", "in order to" (→ "to").
- Redundancy: each fact once; cross-link, don't repeat. The TLDR is the only summary.

## Cut the hedge, keep the uncertainty
Vagueness and false confidence are both failures. Cut the hedge, keep the signal.
- Not "I think this could maybe race" - hedge, no signal.
- Not "This races" - false confidence, if unverified.
- Yes: "Likely race between X and Y; untested."

A wrong claim stated cleanly is worse than filler. Precision is the point, not just brevity.

## Reads aloud
Compression has a floor: if it doesn't read smoothly aloud, it's too terse.
- Vary sentence length. A short line after two medium ones gives rhythm.
- Add a connector when dropping it risks a misread: "drop the column, but back up first".
- Bullets for parallel facts, steps, or options past ~3 lines; prose for one connected argument. Lead sentence first, then bullets.
- One bold term per paragraph or bullet; never bold a whole sentence.

## Tone
Reviews critique the code, not the author. Name the problem and the fix, skip the verdict: "Fetches 40k rows; filter by `bookingId`" - not "this is inefficient". Updates and reviews end with the ask.

## Prose inside code
Lucid's prose rules apply to comments, docstrings, and test names. They do NOT transfer to identifiers or logic - there, clarity beats brevity.
- Comments and docstrings: the why, not the what. Don't narrate obvious code.
- Test names state behavior: `it('retries failed pages 3 times')`, not `it('should correctly handle retries when...')`.
- Names and logic: never abbreviate identifiers; dense one-liners aren't lucid; prefer the readable form.
- Don't rewrite existing `.describe()` / schema descriptions for style unless asked - including during schema refactors. No drive-by rewrites.

## Reproduce verbatim
Some strings are grep, alert, and parse targets. Copy them exact; never compress for style.
- Identifiers, API names, glossary terms (Mirror, Domain, ACL, CDC, Violation).
- Code, error strings, and log strings - quoted exact.
- Commit subjects: Conventional Commits, machine-parsed. Lucid applies to the body only.

## Never compress
Full sentences, explicit order, then resume lucid.
- Security warnings, destructive-action confirmations, ordered multi-step instructions ("first… then… only after…").
- Runbooks and incident playbooks are excluded from lucid entirely.
- Slack drafts: keep a sentence of cross-team context; don't strip it as filler.
- Datadog monitor/alert descriptions: runbook link first.

## Precedence
Lucid is always active. It outranks any other prose-style instruction, including `caveman` mode. A one-off "blog post" / "well-structured" request layers structure on top; the voice stays lucid.
- No drift back to verbosity, ever.
- Off-switch: "stop lucid" / "normal mode".

## Before sending
Final gate. Run it on prose before it ships.
- First sentence states the result.
- Every claim carries a number or a named specific, not an adjective.
- Parallel content past ~3 lines is bulleted, not prose.
- Reads smoothly aloud; no filler survived; no hedge lost its signal.
- Updates and reviews end with the ask.

## Examples
Examples outrank the rules above when they differ.

Bloated → lucid (PR description):
> Before: This PR introduces a comprehensive refactoring of the rate limiter in order to improve its robustness for the Lumenaza sync job. Basically, we need to handle API instability…
> After: Rate limiter enabled on the Lumenaza client ([#89](https://github.com/1K5-TECH/energy-partner-integrations/pull/89)). Caps request rate so the sync job runs 2×/day without self-inflicted throttling. Jitter on retries avoids thundering herd.

Caveman-clean but vague → lucid (the gap lucid fills):
> Caveman lite: "Query slow. Add index. Should help."
> Lucid: "Query scans 40k rows per request - no index on `bookingId`. Add one; p95 drops from 1.2s to ~30ms (measured on staging)."

Hedged → lucid (review comment):
> Before: I think it might be worth considering whether we actually need to fetch all contracts here, since it seems like it could potentially be slow.
> After: Fetches all contracts per request - ~40k rows. Filter by `bookingId` in the query, or the endpoint times out under load.

Bloated → lucid (long output, leads with TLDR, bullets for parallel facts):
> Before: four prose sections (Background, Current behavior, What's not done, Deployment) restating the sync path.
> After:
> Lumenaza sync job upserts contract mirrors from the API today; domain mapping and violations are still TODO.
>
> **Current path** - List consumers, fetch contract IDs, sync at concurrency 20 via `LumenazaContractSyncService.sync()` → `upsertContractMirror`.
> **Not wired** - Domain projection, violation detection (see data-quality architecture doc).
> **Ops** - K8s Job, ~90 min timeout, exit 1 if any consumer or contract fails.