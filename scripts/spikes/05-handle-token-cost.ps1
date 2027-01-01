# Spike 5 on Windows. Computes the D42 formula. Does not download a tokenizer.
param(
    [switch]$Preflight,
    [switch]$Counts
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..\..")
Set-Location $Root
New-Item -ItemType Directory -Force -Path "local\results" | Out-Null
$examples = & cargo run -q -p pkm-harness -- spec-examples
$examples | Set-Content -Path "local\results\spike-05-examples.txt" -Encoding utf8
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("spike: 05")
$lines.Add("examples: local/results/spike-05-examples.txt")
$lines.Add("note: the examples use the spec estimate handle sizes. They are not tokenizer measurements.")
$lines.Add("note: there is no numeric pass line. D48 does not define a token cutoff for a win.")
if (-not $Counts) {
    $lines.Add("status: MATH_ONLY")
    $lines.Add("note: write local/results/spike-05-counts.txt and run this script with -Counts.")
    $lines | Set-Content -Path "local\results\spike-05.txt" -Encoding utf8
    Write-Output "Wrote local/results/spike-05.txt"
    exit 0
}
$path = "local\results\spike-05-counts.txt"
if (-not (Test-Path $path)) {
    $lines.Add("status: BLOCKED")
    $lines.Add("note: missing $path")
    $lines | Set-Content -Path "local\results\spike-05.txt" -Encoding utf8
    exit 2
}
$map = @{}
foreach ($row in Get-Content $path) {
    if ($row -match '^([A-Za-z0-9_]+)=([0-9]+)$') {
        $map[$Matches[1]] = $Matches[2]
    }
}
foreach ($key in @("base32", "base58btc", "hex", "learned_1", "learned_2")) {
    if (-not $map.ContainsKey($key)) {
        $lines.Add("status: BLOCKED")
        $lines.Add("note: $key must be a non-negative integer")
        $lines | Set-Content -Path "local\results\spike-05.txt" -Encoding utf8
        exit 2
    }
    $ratio = & cargo run -q -p pkm-harness -- ratio --original 1024 --codes 16 --handles $map[$key] --delimiters 4 --exact 0
    if ($LASTEXITCODE -ne 0) { throw "pkm-harness ratio failed" }
    $lines.Add("leaf_${key}: handles=$($map[$key]) ratio=$ratio")
}
$lines.Add("status: COUNTS_RECORDED")
$lines.Add("note: COUNTS_RECORDED is not a winner. You choose the encoding in the results memo.")
$lines | Set-Content -Path "local\results\spike-05.txt" -Encoding utf8
Write-Output "Wrote local/results/spike-05.txt"
exit 0
