#!/usr/bin/env bash
# Déploiement local via Docker Compose — chapitre 7.4.
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f backend/.env ]; then
  echo "backend/.env manquant. Lancer d'abord ./scripts/setup-local-env.sh" >&2
  exit 1
fi

# shellcheck disable=SC1091
export "$(grep -v '^#' backend/.env | xargs)"

docker network inspect cicd-mobile-net >/dev/null 2>&1 || docker network create cicd-mobile-net

echo "==> Build et démarrage des services"
docker compose up -d --build

echo "==> Attente de la disponibilité du backend..."
for _ in $(seq 1 15); do
  if curl -sf http://localhost:3000/api/health >/dev/null; then
    echo "Backend disponible : http://localhost:3000/api/health"
    break
  fi
  sleep 2
done

echo "==> Démo web disponible : http://localhost:8080"
