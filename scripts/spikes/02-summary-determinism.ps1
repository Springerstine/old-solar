# Spike 2 on Windows. Local GGUF only. No download. Synthetic prompt only.
param(
    [switch]$Preflight,
    [switch]$Run
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..\..")
Set-Location $Root
New-Item -ItemType Directory -Force -Path "local\results" | Out-Null
$Out = "local\results\spike-02.txt"
$Prompt = Join-Path $Root "scripts\spikes\prompts\synthetic-summary.txt"
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("spike: 02")
$lines.Add("prompt: scripts/spikes/prompts/synthetic-summary.txt")
$lines.Add("note: confirm greedy decoding in your llama.cpp commit. Temperature 0 is not documented as greedy in the CLI README read on 25 Nov 2026.")
if (-not $Run) {
    $lines.Add("status: PREFLIGHT")
    $cli = $env:LLAMA_CLI
    if (-not $cli) { $cli = "unset" }
    $model = $env:MODEL_PATH
    if (-not $model) { $model = "unset" }
    $lines.Add("LLAMA_CLI: $cli")
    $lines.Add("MODEL_PATH: $model")
    $lines | Set-Content -Path $Out -Encoding utf8
    Write-Output "Wrote $Out"
    exit 0
}
if (-not $env:LLAMA_CLI -or -not $env:MODEL_PATH) {
    $lines.Add("status: BLOCKED")
    $lines.Add("note: set LLAMA_CLI and MODEL_PATH. The script does not download a model.")
    $lines | Set-Content -Path $Out -Encoding utf8
    exit 2
}
function Invoke-Once([string]$Dest) {
    $cliArgs = @(
        "-m", $env:MODEL_PATH,
        "--temp", "0",
        "--top-k", "1",
        "--top-p", "1",
        "--min-p", "0",
        "--seed", "1",
        "-n", "64",
        "--single-turn",
        "--simple-io",
        "--no-display-prompt",
        "--log-disable",
        "-f", $Prompt
    )
    $proc = Start-Process -FilePath $env:LLAMA_CLI -ArgumentList $cliArgs -RedirectStandardOutput $Dest -PassThru -NoNewWindow
    if (-not $proc.WaitForExit(180000)) {
        Stop-Process -Id $proc.Id -Force
        return 124
    }
    return $proc.ExitCode
}
$a = Invoke-Once (Join-Path $Root "local\results\spike-02-a.txt")
$b = Invoke-Once (Join-Path $Root "local\results\spike-02-b.txt")
$lines.Add("run_a_exit: $a")
$lines.Add("run_b_exit: $b")
if ($a -eq 124 -or $b -eq 124) {
    $lines.Add("status: BLOCKED")
    $lines.Add("note: stopped after 180 seconds. A hang is not a drift fail.")
    $lines | Set-Content -Path $Out -Encoding utf8
    exit 2
}
if ($a -ne 0 -or $b -ne 0) {
    $lines.Add("status: BLOCKED")
    $lines.Add("note: the CLI exited with an error. This is not a drift fail.")
    $lines | Set-Content -Path $Out -Encoding utf8
    exit 2
}
$left = Get-Content -Raw (Join-Path $Root "local\results\spike-02-a.txt")
$right = Get-Content -Raw (Join-Path $Root "local\results\spike-02-b.txt")
if (-not $left -or -not $right) {
    $lines.Add("status: BLOCKED")
    $lines.Add("note: stdout is empty. PASS requires two non-empty streams that match.")
    $lines | Set-Content -Path $Out -Encoding utf8
    exit 2
}
if ($left -eq $right) {
    $lines.Add("status: PASS")
    $lines.Add("note: the two stdout streams match. Confirm they are the summary text, not a banner.")
} else {
    $lines.Add("status: FAIL")
    $lines.Add("note: stdout bytes differ. Inspect both files before you call this model drift.")
}
$lines | Set-Content -Path $Out -Encoding utf8
Write-Output "Wrote $Out"
exit 0
