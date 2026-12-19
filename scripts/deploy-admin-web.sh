#!/usr/bin/env bash
# 관리자 웹 빌드/배포
#
#   ./scripts/deploy-admin-web.sh                      # 빌드만 (build/admin-web)
#   ./scripts/deploy-admin-web.sh --deploy <projectId> # 빌드 후 Firebase Hosting 배포
#   FLAVOR=dev ./scripts/deploy-admin-web.sh           # dev API로 빌드
#
# .env는 웹에 그대로 공개되므로, 복사본에 아래 키만 남겨 빌드한다. 원본 .env는 건드리지 않는다.
set -euo pipefail

# NAVER_CONSUMER_ID는 네이버 로그인 Client ID(공개 값)다. SECRET은 넣지 않는다.
PUBLIC_KEYS="API_URL DEV_API_URL KAKAO_JAVASCRIPT_KEY NAVER_CONSUMER_ID"
FLAVOR="${FLAVOR:-prod}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/build/admin-web"

PROJECT=""
if [[ "${1:-}" == "--deploy" ]]; then
  PROJECT="${2:?Firebase 프로젝트 ID를 지정해 주세요}"
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

cd "$ROOT"
cp -R pubspec.yaml pubspec.lock shorebird.yaml lib web assets "$WORK/"

: > "$WORK/.env"
for key in $PUBLIC_KEYS; do
  line="$(grep -E "^${key}=" .env | tail -1 || true)"
  [[ -n "$line" ]] || { echo ".env에 ${key}가 없어요" >&2; exit 1; }
  echo "$line" >> "$WORK/.env"
done

(cd "$WORK" && flutter pub get >/dev/null && flutter build web --release \
  -t lib/src/main_admin.dart --dart-define=FLAVOR="$FLAVOR")

# 허용하지 않은 키가 결과물에 들어갔으면 중단한다
extra="$(cut -d= -f1 "$WORK/build/web/assets/.env" | grep -vxF -f <(tr ' ' '\n' <<<"$PUBLIC_KEYS") || true)"
[[ -z "$extra" ]] || { echo "공개하면 안 되는 키가 있어요: $extra" >&2; exit 1; }

rm -rf "$OUT"
mkdir -p "$(dirname "$OUT")"
cp -R "$WORK/build/web" "$OUT"
echo "빌드 완료: $OUT"

if [[ -n "$PROJECT" ]]; then
  firebase deploy --only hosting --project "$PROJECT"
fi
