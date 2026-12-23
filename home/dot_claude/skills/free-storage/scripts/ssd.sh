#!/bin/bash
# Shows the wear of the internal SSD and how long it lasts at the current pace.
# `ssd.sh record` stores today's value instead, once per day (the launchd job runs that).
set -euo pipefail

history="$HOME/.local/state/free-storage/ssd.csv"

# smartctl reports old warnings in its exit code, so only its output counts.
values=$(smartctl -j -a disk0 || true)
read -r written used <<<"$(jq -r '.nvme_smart_health_information_log
  | "\(.data_units_written * 512000 / 1e12) \(.percentage_used)"' <<<"$values")"
[[ $written =~ ^[0-9.]+$ ]] || { echo 'smartctl reports no wear for disk0' >&2; exit 1; }

if [ "${1:-}" = record ]; then
  mkdir -p "$(dirname "$history")"
  [ -s "$history" ] || echo 'date,tb_written,percent_used' >"$history"
  grep -q "^$(date +%F)," "$history" || printf '%s,%.3f,%s\n' "$(date +%F)" "$written" "$used" >>"$history"
  exit
fi

jq -r '.nvme_smart_health_information_log
  | "Wear: \(.percentage_used)% | spare blocks: \(.available_spare)% | media errors: \(.media_errors)"' <<<"$values"

# forecast <label> <TB written in that time> <days>
forecast() {
  awk -v label="$1" -v tb="$2" -v days="$3" -v written="$written" -v used="$used" 'BEGIN {
    if (days < 1) exit
    rate = tb / days
    printf "%s: %.0f GB per day", label, rate * 1000
    if (used > 0 && rate > 0) printf ", 100%% wear in about %.0f years", (written / used * 100 - written) / rate / 365
    print ""
  }'
}

now=$(date +%s)
born=$(/usr/bin/stat -f %B "$HOME")
printf 'Written: %.1f TB\n' "$written"
forecast "Since the setup on $(/bin/date -r "$born" +%d.%m.%Y)" "$written" $(((now - born) / 86400))

boot=$(sysctl -n kern.boottime | sed -E 's/.*{ sec = ([0-9]+).*/\1/')
since_boot=$(ioreg -c IOBlockStorageDriver -r -w0 | grep -oE '"Bytes \(Write\)"=[0-9]+' | cut -d= -f2 | sort -rn | head -1)
if [ $((now - boot)) -ge 86400 ] && [ -n "$since_boot" ]; then
  forecast "Since the restart on $(/bin/date -r "$boot" +%d.%m.%Y)" \
    "$(awk -v b="$since_boot" 'BEGIN { print b / 1e12 }')" "$(awk -v s=$((now - boot)) 'BEGIN { print s / 86400 }')"
fi

[ -s "$history" ] || { echo "No daily values yet in $history"; exit; }
# The oldest value of the last 30 days.
start=$(tail -n +2 "$history" | tail -30 | head -1)
first=$(/bin/date -j -f %Y-%m-%d "${start%%,*}" +%s)
days=$(((now - first) / 86400))
if [ "$days" -ge 3 ]; then
  forecast "Last $days days" "$(awk -v a="$written" -v b="$(cut -d, -f2 <<<"$start")" 'BEGIN { print a - b }')" "$days"
fi
echo "Daily values: $history ($(($(wc -l <"$history") - 1)))"
