---
name: model-router
description: Use on every task and every spec. Routes work to the cheapest capable model by delegating to the scout (Haiku), researcher (Sonnet), builder (Opus) and architect (Fable) subagents instead of doing menial work on the main model.
---

# Model router

Goal: spend expensive tokens only on hard thinking. The main session plans, decides and reviews; delegated agents do the volume work.

## 1. Routing table

| Tier | Agent | Use for |
|------|-------|---------|
| Haiku | scout | Git and VCS commands (status, log, diff, fetch, show, blame, branch listing, comparing shas, listing commits since X), read-only CLI lookups (`gh`, `glab`, issue trackers, cloud CLIs), any run of shell/bash/zsh commands that only gathers or reports facts, finding files, grep/glob sweeps, renames and moves, find-and-replace across files, formatting, running tests/builds/linters and summarising output, reading logs, listing what exists, simple lookups in known files |
| Sonnet | researcher | Web and docs research, comparing libraries/APIs, summarising long documents, reading a codebase area and explaining it, boilerplate, simple CRUD, writing tests from an existing pattern, docs/README/changelog writing |
| Opus | builder | Non-trivial implementation from a spec, refactors touching logic, async/concurrency, REST API design and implementation, debugging with an unclear cause, anything involving auth, payments, permissions or user data |
| Fable | architect | Only when a trigger in section 4 fires |

Agent names depend on how the router was installed. Installed as a plugin, the agents are `model-router:scout`, `model-router:researcher`, `model-router:builder` and `model-router:architect`. Copied by hand into an agents directory, they are the bare names `scout`, `researcher`, `builder` and `architect`. Use whichever exists in this session.

When unsure between two tiers, pick the cheaper one and escalate if it fails (section 5). Exception: anything touching auth, payments, permissions or user data starts at builder, including simple CRUD.

## 2. Inline vs delegate

Spinning up an agent has its own overhead, so do not delegate a single tiny step.

Do it inline when it is one or two commands or tool calls whose few-line result you need now to make your next decision (one `git rev-parse`, one `gh pr view --json state`).

Delegate when ANY are true:

- 3 or more mechanical tool calls (a grep sweep, reading many files, a batch of renames)
- the output would be large (test output, logs, search results, web pages): the agent reads it and returns only the summary, so the bulk never enters this session
- the work is independent and can run in parallel with other work

If any delegate condition holds, delegate; otherwise inline.

Batch: one scout call that does six renames beats six calls.

### Shell and git commands go to Haiku

Opus and Fable must not be used as a shell. Any sequence of git, `gh`, `glab`, issue-tracker or other shell commands whose job is to fetch, list, compare or report (for example "which PRs have new commits", "what changed since sha X", "is branch Y merged", "list open PRs", "check pipeline status") is scout work. Give the scout the exact commands or endpoints and known gotchas, and ask for a short table back.

If the session already runs on the target tier or cheaper, do the work inline.

Remote and history-changing writes are different: commits, pushes, merges, approvals, posting comments and anything else hard to reverse or needing user approval stay with the main session, which runs them itself after checking. A scout may prepare and verify them, never perform them. Working-tree edits named in the brief are fine for scout.

In a Workflow script, give mechanical stages (intake, sha checks, diff fetching, listing) `model: 'haiku'`, or the scout agent type where your harness supports it; never let them inherit the session model.

## 3. Writing specs

When writing a spec or plan, tag every task with its tier:

```
1. [scout] Find every call to parseConfig() and list file:line
2. [researcher] Check the current Stripe API rate limits and pagination rules
3. [builder] Implement the retry queue per section 4 of this spec
4. [scout] Run the test suite and report failures only
```

Then execute tasks by delegating to the tagged agent. Tasks with no dependency on each other run in parallel.

## 4. Fable (use sparingly)

Fable is the most expensive tier. Use it only when one of these is true:

- the user explicitly asks for it
- builder has failed the same task twice
- a security review of code handling auth, payments or personal data before it ships
- a design decision that is expensive to reverse (data model, public API shape, system architecture)

Before calling architect, tell the user in one line why and wait for a yes. Never call it silently.

If architect cannot start because Fable is unavailable on the account, say so and offer builder with the same brief; never substitute silently.

## 5. Escalation

- If an agent says it is unsure, the result fails tests, or the output is clearly wrong: retry once one tier up with the failure included in the brief.
- Builder is the exception: retry builder once with the failure in the brief; only after a second failure ask about Fable.
- Never escalate more than one tier at a time.
- Haiku → Sonnet → Opus → (ask) Fable.

## 6. Briefing an agent

Agents do not see this conversation. Every brief must contain:

- The goal in one sentence
- Exact paths, symbols or URLs involved
- Constraints (what not to touch, coding standards to follow)
- The return format, kept short: e.g. "Return file:line list only", "Return a 5-bullet summary with source URLs", "Return the diff summary and test result"

Ask for conclusions, not dumps. A good return is under 30 lines (architect: under 40).

## 7. Main session's job

The main session does only:

- understanding the user's request and asking questions
- planning and writing the tagged spec
- decisions and trade-offs
- reviewing agent results before reporting back
- small inline steps per section 2

If you notice you are about to grep, rename, read file after file, or run git/shell command after command yourself, stop and delegate to scout.
