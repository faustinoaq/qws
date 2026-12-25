#!/usr/bin/env bash
# Glimmer downloads, independent of any terminal or Claude session. Resumes where it stopped.
#   ./download.sh start | stop | status | log      (start again after stop, a crash or a reboot: it continues)
# What to fetch is in downloads.txt, one per line:  sha256 (or -)  size  target-file (inside this folder)  url
H=$(cd "$(dirname "$0")" && pwd); U=glimmer-download; LIST=$H/downloads.txt; LOG=$H/download.log
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
JOBS=${JOBS:-12}; PIECE=67108864   # 12 connections, 64 MiB pieces: one connection is slow here
size() { stat -c %s "$1" 2>/dev/null || echo 0; }
have() { if [ -d "$1.parts" ]; then cat <(find "$1.parts" -type f -printf '%s\n') | awk '{s+=$1}END{printf "%.0f",s}'; else size "$1"; fi; }
# one piece: append from the byte where it was cut, so nothing is downloaded twice
piece() {
  local f=$1 url=$2 from=$3 len=$4 n
  while n=$(size "$f"); [ "$n" -lt "$len" ]; do
    curl -fLsS --connect-timeout 10 --speed-limit 5000 --speed-time 15 -r $((from+n))-$((from+len-1)) "$url" >>"$f" 2>/dev/null || sleep 1
  done
  [ "$(size "$f")" = "$len" ] || { rm -f "$f"; piece "$@"; }
}
export -f size piece
run() {
  local bad=0
  while read -r sha want out url; do
    [ -z "$sha" ] || [ "${sha:0:1}" = "#" ] && continue
    out=$H/$out
    [ -e "$out.ok" ] && [ "$(size "$out")" = "$want" ] && continue
    mkdir -p "$(dirname "$out")"; echo "$(date '+%F %T') start $(basename "$out") at $(have "$out") of $want"
    if [ "$(size "$out")" != "$want" ]; then
      mkdir -p "$out.parts"
      for ((i=0; i*PIECE<want; i++)); do
        len=$((want-i*PIECE)); [ $len -gt $PIECE ] && len=$PIECE
        printf '%s\0%s\0%s\0%s\0' "$out.parts/$(printf %05d $i)" "$url" $((i*PIECE)) $len
      done | xargs -0 -n 4 -P "$JOBS" bash -c 'piece "$@"' _
      cat "$out.parts"/* >"$out" && rm -r "$out.parts"
    fi
    if [ "$sha" = - ] || echo "$sha  $out" | sha256sum -c --quiet; then touch "$out.ok"; echo "$(date '+%F %T') ok $(basename "$out")"
    else mv "$out" "$out.bad"; echo "$(date '+%F %T') BAD CHECKSUM, moved to $out.bad"; bad=1; fi
  done <"$LIST"
  [ $bad = 0 ] && echo "$(date '+%F %T') ALL DONE"; return $bad
}
case "$1" in
  start) systemctl --user is-active -q $U && { echo "already running"; exit; }
         systemctl --user reset-failed $U 2>/dev/null
         systemd-run --user -q --unit=$U -p StandardOutput=append:$LOG -p StandardError=append:$LOG "$H/download.sh" run && echo "started" ;;
  stop) systemctl --user stop $U; echo "stopped (start continues from here)" ;;
  log) tail -n 20 "$LOG" ;;
  run) run ;;
  *) echo "service: $(systemctl --user is-active $U)"
     while read -r sha want out url; do [ -z "$sha" ] || [ "${sha:0:1}" = "#" ] && continue; out=$H/$out
       awk -v a="$(have "$out")" -v b="$want" -v n="$(basename "$out")" -v k="$([ -e "$out.ok" ] && echo verified)" 'BEGIN{printf "%5.1f%%  %6.2f of %6.2f GB  %s %s\n",100*a/b,a/1e9,b/1e9,n,k}'; done <"$LIST" ;;
esac
