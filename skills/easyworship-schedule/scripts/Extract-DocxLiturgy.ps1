param(
    [Parameter(Mandatory=$true)][string]$DocxPath
)
Add-Type -AssemblyName System.IO.Compression
$fs = [System.IO.File]::Open($DocxPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
try {
    $zip = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Read)
    $entry = $zip.GetEntry("word/document.xml")
    $reader = New-Object System.IO.StreamReader($entry.Open())
    $xmlText = $reader.ReadToEnd()
    $reader.Close()
    $zip.Dispose()
} finally {
    $fs.Dispose()
}

[xml]$doc = $xmlText
$ns = New-Object System.Xml.XmlNamespaceManager($doc.NameTable)
$ns.AddNamespace("w", "http://schemas.openxmlformats.org/wordprocessingml/2006/main")

foreach ($p in $doc.SelectNodes("//w:p", $ns)) {
    $line = ""
    foreach ($r in $p.SelectNodes(".//w:r", $ns)) {
        $hl = $r.SelectSingleNode("w:rPr/w:highlight/@w:val", $ns)
        $shd = $r.SelectSingleNode("w:rPr/w:shd/@w:fill", $ns)
        $tNodes = $r.SelectNodes("w:t", $ns)
        $txt = ($tNodes | ForEach-Object { $_.InnerText }) -join ""
        if ($hl -and $hl.Value) {
            $line += "[HL:$($hl.Value)]$txt[/HL]"
        } elseif ($shd -and $shd.Value -and $shd.Value -notin @("auto","FFFFFF")) {
            $line += "[SHD:$($shd.Value)]$txt[/SHD]"
        } else {
            $line += $txt
        }
    }
    if ($line.Trim()) { Write-Output $line.Trim() }
}
