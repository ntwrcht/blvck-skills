#!/usr/bin/env bash
# Detects how a project is deployed on Vercel and prints a .context/project.md deployment draft.
# Run from the project root: bash <path>/detect-project.sh [root]

set -euo pipefail

ROOT="${1:-.}"
PKG="$ROOT/package.json"

# ── helpers ──────────────────────────────────────────────────────────────────

# Prints the declared version of package $1 without its range prefix, or an empty string.
dep_version() {
  [[ -f "$PKG" ]] || { echo ""; return; }
  python3 -c "
import json,re,sys
d=json.load(open(sys.argv[1]))
deps={**d.get('dependencies',{}),**d.get('devDependencies',{})}
v=deps.get(sys.argv[2],'')
print(re.sub(r'^[\^~>=]+','',v))
" "$PKG" "$1" 2>/dev/null || echo ""
}

# Searches source files (not node_modules or build output) for a pattern and lists matches.
src_grep() {
  grep -rlE --include="*.js" --include="*.mjs" --include="*.ts" --include="*.tsx" --include="*.jsx" \
    --exclude-dir=node_modules --exclude-dir=.next --exclude-dir=.vercel --exclude-dir=dist \
    "$1" "$ROOT" 2>/dev/null | head -10 || true
}

# ── config file ──────────────────────────────────────────────────────────────
# A project uses exactly one config file; more than one is a finding.

CONFIGS=()
for f in vercel.json vercel.toml vercel.ts vercel.mts vercel.js vercel.mjs now.json; do
  [[ -f "$ROOT/$f" ]] && CONFIGS+=("$f")
done
CONFIG="${CONFIGS[*]:-none}"

# Reads top-level keys of vercel.json, the only format parseable without running code.
JSON_KEYS=""
REGIONS="iad1 (default)"
if [[ -f "$ROOT/vercel.json" ]]; then
  JSON_KEYS=$(python3 -c "
import json,sys
d=json.load(open(sys.argv[1]))
print(' '.join(sorted(d.keys())))
" "$ROOT/vercel.json" 2>/dev/null || echo "unparseable")
  R=$(python3 -c "
import json,sys
print(' '.join(json.load(open(sys.argv[1])).get('regions',[])))
" "$ROOT/vercel.json" 2>/dev/null || true)
  [[ -n "$R" ]] && REGIONS="$R"
fi

FINDINGS=()
for legacy in version builds env name scope routes; do
  if [[ " $JSON_KEYS " == *" $legacy "* ]]; then
    case "$legacy" in
      routes) FINDINGS+=("vercel.json uses low-level 'routes' (cannot mix with rewrites/redirects/headers)") ;;
      *)      FINDINGS+=("vercel.json has legacy '$legacy'") ;;
    esac
  fi
done
[[ " $JSON_KEYS " == *" crons "* ]] && FINDINGS+=("Cron Jobs ('crons') are legacy; plan the move to 'schedules'")
[[ " $JSON_KEYS " == *" crons "* && " $JSON_KEYS " == *" schedules "* ]] && FINDINGS+=("both 'crons' and 'schedules' set: jobs may run twice")
[[ ${#CONFIGS[@]} -gt 1 ]] && FINDINGS+=("more than one config file: ${CONFIGS[*]}")
[[ " ${CONFIGS[*]:-} " == *" now.json "* ]] && FINDINGS+=("now.json is no longer supported")

# ── linked project ───────────────────────────────────────────────────────────

LINKED="no (.vercel/project.json missing; run vercel link)"
if [[ -f "$ROOT/.vercel/project.json" ]]; then
  LINKED=$(python3 -c "
import json,sys
d=json.load(open(sys.argv[1]))
print('yes: ' + d.get('projectName', d.get('projectId','?')))
" "$ROOT/.vercel/project.json" 2>/dev/null || echo "yes")
fi
if [[ -d "$ROOT/.vercel" ]] && git -C "$ROOT" rev-parse --is-inside-work-tree &>/dev/null; then
  git -C "$ROOT" check-ignore -q "$ROOT/.vercel" || FINDINGS+=(".vercel/ is not gitignored")
fi

# ── framework and runtime ────────────────────────────────────────────────────

FRAMEWORK="other / static"
for pair in "next:Next.js" "@sveltejs/kit:SvelteKit" "nuxt:Nuxt" "astro:Astro" "@remix-run/node:Remix" \
            "@react-router/dev:React Router" "@tanstack/react-start:TanStack Start" "gatsby:Gatsby" \
            "vite:Vite" "hono:Hono" "express:Express"; do
  pkg="${pair%%:*}"; label="${pair#*:}"
  v=$(dep_version "$pkg")
  if [[ -n "$v" ]]; then FRAMEWORK="$label $v"; break; fi
done
[[ -f "$ROOT/requirements.txt" || -f "$ROOT/pyproject.toml" ]] && [[ "$FRAMEWORK" == "other / static" ]] && FRAMEWORK="Python"

NODE="26.x (Vercel default)"
if [[ -f "$PKG" ]]; then
  N=$(python3 -c "
import json,sys
print(json.load(open(sys.argv[1])).get('engines',{}).get('node',''))
" "$PKG" 2>/dev/null || true)
  [[ -n "$N" ]] && NODE="$N (engines.node)"
fi

EDGE_FILES=$(src_grep "runtime[\"']?[[:space:]]*[:=][[:space:]]*[\"']edge[\"']")
[[ -n "$EDGE_FILES" ]] && FINDINGS+=("Edge runtime in: $(echo $EDGE_FILES | tr '\n' ' ')(migrate to Node.js)")

MIDDLEWARE="none"
for f in proxy.ts proxy.js middleware.ts middleware.js src/proxy.ts src/middleware.ts; do
  [[ -f "$ROOT/$f" ]] && { MIDDLEWARE="$f"; break; }
done

# ── Vercel packages ──────────────────────────────────────────────────────────

VERCEL_PKGS=()
for p in @vercel/functions @vercel/config @vercel/blob @vercel/global-config @vercel/edge-config \
         @vercel/kv @vercel/postgres @vercel/firewall @vercel/otel @vercel/analytics \
         @vercel/speed-insights @vercel/oidc @vercel/queue @vercel/schedules workflow botid ai; do
  v=$(dep_version "$p")
  [[ -n "$v" ]] && VERCEL_PKGS+=("$p@$v")
done
PKGS="${VERCEL_PKGS[*]:-none}"
[[ -n "$(dep_version @vercel/kv)" ]] && FINDINGS+=("@vercel/kv: Vercel KV moved to Upstash via Marketplace")
[[ -n "$(dep_version @vercel/postgres)" ]] && FINDINGS+=("@vercel/postgres: Vercel Postgres moved to Neon via Marketplace")
[[ -n "$(dep_version @vercel/edge-config)" ]] && FINDINGS+=("@vercel/edge-config: Edge Config is now Global Config (@vercel/global-config)")

# ── deploy path ──────────────────────────────────────────────────────────────

CI_DEPLOY="none found"
CI_FILES=$(grep -rlE "vercel (deploy|build|pull)|vercel --prod|amondnet/vercel-action|authenticate-cli-action" \
  "$ROOT/.github/workflows" "$ROOT/.gitlab-ci.yml" "$ROOT/bitbucket-pipelines.yml" 2>/dev/null || true)
if [[ -n "$CI_FILES" ]]; then
  CI_DEPLOY=$(echo "$CI_FILES" | tr '\n' ' ')
  if [[ " $JSON_KEYS " != *" git "* ]]; then
    FINDINGS+=("CI deploys with the CLI but vercel.json has no 'git' key: check the Git integration is not also deploying")
  fi
  grep -qE -- "--token[ =]" $CI_FILES 2>/dev/null && FINDINGS+=("CI passes --token on the command line; use VERCEL_TOKEN env or OIDC")
fi

MONOREPO="single app"
[[ -f "$ROOT/turbo.json" ]] && MONOREPO="Turborepo"
[[ -f "$ROOT/pnpm-workspace.yaml" && "$MONOREPO" == "single app" ]] && MONOREPO="pnpm workspaces"
[[ -f "$ROOT/nx.json" ]] && MONOREPO="Nx"

PROD_BRANCH="___"
if git -C "$ROOT" rev-parse --is-inside-work-tree &>/dev/null; then
  PROD_BRANCH=$(git -C "$ROOT" symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's|refs/remotes/origin/||' || true)
  [[ -z "$PROD_BRANCH" ]] && PROD_BRANCH="___ (confirm in Settings > Environments)"
fi

# ── output ───────────────────────────────────────────────────────────────────

cat <<EOF
# .context/project.md: deployment section draft generated by detect-project.sh

## Deployment

- Host: Vercel
- Plan: ___ (Hobby, Pro, or Enterprise)
- Linked project: $LINKED
- Config file: $CONFIG
- Framework: $FRAMEWORK
- Node.js: $NODE
- Function regions: $REGIONS
- Database location: ___
- Production branch: $PROD_BRANCH
- Deploy path: Git integration${CI_FILES:+ and/or CI ($CI_DEPLOY)}
- Repo shape: $MONOREPO
- Routing Middleware: $MIDDLEWARE
- Vercel packages: $PKGS
EOF

{
  echo ""
  echo "=== Findings ==="
  if [[ ${#FINDINGS[@]} -eq 0 ]]; then
    echo "  none"
  else
    for f in "${FINDINGS[@]}"; do echo "  - $f"; done
  fi
  echo ""
  echo "Fill in the ___ blanks (the plan is never in the repo), then save into .context/project.md."
} >&2
