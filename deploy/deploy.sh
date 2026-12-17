#!/usr/bin/env bash
# 이 PC(Git Bash)에서 테스트 서버로 배포한다 — jar 빌드 → 올리기 → 재시작.
#
#   bash deploy/deploy.sh <서버 고정 IP> [SITE_ADDRESS]
#
# - SSH 키: ~/.ssh/moonlight_lightsail (저장소 밖. Lightsail에 공개키만 올렸다)
# - SITE_ADDRESS를 안 주면 <IP>.sslip.io (점을 -로)
# - 처음이면 server-setup.sh를 돌려 Docker·.env·백업을 준비한다
# - DB 스키마는 서버가 뜨면서 Flyway로 적용된다(dev 프로필)
set -euo pipefail
HOST="${1:?서버 IP가 필요하다}"
SITE="${2:-${HOST//./-}.sslip.io}"
KEY="${SSH_KEY:-$HOME/.ssh/moonlight_lightsail}"
USER_AT="ubuntu@$HOST"
SSH=(ssh -i "$KEY" -o StrictHostKeyChecking=accept-new "$USER_AT")
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "▶ jar 빌드"
( cd "$ROOT/server" && ./gradlew -q bootJar -x test )
JAR=$(ls -t "$ROOT"/server/build/libs/*.jar | grep -v -- '-plain' | head -1)
echo "   $JAR"

echo "▶ 파일 올리기 → $HOST"
"${SSH[@]}" "mkdir -p ~/moonlight && install -d -m 700 ~/moonlight/secrets"
# 🔐 푸시 키(Firebase 서비스 계정) — deploy/secrets/fcm.json 이 있을 때만 올린다(.gitignore). 한 번 올리면 서버에 남는다.
if [ -f "$ROOT/deploy/secrets/fcm.json" ]; then
  scp -i "$KEY" -q "$ROOT/deploy/secrets/fcm.json" "$USER_AT:~/moonlight/secrets/fcm.json"
  "${SSH[@]}" "chmod 600 ~/moonlight/secrets/fcm.json"
  echo "   푸시 키도 올렸다"
fi
scp -i "$KEY" -q "$ROOT/deploy/docker-compose.yml" "$ROOT/deploy/Caddyfile" \
  "$ROOT/deploy/server-setup.sh" "$ROOT/deploy/backup.sh" "$USER_AT:~/moonlight/"
scp -i "$KEY" -q "$JAR" "$USER_AT:~/moonlight/app.jar.new"

echo "▶ 서버 준비(처음만 실제로 일함)"
"${SSH[@]}" "bash ~/moonlight/server-setup.sh '$SITE'"

echo "▶ 재시작"
"${SSH[@]}" "cd ~/moonlight && mv -f app.jar.new app.jar && sudo docker compose up -d && sudo docker compose restart app"

echo "▶ 기동 확인 (최대 2분)"
for i in $(seq 1 24); do
  code=$(curl -s -o /dev/null -w '%{http_code}' -X POST "https://$SITE/auth/social" || true)
  if [ "$code" = "400" ] || [ "$code" = "401" ]; then echo "   ✅ https://$SITE 응답 $code (켜져 있음)"; exit 0; fi
  sleep 5
done
echo "   ⚠️ 아직 응답이 없다 — 로그: ssh -i $KEY $USER_AT 'cd ~/moonlight && sudo docker compose logs --tail 80 app'"
exit 1
