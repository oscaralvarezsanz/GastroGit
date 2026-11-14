# syntax=docker/dockerfile:1
# Build context: app/

FROM ghcr.io/cirruslabs/flutter:stable AS builder
WORKDIR /app

ARG API_BASE_URL=""
ARG APP_VERSION="1.0.0"

COPY pubspec.yaml pubspec.lock l10n.yaml build.yaml ./
COPY packages ./packages
RUN flutter pub get

COPY . .
RUN flutter gen-l10n \
    && dart run build_runner build --delete-conflicting-outputs \
    && if [ -n "$API_BASE_URL" ]; then \
         flutter build web --release --dart-define-from-file=env/prod.json --dart-define=API_BASE_URL="$API_BASE_URL" --dart-define=APP_VERSION="$APP_VERSION"; \
       else \
         flutter build web --release --dart-define-from-file=env/prod.json --dart-define=APP_VERSION="$APP_VERSION"; \
       fi

FROM nginx:stable-alpine AS runtime

COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/build/web /usr/share/nginx/html

EXPOSE 8080

HEALTHCHECK --interval=15s --timeout=3s --retries=3 \
    CMD wget -qO- http://127.0.0.1:8080/ >/dev/null 2>&1 || exit 1
