#!/usr/bin/env python3
"""Run a command while holding an exclusive machine-wide lock, so timed runs never overlap. Usage: benchlock.py CMD [ARGS...]
Portable (macOS, Linux): fcntl.flock on $BENCHLOCK_FILE (default /tmp/reglut_bench.lock). Exit status is the command's."""
import fcntl, os, subprocess, sys
f = open(os.environ.get('BENCHLOCK_FILE', '/tmp/reglut_bench.lock'), 'w')
fcntl.flock(f, fcntl.LOCK_EX)
sys.exit(subprocess.call(sys.argv[1:]))
