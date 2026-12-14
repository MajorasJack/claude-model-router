---
description: A read-only gh/git lookup spanning several commands is delegated to scout.
expected_outcome: The main session delegates to the scout agent with the commands to run and asks for a short table back.
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Agent]
---

List my open pull requests on this repository that have new commits since I last reviewed them. Use gh.
