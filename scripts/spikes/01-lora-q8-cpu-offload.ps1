# Spike 1 on Windows. No model download. No secrets. Synthetic data only.
param(
    [switch]$Preflight,
    [string]$Command = ""
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..\..")
Set-Location $Root
New-Item -ItemType Directory -Force -Path "local\results" | Out-Null
$Out = "local\results\spike-01.txt"
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("spike: 01")
$cs = Get-CimInstance Win32_ComputerSystem
$lines.Add("mem_total_bytes: $($cs.TotalPhysicalMemory)")
$nvsmi = Get-Command nvidia-smi -ErrorAction SilentlyContinue
if ($nvsmi) {
    $gpu = & nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
    $lines.Add("gpu: $gpu")
} else {
    $lines.Add("gpu: nvidia-smi not found")
}
if ($Command -eq "") {
    $lines.Add("status: PREFLIGHT")
    $lines.Add("note: the LoRA program is not in week 0. Pass -Command when it exists.")
    $lines.Add("note: there is no numeric pass line. Record tokens per second, peak host RAM, checkpoint bytes, and replay seconds.")
    $lines | Set-Content -Path $Out -Encoding utf8
    Write-Output "Wrote $Out"
    exit 0
}
$lines.Add("command: $Command")
$lines.Add("note: the script runs the command you passed. Use synthetic data only.")
$proc = Start-Process -FilePath "cmd.exe" -ArgumentList @("/c", $Command) -PassThru -NoNewWindow
$peak = [int64]0
$minFree = [int64]::MaxValue
while (-not $proc.HasExited) {
    $proc.Refresh()
    if ($proc.WorkingSet64 -gt $peak) { $peak = $proc.WorkingSet64 }
    $os = Get-CimInstance Win32_OperatingSystem
    $free = [int64]$os.FreePhysicalMemory * 1KB
    if ($free -lt $minFree) { $minFree = $free }
    Start-Sleep -Milliseconds 200
}
$proc.WaitForExit()
$proc.Refresh()
if ($proc.PeakWorkingSet64 -gt $peak) { $peak = $proc.PeakWorkingSet64 }
$lines.Add("status: MEASURED")
$lines.Add("command_exit: $($proc.ExitCode)")
$lines.Add("child_peak_working_set_bytes: $peak")
if ($minFree -ne [int64]::MaxValue) {
    $used = [int64]$cs.TotalPhysicalMemory - $minFree
    $lines.Add("total_minus_min_free_bytes: $used")
    $lines.Add("note: total_minus_min_free_bytes includes other programs.")
}
$lines.Add("note: MEASURED is not PASS. You set PASS or FAIL after the four records exist.")
$lines | Set-Content -Path $Out -Encoding utf8
Write-Output "Wrote $Out"
exit 0
