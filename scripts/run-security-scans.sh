#!/usr/bin/env bash
# Exécute localement l'ensemble des scans de sécurité du pipeline
# (chapitres 2.4 et 8) — utile pour vérifier avant de pousser en CI.
export MSYS_NO_PATHCONV=1
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p reports

echo "==> [1/5] Gitleaks (secrets)"
docker run --rm -v "$PWD:/repo" zricethezav/gitleaks:latest \
  detect --source=/repo --config=/repo/security/gitleaks.toml \
  --report-format=json --report-path=/repo/reports/gitleaks-report.json --exit-code=0

echo "==> [2/5] Semgrep (SAST)"
docker run --rm -v "$PWD:/src" returntocorp/semgrep:latest \
  semgrep scan --config=/src/security/.semgrep.yml --config=p/owasp-top-ten \
  --json --output=/src/reports/semgrep-report.json /src/backend || true

echo "==> [3/5] npm audit (SCA)"
(cd backend && npm audit --audit-level=high --json > ../reports/npm-audit-report.json) || true

echo "==> [4/5] Build + Trivy (scan image backend)"
docker build -t cicd-mobile-backend:scan-local backend/
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  -v "$PWD/security/trivy.yaml:/trivy.yaml" -v "$PWD/reports:/reports" \
  aquasec/trivy:latest --config /trivy.yaml image \
  --format json --output /reports/trivy-report.json cicd-mobile-backend:scan-local || true

echo "==> [5/5] Résumé"
echo "Rapports générés dans ./reports/"
ls -la reports/
