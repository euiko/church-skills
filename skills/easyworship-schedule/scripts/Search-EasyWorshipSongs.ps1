param(
    [string]$Pattern = "",
    [int]$SongId = 0,
    [string]$SongsDb = "D:\EasyWorship\v6.1\Databases\Data\Songs.db",
    [string]$WordsDb = "D:\EasyWorship\v6.1\Databases\Data\SongWords.db"
)
# Must be executed via 32-bit PowerShell (SysWOW64) to load 32-bit sqlite3.dll
Add-Type -Path (Join-Path $PSScriptRoot "SqliteHelper.cs")

if ($SongId -gt 0) {
    $s = [SqliteHelper]::Query($SongsDb, "SELECT rowid, title, author FROM song WHERE rowid=$SongId")
    $w = [SqliteHelper]::Query($WordsDb, "SELECT words FROM word WHERE song_id=$SongId")
    if ($s.Count -gt 0) { Write-Output "=== SONG[$SongId] $($s[0]['title']) ($($s[0]['author'])) ===" }
    if ($w.Count -gt 0) { Write-Output $w[0]['words'] }
    exit 0
}

$allSongs = [SqliteHelper]::Query($SongsDb, "SELECT rowid, title, author FROM song")
foreach ($s in $allSongs) {
    if (-not $Pattern -or $s['title'] -match $Pattern -or ($s['author'] -and $s['author'] -match $Pattern)) {
        Write-Output ("SONG[{0}] title='{1}' author='{2}'" -f $s['rowid'], $s['title'], $s['author'])
    }
}
