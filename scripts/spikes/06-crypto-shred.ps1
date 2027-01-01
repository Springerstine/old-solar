# Spike 6 checklist. The prototype is not in this revision.
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..\..")
Set-Location $Root
New-Item -ItemType Directory -Force -Path "local\results" | Out-Null
@(
    "spike: 06"
    "status: NOT_RUN"
    "note: the crypto-shred prototype is not in week 0. There is no numeric pass line."
    "check: a write returns a ticket id that is not a handle."
    "check: a rule can flag the synthetic marker PII_MARK."
    "check: release uses HMAC-SHA256 when any check flagged the item."
    "check: release uses sha2-256 when no check flagged the item."
    "check: the HMAC code is the proposed private-use value 0x300001."
    "check: forget destroys the item key and the bytes are not readable."
    "check: forget before release does not append the item to the log."
    "check: checkpoint rewind loads the last clean adapter checkpoint and you record replay time."
    "note: use synthetic data only. Do not write a real key or personal text in this file."
) | Set-Content -Path "local\results\spike-06.txt" -Encoding utf8
Write-Output "Wrote local/results/spike-06.txt"
exit 0
