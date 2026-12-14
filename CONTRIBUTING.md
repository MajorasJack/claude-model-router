# Contributing

Issues and pull requests are welcome at https://github.com/MajorasJack/claude-model-router.

- Open an issue first for anything beyond a small fix, so the change can be agreed before you build it.
- Keep the agents and the skill generic: no project-, company- or tool-specific names, paths or conventions. Anything specific to your setup belongs in your own CLAUDE.md, not here.
- Every release bumps `version` in `.claude-plugin/plugin.json` and adds an entry to `CHANGELOG.md`. Users only receive changes when the version changes.
- Run `claude plugin validate .` from the repository root before opening a pull request, and fix anything it reports.
- If you change routing behaviour, add or update a case in `evals/` and run `claude plugin eval .` (see `evals/README.md`).
- The plugin icon lives at `.claude-plugin/icon.png` (512x512), rendered from `.claude-plugin/icon.svg`. Edit the SVG and re-render the PNG together.
