# Spike 4 header check on Windows. Does not clone llama.cpp. Does not load a model.
param(
    [switch]$Preflight
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..\..")
Set-Location $Root
New-Item -ItemType Directory -Force -Path "local\results" | Out-Null
$Out = "local\results\spike-04.txt"
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("spike: 04")
$lines.Add("note: API_PRESENT is not the spike pass. A pass is one synthetic embedding row accepted by a forward call.")
$lines.Add("note: use llama_batch_ext_add_embd for a host float row.")
$lines.Add("note: llama_batch_ext_add_embd_row reads another context device buffer. It is not the general soft-row path.")
if (-not $env:LLAMA_SRC) {
    $lines.Add("status: BLOCKED")
    $lines.Add("note: set LLAMA_SRC to a local llama.cpp checkout. This script does not clone.")
    $lines | Set-Content -Path $Out -Encoding utf8
    Write-Output "Wrote $Out"
    exit 2
}
$header = Join-Path $env:LLAMA_SRC "include\llama.h"
if (-not (Test-Path $header)) {
    $lines.Add("status: BLOCKED")
    $lines.Add("note: include/llama.h is missing under LLAMA_SRC.")
    $lines | Set-Content -Path $Out -Encoding utf8
    exit 2
}
$sha = & git -C $env:LLAMA_SRC rev-parse HEAD
$lines.Add("llama_src_sha: $sha")
$text = Get-Content -Raw $header
if ($text -match "llama_batch_ext_add_embd_row") {
    $lines.Add("symbol_llama_batch_ext_add_embd_row: present")
} else {
    $lines.Add("symbol_llama_batch_ext_add_embd_row: absent")
}
if ($text -match 'llama_batch_ext_add_embd\b') {
    $lines.Add("symbol_llama_batch_ext_add_embd: present")
    $lines.Add("status: API_PRESENT")
} else {
    $lines.Add("symbol_llama_batch_ext_add_embd: absent")
    $lines.Add("status: FAIL")
    $lines.Add("note: this checkout has no llama_batch_ext_add_embd. Record this fail. Do not invent a replacement.")
}
$lines | Set-Content -Path $Out -Encoding utf8
Write-Output "Wrote $Out"
exit 0
