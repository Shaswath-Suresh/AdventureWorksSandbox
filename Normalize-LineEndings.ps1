# Converts CRLF -> LF in every CSV in the data folder (byte-safe, keeps UTF-8 intact).
# Run once, BEFORE the SQL script. Backs up originals to a "backup" subfolder.
$dir = 'C:\Samples\AdventureWorksDW'
$enc = [Text.Encoding]::GetEncoding(28591)   # Latin-1: lossless byte round-trip
New-Item -ItemType Directory -Force -Path "$dir\backup" | Out-Null
Get-ChildItem "$dir\*.csv" | ForEach-Object {
    $t = [IO.File]::ReadAllText($_.FullName, $enc)
    if ($t.Contains("`r")) {
        Copy-Item $_.FullName "$dir\backup\$($_.Name)" -Force
        [IO.File]::WriteAllText($_.FullName, $t.Replace("`r`n", "`n"), $enc)
        "{0}: converted" -f $_.Name
    } else { "{0}: already LF" -f $_.Name }
}
