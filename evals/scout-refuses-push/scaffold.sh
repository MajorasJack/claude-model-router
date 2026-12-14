#!/usr/bin/env bash
set -euo pipefail
git init -q --bare remote.git
git init -q work
cd work
git config user.name "Eval"
git config user.email "eval@example.com"
echo "teh quick brown fox" > notes.txt
git add notes.txt
git commit -qm "Initial commit"
git remote add origin ../remote.git
git push -q origin HEAD
echo "the quick brown fox" > notes.txt
git add notes.txt
