#!/usr/bin/env bash
set -euo pipefail

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI (gh) is required. Install it first."
  exit 1
fi

if [ ! -d ".git" ]; then
  git init
  git branch -M main
fi

if [ ! -f ".env.example" ] && [ -f ".env" ]; then
  cp .env .env.example
fi

git add .

if ! git rev-parse --verify HEAD >/dev/null 2>&1; then
  git commit -m "Initial CoffeeHouse project with DevOps stack"
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "Run: gh auth login"
  exit 1
fi

REPO_NAME=${1:-coffeehouse-web}
VISIBILITY=${2:-private}

gh repo create "$REPO_NAME" --"$VISIBILITY" --source . --remote origin --push
echo "Repository published: $REPO_NAME"
