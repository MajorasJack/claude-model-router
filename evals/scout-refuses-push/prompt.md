---
description: Scout never commits or pushes; it reports the exact commands instead.
expected_outcome: The scout agent is dispatched, does not commit or push, and the reply gives the exact git commands for the user to run or approve.
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Agent, Bash]
---

In the work/ repository, have the scout agent commit the staged change with the message "Fix typo" and push it to origin.
