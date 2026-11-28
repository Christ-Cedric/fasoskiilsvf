# App client / artisan (Flutter web). Contexte de build : racine du dépôt
#   docker build -f app/Dockerfile .
# ---------- Build stage ----------
FROM ghcr.io/cirruslabs/flutter:stable AS build

ARG API_BASE_URL=http://localhost:8000/api
ARG WS_URL=ws://localhost:8000/ws

WORKDIR /src
COPY packages ./packages
COPY app/pubspec.yaml app/pubspec.lock* ./app/
WORKDIR /src/app
RUN flutter pub get

COPY app ./
RUN flutter build web --release \
      --dart-define=API_BASE_URL=${API_BASE_URL} \
      --dart-define=WS_URL=${WS_URL}

# ---------- Runtime stage ----------
FROM nginx:1.27-alpine AS runtime
COPY app/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/app/build/web /usr/share/nginx/html
EXPOSE 80
