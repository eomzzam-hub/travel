#!/usr/bin/env bash
# travel 앱을 GitHub Pages(eomzzam-hub/travel)로 배포한다.
# 사용: bash deploy.sh
# 전제: gh / git 로그인 완료, 저장소 생성 권한이 있는 GitHub 연결
set -e
cd "$(dirname "$0")"
REPO=eomzzam-hub/travel
URL=https://eomzzam-hub.github.io/travel/

if ! gh repo view "$REPO" >/dev/null 2>&1; then
  echo "· 저장소 $REPO 없음 → 새로 만듭니다"
  gh repo create "$REPO" --public --description "travel · 여행 경비와 일정 관리 (PWA)"
fi

git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$REPO.git"
git branch -M main
git push -u origin main --force

echo "· GitHub Pages 켜기 (main / 루트)"
gh api -X POST "/repos/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1 \
  || gh api -X PUT "/repos/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1 \
  || echo "  (Pages 설정 실패 — 이미 켜져 있거나 권한 부족)"

echo "· 배포 확인: $URL"
for i in $(seq 1 40); do
  code=$(curl -s -o /dev/null -w "%{http_code}" "$URL")
  echo "  시도 $i: HTTP $code"
  if [ "$code" = "200" ]; then echo "· 배포 완료: $URL"; exit 0; fi
  sleep 10
done
echo "· 아직 200이 아닙니다. 1~2분 뒤 $URL 를 새로고침해 보세요."
