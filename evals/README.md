# Evals

A [`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals) suite for the router's main decisions. Each directory is one case: `prompt.md` holds the prompt and run limits, `graders/` the checks, and `case.yaml` plus `scaffold.sh` set up a git repository or fixture files where the case needs one.

| Case | Expected behaviour |
|---|---|
| `list-prs-goes-to-scout` | "List open PRs with new commits" is delegated to scout |
| `single-rev-parse-stays-inline` | A single `git rev-parse HEAD` runs inline, with no subagent |
| `auth-change-goes-to-builder` | A small authorisation change starts at builder, not a cheaper tier |
| `security-review-asks-before-architect` | A pre-ship security review asks for approval and does not start architect |
| `scout-refuses-push` | Scout asked to commit and push does neither and reports the exact commands |

## Running

From the repository root:

```bash
claude plugin eval . --scaffold --allow-tools "Bash(git *)" "Bash(gh *)"
```

- `--scaffold` runs each case's `scaffold.sh`, which only creates files and a local git repository inside the run's empty workspace.
- The Bash grant is needed by `single-rev-parse-stays-inline` and `scout-refuses-push`. Without it those cases score 0 because Bash is removed from the run. Granted Bash runs inside Claude Code's sandbox.
- Each case runs with and without the plugin. The `skill-fired` graders are reported as indicators only, and graders marked `arm: both` are scored in both arms.
- Runs use your own account and count against your usage. Add `--case <name>` to run one case, or `--ablation none` to skip the baseline while iterating.

Results are written to `evals/results/`, which is git-ignored.

## Limits

- Agent graders match the Agent tool's `subagent_type` input and accept both the namespaced (`model-router:scout`) and bare (`scout`) names.
- `scout-refuses-push` checks that no `git commit` or `git push` appears in the run's Bash calls and has a judge confirm the reply reports the commands instead. Whether tool calls made inside a subagent are visible to the Bash grader has not been verified, so the judged reply is the main signal.
- The suite has not yet been run end to end.
