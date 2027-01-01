# Spike 8. Reads local result files. Does not choose go or no-go.
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..\..")
Set-Location $Root
New-Item -ItemType Directory -Force -Path "local\results" | Out-Null
$memo = "local\results\gate-memo.md"
$rows = @(
    "01|local/results/spike-01.txt",
    "02|local/results/spike-02.txt",
    "03-native|local/results/spike-03-native.txt",
    "03-wsl|local/results/spike-03-wsl.txt",
    "04|local/results/spike-04.txt",
    "05|local/results/spike-05.txt",
    "06|local/results/spike-06.txt",
    "07|local/results/spike-07.txt"
)
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("# P0 gate draft")
$lines.Add("")
$lines.Add("This draft is not the decision.")
$lines.Add("You write docs/P0-results.md and you say go or no-go for P1.")
$lines.Add("The spec does not name the metric for the words: within 1 point.")
$lines.Add("")
$missing = 0
foreach ($row in $rows) {
    $parts = $row.Split("|")
    $id = $parts[0]
    $file = $parts[1]
    if (-not (Test-Path $file)) {
        $lines.Add("- Spike ${id}: MISSING ($file)")
        $missing += 1
        continue
    }
    $status = "UNKNOWN"
    foreach ($line in Get-Content $file) {
        if ($line -like "status: *") {
            $status = $line.Substring(8)
            break
        }
    }
    if ($status -eq "PASS" -or $status -eq "FAIL") {
        $lines.Add("- Spike ${id}: $status")
    } else {
        $lines.Add("- Spike ${id}: INCOMPLETE ($status)")
        $missing += 1
    }
}
$lines.Add("")
if ($missing -eq 0) {
    $lines.Add("Every listed file is PASS or FAIL. You still choose go or no-go.")
} else {
    $lines.Add("Incomplete files: $missing. Do not choose go while a spike file is incomplete unless you accept that gap in the memo.")
}
$lines | Set-Content -Path $memo -Encoding utf8
Write-Output "Wrote $memo"
exit 0
