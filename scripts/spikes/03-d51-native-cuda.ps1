# D51 native Windows probe. -RunBuild downloads crate sources. It does not download a model.
param(
    [switch]$Preflight,
    [switch]$RunBuild
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..\..")
Set-Location $Root
New-Item -ItemType Directory -Force -Path "local\results" | Out-Null
$Out = "local\results\spike-03-native.txt"
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("spike: 03-native")
function Add-Tool([string]$Name) {
    $cmd = Get-Command $Name -ErrorAction SilentlyContinue
    if ($cmd) { return "$Name: $($cmd.Source)" }
    return "$Name: not found"
}
$lines.Add((Add-Tool "nvcc"))
$lines.Add((Add-Tool "cl"))
$lines.Add((Add-Tool "nvidia-smi"))
$cap = ""
if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
    $cap = (& nvidia-smi --query-gpu=compute_cap --format=csv,noheader).Trim()
    $lines.Add("compute_cap_raw: $cap")
    $compact = $cap -replace '\.', ''
    $lines.Add("compute_cap_no_dot: $compact")
}
if (-not $RunBuild) {
    $lines.Add("status: PREFLIGHT")
    $lines.Add("note: -RunBuild compiles scripts/spikes/probes/candle-cuda and opens CUDA device 0.")
    $lines.Add("note: if cl.exe is missing, open the x64 Native Tools Command Prompt for VS 2022 and run this script again.")
    $lines | Set-Content -Path $Out -Encoding utf8
    Write-Output "Wrote $Out"
    exit 0
}
if (-not (Get-Command nvcc -ErrorAction SilentlyContinue)) {
    $lines.Add("status: BLOCKED")
    $lines.Add("note: nvcc is not on PATH.")
    $lines | Set-Content -Path $Out -Encoding utf8
    exit 2
}
if (-not (Get-Command cl -ErrorAction SilentlyContinue)) {
    $lines.Add("status: BLOCKED")
    $lines.Add("note: cl.exe is not on PATH. A public candle issue reports that the x64 Native Tools prompt supplies it.")
    $lines | Set-Content -Path $Out -Encoding utf8
    exit 2
}
if ($cap -ne "") {
    $env:CUDA_COMPUTE_CAP = ($cap -replace '\.', '')
    $lines.Add("CUDA_COMPUTE_CAP: $($env:CUDA_COMPUTE_CAP)")
}
$env:CARGO_TARGET_DIR = Join-Path $Root "local\candle-cuda-target"
$log = "local\results\spike-03-native-build.txt"
$buildOutput = & cargo build --manifest-path "scripts\spikes\probes\candle-cuda\Cargo.toml" 2>&1
$buildCode = $LASTEXITCODE
$buildOutput | Set-Content -Path $log -Encoding utf8
if ($buildCode -ne 0) {
    $lines.Add("status: FAIL")
    $lines.Add("note: cargo build failed. Native Windows is the D51 fail path. Use the WSL2 fallback.")
    $lines.Add("build_log: $log")
    $lines | Set-Content -Path $Out -Encoding utf8
    exit 1
}
$exe = Join-Path $env:CARGO_TARGET_DIR "debug\candle-cuda-probe.exe"
$deviceOutput = & $exe 2>&1
$deviceCode = $LASTEXITCODE
$deviceOutput | Set-Content -Path "local\results\spike-03-native-device.txt" -Encoding utf8
if ($deviceCode -ne 0) {
    $lines.Add("status: FAIL")
    $lines.Add("note: the binary built, but CUDA device 0 did not open.")
} else {
    $lines.Add("status: PASS")
    $lines.Add("note: candle-core 0.11.1 with the cuda feature opened device 0. This is not a LoRA training pass.")
}
$lines | Set-Content -Path $Out -Encoding utf8
Write-Output "Wrote $Out"
exit $deviceCode
