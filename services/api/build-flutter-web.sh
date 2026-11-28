#!/usr/bin/env bash
set -euo pipefail

api_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
flutter_bin="${FLUTTER_BIN:-}"
if [[ -z "$flutter_bin" ]]; then
  if command -v flutter >/dev/null 2>&1; then
    flutter_bin="$(command -v flutter)"
  else
    flutter_sdk="$(mktemp -d)"
    trap 'rm -rf "$flutter_sdk"' EXIT
    git clone --quiet --depth 1 --branch 3.44.0 https://github.com/flutter/flutter.git "$flutter_sdk"
    flutter_bin="$flutter_sdk/bin/flutter"
  fi
fi

# Use the same public Supabase settings as the Worker runtime.
cd "$api_dir"
mapfile -t public_settings < <(node -e '
  const { vars } = require("node:fs").existsSync("wrangler.jsonc")
    ? JSON.parse(require("node:fs").readFileSync("wrangler.jsonc", "utf8"))
    : {};
  console.log(process.env.SUPABASE_URL || vars?.SUPABASE_URL || "");
  console.log(process.env.SUPABASE_PUBLISHABLE_KEY || vars?.SUPABASE_PUBLISHABLE_KEY || "");
')
: "${public_settings[0]:?SUPABASE_URL is required}"
: "${public_settings[1]:?SUPABASE_PUBLISHABLE_KEY is required}"

cd "$api_dir/../../apps/flutter"
"$flutter_bin" build web --release \
  --dart-define="SUPABASE_URL=${public_settings[0]}" \
  --dart-define="SUPABASE_PUBLISHABLE_KEY=${public_settings[1]}" \
  --dart-define="OG_WORKFORCE_API_BASE_URL="
