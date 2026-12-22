#!/bin/sh
# CodeFO gate for Node, with npm, pnpm or yarn, whichever wrote the lock file: install when the lock changed, then the project's
# own lint and type check scripts when it has them, then test.
set -e
CI=1; export CI   # test runners end instead of watching
if [ -f pnpm-lock.yaml ]; then pm=pnpm; lock=pnpm-lock.yaml; install='pnpm install --frozen-lockfile --silent'
elif [ -f yarn.lock ]; then pm=yarn; lock=yarn.lock; install='yarn install --silent'
elif [ -f package-lock.json ]; then pm=npm; lock=package-lock.json; install='npm ci --silent --no-audit --no-fund'
else pm=npm; lock=package.json; install='npm install --silent --no-package-lock --no-audit --no-fund'; fi
if [ ! -f node_modules/.codefo-ok ] || [ "$lock" -nt node_modules/.codefo-ok ]; then $install; mkdir -p node_modules; touch node_modules/.codefo-ok; fi
for s in lint typecheck type-check check-types test; do
  if node -e 'process.exit((require("./package.json").scripts || {})[process.argv[1]] ? 0 : 1)' "$s"; then $pm run "$s"; fi
done
