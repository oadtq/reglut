#!/bin/bash
# Orin runs of 2026-11-29 (hybrid split rerun, small-N crossover, speculative decoding with G5_MIN_N=4), one after another.
# Usage: nohup scripts/orin/queue_final.sh > scripts/orin/raw/queue_final.log 2>&1 &   (heartbeat: the log, one line per step)
H="$(cd "$(dirname "$0")" && pwd)"; cd $H
echo "$(date +%T) start"
MODEL=falcon3-1b OUT=hyb_1b NS=40,48,56,64,72,96,120,128,144,192,512 CFGS="hyb hybbal vlut" ./run_e2e.sh 2 6
for m in falcon3-3b falcon3-7b bitnet-2b; do MODEL=$m OUT=hyb_${m} NS=512 CFGS="hyb hybbal vlut" ./run_e2e.sh 2 6; done
echo "$(date +%T) hybrid done"
./xover.sh; echo "$(date +%T) xover done"
RBUILD=build-hyb TAG=spec_hyb_d8 ./spec.sh 2 6
RBUILD=build-hyb TAG=spec_hyb_d3 DMAX=3 ./spec.sh 2 6
RBUILD=build-hyb TAG=spec_hyb_p75 DMAX=8 DMIN=0 PMIN=0.75 ./spec.sh 2 6
echo "$(date +%T) ALL DONE"
