#!/bin/bash
# Runs on the server: switches to the files and images of one commit, and goes
# back when the apps do not answer. GitHub calls it over SSH with a key that
# may run nothing else.
set -euo pipefail
cd "$(dirname "$0")/.."

answer() {
	for _ in $(seq 20); do
		if docker compose exec -T caddy wget -qO /dev/null http://notebook:3000/signin 2>/dev/null &&
			docker compose exec -T caddy wget -qO /dev/null http://scoreboard:8080/readyz 2>/dev/null; then
			return 0
		fi
		sleep 2
	done
	return 1
}

switch_to() {
	git checkout --quiet --detach "$1"
	sed -i '/^TAG=/d' .env
	echo "TAG=$1" >> .env
	docker compose pull --quiet notebook scoreboard
	docker compose up -d --no-build --quiet-pull
	docker compose exec -T caddy caddy reload --config /etc/caddy/Caddyfile 2>/dev/null
	answer
}

main() {
	local new=${SSH_ORIGINAL_COMMAND:-${1:-}} old
	if [[ ! $new =~ ^[0-9a-f]{40}$ ]]; then
		echo "not a commit: $new"
		exit 1
	fi
	old=$(git rev-parse HEAD)
	git fetch --quiet origin main

	if switch_to "$new"; then
		echo "now running $new"
	else
		echo "$new does not answer, going back to $old"
		switch_to "$old"
		exit 1
	fi
}

main "$@"
