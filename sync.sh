#!/usr/bin/env bash
set -e

cd "$HOME/dotfiles"
msg="${1:-Update dotfiles}"
git add -A
if git diff --cached --quiet; then
  echo "Nothing staged to commit."
else
  git commit -m "$msg"
fi
git pull --rebase
git push
