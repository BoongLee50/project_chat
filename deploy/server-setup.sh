#!/usr/bin/env bash
# 새 Lightsail 서버(Ubuntu 24.04)에 한 번만 돌린다 — Docker 설치 · 스왑 · 비밀값(.env) 만들기 · 백업 예약.
# deploy.sh가 처음 배포할 때 알아서 부른다. 다시 돌려도 안전하다(이미 된 것은 건너뜀).
#   사용: bash server-setup.sh <SITE_ADDRESS>
set -euo pipefail
SITE_ADDRESS="${1:?SITE_ADDRESS가 필요하다 (예: 3-34-12-56.sslip.io)}"
APP_DIR="$HOME/moonlight"

# 1) Docker
if ! command -v docker >/dev/null 2>&1; then
  sudo apt-get update -y
  sudo apt-get install -y docker.io docker-compose-v2
  sudo systemctl enable --now docker
  sudo usermod -aG docker "$USER"
fi

# 2) 스왑 2GB — 서버·DB·Redis가 한 대에 있어 메모리가 잠깐 몰릴 때 죽지 않게
if ! swapon --show | grep -q /swapfile; then
  sudo fallocate -l 2G /swapfile
  sudo chmod 600 /swapfile
  sudo mkswap /swapfile
  sudo swapon /swapfile
  echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
fi

# 3) 시간대
sudo timedatectl set-timezone Asia/Seoul || true

# 4) .env — 없을 때만 만든다(있으면 비밀값을 절대 덮어쓰지 않는다)
mkdir -p "$APP_DIR/backups"
if [ ! -f "$APP_DIR/.env" ]; then
  umask 077
  cat > "$APP_DIR/.env" <<EOF
SITE_ADDRESS=$SITE_ADDRESS
DB_PASSWORD=$(openssl rand -hex 24)
DB_ROOT_PASSWORD=$(openssl rand -hex 24)
APP_JWT_SECRET=$(openssl rand -base64 48 | tr -d '\n')
EOF
  echo ".env 를 새로 만들었다 (비밀값은 서버에만 있다)"
else
  sed -i "s|^SITE_ADDRESS=.*|SITE_ADDRESS=$SITE_ADDRESS|" "$APP_DIR/.env"
fi

# 5) DB 백업 — 매일 04:30, 7일치 보관
chmod +x "$APP_DIR/backup.sh" 2>/dev/null || true
# (crontab이 비어 있으면 crontab -l·grep이 실패로 끝난다 — set -e에 걸리지 않게 || true)
{ crontab -l 2>/dev/null | grep -v 'moonlight/backup.sh' || true; echo "30 4 * * * $APP_DIR/backup.sh >> $APP_DIR/backups/backup.log 2>&1"; } | crontab -

echo "준비 끝: $APP_DIR"
