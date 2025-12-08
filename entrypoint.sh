#!/bin/bash
set -e

# Export container environment so cron jobs can see runtime variables
printenv | sed 's/^\([^=]*\)=\(.*\)$/\1="\2"/' > /etc/environment

# Resolve human-friendly presets to cron expressions
resolve_schedule() {
  case "$1" in
    EVERY_5_MIN) echo "*/5 * * * *" ;;
    EVERY_15_MIN) echo "*/15 * * * *" ;;
    EVERY_30_MIN) echo "*/30 * * * *" ;;
    EVERY_HOUR) echo "0 * * * *" ;;
    EVERY_SIX_HOURS|EVERY_6_HOURS) echo "0 */6 * * *" ;;
    DAILY) echo "0 0 * * *" ;;
    WEEKLY) echo "0 0 * * 0" ;;
    "") echo "$CRON_SCHEDULE" ;; # no preset provided
    *) echo "$CRON_SCHEDULE" ;;  # fallback to CRON_SCHEDULE
  esac
}

SCHEDULE="$(resolve_schedule "$CRON_PRESET")"
echo "Using schedule: ${SCHEDULE} (preset: ${CRON_PRESET:-none})"

# Write cron file using resolved schedule
echo "${SCHEDULE} root . /etc/environment && /scripts/backup.sh >> /var/log/cron.log 2>&1" > /etc/cron.d/mongo-backup
chmod 0644 /etc/cron.d/mongo-backup

# Ensure cron log exists
touch /var/log/cron.log

# Run cron in foreground
exec cron -f

