#!/usr/bin/env bash
# Prépare l'environnement local : réseau Docker partagé, fichiers .env à partir
# des templates. Chapitre 7.1 : configuration de l'environnement.
set -euo pipefail

echo "==> Vérification des prérequis (docker, docker compose)"
command -v docker >/dev/null || { echo "Docker requis." >&2; exit 1; }
docker compose version >/dev/null || { echo "Docker Compose v2 requis." >&2; exit 1; }

echo "==> Création du réseau Docker partagé cicd-mobile-net (si absent)"
docker network inspect cicd-mobile-net >/dev/null 2>&1 || docker network create cicd-mobile-net

echo "==> Préparation des fichiers d'environnement"
[ -f backend/.env ] || cp backend/.env.example backend/.env
[ -f jenkins/.env.jenkins ] || cp jenkins/.env.jenkins.example jenkins/.env.jenkins

cat <<'EOF'

Étapes suivantes :
  1. Éditer backend/.env et jenkins/.env.jenkins avec des secrets forts.
  2. Lancer Jenkins :   docker compose -f jenkins/docker-compose.jenkins.yml --env-file jenkins/.env.jenkins up -d --build
  3. Ou déployer directement la démo : ./scripts/deploy-docker-compose.sh
EOF
