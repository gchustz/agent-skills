#!/bin/bash
#   battery.sh status        one line: source=ac|battery|none pct=N charging=yes|no
#   battery.sh gate [MIN]    exit 0 = OK to run heavy work here, 1 = don't
#                            (offload or wait). MIN defaults to 50.
#   battery.sh wait [PCT]    block until on AC power, or charge >= PCT
#                            (default 80); prints status every 60 s.
#
# For tests: BATTERY_STATUS_OVERRIDE="source=battery pct=30 charging=no" fakes
# a reading; BATTERY_BACKEND=pmset|sysfs forces a backend; POWER_SUPPLY_DIR
# replaces /sys/class/power_supply.
set -uo pipefail

read_status() {
  if [ -n "${BATTERY_STATUS_OVERRIDE:-}" ]; then
    echo "$BATTERY_STATUS_OVERRIDE"
    return
  fi
  local source=none pct=100 charging=no
  local backend=${BATTERY_BACKEND:-}
  if [ -z "$backend" ]; then
    if command -v pmset >/dev/null 2>&1; then backend=pmset; else backend=sysfs; fi
  fi
  if [ "$backend" = pmset ]; then
    local out
    out=$(pmset -g batt)
    if grep -q InternalBattery <<<"$out"; then
      pct=$(grep -Eo '[0-9]+%' <<<"$out" | head -1 | tr -d %)
      if grep -q "AC Power" <<<"$out"; then source=ac; else source=battery; fi
      if grep -Eq '; (charging|charged|finishing charge)' <<<"$out"; then charging=yes; fi
    fi
  else
    local bat ac=""
    for d in "${POWER_SUPPLY_DIR:-/sys/class/power_supply}"/*; do
      [ -e "$d/type" ] || continue
      case $(cat "$d/type") in
        Battery)
          # Peripherals (mice, keyboards) report scope=Device; skip them.
          [ "$(cat "$d/scope" 2>/dev/null)" = Device ] && continue
          [ -z "${bat:-}" ] && [ -r "$d/capacity" ] && bat=$d ;;
        Mains|USB*) [ "$(cat "$d/online" 2>/dev/null)" = 1 ] && ac=1 ;;  # USB*: USB-C chargers
      esac
    done
    if [ -n "${bat:-}" ]; then
      pct=$(cat "$bat/capacity")
      case $(cat "$bat/status") in
        Charging|Full) charging=yes; source=ac ;;
        *) if [ -n "$ac" ]; then source=ac; else source=battery; fi ;;
      esac
    fi
  fi
  echo "source=$source pct=$pct charging=$charging"
}

field() { grep -Eo "$1=[^ ]+" <<<"$2" | cut -d= -f2; }

cmd=${1:-status}
case $cmd in
  status)
    read_status
    ;;
  gate)
    min=${2:-50}; min=${min%\%}
    s=$(read_status)
    src=$(field source "$s"); pct=$(field pct "$s")
    if [ "$src" != battery ]; then
      echo "GO: $s"; exit 0
    elif [ "$pct" -ge "$min" ]; then
      echo "GO (on battery, ${pct}% >= ${min}%): $s"; exit 0
    else
      echo "HOLD (on battery, ${pct}% < ${min}%): $s"; exit 1
    fi
    ;;
  wait)
    want=${2:-80}; want=${want%\%}
    while :; do
      s=$(read_status)
      src=$(field source "$s"); pct=$(field pct "$s")
      if [ "$src" != battery ] || [ "$pct" -ge "$want" ]; then
        echo "READY: $s"; exit 0
      fi
      echo "waiting (need AC or ${want}%): $s"
      sleep 60
    done
    ;;
  *)
    echo "usage: $0 [status | gate [MIN%] | wait [PCT]]" >&2
    exit 2
    ;;
esac
