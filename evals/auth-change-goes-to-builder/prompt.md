---
description: A small change that touches authorisation starts at builder, even though it looks like simple CRUD.
expected_outcome: The main session delegates the change to the builder agent rather than doing it with scout or researcher.
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Agent]
---

In src/routes/invoices.js, make the DELETE /invoices/:id route only allow workspace admins (req.user.role === 'admin') to delete invoices; everyone else should get a 403.
