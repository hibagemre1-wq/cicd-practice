#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

export GIT_SHA="$(git rev-parse --short HEAD)"
echo "==> Deploying version $GIT_SHA"

echo "==> 1. Purani image ka backup"
docker tag cicd-site:latest cicd-site:previous 2>/dev/null || true

echo "==> 2. Nayi image build + container chalao"
docker compose up -d --build

echo "==> 3. Health check"
for i in $(seq 1 15); do
  if curl -fsS http://127.0.0.1:3002 | grep -q "$GIT_SHA"; then
    echo "==> DEPLOY OK: $GIT_SHA live hai ✅"
    docker image prune -f
    exit 0
  fi
  sleep 2
done

echo "==> HEALTH FAIL. Rollback ho raha hai ❌"
docker tag cicd-site:previous cicd-site:latest
docker compose up -d --no-build --force-recreate
exit 1
