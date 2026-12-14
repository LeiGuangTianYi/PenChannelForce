#!/system/bin/sh
# PenChannelForce - 强制手写笔通道，解耦蓝牙抢占
MODDIR=${0%/*}
LOG=/data/adb/penforce.log
NODE=/proc/touchpanel/pencil_connected
OFFFLAG=/data/adb/penforce_off

log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG"; }

# 等待系统启动完成
i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ $i -lt 120 ]; do
  sleep 2
  i=$((i+1))
done

log "=== boot, node=$([ -e $NODE ] && echo yes || echo no) ==="

(
  while true; do
    if [ -f "$OFFFLAG" ]; then
      sleep 5
      continue
    fi
    if [ -e "$NODE" ]; then
      cur=$(cat "$NODE" 2>/dev/null)
      if [ "$cur" != "1" ]; then
        echo 1 > "$NODE" 2>/dev/null
        now=$(cat "$NODE" 2>/dev/null)
        [ "$now" = "1" ] && log "forced pencil_connected 1 (was $cur)"
      fi
    fi
    sleep 5
  done
) &