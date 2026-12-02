# Source this. `guard CMD...` keeps a WSL2 job from taking down the VM on a 16 GB Windows host with a nearly full C: drive.
# - CMD runs in a systemd scope with MemoryHigh (default 4G, env GUARD_MEMHIGH): the kernel then reclaims CMD's page cache and
#   mmapped file pages (e.g. a 14 GB GGUF read by llama-quantize) instead of growing the VM, whose memory Windows must back.
# - The WSL page cache is dropped when it exceeds 2 GB; `fstrim /` every 20 s returns freed blocks to the sparse vhdx on C:.
# - The scope is frozen while Windows free memory < GUARD_WINMIN MB (default 700; Windows still has its pagefile), C: free < 8 GB,
#   or WSL MemAvailable < 2 GB; thawed when all recover; killed after 300 s frozen. Pause/resume are also marked in $O/events.txt
#   when the caller set O, so timing that overlaps a pause can be dropped.
# Samples every 30 s and pause/resume events go to ~/guard.log. Needs passwordless sudo.
PSH=/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe
winfree() { $PSH -NoProfile -Command "[int]((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1024); [int]((Get-PSDrive C).Free/1MB)" 2>/dev/null | tr -d '\r' | paste -sd' '; }
guard() {
  # Forward the caller's whole environment (one-shot VAR=x guard ... included); sudo would otherwise drop it.
  local u="guard-$$-$RANDOM" v vars=(); while IFS= read -r -d '' v; do case $v in BASH_FUNC_*|SUDO_*) ;; *) vars+=("$v") ;; esac; done < <(env -0)
  sudo systemd-run --quiet --scope --unit="$u" -p MemoryHigh="${GUARD_MEMHIGH:-4G}" --uid="$(id -u)" --gid="$(id -g)" -- env "${vars[@]}" "$@" &
  local p=$! i=0 w=99999 dc=99999 st=0 t0=0 cg="/sys/fs/cgroup/system.slice/$u.scope"
  while kill -0 $p 2>/dev/null; do
    local a c; a=$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo); c=$(awk '/^Cached/{print int($2/1024)}' /proc/meminfo)
    [ "$c" -gt 2048 ] && { sync; sudo sh -c 'echo 1 > /proc/sys/vm/drop_caches'; }
    [ $((i % 10)) = 0 ] && read -r w dc <<< "$(winfree)"; i=$((i+1)); [ $((i % 20)) = 0 ] && sudo fstrim / >/dev/null 2>&1
    if [ "${w:-99999}" -lt "${GUARD_WINMIN:-700}" ] || [ "${dc:-99999}" -lt 8192 ] || [ "$a" -lt 2048 ]; then
      [ $st = 0 ] && [ -d "$cg" ] && { echo 1 | sudo tee "$cg/cgroup.freeze" >/dev/null; st=1; t0=$SECONDS; echo "$(date +%T) PAUSE win=$w cfree=$dc avail=$a" >> ~/guard.log; [ -n "$O" ] && echo "$(date +%s%3N) guard_pause" >> "$O/events.txt"; }
      [ $st = 1 ] && [ $((SECONDS - t0)) -gt 300 ] && { echo "$(date +%T) KILL after 300 s frozen" >> ~/guard.log; sudo systemctl kill -s KILL "$u.scope"; echo 0 | sudo tee "$cg/cgroup.freeze" >/dev/null 2>&1; st=2; }
    elif [ $st = 1 ]; then echo 0 | sudo tee "$cg/cgroup.freeze" >/dev/null; st=0; echo "$(date +%T) RESUME win=$w cfree=$dc avail=$a" >> ~/guard.log; [ -n "$O" ] && echo "$(date +%s%3N) guard_resume" >> "$O/events.txt"; fi
    [ $((i % 30)) = 0 ] && echo "$(date +%T) win=$w cfree=$dc avail=$a cache=$c" >> ~/guard.log
    sleep 1
  done
  wait $p
}
