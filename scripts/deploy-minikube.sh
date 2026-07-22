#!/usr/bin/env bash
# Déploiement de démonstration sur Minikube — alternative à Docker Compose
# pour illustrer la scalabilité (chapitre 4.2 : besoins non fonctionnels).
set -euo pipefail

cd "$(dirname "$0")/.."

command -v minikube >/dev/null || { echo "Minikube requis." >&2; exit 1; }
command -v kubectl >/dev/null || { echo "kubectl requis." >&2; exit 1; }

echo "==> Démarrage de Minikube (si nécessaire)"
minikube status >/dev/null 2>&1 || minikube start --cpus=2 --memory=4096

echo "==> Construction de l'image backend dans le registre Docker de Minikube"
eval "$(minikube docker-env)"
docker build -t localhost:5000/cicd-mobile-backend:latest backend/

echo "==> Application des manifests Kubernetes"
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml

if [ ! -f k8s/secrets.yaml ]; then
  echo "k8s/secrets.yaml manquant : copier k8s/secrets.yaml.example et le compléter." >&2
  exit 1
fi
kubectl apply -f k8s/secrets.yaml

kubectl apply -f k8s/backend-deployment.yaml
kubectl apply -f k8s/backend-service.yaml

echo "==> Attente du rollout"
kubectl -n cicd-mobile-demo rollout status deployment/backend --timeout=120s

echo "==> Accès au service (Ctrl+C pour arrêter le port-forward)"
kubectl -n cicd-mobile-demo port-forward svc/backend 3000:3000
