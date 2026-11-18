#!/usr/bin/env bash
# ============================================================
#  .env ni tekshiradi va native sozlamalarni yaratadi.
#   * .env yo'q bo'lsa — .env.example dan nusxa oladi.
#   * Majburiy kalitlar bo'shligini tekshiradi.
#   * ios/Flutter/Env.xcconfig ni yaratadi (Info.plist → AppDelegate).
#  Android .env ni o'zi o'qiydi (android/app/build.gradle.kts).
#
#  Ishlatish:  ./scripts/setup_env.sh      (yoki: make env)
# ============================================================
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT/.env}"
XCCONFIG="$ROOT/ios/Flutter/Env.xcconfig"

# iOS'ga uzatiladigan (native) kalitlar.
NATIVE_KEYS=(YANDEX_MAPKIT_API_KEY)
# Bo'sh bo'lishi mumkin bo'lmagan kalitlar.
REQUIRED_KEYS=(API_BASE_URL YANDEX_MAPKIT_API_KEY)

if [[ ! -f "$ENV_FILE" ]]; then
  cp "$ROOT/.env.example" "$ENV_FILE"
  echo "ℹ️  .env yaratildi (.env.example dan). Qiymatlarni to'ldiring: $ENV_FILE"
fi

# KEY=VALUE qiymatini o'qish (izoh va bo'sh qatorlar o'tkazib yuboriladi).
get_value() {
  local key="$1"
  grep -E "^[[:space:]]*${key}[[:space:]]*=" "$ENV_FILE" | tail -n1 \
    | sed -E "s/^[[:space:]]*${key}[[:space:]]*=[[:space:]]*//; s/[[:space:]]+$//; s/^\"(.*)\"$/\1/; s/^'(.*)'$/\1/" || true
}

missing=0
for key in "${REQUIRED_KEYS[@]}"; do
  value="$(get_value "$key")"
  if [[ -z "$value" || "$value" == your-* ]]; then
    echo "❌ .env: $key to'ldirilmagan"
    missing=1
  fi
done

{
  echo "// AVTOMATIK YARATILGAN — tahrirlamang. Manba: .env (scripts/setup_env.sh)"
  echo "// Bu fayl git'ga tushmaydi."
  for key in "${NATIVE_KEYS[@]}"; do
    value="$(get_value "$key")"
    # xcconfig'da "//" izoh hisoblanadi — native kalitlarda bo'lmasligi kerak.
    if [[ "$value" == *"//"* ]]; then
      echo "❌ $key qiymatida '//' bo'lmasligi kerak (xcconfig cheklovi)" >&2
      exit 1
    fi
    echo "$key = $value"
  done
} > "$XCCONFIG"

echo "✅ ios/Flutter/Env.xcconfig yangilandi"
if [[ $missing -ne 0 ]]; then
  echo "⚠️  Yuqoridagi kalitlarni .env da to'ldiring." >&2
  exit 1
fi
