# Pipeline CI/CD sécurisé pour le déploiement automatisé d'une application mobile conteneurisée

Implémentation pratique associée au mémoire *« Étude et mise en œuvre d'un
pipeline CI/CD sécurisé pour le déploiement automatisé d'une application
mobile conteneurisée »*. Ce dépôt couvre la **Partie III** du plan (Chapitres
7, 8, 9) : implémentation, sécurisation, tests, résultats.

## Stack retenue

| Choix | Valeur |
|---|---|
| Orchestrateur CI/CD | **Jenkins** (Configuration as Code) |
| Application mobile | **Flutter** (APK Android + build Web conteneurisé pour la démo) |
| Backend API | Node.js / Express |
| Déploiement démo | **Docker Compose** (local), variante **Kubernetes/Minikube** fournie |
| Sécurité | Gitleaks, Semgrep, OWASP Dependency-Check, Trivy, OWASP ZAP |

## Structure du projet

```
secure-cicd-mobile-pipeline/
├── backend/            # API Node.js/Express (source des tâches consommées par l'app)
├── mobile/             # Application Flutter (APK + build Web conteneurisé)
├── jenkins/             # Jenkinsfile, image Jenkins personnalisée, JCasC
├── security/            # Configurations des outils de sécurité (SAST/SCA/DAST/secrets)
├── k8s/                 # Manifests Kubernetes (alternative à Docker Compose)
├── scripts/             # Scripts d'automatisation (setup, déploiement, scans)
├── docs/                 # Architecture détaillée et flux du pipeline
└── docker-compose.yml   # Orchestration locale de la démo
```

## Démarrage rapide (démo locale, sans Jenkins)

Prérequis : Docker + Docker Compose v2, `curl`.

```bash
./scripts/setup-local-env.sh          # crée le réseau Docker + fichiers .env
# éditer backend/.env : définir un vrai JWT_SECRET
./scripts/deploy-docker-compose.sh
```

- API backend : http://localhost:3000/api/health
- Démo web mobile : http://localhost:8080

## Démarrage avec Jenkins (pipeline complet)

```bash
cp jenkins/.env.jenkins.example jenkins/.env.jenkins   # éditer les secrets
docker network create cicd-mobile-net
docker compose -f jenkins/docker-compose.jenkins.yml --env-file jenkins/.env.jenkins up -d --build
```

Puis dans Jenkins (http://localhost:8080) : créer un pipeline pointant vers
ce dépôt et utilisant `jenkins/Jenkinsfile`. Ajouter les credentials
`registry-credentials` et `backend-jwt-secret` (déjà pré-configurées via
JCasC si les variables d'environnement sont renseignées).

Voir `docs/pipeline-flow.md` pour le détail de chaque étape.

## Déploiement alternatif sur Minikube

```bash
cp k8s/secrets.yaml.example k8s/secrets.yaml   # éditer JWT_SECRET
./scripts/deploy-minikube.sh
```

## Lancer les tests / scans en local (avant de pousser en CI)

```bash
# Backend
cd backend && npm ci && npm test && npm run lint

# Sécurité (nécessite Docker)
./scripts/run-security-scans.sh
```

## Ce que ce projet démontre (correspondance avec le mémoire)

- **Partie II (conception)** : `docs/architecture.md` détaille l'architecture, les
  composants (chapitre 5) et la conception sécurisée du pipeline (chapitre 6).
- **Partie III (mise en œuvre)** :
  - Chapitre 7 : `jenkins/Jenkinsfile`, `Dockerfile` (backend et mobile), `docker-compose.yml`.
  - Chapitre 8 : intégration de SAST/SCA/DAST/scan de secrets/scan d'images
    directement dans les stages du pipeline (`security/`).
  - Chapitre 9 : les rapports archivés par Jenkins (couverture de tests,
    Semgrep, Trivy, ZAP) constituent la matière première pour l'analyse des
    résultats et la discussion critique du mémoire.

## Limites connues de cette implémentation de démonstration

- Le store de tâches du backend est en mémoire (à but pédagogique) ; en
  conditions réelles, remplacer par une base de données persistante.
- Le build Flutter (APK et Web) nécessite le SDK Flutter et n'est pas
  exécutable dans un environnement sans accès à `pub.dev` — il est validé
  par le stage Jenkins dédié (conteneur `cirruslabs/flutter`).
- Le registre Docker local (`registry:2`) est fourni sans authentification :
  à durcir avant tout usage au-delà d'une démo locale.
