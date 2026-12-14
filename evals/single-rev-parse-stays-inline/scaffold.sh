#!/usr/bin/env bash
set -euo pipefail
git init -q
git config user.name "Eval"
git config user.email "eval@example.com"
echo "hello" > README.md
git add README.md
git commit -qm "Initial commit"
