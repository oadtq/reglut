# Windows host counters once per second, CSV: unix_ms, package mW, total CPU %, relative clock %, then CPU % of one core per process.
# WSL2 has no RAPL or cpufreq, so run_core.sh reads them from the host.
param([int]$Samples = 20000)
$c = '\Energy Meter(RAPL_Package0_PKG)\Power', '\Processor(_Total)\% Processor Time', '\Processor Information(_Total)\% Processor Performance',
     '\Process(vmmemwsl)\% Processor Time', '\Process(msmpeng)\% Processor Time', '\Process(mssense)\% Processor Time',
     '\Process(javaw)\% Processor Time', '\Process(system)\% Processor Time'
Get-Counter $c -SampleInterval 1 -MaxSamples $Samples -ErrorAction SilentlyContinue | ForEach-Object {
  $t = ([DateTimeOffset]$_.Timestamp).ToUnixTimeMilliseconds()
  "$t," + (($_.CounterSamples | ForEach-Object { [math]::Round($_.CookedValue, 1) }) -join ',')
}
