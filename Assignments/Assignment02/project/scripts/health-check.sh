#!/usr/bin/env bash
# Usage: ./health-check.sh WEB1_IP WEB2_IP WEB3_IP
set -u

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 WEB1_IP WEB2_IP WEB3_IP"
  exit 1
fi

LOG_FILE="$HOME/backend-health.log"
names=(web-1 web-2 web-3)
ips=("$@")
state=(UP UP UP)

while true; do
  for i in 0 1 2; do
    if curl -fsS --max-time 5 -o /dev/null "http://${ips[$i]}/"; then
      if [[ ${state[$i]} == DOWN ]]; then msg="RECOVERY"; else msg="OK"; fi
      state[$i]=UP
    else
      msg="ALERT DOWN"
      state[$i]=DOWN
    fi
    echo "$(date '+%F %T') $msg ${names[$i]} (${ips[$i]})" | tee -a "$LOG_FILE"
  done
  sleep 30
done
