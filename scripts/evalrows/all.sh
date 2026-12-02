#!/bin/bash
H="$(cd "$(dirname "$0")" && pwd)"; cd $H
./run_bench.sh prefill 2; ./run_bench.sh gops 2; ./run_bench.sh ablate 2; python3 footprint.py 3; ./ppl_eval.sh; echo ALLDONE
