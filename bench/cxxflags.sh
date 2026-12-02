#!/bin/sh
# Prints the compiler and target flags for the NEON benches: Apple Silicon -> clang -mcpu=apple-m1; Linux aarch64 -> -mcpu=native (e.g. Cortex-A78AE on Jetson Orin).
if [ "$(uname -s)" = Darwin ]; then echo "${CXX:-clang++} -mcpu=apple-m1"; else echo "${CXX:-g++} -mcpu=native"; fi
