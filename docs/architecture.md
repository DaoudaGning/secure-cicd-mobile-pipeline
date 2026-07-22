# Architecture — Pipeline CI/CD sécurisé pour application mobile conteneurisée

## 1. Vue d'ensemble (chapitre 5.1)

```
 Développeur
     │  git push
     ▼
 ┌─────────────┐      webhook       ┌───────────────────────────────────────┐
 │  Dépôt Git   │ ─────────────────▶│              Jenkins (CI/CD)           │
 └─────────────┘                    │                                       │
                                     │  1. Checkout                         │
                                     │  2. Secrets scan   (Gitleaks)        │
                                     │  3-4. Backend lint + tests           │
                                     │  5. SAST           (Semgrep)         │
                                     │  6. SCA            (npm audit +      │
                                     │                      Dependency-Check)│
                                     │  7. Mobile analyze + tests (Flutter) │
                                     │  8. Build images Docker (parallèle)  │
                                     │  9. Scan images     (Trivy)          │
                                     │ 10. Push registry                    │
                                     │ 11. Deploy (Compose / Minikube)      │
                                     │ 12. DAST            (OWASP ZAP)      │
                                     └───────────────┬───────────────────────┘
                                                      │ docker push / kubectl apply
                                                      ▼
                                     ┌───────────────────────────────────────┐
                                     │        Registre Docker local           │
                                     └───────────────┬───────────────────────┘
                                                      ▼
                        ┌──────────────────────────────────────────────────┐
                        │   Environnement de déploiement (chapitre 5.3)     │
                        │                                                    │
                        │   ┌────────────┐   ┌────────────────────────┐    │
                        │   │  Backend    │◀──│  Mobile (Web-demo/APK)  │    │
                        │   │  API (Node) │   │  Flutter conteneurisé   │    │
                        │   └────────────┘   └────────────────────────┘    │
                        │   Docker Compose (local) ou Minikube (K8s)        │
                        └──────────────────────────────────────────────────┘
```

## 2. Composants (chapitre 5.3)

| Composant | Rôle | Technologie |
|---|---|---|
| Repository | Source de vérité du code | Git |
| Runner CI/CD | Exécute le pipeline | Jenkins (agent Docker) |
| Registry Docker | Stocke les images versionnées | `registry:2` local |
| Backend API | Logique métier, exposée à l'app mobile | Node.js / Express |
| App mobile | Client consommant l'API | Flutter (Android APK + build Web conteneurisé) |
| Serveur de déploiement | Exécute les conteneurs | Docker Compose ou Kubernetes (Minikube) |

## 3. Choix technologiques et justification (chapitre 5.2)

- **Jenkins** : orchestrateur CI/CD choisi (cf. comparatif chapitre 3.1), auto-hébergé via Docker, configuré "as Code" (JCasC) pour la reproductibilité.
- **Docker** : conteneurisation du backend et de l'environnement de build/exécution mobile, garantissant portabilité et isolation.
- **Flutter** : permet un build multi-cible (APK Android + Web) à partir d'une base de code unique, facilitant la démonstration en environnement conteneurisé sans matériel physique.
- **Sécurité intégrée (DevSecOps, chapitre 2/6)** :
  - *Secrets* : Gitleaks (détection dans le code) + Jenkins Credentials / JCasC (stockage chiffré) + Kubernetes Secrets.
  - *SAST* : Semgrep (backend), `flutter analyze` (mobile).
  - *SCA* : `npm audit` + OWASP Dependency-Check.
  - *Scan d'images* : Trivy (vulnérabilités OS/paquets + secrets + mauvaises configurations Dockerfile).
  - *DAST* : OWASP ZAP Baseline Scan sur l'API déployée.

## 4. Flux de sécurité par étape (correspondance chapitre 6)

| Étape pipeline | Contrôle de sécurité | Chapitre mémoire |
|---|---|---|
| Avant commit | `.env` jamais committé, `.gitignore` | 6.2 |
| Stage 2 | Scan de secrets (Gitleaks) — bloque le build si détection | 6.2 |
| Stage 5 | SAST (Semgrep, règles OWASP Top 10 + règles maison) | 6.3 |
| Stage 6 | SCA (dépendances vulnérables) | 6.3 |
| Stage 8 | Build en utilisateur non-root, image minimale (alpine) | 6.4 |
| Stage 9 | Scan d'image (CVE critiques/élevées bloquantes) | 6.3 |
| Stage 11 | Déploiement avec `read_only`, `no-new-privileges`, NetworkPolicy K8s | 6.4 |
| Stage 12 | DAST post-déploiement (en-têtes de sécurité, erreurs exposées) | 8.1 |

## 5. Environnements

- **Local (démo)** : Docker Compose (`docker-compose.yml`) — cible par défaut choisie pour ce projet.
- **Alternative Kubernetes** : manifests dans `k8s/`, déployables sur Minikube via `scripts/deploy-minikube.sh`, illustrant la scalabilité (réplicas, rolling update, probes).
