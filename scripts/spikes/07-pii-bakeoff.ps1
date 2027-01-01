# Spike 7 checklist. Does not download models or datasets.
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..\..")
Set-Location $Root
New-Item -ItemType Directory -Force -Path "local\results" | Out-Null
@(
    "SYNTHETIC-ITEM-0001"
    "NAME_TOKEN lives in CITY_TOKEN."
    "EMAIL_TOKEN"
    "PHONE_TOKEN"
    "PII_MARK"
) | Set-Content -Path "local\results\spike-07-synthetic.txt" -Encoding utf8
@(
    "spike: 07"
    "status: NOT_RUN"
    "note: this fixture cannot decide recall. Real labels stay off git and off CI."
    "note: there is no minimum recall in D43. Higher recall on your labeled data wins."
    "candidate: https://huggingface.co/goku-san/laya-experts"
    "candidate: https://huggingface.co/knowledgator/gliner-pii-base-v1.0"
    "route: non-English text goes to the GLiNER model (D45)."
    "license: read https://huggingface.co/datasets/ai4privacy/pii-masking-openpii-1.5m before you adopt Laya."
    "license: do not use https://huggingface.co/datasets/ai4privacy/pii-masking-400k"
    "note: the spec early finding from 24 Nov 2026 is not the adoption decision. You read the full terms."
    "fixture: local/results/spike-07-synthetic.txt"
) | Set-Content -Path "local\results\spike-07.txt" -Encoding utf8
Write-Output "Wrote local/results/spike-07.txt"
exit 0
