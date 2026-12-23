#!/bin/bash
# Copies both databases into backups/ and keeps the newest 14 of each.
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
mkdir -p backups
now=$(date -u +%Y-%m-%dT%H-%M-%SZ)

docker compose exec -T notebook node scripts/backup.js
latest=$(docker compose exec -T notebook sh -c 'ls /data/backups | tail -1')
docker compose cp "notebook:/data/backups/$latest" "backups/notebook-$now.db"
chmod 600 "backups/notebook-$now.db"

# Written under another name first, so a failed dump never looks like a backup.
docker compose exec -T db pg_dump -U scoreboard -Fc scoreboard > backups/scoreboard.tmp
mv backups/scoreboard.tmp "backups/scoreboard-$now.dump"

for kind in notebook scoreboard; do
	ls "backups/$kind"-* | head -n -14 | xargs -r rm
done
echo "backup written: $now"
