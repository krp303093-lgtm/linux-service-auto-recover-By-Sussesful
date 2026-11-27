#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONF_FILE="${1:-$SCRIPT_DIR/services.conf}"

if [[ ! -f "$CONF_FILE" ]]; then
    echo "Config file not found: $CONF_FILE" >&2
    exit 1
fi

# shellcheck disable=SC1090
source "$CONF_FILE"

SERVICES="${SERVICES:-docker,ssh}"
LOG_FILE="${LOG_FILE:-/var/log/service-auto-recover.log}"
MAX_ATTEMPTS="${MAX_ATTEMPTS:-2}"
RETRY_DELAY="${RETRY_DELAY:-3}"

mkdir -p "$(dirname "$LOG_FILE")"
touch "$LOG_FILE" 2>/dev/null || LOG_FILE="$SCRIPT_DIR/service-auto-recover.log"

log_msg() {
    local level="$1"
    local msg="$2"
    local ts
    ts="$(date '+%Y-%m-%d %H:%M:%S')"
    echo "[$ts] [$level] $msg" | tee -a "$LOG_FILE"
}

IFS=',' read -ra SERVICE_LIST <<< "$SERVICES"

for raw_svc in "${SERVICE_LIST[@]}"; do
    svc="$(echo "$raw_svc" | xargs)"
    [[ -z "$svc" ]] && continue

    if systemctl is-active --quiet "$svc"; then
        log_msg "OK" "Service '$svc' is active."
        continue
    fi

    log_msg "WARN" "Service '$svc' is DOWN. Attempting recovery..."
    recovered=false

    for attempt in $(seq 1 "$MAX_ATTEMPTS"); do
        log_msg "INFO" "Restarting '$svc' (attempt $attempt/$MAX_ATTEMPTS)..."
        systemctl restart "$svc" >/dev/null 2>&1
        sleep "$RETRY_DELAY"

        if systemctl is-active --quiet "$svc"; then
            log_msg "RECOVERED" "Service '$svc' is back online after attempt $attempt."
            recovered=true
            break
        fi
    done

    if [[ "$recovered" == false ]]; then
        log_msg "ERROR" "Failed to recover service '$svc' after $MAX_ATTEMPTS attempts."
        systemctl status "$svc" --no-pager -l 2>&1 | tail -n 10 >> "$LOG_FILE"
    fi
done