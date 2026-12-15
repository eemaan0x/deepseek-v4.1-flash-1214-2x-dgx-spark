#!/usr/bin/env bash
# Optional watchdog for the long compression. Every 60 s logs GPU temp/util/power, hottest
# thermal zone, available memory and free disk to ~/spark-guard.log. Pauses the quant
# container when too hot or short on memory/disk and resumes when back to normal.
C="${C:-dsv41-quant}"; LOG="${LOG:-$HOME/spark-guard.log}"
GPU_MAX=${GPU_MAX:-88}; ZONE_MAX=${ZONE_MAX:-95}; MEM_MIN=${MEM_MIN:-6}; DISK_MIN=${DISK_MIN:-20}
while pgrep -f "04-quantize.s[h]" >/dev/null; do
  read -r gt gu gp <<<"$(nvidia-smi --query-gpu=temperature.gpu,utilization.gpu,power.draw --format=csv,noheader,nounits | tr -d ,)"
  zt=$(( $(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | tail -1) / 1000 ))
  ma=$(free -g | awk '/^Mem/{print $7}'); df=$(df -BG --output=avail / | tail -1 | tr -dc 0-9)
  st=$(docker inspect -f '{{.State.Status}}' "$C" 2>/dev/null || echo none)
  echo "$(date +%F_%T) gpu=${gt}C util=${gu}% pw=${gp}W zone=${zt}C memavail=${ma}G disk=${df}G quant=$st" >> "$LOG"
  if [ "$st" = running ] && { [ "$gt" -ge $GPU_MAX ] || [ "$zt" -ge $ZONE_MAX ] || [ "$ma" -lt $MEM_MIN ] || [ "$df" -lt $DISK_MIN ]; }; then
    docker pause "$C" >/dev/null && echo "$(date +%F_%T) ALERT paused" >> "$LOG"
  elif [ "$st" = paused ] && [ "$gt" -lt 75 ] && [ "$zt" -lt 85 ] && [ "$ma" -ge $MEM_MIN ] && [ "$df" -ge $DISK_MIN ]; then
    docker unpause "$C" >/dev/null && echo "$(date +%F_%T) ALERT resumed" >> "$LOG"
  fi
  sleep 60
done
