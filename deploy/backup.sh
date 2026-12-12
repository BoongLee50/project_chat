#!/usr/bin/env bash
# 테스트 서버 DB 백업 — server-setup.sh가 매일 04:30에 돌게 걸어 둔다. 7일치만 남긴다.
# 되살리기:  gunzip -c backups/db-YYYYmmdd-HHMM.sql.gz | docker compose exec -T db sh -c 'mariadb -uroot -p"$MARIADB_ROOT_PASSWORD" moonlighttalk'
set -euo pipefail
cd "$(dirname "$0")"
STAMP=$(date +%Y%m%d-%H%M)
docker compose exec -T db sh -c 'mariadb-dump -uroot -p"$MARIADB_ROOT_PASSWORD" --single-transaction --routines moonlighttalk' \
  | gzip > "backups/db-$STAMP.sql.gz"
find backups -name 'db-*.sql.gz' -mtime +7 -delete
echo "$(date '+%F %T') backup ok: db-$STAMP.sql.gz"
