#!/usr/bin/env bash
# Drippy rule checks. Run before every merge; CI runs the same script.
#   bash scripts/check.sh [base]     base: branch or commit to diff against (default origin/main)
# Checks: secrets in the change, tracked .env files, clients writing scores, change log line,
# migration rules (RLS, policies, grants, naming, no edits to applied files), npm audit.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)"

BASE="${1:-origin/main}"
fails=0
fail() { echo "FAIL  $*"; fails=$((fails + 1)); }
ok()   { echo "ok    $*"; }
warn() { echo "warn  $*"; }

if [[ -n "$BASE" && ! "$BASE" =~ ^0+$ ]] && git rev-parse --verify -q "$BASE^{commit}" >/dev/null; then
  HAVE_BASE=1
else
  HAVE_BASE=0
  warn "no usable base '$BASE': diff checks skipped"
fi

# 1. Secrets in added lines (this change, plus untracked files)
SECRET_RE='sk-ant-[A-Za-z0-9_-]{20,}|sb_secret_[A-Za-z0-9_-]{10,}|(^|[^A-Za-z0-9_])re_[A-Za-z0-9_]{20,}|phx_[A-Za-z0-9]{20,}|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|SERVICE_ROLE_KEY[[:space:]]*[=:][[:space:]]*["'"'"']?eyJ'
if [[ $HAVE_BASE == 1 ]]; then
  added=$( { git diff "$BASE" -- . ':(exclude)scripts/check.sh' | grep -E '^\+[^+]' ;
             git ls-files --others --exclude-standard -z | xargs -0 cat 2>/dev/null ; } || true)
  hits=$(printf '%s\n' "$added" | grep -nE "$SECRET_RE" | cut -c1-120 || true)
  if [[ -n "$hits" ]]; then fail "possible secret in the change:"; echo "$hits" | sed 's/^/        /'; else ok "no secrets in the change"; fi
fi

# 2. No tracked .env files (examples are fine)
envs=$(git ls-files | grep -E '(^|/)\.env($|\.)' | grep -v -i example || true)
if [[ -n "$envs" ]]; then fail ".env file tracked by git: $envs"; else ok "no .env files tracked"; fi

# 3. Clients never write scores: no insert/update/upsert on scans from web/ or ios/
client_files=$(git ls-files --cached --others --exclude-standard web/lib web/components web/app ios |grep -E '\.(ts|tsx|swift)$' || true)
writes=""
for f in $client_files; do
  [[ -f "$f" ]] || continue
  if perl -0777 -ne 'exit(!/from\(\s*["\x27]scans["\x27]\s*\)\s*\.\s*(insert|update|upsert)\b/)' "$f"; then writes+="$f "; fi
done
if [[ -n "$writes" ]]; then fail "client code writes to scans (only score-fit may): $writes"; else ok "clients don't write scores"; fi

# 4. Migrations
mig=supabase/migrations
before=$fails
for f in "$mig"/*.sql; do
  for t in $(perl -ne 'print "$1\n" if /^\s*create\s+table\s+(?:if\s+not\s+exists\s+)?([\w.]+)/i' "$f"); do
    grep -qiE "alter table (only )?$t enable row level security" "$f" || fail "$f: table $t has no RLS in the same file"
  done
done
if [[ $HAVE_BASE == 1 ]]; then
  changed=$(git diff --name-status "$BASE" -- "$mig" | grep -v '^A' || true)
  if [[ -n "$changed" ]]; then fail "applied migrations changed (add a new file instead):"; echo "$changed" | sed 's/^/        /'; fi
  for f in $( { git diff --name-only --diff-filter=A "$BASE" -- "$mig"; git ls-files --others --exclude-standard -- "$mig"; } | sort -u); do
    [[ -f "$f" ]] || continue
    [[ $(basename "$f") =~ ^[0-9]{14}_[a-z]+_[a-z0-9_]+\.sql$ ]] || fail "$f: name must be YYYYMMDDHHMMSS_<area>_<what>.sql"
    if grep -qiE '^[[:space:]]*create[[:space:]]+table' "$f"; then
      grep -qi 'create policy' "$f" || fail "$f: new table without policies"
      grep -qiE '^[[:space:]]*grant ' "$f" || fail "$f: new table without grants"
    fi
  done
fi
[[ $fails == "$before" ]] && ok "migration rules"

# 5. App changes come with a line in the shared change log (Dependabot bumps are exempt)
if [[ $HAVE_BASE == 1 && "${GITHUB_ACTOR:-}" != "dependabot[bot]" ]]; then
  touched=$( { git diff --name-only "$BASE"; git ls-files --others --exclude-standard; } | sort -u)
  if grep -qE '^(web|supabase|ios)/' <<<"$touched" && ! grep -qx 'docs/changes.md' <<<"$touched"; then
    fail "app files changed but docs/changes.md has no new line (add one at the top of the list)"
  else
    ok "change log"
  fi
fi

# 6. Known vulnerabilities in production dependencies
if command -v npm >/dev/null; then
  out=$(cd web && npm audit --omit=dev --audit-level=high 2>&1); code=$?
  if [[ $code == 0 ]]; then ok "npm audit: no high or critical issues"
  elif grep -qiE 'ENOTFOUND|ECONNREFUSED|ETIMEDOUT|network' <<<"$out"; then warn "npm audit: offline, skipped"
  else fail "npm audit found high or critical issues:"; echo "$out" | tail -15 | sed 's/^/        /'; fi
else
  warn "npm not on PATH: audit skipped (export PATH=\"\$HOME/.local/node/bin:\$PATH\")"
fi

echo
if [[ $fails == 0 ]]; then echo "All checks passed."; else echo "$fails check(s) failed."; exit 1; fi
