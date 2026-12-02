#!/bin/sh
# Portable environment record for bench runs (macOS arm64, Linux aarch64, Linux x86_64). Usage: ./env.sh > raw/.../env.txt
if [ "$(uname -s)" = Darwin ]; then sysctl -n machdep.cpu.brand_string
else
  m=$(grep -m1 -E 'model name|Model' /proc/cpuinfo | cut -d: -f2-); echo "${m:-$(lscpu | grep -m1 'Model name' | cut -d: -f2-)}"
  [ -f /etc/nv_tegra_release ] && head -1 /etc/nv_tegra_release
  [ -x /usr/sbin/nvpmodel ] && sudo -n /usr/sbin/nvpmodel -q 2>/dev/null | head -1
  cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq 2>/dev/null
fi
${CXX:-c++} --version | head -1; uname -srm; uptime
