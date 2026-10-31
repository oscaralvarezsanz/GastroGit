#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "${SCRIPT_DIR}/../.." && pwd)"
PACKAGES_DIR="${APP_DIR}/packages/gastrogit_api"

echo "==> Generating OpenAPI client..."
cd "${SCRIPT_DIR}"
npx --yes @openapitools/openapi-generator-cli generate -c config.yaml

echo "==> Resolving packages and building code in gastrogit_api..."
cd "${PACKAGES_DIR}"
dart pub get
dart run build_runner build --delete-conflicting-outputs
dart fix --apply
dart format .

echo "==> OpenAPI client generation complete."
