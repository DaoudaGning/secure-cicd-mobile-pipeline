# Flux détaillé du pipeline Jenkins

Référence : `jenkins/Jenkinsfile`. Chaque stage correspond à une section du
chapitre 7 (Implémentation) et 8 (Sécurisation et tests) du mémoire.

| # | Stage | Objectif | Échec bloquant ? |
|---|---|---|---|
| 1 | Checkout | Récupère le code source | Oui |
| 2 | Secrets Scan (Gitleaks) | Empêche la fuite de clés/API tokens | Oui |
| 3 | Backend: Install & Lint | Installe les dépendances, analyse statique JS | Oui |
| 4 | Backend: Tests unitaires | Jest + Supertest, couverture publiée | Oui |
| 5 | SAST (Semgrep) | Détecte les patterns de code dangereux | Oui |
| 6 | SCA | `npm audit` + OWASP Dependency-Check | Oui (CVSS ≥ 8) |
| 7 | Mobile: Analyze & Test | `flutter analyze` + `flutter test` en conteneur | Oui |
| 8 | Build Images Docker | Backend, Web-demo, APK (parallélisé) | Oui |
| 9 | Scan Images (Trivy) | CVE CRITICAL/HIGH sur les images construites | Oui |
| 10 | Push Registry | Publie les images taguées (branche `main` uniquement) | Oui |
| 11 | Deploy | `docker compose up -d` (ou Minikube en variante) | Oui |
| 12 | DAST (OWASP ZAP) | Scan dynamique de l'API déployée | Non bloquant (`\|\| true`), rapport archivé |

## Stratégie de gestion des secrets (chapitre 6.2)

Aucun secret n'est écrit en clair dans le dépôt :

1. **En développement local** : fichiers `.env` (gitignorés), copiés depuis des `.env.example`.
2. **En CI** : Jenkins Credentials Store, injectées via `environment { JWT_SECRET = credentials('backend-jwt-secret') }`. Le plugin masque automatiquement la valeur dans les logs.
3. **En configuration Jenkins elle-même** : JCasC substitue des variables d'environnement (`${BACKEND_JWT_SECRET}`) au démarrage — jamais de valeur en dur dans `jenkins.yaml`.
4. **En déploiement Kubernetes** : objets `Secret` (à générer localement depuis un template, jamais committés) ; en production, remplacer par Vault / External Secrets Operator / Sealed Secrets.

## Étendre le pipeline

- **Ajouter un environnement de staging distant** : dupliquer le stage 11 avec un contexte Docker distant (`DOCKER_HOST`) ou un agent Kubernetes dédié.
- **Notifications** : ajouter un bloc `post { failure { ... } }` avec une intégration Slack/Email.
- **Qualité de code** : ajouter SonarQube en complément de Semgrep pour un tableau de bord de dette technique (chapitre 2.4).
