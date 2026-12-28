#!/bin/bash
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
b=$here/battery.sh
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fail=0
expect() { # name expected actual
  if [ "$2" = "$3" ]; then echo "ok: $1"; else echo "FAIL: $1: want '$2' got '$3'"; fail=1; fi
}

fakepmset() {
  mkdir -p "$tmp/bin"
  printf '#!/bin/sh\ncat <<X\n%s\nX\n' "$1" >"$tmp/bin/pmset"
  chmod +x "$tmp/bin/pmset"
}
pm() { PATH="$tmp/bin:$PATH" BATTERY_BACKEND=pmset "$b" "$@"; }

fakepmset "Now drawing from 'AC Power'
 -InternalBattery-0 (id=1)	7%; charging; 5:34 remaining present: true"
expect "pmset AC charging" "source=ac pct=7 charging=yes" "$(pm status)"
pm gate >/dev/null; expect "pmset AC gate passes at 7%" 0 $?

fakepmset "Now drawing from 'Battery Power'
 -InternalBattery-0 (id=1)	34%; discharging; 2:10 remaining present: true"
expect "pmset battery" "source=battery pct=34 charging=no" "$(pm status)"
pm gate 50 >/dev/null; expect "pmset 34% < 50 holds" 1 $?
pm gate 30 >/dev/null; expect "pmset 34% >= 30 passes" 0 $?
pm gate 30% >/dev/null; expect "gate accepts a trailing %" 0 $?

fakepmset "Now drawing from 'AC Power'"
expect "pmset desktop (no battery)" "source=none pct=100 charging=no" "$(pm status)"

sys=$tmp/ps
mkdir -p "$sys/BAT0" "$sys/AC"
echo Battery >"$sys/BAT0/type"; echo Mains >"$sys/AC/type"
sy() { BATTERY_BACKEND=sysfs POWER_SUPPLY_DIR=$sys "$b" "$@"; }
echo 15 >"$sys/BAT0/capacity"; echo Discharging >"$sys/BAT0/status"; echo 0 >"$sys/AC/online"
expect "sysfs battery" "source=battery pct=15 charging=no" "$(sy status)"
sy gate >/dev/null; expect "sysfs 15% holds" 1 $?
echo Charging >"$sys/BAT0/status"; echo 1 >"$sys/AC/online"
expect "sysfs charging" "source=ac pct=15 charging=yes" "$(sy status)"
echo "Not charging" >"$sys/BAT0/status"
expect "sysfs plugged, not charging" "source=ac pct=15 charging=no" "$(sy status)"
echo 0 >"$sys/AC/online"; mkdir -p "$sys/ucsi-source-psy-1"
echo USB >"$sys/ucsi-source-psy-1/type"; echo 1 >"$sys/ucsi-source-psy-1/online"
expect "sysfs USB-C charger, not charging" "source=ac pct=15 charging=no" "$(sy status)"
rm -rf "$sys/ucsi-source-psy-1"
rm -rf "$sys/BAT0"
mkdir -p "$sys/hidpp_battery_0"
echo Battery >"$sys/hidpp_battery_0/type"; echo Device >"$sys/hidpp_battery_0/scope"
echo Discharging >"$sys/hidpp_battery_0/status"; echo 0 >"$sys/AC/online"
expect "sysfs mouse battery ignored" "source=none pct=100 charging=no" "$(sy status)"
sy gate >/dev/null; expect "sysfs mouse battery gate passes" 0 $?
rm -rf "$sys/hidpp_battery_0"
expect "sysfs no battery" "source=none pct=100 charging=no" "$(sy status)"

out=$(BATTERY_STATUS_OVERRIDE="source=ac pct=5 charging=yes" "$b" wait 80)
expect "wait returns on AC" 0 $?
expect "wait prints READY" "READY" "${out%%:*}"
out=$(BATTERY_STATUS_OVERRIDE="source=battery pct=85 charging=no" "$b" wait 80%)
expect "wait accepts a trailing %" 0 $?

exit $fail
