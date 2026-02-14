#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPORT_DIR="$ROOT_DIR/reports"
REPORT_FILE="$REPORT_DIR/git-repo-inventory.md"

mkdir -p "$REPORT_DIR"

emit_row() {
  local dir="$1"
  local rel="${dir#$ROOT_DIR/}"
  [[ "$dir" == "$ROOT_DIR" ]] && rel="."

  local has_git="no"
  local has_remote="no"
  local branch="-"

  if [[ -d "$dir/.git" ]]; then
    has_git="yes"
    branch="$(git -C "$dir" branch --show-current 2>/dev/null || true)"
    [[ -z "$branch" ]] && branch="-"
    if [[ -n "$(git -C "$dir" remote 2>/dev/null || true)" ]]; then
      has_remote="yes"
    fi
  fi

  local needs_git="no"
  local needs_remote="no"
  [[ "$has_git" == "no" ]] && needs_git="yes"
  [[ "$has_git" == "yes" && "$has_remote" == "no" ]] && needs_remote="yes"

  local has_gitignore="no"
  local has_readme="no"
  local has_docker_stub="no"
  local has_ci="no"
  [[ -f "$dir/.gitignore" ]] && has_gitignore="yes"
  [[ -f "$dir/README.md" ]] && has_readme="yes"
  if [[ -f "$dir/Dockerfile" || -f "$dir/docker-compose.yml" || -f "$dir/docker-compose.yaml" ]]; then
    has_docker_stub="yes"
  fi
  if [[ -f "$dir/docker-compose.unified.yml" ]]; then
    has_docker_stub="yes"
  fi
  if [[ -d "$dir/.github/workflows" ]] && compgen -G "$dir/.github/workflows/*.yml" >/dev/null; then
    has_ci="yes"
  fi
  if [[ -d "$dir/.github/workflows" ]] && compgen -G "$dir/.github/workflows/*.yaml" >/dev/null; then
    has_ci="yes"
  fi

  printf '| `%s` | %s | %s | %s | %s | %s | %s | %s | %s | %s |\n' \
    "$rel" "$has_git" "$has_remote" "$needs_git" "$needs_remote" "$branch" \
    "$has_gitignore" "$has_readme" "$has_docker_stub" "$has_ci"
}

declare -a roots=("$ROOT_DIR")
while IFS= read -r subdir; do
  roots+=("$subdir")
done < <(find "$ROOT_DIR" -mindepth 1 -maxdepth 1 -type d \
  ! -name '.git' \
  ! -name 'config' \
  ! -name 'data' \
  ! -name 'memory' \
  ! -name 'notes' \
  ! -name 'node_modules' \
  ! -name '.github' \
  ! -name 'reports' \
  ! -name 'scripts' \
  ! -name 'skills' \
  | sort)

{
  echo "# Git Repo Inventory"
  echo
  echo "Generated on $(date -u '+%Y-%m-%d %H:%M:%S UTC')."
  echo
  echo "| Root | Has Git | Has Remote | Needs Git | Needs Remote | Branch | .gitignore | README | Docker Stub | CI |"
  echo "|---|---|---|---|---|---|---|---|---|---|"
  for dir in "${roots[@]}"; do
    emit_row "$dir"
  done
} > "$REPORT_FILE"

echo "Wrote $REPORT_FILE"
