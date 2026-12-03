param(
    [ValidateSet("all", "antigravity", "opencode")][string]$Target = "all",
    [ValidateSet("global", "workspace")][string]$Scope = "global",
    [string]$WorkspaceDir = "",
    [switch]$Link,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$skillsSrc = Join-Path $PSScriptRoot "skills"
if (-not (Test-Path $skillsSrc)) {
    throw "Skills directory not found: $skillsSrc"
}

if (-not $WorkspaceDir) {
    $WorkspaceDir = Split-Path $PSScriptRoot -Parent
}

$destRoots = New-Object System.Collections.Generic.List[hashtable]

if ($Target -in @("all", "antigravity")) {
    if ($Scope -eq "global") {
        $destRoots.Add(@{ Name = "Antigravity (Global)"; Path = (Join-Path $env:USERPROFILE ".gemini\config\skills") })
    } else {
        $destRoots.Add(@{ Name = "Antigravity (Workspace)"; Path = (Join-Path $WorkspaceDir ".agents\skills") })
    }
}

if ($Target -in @("all", "opencode")) {
    if ($Scope -eq "global") {
        $destRoots.Add(@{ Name = "OpenCode (Global)"; Path = (Join-Path $env:USERPROFILE ".config\opencode\skills") })
    } else {
        $destRoots.Add(@{ Name = "OpenCode (Workspace)"; Path = (Join-Path $WorkspaceDir ".opencode\skills") })
    }
}

$skillDirs = Get-ChildItem $skillsSrc -Directory
foreach ($root in $destRoots) {
    Write-Output "=== Installing to $($root.Name): $($root.Path) ==="
    if (-not $DryRun -and -not (Test-Path $root.Path)) {
        New-Item -ItemType Directory -Force -Path $root.Path | Out-Null
    }
    foreach ($sd in $skillDirs) {
        $dst = Join-Path $root.Path $sd.Name
        if ($DryRun) {
            $mode = if ($Link) { "JUNCTION" } else { "COPY" }
            Write-Output "  [DryRun][$mode] $($sd.FullName) -> $dst"
            continue
        }
        if (Test-Path $dst) {
            $item = Get-Item $dst -Force
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                cmd /c rmdir "`"$dst`"" | Out-Null
            } else {
                Remove-Item -Recurse -Force $dst
            }
        }
        if ($Link) {
            New-Item -ItemType Junction -Path $dst -Target $sd.FullName | Out-Null
            Write-Output "  [Linked] $($sd.Name) -> $dst"
        } else {
            Copy-Item -Recurse -Force $sd.FullName $dst
            Write-Output "  [Copied] $($sd.Name) -> $dst"
        }
    }
}

Write-Output "`nDone."
