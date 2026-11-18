#!/usr/bin/env bash
# ============================================================
#  Jobbank — GitHub'ga yuborish
#
#   master         → faqat README.md (loyiha haqida)
#   flutter-build  → butun Flutter kodi (README.md bilan)
#
#  Ishlatish (loyiha ildizidan):
#    ./scripts/publish_github.sh                     # standart commit xabari
#    ./scripts/publish_github.sh "feat: auth ulandi"  # o'z xabaringiz
#    make publish MSG="feat: auth ulandi"
#
#  Birinchi marta ishga tushirilganda papkada git repo yaratadi, origin'ni
#  ulaydi va flutter-build ni master tarixidan davom ettiradi. Keyingi
#  safarlarda faqat o'zgarishlarni commit qilib, push qiladi.
#
#  Xavfsizlik: .env, Env.xcconfig, keystore va .env dagi maxfiy qiymatlar
#  commit'ga tushsa — push qilinmaydi.
#
#  Sozlash (ixtiyoriy):  REPO_URL=...  CODE_BRANCH=...  DOCS_BRANCH=...
# ============================================================
set -euo pipefail

REPO_URL="${REPO_URL:-https://github.com/Muhammadzohid-Qahramonov/Jobbank-Mobile.git}"
CODE_BRANCH="${CODE_BRANCH:-flutter-build}"
DOCS_BRANCH="${DOCS_BRANCH:-master}"
MAX_FILE_MB=50
MSG="${1:-}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

info() { printf '\033[36m▸ %s\033[0m\n' "$*"; }
ok()   { printf '\033[32m✔ %s\033[0m\n' "$*"; }
warn() { printf '\033[33m⚠ %s\033[0m\n' "$*"; }
fail() { printf '\033[31m✖ %s\033[0m\n' "$*" >&2; exit 1; }

# ---------- 0. Tekshiruvlar ----------
command -v git >/dev/null || fail "git o'rnatilmagan"
[[ -f README.md ]] || fail "README.md topilmadi ($ROOT)"
[[ -f pubspec.yaml ]] || fail "Bu Flutter loyiha ildizi emas: $ROOT"

# ---------- 1. Repo va origin ----------
if [[ ! -d .git ]]; then
  info "Git repo yaratilmoqda"
  git init -q
  git symbolic-ref HEAD "refs/heads/$CODE_BRANCH"
fi

if [[ -z "$(git config user.name || true)" || -z "$(git config user.email || true)" ]]; then
  fail "Git foydalanuvchisi sozlanmagan. Avval:
    git config --global user.name  \"Ismingiz\"
    git config --global user.email \"email@example.com\""
fi

if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "$REPO_URL"
else
  git remote add origin "$REPO_URL"
fi

info "origin yangilanmoqda: $REPO_URL"
git fetch --quiet --prune origin || fail "origin'ga ulanib bo'lmadi (internet yoki GitHub huquqlarini tekshiring)"

# Joriy branch flutter-build bo'lishi kerak.
current="$(git symbolic-ref --short -q HEAD || true)"
if [[ "$current" != "$CODE_BRANCH" ]]; then
  if git rev-parse -q --verify HEAD >/dev/null; then
    fail "Siz '$current' branchidasiz. Avval: git switch $CODE_BRANCH"
  fi
  git symbolic-ref HEAD "refs/heads/$CODE_BRANCH"
fi

# ---------- 2. Maxfiy fayllar ignore qilinganmi ----------
for f in .env ios/Flutter/Env.xcconfig; do
  if [[ -e "$f" ]] && ! git check-ignore -q "$f"; then
    fail "$f .gitignore da emas — commit qilinmasligi kerak"
  fi
done

# .env dagi maxfiy qiymatlar (KEY / PASSWORD / SECRET / TOKEN; ALIAS va PATH emas).
SECRETS=""
if [[ -f .env ]]; then
  SECRETS="$(grep -E '^[[:space:]]*[A-Z0-9_]*(KEY|PASSWORD|SECRET|TOKEN)[A-Z0-9_]*[[:space:]]*=' .env \
    | grep -vE '^[[:space:]]*[A-Z0-9_]*(ALIAS|PATH)[[:space:]]*=' \
    | sed -E 's/^[^=]*=[[:space:]]*//; s/[[:space:]]+$//; s/^"(.*)"$/\1/' \
    | awk 'length($0) >= 6 && $0 !~ /^your-/' || true)"
fi

# ---------- 3. master: faqat README.md ----------
remote_docs="$(git rev-parse -q --verify "refs/remotes/origin/$DOCS_BRANCH" || true)"
readme_blob="$(git hash-object -w README.md)"
readme_tree="$(printf '100644 blob %s\tREADME.md\n' "$readme_blob" | git mktree)"

if [[ -n "$remote_docs" && "$(git rev-parse "$remote_docs^{tree}")" == "$readme_tree" ]]; then
  ok "$DOCS_BRANCH: README o'zgarmagan"
  docs_commit="$remote_docs"
else
  if [[ -n "$remote_docs" ]]; then
    extra="$(git ls-tree --name-only "$remote_docs" | grep -vx 'README.md' || true)"
    [[ -n "$extra" ]] && warn "$DOCS_BRANCH dagi boshqa fayllar olib tashlanadi: $(echo "$extra" | tr '\n' ' ')"
  fi
  docs_commit="$(git commit-tree "$readme_tree" ${remote_docs:+-p "$remote_docs"} -m "docs: README — Jobbank mobil ilovasi haqida")"
  info "$DOCS_BRANCH ga README yuborilmoqda"
  git push --quiet origin "$docs_commit:refs/heads/$DOCS_BRANCH"
  ok "$DOCS_BRANCH yangilandi"
fi

# ---------- 4. flutter-build: asos ----------
remote_code="$(git rev-parse -q --verify "refs/remotes/origin/$CODE_BRANCH" || true)"
if ! git rev-parse -q --verify HEAD >/dev/null; then
  # Birinchi commit: masofadagi flutter-build yoki master tarixidan davom
  # etamiz (mixed reset — ishchi papkadagi fayllarga tegmaydi).
  git reset -q "${remote_code:-$docs_commit}"
fi

# ---------- 5. Stage va xavfsizlik tekshiruvi ----------
git add -A

blocked="$(git diff --cached --name-only --diff-filter=AM \
  | grep -E '(^|/)\.env$|(^|/)\.env\.[^e]|Env\.xcconfig$|\.jks$|\.keystore$|(^|/)key\.properties$' || true)"
if [[ -n "$blocked" ]]; then
  git reset -q
  fail "Maxfiy fayllar commit'ga tushdi:
$blocked"
fi

while IFS= read -r f; do
  [[ -f "$f" ]] || continue
  size=$(wc -c < "$f" | tr -d ' ')
  if (( size > MAX_FILE_MB * 1024 * 1024 )); then
    git reset -q
    fail "$f juda katta ($((size / 1024 / 1024)) MB > ${MAX_FILE_MB} MB). .gitignore ga qo'shing."
  fi
done < <(git diff --cached --name-only --diff-filter=AM)

if [[ -n "$SECRETS" ]]; then
  while IFS= read -r secret; do
    [[ -z "$secret" ]] && continue
    leaked="$(git grep --cached -l -F -- "$secret" || true)"
    if [[ -n "$leaked" ]]; then
      git reset -q
      fail ".env dagi maxfiy qiymat kodda ochiq turibdi — uni .env orqali o'qing:
$leaked"
    fi
  done <<< "$SECRETS"
fi
ok "Xavfsizlik tekshiruvi o'tdi"

# ---------- 6. Commit ----------
if git diff --cached --quiet; then
  ok "$CODE_BRANCH: yangi o'zgarish yo'q"
else
  if [[ -z "$MSG" ]]; then
    if [[ -z "$remote_code" ]] && [[ "$(git rev-parse HEAD)" == "$docs_commit" ]]; then
      MSG="feat: Jobbank Flutter mobil ilovasi"
    else
      MSG="chore: yangilanish $(date '+%Y-%m-%d %H:%M')"
    fi
  fi
  git commit -q -m "$MSG"
  ok "Commit: $MSG ($(git diff --shortstat HEAD~1 HEAD 2>/dev/null | sed 's/^ //'))"
fi

# ---------- 7. Masofadagi o'zgarishlar bilan birlashtirish ----------
if [[ -n "$remote_code" ]] && ! git merge-base --is-ancestor "$remote_code" HEAD; then
  info "origin/$CODE_BRANCH da yangi commitlar bor — rebase qilinmoqda"
  git rebase -q "$remote_code" || fail "Rebase'da konflikt. Tuzatib: git rebase --continue, so'ng skriptni qayta ishga tushiring."
fi

# ---------- 8. Push ----------
info "$CODE_BRANCH yuborilmoqda"
git push --quiet -u origin "$CODE_BRANCH"
ok "$CODE_BRANCH yangilandi"

repo_web="${REPO_URL%.git}"
echo
ok "Tayyor!"
echo "   README: $repo_web/tree/$DOCS_BRANCH"
echo "   Kod:    $repo_web/tree/$CODE_BRANCH"
