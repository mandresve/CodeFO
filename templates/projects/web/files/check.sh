#!/bin/sh
# Install what package-lock.json says, when it changed; then types and tests. Arguments go to vitest: sh check.sh src/App.test.tsx
set -e
cd "$(dirname "$0")"
if [ ! -f node_modules/.ok ] || [ package-lock.json -nt node_modules/.ok ]; then npm ci --silent --no-audit --no-fund; touch node_modules/.ok; fi
npx tsc --noEmit
npx vitest run "$@"
