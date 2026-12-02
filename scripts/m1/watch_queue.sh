#!/bin/bash
# Watch a running queue_full.sh; print one line per event worth acting on, then exit when the queue ends.
# Events: stage start/end, GAP / INVALID, FAILED cells, queue process gone without QUEUE_DONE, heartbeat stale > 60 s
# (queue dead or machine asleep), no new output file for STALL_MIN minutes (hung run). Usage: scripts/m1/watch_queue.sh
H="$(cd "$(dirname "$0")" && pwd)"; R="$H/../.."; L=$H/raw/queue.log; STALL=${STALL_MIN:-30}
start=$(wc -l < $L); warned_hb=0; warned_stall=0; t0=$(date +%s)
until pgrep -f scripts/m1/queue_full.sh > /dev/null || [ $(( $(date +%s) - t0 )) -gt 120 ]; do sleep 2; done; sleep 10   # let a fresh queue write its first heartbeat
while :; do
  n=$(wc -l < $L)
  if [ $n -gt $start ]; then sed -n "$((start + 1)),${n}p" $L; start=$n; fi
  grep -q QUEUE_DONE <(tail -1 $L) && { echo "WATCH: queue finished"; exit 0; }
  pgrep -f scripts/m1/queue_full.sh > /dev/null || { sleep 3; tail -1 $L | grep -q QUEUE_DONE || { echo "WATCH: queue process gone without QUEUE_DONE"; exit 1; }; }
  hb=$(( $(date +%s) - $(cat $H/raw/heartbeat 2>/dev/null || echo 0) ))
  if [ $hb -gt 60 ]; then [ $warned_hb = 0 ] && echo "WATCH: heartbeat stale ${hb} s"; warned_hb=1; else warned_hb=0; fi
  new=$(find $H/raw $R/scripts/models/raw $R/scripts/evalrows/raw $R/bench/raw -type f -mmin -$STALL 2>/dev/null | head -1)
  if [ -z "$new" ]; then [ $warned_stall = 0 ] && echo "WATCH: no new output for $STALL min in stage $(cat $H/raw/queue.state)"; warned_stall=1; else warned_stall=0; fi
  for f in $H/raw/stage_*.log; do grep -h "FAILED" $f 2>/dev/null | while read l; do grep -qxF "$l" $H/raw/.seen_failed 2>/dev/null || { echo "WATCH: $l"; echo "$l" >> $H/raw/.seen_failed; }; done; done
  sleep 20
done
