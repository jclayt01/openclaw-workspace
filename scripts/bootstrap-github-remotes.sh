#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <github-owner> [--apply]"
  exit 1
fi

OWNER="$1"
APPLY="no"
if [[ "${2:-}" == "--apply" ]]; then
  APPLY="yes"
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

declare -a repos=("$ROOT_DIR")
while IFS= read -r d; do
  repos+=("$d")
done < <(find "$ROOT_DIR" -mindepth 1 -maxdepth 1 -type d -exec test -d "{}/.git" \; -print | sort)

slug_for_repo() {
  local repo_path="$1"
  local rel="${repo_path#$ROOT_DIR/}"
  if [[ "$repo_path" == "$ROOT_DIR" ]]; then
    echo "openclaw-workspace"
    return
  fi
  echo "$rel" | tr '[:upper:]' '[:lower:]'
}

for repo in "${repos[@]}"; do
  if [[ ! -d "$repo/.git" ]]; then
    continue
  fi

  if [[ -n "$(git -C "$repo" remote 2>/dev/null || true)" ]]; then
    continue
  fi

  branch="$(git -C "$repo" branch --show-current 2>/dev/null || true)"
  [[ -z "$branch" ]] && branch="main"
  slug="$(slug_for_repo "$repo")"
  remote_url="https://github.com/$OWNER/$slug.git"

  echo "[repo] $repo"
  echo "  git remote add origin $remote_url"
  echo "  git push -u origin $branch"

  if [[ "$APPLY" == "yes" ]]; then
    git -C "$repo" remote add origin "$remote_url"
    git -C "$repo" push -u origin "$branch"
  fi
done
