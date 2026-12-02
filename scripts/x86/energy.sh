#!/bin/bash
# Package energy per prefill token, Falcon3-1B p512, 2 threads. WSL2 has no RAPL, so power is the Windows-side CPU package counter
# (host_monitor.ps1, 1 Hz, includes the Windows host). One long process per kernel (REPS prompts), interleaved sessions;
# the cooldown before each process is the idle reference. Usage: scripts/x86/energy.sh SESSIONS   (env REPS=20 COOL=30)
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT=${OUT:-energy} FA=off CFGS=${CFGS:-"q4_0 vlut4 tq2 rl8 rl16"} THREADS=2 NS=512 REPS=${REPS:-20} COOL=${COOL:-30} "$HERE/run_core.sh" 1 "${1:-3}"
