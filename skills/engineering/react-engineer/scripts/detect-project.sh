#!/usr/bin/env bash
# Detects React project context and prints pre-filled .context/ domain drafts.
# Run from the project root: bash <path>/detect-project.sh [root]

set -euo pipefail

ROOT="${1:-.}"
PKG="$ROOT/package.json"
TS_JSON="$ROOT/tsconfig.json"

# ── helpers ──────────────────────────────────────────────────────────────────

# Prints "yes" when package $1 is in dependencies or devDependencies.
has_dep() {
  [[ -f "$PKG" ]] && python3 -c "
import json
d=json.load(open('$PKG'))
deps={**d.get('dependencies',{}),**d.get('devDependencies',{})}
print('yes' if '$1' in deps else 'no')
" 2>/dev/null || echo "no"
}

# Prints the declared version of package $1 without its range prefix, or ___.
dep_version() {
  [[ -f "$PKG" ]] && python3 -c "
import json,re
d=json.load(open('$PKG'))
deps={**d.get('dependencies',{}),**d.get('devDependencies',{})}
v=deps.get('$1','___')
print(re.sub(r'^[\^~>=]+','',v) if v!='___' else '___')
" 2>/dev/null || echo "___"
}

# Prints the first package from the arguments that the project depends on.
first_dep() {
  for name in "$@"; do
    if [[ $(has_dep "$name") == "yes" ]]; then echo "$name"; return; fi
  done
  echo ""
}

# Searches the source folders for a pattern, quietly.
src_has() {
  grep -rqE --include="*.js" --include="*.jsx" --include="*.ts" --include="*.tsx" \
    --exclude-dir=node_modules "$1" "$ROOT/src" "$ROOT/app" 2>/dev/null
}

# ── React version ─────────────────────────────────────────────────────────────

REACT_VERSION=$(dep_version "react")
REACT_DOM_VERSION=$(dep_version "react-dom")
REACT_MAJOR=""
[[ "$REACT_VERSION" != "___" ]] && REACT_MAJOR=$(echo "$REACT_VERSION" | cut -d. -f1)

# ── Framework or build tool ───────────────────────────────────────────────────
# A framework owns routing and data loading; a bare build tool leaves both to the app.

FRAMEWORK="none (client-only app)"
if [[ $(has_dep "next") == "yes" ]]; then
  FRAMEWORK="Next.js $(dep_version next)  # use next-engineer for framework work"
elif [[ $(has_dep "@react-router/dev") == "yes" || -f "$ROOT/react-router.config.ts" ]]; then
  FRAMEWORK="React Router $(dep_version react-router) (framework mode)"
elif [[ $(has_dep "@tanstack/react-start") == "yes" ]]; then
  FRAMEWORK="TanStack Start $(dep_version @tanstack/react-start)"
elif [[ $(has_dep "@remix-run/react") == "yes" ]]; then
  FRAMEWORK="Remix $(dep_version @remix-run/react) (succeeded by React Router v7)"
elif [[ $(has_dep "expo") == "yes" ]]; then
  FRAMEWORK="Expo $(dep_version expo)  # React Native, outside this skill"
elif [[ $(has_dep "gatsby") == "yes" ]]; then
  FRAMEWORK="Gatsby $(dep_version gatsby)"
fi

BUILD_TOOL="___"
if [[ $(has_dep "vite") == "yes" ]]; then
  BUILD_TOOL="Vite $(dep_version vite)"
elif [[ $(has_dep "react-scripts") == "yes" ]]; then
  BUILD_TOOL="Create React App (deprecated: migrate to a framework or Vite)"
elif [[ $(has_dep "@rsbuild/core") == "yes" ]]; then
  BUILD_TOOL="Rsbuild"
elif [[ $(has_dep "parcel") == "yes" ]]; then
  BUILD_TOOL="Parcel"
elif [[ $(has_dep "webpack") == "yes" ]]; then
  BUILD_TOOL="webpack (custom config)"
fi

# ── React Compiler and lint ───────────────────────────────────────────────────

REACT_COMPILER="off"
if [[ $(has_dep "babel-plugin-react-compiler") == "yes" ]]; then
  REACT_COMPILER="installed (babel-plugin-react-compiler $(dep_version babel-plugin-react-compiler)); confirm it is in the build config"
fi
for cfg in "$ROOT"/next.config.*; do
  [[ -f "$cfg" ]] && grep -qE 'reactCompiler\s*:\s*(true|\{)' "$cfg" 2>/dev/null && REACT_COMPILER="on (Next.js reactCompiler)"
done

HOOKS_LINT="not installed"
if [[ $(has_dep "eslint-plugin-react-hooks") == "yes" ]]; then
  HOOKS_LINT="eslint-plugin-react-hooks $(dep_version eslint-plugin-react-hooks)"
fi
if [[ $(has_dep "eslint-plugin-react-compiler") == "yes" ]]; then
  HOOKS_LINT="$HOOKS_LINT; eslint-plugin-react-compiler present (replaced by react-hooks, remove it)"
fi

LINTER="none detected"
if [[ $(has_dep "@biomejs/biome") == "yes" ]]; then
  LINTER="Biome"
elif [[ $(has_dep "eslint") == "yes" ]]; then
  LINTER="ESLint $(dep_version eslint)"
  for flat in eslint.config.mjs eslint.config.js eslint.config.ts; do
    [[ -f "$ROOT/$flat" ]] && LINTER="$LINTER (flat config)"
  done
fi

STRICT_MODE="not found in src/"
src_has "StrictMode" && STRICT_MODE="in use"

# ── Routing, data, state, forms ───────────────────────────────────────────────

ROUTER=$(first_dep "react-router" "react-router-dom" "@tanstack/react-router" "wouter")
[[ -z "$ROUTER" ]] && ROUTER="none detected" || ROUTER="$ROUTER $(dep_version "$ROUTER")"

DATA=$(first_dep "@tanstack/react-query" "swr" "@reduxjs/toolkit" "@apollo/client" "react-relay" "urql")
[[ -z "$DATA" ]] && DATA="none detected (check for fetches in Effects)"
[[ "$DATA" == "@reduxjs/toolkit" ]] && DATA="RTK Query (via @reduxjs/toolkit), if used"

STATE=$(first_dep "zustand" "jotai" "@reduxjs/toolkit" "valtio" "mobx-react-lite" "xstate")
[[ -z "$STATE" ]] && STATE="React state and context"

FORMS=$(first_dep "react-hook-form" "@tanstack/react-form" "formik")
[[ -z "$FORMS" ]] && FORMS="native forms / Actions"

VALIDATION=$(first_dep "zod" "valibot" "yup" "@sinclair/typebox")
[[ -z "$VALIDATION" ]] && VALIDATION="none detected"

# ── UI ────────────────────────────────────────────────────────────────────────

STYLING="CSS Modules / plain CSS"
if [[ $(has_dep "tailwindcss") == "yes" ]]; then
  STYLING="Tailwind CSS $(dep_version tailwindcss)"
elif [[ $(has_dep "styled-components") == "yes" ]]; then
  STYLING="styled-components"
elif [[ $(has_dep "@emotion/react") == "yes" ]]; then
  STYLING="Emotion"
elif [[ $(has_dep "@vanilla-extract/css") == "yes" ]]; then
  STYLING="vanilla-extract"
elif [[ $(has_dep "sass") == "yes" ]]; then
  STYLING="Sass / SCSS"
fi

COMPONENT_LIB="none detected"
if [[ -f "$ROOT/components.json" ]]; then
  COMPONENT_LIB="shadcn/ui (source-copied into the repo)"
elif [[ $(has_dep "@mui/material") == "yes" ]]; then
  COMPONENT_LIB="MUI $(dep_version @mui/material)"
elif [[ $(has_dep "@mantine/core") == "yes" ]]; then
  COMPONENT_LIB="Mantine"
elif [[ $(has_dep "@chakra-ui/react") == "yes" ]]; then
  COMPONENT_LIB="Chakra UI"
elif [[ $(has_dep "antd") == "yes" ]]; then
  COMPONENT_LIB="Ant Design"
elif [[ $(has_dep "react-aria-components") == "yes" ]]; then
  COMPONENT_LIB="React Aria Components"
fi

# ── Testing ───────────────────────────────────────────────────────────────────

TEST_RUNNER="none detected"
if [[ $(has_dep "vitest") == "yes" ]]; then
  TEST_RUNNER="Vitest $(dep_version vitest)"
elif [[ $(has_dep "jest") == "yes" ]]; then
  TEST_RUNNER="Jest $(dep_version jest)"
fi
[[ $(has_dep "@testing-library/react") == "yes" ]] && TEST_RUNNER="$TEST_RUNNER + React Testing Library"
[[ $(has_dep "react-test-renderer") == "yes" ]] && TEST_RUNNER="$TEST_RUNNER; react-test-renderer present (deprecated)"
[[ $(has_dep "msw") == "yes" ]] && TEST_RUNNER="$TEST_RUNNER + MSW"

E2E_RUNNER=$(first_dep "@playwright/test" "cypress")
[[ -z "$E2E_RUNNER" ]] && E2E_RUNNER="none detected" || E2E_RUNNER="$E2E_RUNNER $(dep_version "$E2E_RUNNER")"

# ── TypeScript strictness ─────────────────────────────────────────────────────

TYPES="JavaScript"
if [[ -f "$TS_JSON" ]]; then
  TYPES=$(python3 -c "
import json,re
raw=open('$TS_JSON').read()
raw=re.sub(r'//.*',  '', raw)
raw=re.sub(r'/\*.*?\*/', '', raw, flags=re.S)
raw=re.sub(r',(\s*[}\]])', r'\1', raw)
d=json.loads(raw)
print('TypeScript, strict' if d.get('compilerOptions',{}).get('strict') else 'TypeScript, not strict')
" 2>/dev/null || echo "TypeScript (tsconfig unreadable)")
fi

# ── Repo shape ────────────────────────────────────────────────────────────────

MONOREPO="single package"
[[ -f "$ROOT/pnpm-workspace.yaml" ]] && MONOREPO="pnpm workspaces"
[[ -f "$ROOT/turbo.json" ]] && MONOREPO="Turborepo"
[[ -f "$ROOT/nx.json" ]] && MONOREPO="Nx"

PKG_MANAGER="npm"
[[ -f "$ROOT/pnpm-lock.yaml" ]] && PKG_MANAGER="pnpm"
[[ -f "$ROOT/yarn.lock" ]] && PKG_MANAGER="yarn"
[[ -f "$ROOT/bun.lockb" || -f "$ROOT/bun.lock" ]] && PKG_MANAGER="bun"

# ── Git: main branch and ticket prefix ────────────────────────────────────────

MAIN_BRANCH="main"
TICKET_PREFIX="___"
if git -C "$ROOT" rev-parse --is-inside-work-tree &>/dev/null; then
  REMOTE_HEAD=$(git -C "$ROOT" symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's|refs/remotes/origin/||') || true
  if [[ -n "$REMOTE_HEAD" ]]; then
    MAIN_BRANCH="$REMOTE_HEAD"
  else
    MAIN_BRANCH=$(git -C "$ROOT" config init.defaultBranch 2>/dev/null || echo "main")
  fi
  # The most frequent ABC-123 style prefix in the last 50 commit subjects.
  TICKET_PREFIX=$(git -C "$ROOT" log --oneline -50 2>/dev/null \
    | grep -oE '\b[A-Z]{2,8}-[0-9]+\b' | sed 's/-[0-9]*$//' \
    | sort | uniq -c | sort -rn | awk 'NR==1{print $2}' || true)
  [[ -z "$TICKET_PREFIX" ]] && TICKET_PREFIX="___"
fi

# ── Output ────────────────────────────────────────────────────────────────────

cat <<EOF
# .context/project.md — draft generated by detect-project.sh

# Project Context

## Stack

- Frontend: React $REACT_VERSION (react-dom $REACT_DOM_VERSION)
- Framework: $FRAMEWORK
- Build tool: $BUILD_TOOL
- Repo shape: $MONOREPO
- Package manager: $PKG_MANAGER
- Backend / API: ___
- Deployment: ___

## Repo Structure

[Folder layout and what lives where]

## Environment

[Dev setup, env vars, local run commands]

## Glossary

| Term | Meaning |
|---|---|
| ___ | ___ |

---

# .context/engineering.md — draft generated by detect-project.sh

# Engineering Context

## Conventions

- React version: $REACT_VERSION
- Framework: $FRAMEWORK
- Build tool: $BUILD_TOOL
- React Compiler: $REACT_COMPILER
- Hooks lint: $HOOKS_LINT
- Linter: $LINTER
- StrictMode: $STRICT_MODE
- Language: $TYPES

## UI

- Styling: $STYLING
- Component library: $COMPONENT_LIB

## Data and State

- Routing: $ROUTER
- Server data: $DATA
- Client state: $STATE
- Forms: $FORMS
- Validation: $VALIDATION

## Testing Strategy

- Unit test runner: $TEST_RUNNER
- E2E runner: $E2E_RUNNER

## Framework Notes

[Version-specific rules or non-obvious behaviours]

---

# .context/git-workflow.md — draft generated by detect-project.sh

# Git Workflow

## Branch Naming

- Main branch: $MAIN_BRANCH
- Ticket prefix: $TICKET_PREFIX
- Strategy: ___

## Commit Convention

[Commit format and scope rules]

## Pull Requests

[PR template, reviewer rules, merge strategy]
EOF

# ── Summary to stderr, so it stays out of the drafts ─────────────────────────

{
  echo ""
  echo "=== Detection summary ==="
  echo "  React:          $REACT_VERSION"
  echo "  Framework:      $FRAMEWORK"
  echo "  Build tool:     $BUILD_TOOL"
  echo "  React Compiler: $REACT_COMPILER"
  echo "  Hooks lint:     $HOOKS_LINT"
  echo "  StrictMode:     $STRICT_MODE"
  echo "  Router:         $ROUTER"
  echo "  Server data:    $DATA"
  echo "  Client state:   $STATE"
  echo "  Tests:          $TEST_RUNNER / e2e: $E2E_RUNNER"
  echo "  Language:       $TYPES"
  echo ""
  if [[ "$REACT_VERSION" == "___" ]]; then
    echo "  WARNING: 'react' not found in package.json. Is this the app's root?"
    echo ""
  fi
  echo "Review the drafts, fill in any ___ blanks, then save them into .context/."
} >&2
