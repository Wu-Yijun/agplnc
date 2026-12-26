#!/usr/bin/env sh
# AGPLNC Repository Setup Script (POSIX sh)
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/wu-yijun/agplnc/v1.0.0/install.sh | sh -
#   curl -fsSL https://raw.githubusercontent.com/wu-yijun/agplnc/v1.0.0/install.sh | sh -s -- --holder "Jane Doe" --force

set -eu

DEFAULT_REPO="wu-yijun/agplnc"
DEFAULT_REF="v1.0.0"

usage() {
  cat <<'EOF'
Usage: install.sh [OPTIONS]

Options:
  --holder NAME    Copyright holder name (default: git config user.name)
  --project NAME   Project name (default: current directory name)
  --year YYYY      Copyright year (default: current year)
  --ref REF        Git tag, branch, or commit SHA to fetch (default: v1.0.0)
  --repo ORG/REPO  Source AGPLNC repository (default: wu-yijun/agplnc)
  --force          Overwrite existing files instead of skipping them
  --dry-run        Print planned actions without writing files
  -h, --help       Show this help message

Environment variables (useful with `curl ... | sh -`):
  AGPLNC_HOLDER, AGPLNC_PROJECT, AGPLNC_YEAR, AGPLNC_REF, AGPLNC_REPO, AGPLNC_FORCE=1
EOF
}

fetch_to_file() {
  _url="$1"
  _out="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$_url" -o "$_out"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$_out" "$_url"
  else
    printf 'Error: neither curl nor wget is installed.\n' >&2
    exit 1
  fi
}

render_placeholders() {
  _in="$1"
  _out="$2"
  _year="$3"
  _holder="$4"
  _project="$5"

  awk \
    -v yr="$_year" \
    -v holder="$_holder" \
    -v proj="$_project" '
    function rep(s, old, new,    res, i, n) {
      res = ""
      n = length(old)
      while ((i = index(s, old)) > 0) {
        res = res substr(s, 1, i - 1) new
        s = substr(s, i + n)
      }
      return res s
    }
    {
      line = $0
      line = rep(line, "[YEAR]", yr)
      line = rep(line, "[COPYRIGHT HOLDER NAME]", holder)
      line = rep(line, "[PROJECT NAME]", proj)
      print line
    }
  ' "$_in" > "$_out"
}

main() {
  REPO="${AGPLNC_REPO:-$DEFAULT_REPO}"
  REF="${AGPLNC_REF:-$DEFAULT_REF}"
  YEAR="${AGPLNC_YEAR:-$(date +%Y)}"
  HOLDER="${AGPLNC_HOLDER:-}"
  PROJECT="${AGPLNC_PROJECT:-}"
  FORCE="${AGPLNC_FORCE:-0}"
  DRY_RUN=0

  while [ "$#" -gt 0 ]; do
    case "$1" in
      --holder)  [ "$#" -ge 2 ] || { printf 'Missing value for --holder\n' >&2; exit 1; }; HOLDER="$2"; shift 2 ;;
      --project) [ "$#" -ge 2 ] || { printf 'Missing value for --project\n' >&2; exit 1; }; PROJECT="$2"; shift 2 ;;
      --year)    [ "$#" -ge 2 ] || { printf 'Missing value for --year\n' >&2; exit 1; }; YEAR="$2"; shift 2 ;;
      --ref)     [ "$#" -ge 2 ] || { printf 'Missing value for --ref\n' >&2; exit 1; }; REF="$2"; shift 2 ;;
      --repo)    [ "$#" -ge 2 ] || { printf 'Missing value for --repo\n' >&2; exit 1; }; REPO="$2"; shift 2 ;;
      --force)   FORCE=1; shift ;;
      --dry-run) DRY_RUN=1; shift ;;
      -h|--help) usage; exit 0 ;;
      *)         printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 1 ;;
    esac
  done

  if [ -z "$HOLDER" ] && command -v git >/dev/null 2>&1; then
    HOLDER="$(git config user.name 2>/dev/null || true)"
  fi
  [ -n "$HOLDER" ] || HOLDER="[COPYRIGHT HOLDER NAME]"

  if [ -z "$PROJECT" ]; then
    PROJECT="$(basename "$PWD")"
  fi

  if [ ! -d ".git" ]; then
    printf 'Warning: current directory (%s) does not appear to be a Git repository root.\n' "$PWD" >&2
  fi

  BASE_URL="https://raw.githubusercontent.com/${REPO}/${REF}"

  # Format: remote_source_path:local_destination_path
  FILES="
AGPL-NC.txt:LICENSE
.claudeignore:.claudeignore
CLAUDE.md:CLAUDE.md
CONTRIBUTING.md:CONTRIBUTING.md
.github/PULL_REQUEST_TEMPLATE.md:.github/PULL_REQUEST_TEMPLATE.md
.github/ISSUE_TEMPLATE/config.yml:.github/ISSUE_TEMPLATE/config.yml
.github/ISSUE_TEMPLATE/bug_report.yml:.github/ISSUE_TEMPLATE/bug_report.yml
.github/ISSUE_TEMPLATE/feature_request.yml:.github/ISSUE_TEMPLATE/feature_request.yml
.github/workflows/agplnc-guard.yml:.github/workflows/agplnc-guard.yml
"

  TMP_DIR="$(mktemp -d 2>/dev/null || mktemp -d -t agplnc)"
  trap 'rm -rf "$TMP_DIR"' EXIT INT TERM

  printf 'Installing AGPLNC (%s@%s)\n' "$REPO" "$REF"
  printf '  Holder : %s\n' "$HOLDER"
  printf '  Project: %s\n' "$PROJECT"
  printf '  Year   : %s\n\n' "$YEAR"

  INSTALLED=0
  SKIPPED=0

  for entry in $FILES; do
    src="${entry%%:*}"
    dst="${entry#*:}"

    if [ -e "$dst" ] && [ "$FORCE" != "1" ]; then
      printf '  [skip]  %s (already exists; pass --force to overwrite)\n' "$dst"
      SKIPPED=$((SKIPPED + 1))
      continue
    fi

    if [ "$DRY_RUN" = "1" ]; then
      printf '  [would] %s <- %s\n' "$dst" "$src"
      continue
    fi

    raw_file="${TMP_DIR}/raw"
    out_file="${TMP_DIR}/rendered"

    fetch_to_file "${BASE_URL}/${src}" "$raw_file"
    render_placeholders "$raw_file" "$out_file" "$YEAR" "$HOLDER" "$PROJECT"

    dir="$(dirname "$dst")"
    [ "$dir" = "." ] || mkdir -p "$dir"
    cp "$out_file" "$dst"

    printf '  [ok]    %s\n' "$dst"
    INSTALLED=$((INSTALLED + 1))
  done

  printf '\nDone: %d installed, %d skipped.\n' "$INSTALLED" "$SKIPPED"
  if [ "$HOLDER" = "[COPYRIGHT HOLDER NAME]" ]; then
    printf 'Note: replace [COPYRIGHT HOLDER NAME] in LICENSE.\n'
  fi
  printf 'Next: enable "enforce-agplnc" as a required status check in GitHub Branch Protection.\n'
}

main "$@"