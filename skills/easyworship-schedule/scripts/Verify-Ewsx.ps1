param(
    [Parameter(Mandatory=$true)][string]$EwsxPath,
    [string]$ForbiddenWord = ""
)
# Must be executed via 32-bit PowerShell (SysWOW64) to load 32-bit sqlite3.dll
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -Path (Join-Path $PSScriptRoot "SqliteHelper.cs")

$tmp = Join-Path $env:TEMP ("ewsx_verify_" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
try {
    $zip = [System.IO.Compression.ZipFile]::OpenRead($EwsxPath)
    $zipFiles = @()
    foreach ($e in $zip.Entries) {
        $rel = $e.FullName -replace '\\','/'
        if ($e.Length -eq 0 -and -not $rel.Contains('.')) { continue }
        $out = Join-Path $tmp ($rel -replace '/','\')
        $dir = Split-Path $out -Parent
        if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
        [System.IO.Compression.ZipFileExtensions]::ExtractToFile($e, $out, $true)
        if ($rel -like "media/*") { $zipFiles += (Split-Path $out -Leaf) }
    }
    $zip.Dispose()

    $db = Join-Path $tmp "main.db"
    $ic = [SqliteHelper]::Query($db, "PRAGMA integrity_check;")[0]['integrity_check']
    $fk = [SqliteHelper]::Query($db, "PRAGMA foreign_key_check;")
    $badProps = [SqliteHelper]::Query($db, "SELECT * FROM element_property WHERE length(key) <= 2 OR typeof(value_type) != 'integer' OR (value_type IN (0,5,6) AND value NOT GLOB '*[0-9]*')")
    $dbFiles = [SqliteHelper]::Query($db, "SELECT filename FROM file") | ForEach-Object { $_['filename'] }
    $missing = $dbFiles | Where-Object { $_ -notin $zipFiles }

    Write-Output "integrity_check: $ic"
    Write-Output "foreign_key_check violations: $($fk.Count)"
    Write-Output "bad element_property rows: $($badProps.Count)"
    Write-Output "db files: $($dbFiles.Count), zip media: $($zipFiles.Count), missing: $($missing.Count)"

    if ($ForbiddenWord) {
        $w = $ForbiddenWord.ToLower().Replace("'", "''")
        $bp = [SqliteHelper]::Query($db, "SELECT rowid FROM presentation WHERE LOWER(title) LIKE '%$w%' OR LOWER(notes) LIKE '%$w%'")
        $br = [SqliteHelper]::Query($db, "SELECT resource_id FROM resource_text WHERE LOWER(rtf) LIKE '%$w%'")
        Write-Output "forbidden '$ForbiddenWord' matches: pres=$($bp.Count), rtf=$($br.Count)"
    }

    Write-Output "`nSchedule Items:"
    [SqliteHelper]::Query($db, "SELECT p.order_index, p.presentation_type, p.title, (SELECT COUNT(*) FROM slide s WHERE s.presentation_id=p.rowid) AS slides FROM presentation p WHERE p.group_level=0 ORDER BY p.order_index, p.rowid") | ForEach-Object {
        Write-Output ("  [{0}] type={1} slides={2} '{3}'" -f $_['order_index'], $_['presentation_type'], $_['slides'], $_['title'])
    }
} finally {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
