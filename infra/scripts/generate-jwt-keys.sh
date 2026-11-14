#!/usr/bin/env sh
set -eu

# Generates an RSA-2048 keypair and prints single-line base64/PEM env vars
# suitable for GASTROGIT_JWT_PUBLIC_KEY and GASTROGIT_JWT_PRIVATE_KEY.

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out "$TMP_DIR/private.pem" >/dev/null 2>&1
openssl rsa -pubout -in "$TMP_DIR/private.pem" -out "$TMP_DIR/public.pem" >/dev/null 2>&1

PUBLIC_KEY="$(awk 'NF {printf "%s\\n", $0}' "$TMP_DIR/public.pem")"
PRIVATE_KEY="$(awk 'NF {printf "%s\\n", $0}' "$TMP_DIR/private.pem")"

echo "GASTROGIT_JWT_PUBLIC_KEY=\"$PUBLIC_KEY\""
echo "GASTROGIT_JWT_PRIVATE_KEY=\"$PRIVATE_KEY\""
