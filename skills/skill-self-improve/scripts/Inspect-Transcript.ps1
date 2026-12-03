param(
    [string]$TranscriptPath = "",
    [switch]$LatestAntigravity
)

if (-not $TranscriptPath -and $LatestAntigravity) {
    $brainDir = Join-Path $env:USERPROFILE ".gemini\antigravity\brain"
    $latest = Get-ChildItem $brainDir -Directory | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($latest) {
        $candidate = Join-Path $latest.FullName ".system_generated\logs\transcript.jsonl"
        if (Test-Path $candidate) { $TranscriptPath = $candidate }
    }
}

if (-not $TranscriptPath -or -not (Test-Path $TranscriptPath)) {
    Write-Error "Transcript not found. Pass -TranscriptPath <path> or -LatestAntigravity."
    exit 1
}

Write-Output "=== Inspecting: $TranscriptPath ==="
$lineNum = 0
$userMsgs = New-Object System.Collections.Generic.List[string]
$errors   = New-Object System.Collections.Generic.List[string]

foreach ($line in [System.IO.File]::ReadLines($TranscriptPath)) {
    $lineNum++
    if (-not $line.Trim()) { continue }
    try {
        $obj = $line | ConvertFrom-Json
    } catch { continue }

    $src  = [string]$obj.source
    $type = [string]$obj.type
    $role = [string]$obj.role
    $text = if ($obj.content) { ($obj.content | Out-String).Trim() } else { $line }

    if ($src -eq "USER" -or $role -eq "user" -or $type -eq "USER_INPUT") {
        $clean = ($text -replace '<ADDITIONAL_METADATA>[\s\S]*$', '' -replace '</?USER_REQUEST>', '').Trim()
        $clean = $clean -replace '\r?\n', ' '
        if ($clean.Length -gt 300) { $clean = $clean.Substring(0, 300) + "..." }
        $userMsgs.Add("Line ${lineNum}: $clean")
    } elseif ($type -ne "PLANNER_RESPONSE" -and ($text -match 'Command exited with code [1-9]\d*|ParserError|Exception calling|is not a valid|UNAVAILABLE|RESOURCE_EXHAUSTED|Prepare failed')) {
        $snip = ($text -replace '\r?\n', ' ')
        if ($snip.Length -gt 260) { $snip = $snip.Substring(0, 260) + "..." }
        $errors.Add("Line ${lineNum}: $snip")
    }
}

Write-Output "`n--- USER MESSAGES / CORRECTIONS ($($userMsgs.Count)) ---"
$userMsgs | ForEach-Object { Write-Output $_ }

Write-Output "`n--- TOOL ERRORS / NON-ZERO EXITS ($($errors.Count)) ---"
$errors | Select-Object -First 40 | ForEach-Object { Write-Output $_ }
