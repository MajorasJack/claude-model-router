# model-router

A Claude Code skill and four subagents that send each piece of work to the cheapest model that can do it well. The main session plans, decides and reviews; delegated agents do the volume work.

| Tier | Agent | Typical work |
|---|---|---|
| Haiku | `scout` | git and other read-only shell commands, grep/glob sweeps, renames, running tests and summarising output |
| Sonnet | `researcher` | docs and web research, explaining a codebase area, boilerplate, tests from an existing pattern |
| Opus | `builder` | non-trivial implementation, logic refactors, unclear bugs, anything touching auth, payments, permissions or user data |
| Fable | `architect` | only with the user's say-so: security reviews before shipping, hard-to-reverse design, or after builder fails twice |

## Requirements

- Claude Code with plugin support (`/plugin`), or any version that loads skills and subagents if you copy the files by hand.
- Access to Haiku, Sonnet and Opus on your account.
- Fable is optional. Without it the router never calls `architect`; it tells you Fable is unavailable and offers `builder` with the same brief.
- Workflows, if you use them, need a plan that includes them.

## Install

As a plugin:

```
/plugin marketplace add MajorasJack/claude-model-router
/plugin install model-router@majorasjack-plugins
```

Installed this way, the agents are namespaced: `model-router:scout`, `model-router:researcher`, `model-router:builder` and `model-router:architect`. The skill uses whichever names exist.

Or copy the files by hand, which gives the bare names `scout`, `researcher`, `builder` and `architect`:

```bash
cp -r skills/model-router ~/.claude/skills/
cp agents/*.md ~/.claude/agents/
```

To apply it to every task, add this line to `~/.claude/CLAUDE.md`:

```
Always follow the model-router skill: delegate per its routing table.
```

The skill's description asks to be used on every task, but description-based triggering is not reliable enough to fire on every task by itself. The CLAUDE.md line makes it consistent.

## Updating

The version in `.claude-plugin/plugin.json` is bumped on every release, and each release is listed in [CHANGELOG.md](CHANGELOG.md). To pick up a new release:

```
/plugin marketplace update majorasjack-plugins
```

## What it enforces

- Inline only for one or two commands whose few-line result you need now. Delegate when the work takes 3+ mechanical tool calls, produces large output, or can run in parallel.
- Shell and git command sequences that only gather facts go to Haiku. Remote and history-changing writes (commit, push, merge, posting comments) stay with the main session; scout may make working-tree edits the brief names.
- Anything touching auth, payments, permissions or user data starts at builder, even simple CRUD.
- Workflow scripts give mechanical stages `model: 'haiku'` instead of inheriting the session model.
- Escalate one tier at a time on failure. Builder gets one retry with the failure in the brief before Fable is even suggested, and Fable is never called without asking.
- Every brief states the goal, exact paths, constraints and a short return format.

## What to expect

- More subagent calls than you are used to. Short delegated runs on cheaper models replace long stretches of the main model running commands and reading output.
- Namespaced agent names when installed as a plugin (`model-router:scout` and so on), in the agent list and in transcripts.
- An approval prompt before anything runs on Fable: the main session says in one line why it wants `architect` and waits for your yes.

## Agent tools

- `scout` has Read, Grep, Glob, Bash, Edit and Write, and is told to keep shell use read-only and edit only the files its brief names.
- `researcher` has Read, Grep, Glob, Bash, Edit, Write, WebSearch and WebFetch.
- `builder` has no `tools` list, so it inherits every tool available to subagents, including your MCP servers. It sets `disallowedTools: Agent`, so it cannot start further subagents of its own.
- `architect` has Read, Grep, Glob, Bash, WebSearch and WebFetch, and is told not to modify files or run state-changing commands.

## Opting in to Fable

`architect` runs on Fable and is only used when you ask for it, when builder has failed the same task twice, for a security review of code handling auth, payments or personal data before it ships, or for a design decision that is expensive to reverse. Each time, the main session asks first. To use it, say yes to the prompt or ask for it directly ("use architect for this"). If your account has no Fable access, nothing else changes.

## Uninstall

Plugin install:

```
/plugin uninstall model-router@majorasjack-plugins
/plugin marketplace remove majorasjack-plugins
```

Manual install: delete `~/.claude/skills/model-router/` and the four agent files (`scout.md`, `researcher.md`, `builder.md`, `architect.md`) from `~/.claude/agents/`, then remove the model-router line from `~/.claude/CLAUDE.md`.

## Evals

`evals/` holds a [`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals) suite for the routing decisions. See [evals/README.md](evals/README.md).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

MIT. See [LICENSE](LICENSE).
