# =========================================================================
# Dockerfile de l'application mobile Flutter — chapitre 7.3 (conteneurisation)
#
# Deux cibles (--target) :
#   apk-artifact : compile l'APK Android dans un conteneur reproductible,
#                  utilisé par Jenkins pour garantir un environnement de
#                  build identique quel que soit l'agent (chapitre 5.2).
#   web-demo     : compile Flutter Web et le sert via Nginx, pour permettre
#                  une démonstration du déploiement "conteneurisé" en local
#                  (docker-compose / Minikube) sans matériel Android.
# =========================================================================

# --- Stage commun : image Flutter officielle avec le SDK ---
FROM ghcr.io/cirruslabs/flutter:3.22.2 AS flutter-base
WORKDIR /app
COPY pubspec.yaml pubspec.lock* ./
RUN flutter pub get
COPY . .

# --- Cible 1 : build de l'APK (artifact CI, pas d'exécution en conteneur) ---
FROM flutter-base AS apk-builder
RUN flutter analyze
RUN flutter test
RUN flutter build apk --release \
      --dart-define=API_BASE_URL=${API_BASE_URL:-http://backend:3000/api}

FROM scratch AS apk-artifact
COPY --from=apk-builder /app/build/app/outputs/flutter-apk/app-release.apk /app-release.apk

# --- Cible 2 : build Web + service via Nginx non-root (démo déployable) ---
FROM flutter-base AS web-builder
RUN flutter build web --release \
      --dart-define=API_BASE_URL=${API_BASE_URL:-http://localhost:3000/api}

FROM nginxinc/nginx-unprivileged:1.27-alpine AS web-demo
COPY --from=web-builder /app/build/web /usr/share/nginx/html
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s CMD wget -q --spider http://localhost:8080 || exit 1
