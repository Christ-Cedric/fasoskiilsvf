# App d'administration (Flutter web). Contexte de build : racine du dépôt
#   docker build -f admin/Dockerfile .
# ---------- Build stage ----------
FROM ghcr.io/cirruslabs/flutter:stable AS build

ARG API_BASE_URL=http://localhost:8000/api
ARG WS_URL=ws://localhost:8000/ws

WORKDIR /src
COPY packages ./packages
COPY admin/pubspec.yaml admin/pubspec.lock* ./admin/
WORKDIR /src/admin
RUN flutter pub get

COPY admin ./
RUN flutter build web --release \
      --dart-define=API_BASE_URL=${API_BASE_URL} \
      --dart-define=WS_URL=${WS_URL}

# ---------- Runtime stage ----------
FROM nginx:1.27-alpine AS runtime
COPY admin/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/admin/build/web /usr/share/nginx/html
EXPOSE 80
