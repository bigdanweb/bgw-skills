# Sourced in front of a heavy command by heavy-queue.js. Waits while HEAVY_SLOTS or more
# earlier heavy commands still run, from any session, so they don't fill the memory together.
# The log is append-only: its order is the queue. A line counts while its shell is alive, so a
# killed command frees its slot by itself and there is nothing to clean up.
# Settings: HEAVY_SLOTS (3), HEAVY_WAIT in seconds (240), HEAVY_LOG.
_heavy_queue() {
  # Inside another heavy command: waiting for our own parent would never end.
  [ -n "${HEAVY_TICKET:-}" ] && return 0
  # Older bash or another shell has no EPOCHSECONDS: run without a queue.
  [ -n "${EPOCHSECONDS:-}" ] || return 0
  local log="${HEAVY_LOG:-$HOME/.claude/state/heavy-queue.log}" slots="${HEAVY_SLOTS:-3}" limit="${HEAVY_WAIT:-240}"
  local start=$SECONDS told= ahead at pid
  # A value that is not a number above 0 would never let anyone through.
  case "$slots" in *[!0-9]* | 0) slots=3 ;; esac
  mkdir -p "${log%/*}" 2>/dev/null
  export HEAVY_TICKET="$EPOCHSECONDS $$"
  echo "$HEAVY_TICKET" 2>/dev/null >> "$log" || return 0
  while :; do
    ahead=0
    while read -r at pid; do
      [ "$at $pid" = "$HEAVY_TICKET" ] && break
      # Older than an hour: a stuck command, or a process id the system gave to something else.
      [ $((EPOCHSECONDS - at)) -lt 3600 ] && kill -0 "$pid" 2>/dev/null && ahead=$((ahead + 1))
    done < <(tail -n 200 "$log")
    [ "$ahead" -lt "$slots" ] && break
    if [ $((SECONDS - start)) -ge "$limit" ]; then
      told=
      echo "[heavy-queue] still $ahead ahead after ${limit}s, running anyway" >&2
      break
    fi
    [ -z "$told" ] && echo "[heavy-queue] $ahead heavy commands ahead, waiting" >&2
    told=1
    sleep 1
  done
  [ -n "$told" ] && echo "[heavy-queue] waited $((SECONDS - start))s" >&2
  # The command may time itself with SECONDS.
  SECONDS=$start
  return 0
}
_heavy_queue
