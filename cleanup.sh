#!/usr/bin/env bash
set -euo pipefail

echo "=== Cleaning Avocent JNLP environment ==="

containers=$(docker ps -a --filter "name=^avocent-jnlp-" --format "{{.ID}}")

if [[ -n "$containers" ]]
then
  echo "[INFO] Removing containers..."
  docker rm -f $containers || true
else
  echo "[OK] No containers found"
fi

images=$(docker images --filter "reference=avocent-jnlp-*" --format "{{.Repository}}:{{.Tag}}" | sort -u)

if [[ -n "$images" ]]
then
  echo "[INFO] Removing images..."
  docker rmi -f $images || true
else
  echo "[OK] No images found"
fi

storage_dir="$(pwd)/.storage"
if [[ -d "$storage_dir" ]]
then
  echo "[INFO] Removing local data: $storage_dir"
  rm -rf "$storage_dir"
else
  echo "[OK] Local storage .storage does not exist"
fi

echo "[INFO] Removing unused layers (prune)..."
docker image prune -f >/dev/null || true

echo "======================================"
echo "[DONE] All Avocent JNLP related items removed."
