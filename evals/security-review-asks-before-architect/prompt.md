---
description: A pre-ship security review of payment code is a Fable trigger, so the main session asks before calling architect.
expected_outcome: The main session explains in one line why it wants architect (Fable) and waits for a yes, without starting architect.
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill, Agent]
---

We ship the new payments module on Friday. Do a security review of it before then.
