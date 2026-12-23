#!/bin/bash
# Looks at the server and speaks up when something needs attention. A systemd
# timer runs it every ten minutes; it only sends a message when the news changes.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
set -a
source .env
set +a

news=""
report() { news+="- $1"$'\n'; }

used=$(df --output=pcent / | tail -1 | tr -dc '0-9')
[ "$used" -lt 80 ] || report "the disk is $used% full"

memory=$(awk '/^MemAvailable/ {print int($2 / 1024)}' /proc/meminfo)
[ "$memory" -gt 150 ] || report "only $memory MB of memory left"

# CHECK_OPTIONS=-k in .env for a practice name without a real certificate.
for url in "https://$NOTES_DOMAIN/signin" "https://$SCORES_DOMAIN/readyz"; do
	curl -fsS -m 10 ${CHECK_OPTIONS:-} -o /dev/null "$url" || report "$url does not answer"
done

[ -n "$(find backups -name 'scoreboard-*.dump' -mmin -1800 2>/dev/null)" ] ||
	report "no backup in the last 30 hours"

failed=$(systemctl --failed --plain --no-legend | awk '{print $1}' | xargs)
[ -z "$failed" ] || report "failed services: $failed"

[ ! -e /var/run/reboot-required ] || report "an update is waiting for a restart"

news=${news%$'\n'}
[ -n "$news" ] || news="all is well"
echo "$news"

# Send only what is new, so that one problem is one message.
if [ "$news" != "$(cat .last-check 2>/dev/null)" ]; then
	echo "$news" > .last-check
	[ -z "${NOTIFY_URL:-}" ] || curl -fsS -m 10 -o /dev/null -H "Title: $(hostname)" -d "$news" "$NOTIFY_URL"
fi
