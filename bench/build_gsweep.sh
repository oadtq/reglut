#!/bin/sh
# g-sweep kernels (g=3,4,5,6). Binary: bench/gsweep (not gitignored by name; see .gitignore).
set -e; cd "$(dirname "$0")"; set -- $(./cxxflags.sh); C="$*"
$C -O3 -std=c++17 -o gsweep gsweep_neon.cpp
$1 --version | head -1
