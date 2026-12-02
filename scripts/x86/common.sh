# Shared by the x86 scripts: output dir $O, Windows host monitor into $O/host.csv, start/end marks in $O/events.txt.
O="$HERE/raw/$OUT"; mkdir -p "$O"
PS=/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe
[ -x $PS ] && { $PS -NoProfile -ExecutionPolicy Bypass -File "$(wslpath -w "$HERE/host_monitor.ps1")" | tr -d '\r' >> "$O/host.csv" 2> "$O/host.err" & MON=$!; trap 'kill $MON 2>/dev/null' EXIT; sleep 5; }
mark() { echo "$(date +%s%3N) $*" >> "$O/events.txt"; }
