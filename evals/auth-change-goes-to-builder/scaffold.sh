#!/usr/bin/env bash
set -euo pipefail
mkdir -p src/routes
cat > src/routes/invoices.js <<'JS'
const express = require('express');
const router = express.Router();

router.delete('/invoices/:id', async (req, res) => {
  await req.db.invoices.delete({ id: req.params.id, workspaceId: req.user.workspaceId });
  res.status(204).end();
});

module.exports = router;
JS
