# For those who take the result screenshots as PNG at the standard compression (Reflux API Manager's settings,
# "PNG compression" = standard, zlib level 6: about 1 s per image, less load while playing) and want them smaller
# afterwards: run this when not playing, e.g. now and then, to bring the saved ones to the highest level (9, about 3 % smaller).
#
# Recompress the result screenshots (screenshots\*.png next to this script) at zlib level 9, losslessly:
# only the IDAT data is deflated again (same pixels, same row filters, other chunks kept), and only when it gets smaller.
# File names and timestamps (created / modified / accessed) are kept.
# A PNG whose zlib header already says level 7-9 (0x78 0xDA) is skipped, so running it again only touches new ones.
# Uses SharpZipLib inside RefluxAPIManager.exe (no other install needed). Runs at low priority.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File Recompress-PNG-ScreenShots.ps1 [-Folder <dir>] [-Force] [-WhatIf]
#   -Force: also recompress the ones that look like level 7-9 already
param([string]$Folder, [switch]$Force, [switch]$WhatIf)
$ErrorActionPreference = 'Stop'
$base = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Folder) { $Folder = Join-Path $base 'screenshots' }
$exe = Join-Path $base 'RefluxAPIManager.exe'
try { (Get-Process -Id $PID).PriorityClass = 'BelowNormal' } catch {}

$asm = [Reflection.Assembly]::LoadFrom($exe)
$res = $asm.GetManifestResourceNames() | Where-Object { $_ -like 'lib.ICSharpCode.SharpZipLib*.dll' } | Select-Object -First 1
if (-not $res) { throw "SharpZipLib not found in $exe" }
$st = $asm.GetManifestResourceStream($res); $ms = New-Object IO.MemoryStream; $st.CopyTo($ms)
$zip = [Reflection.Assembly]::Load($ms.ToArray())
$tInflate = $zip.GetType('ICSharpCode.SharpZipLib.Zip.Compression.Streams.InflaterInputStream')
$tDeflate = $zip.GetType('ICSharpCode.SharpZipLib.Zip.Compression.Streams.DeflaterOutputStream')
$tDeflater = $zip.GetType('ICSharpCode.SharpZipLib.Zip.Compression.Deflater')
$tCrc = $zip.GetType('ICSharpCode.SharpZipLib.Checksum.Crc32')

function Get-BE([byte[]]$b, [int]$o) { ([uint32]$b[$o] -shl 24) -bor ([uint32]$b[$o + 1] -shl 16) -bor ([uint32]$b[$o + 2] -shl 8) -bor [uint32]$b[$o + 3] }
function Write-BE([IO.Stream]$s, [uint32]$v) { $s.WriteByte(($v -shr 24) -band 255); $s.WriteByte(($v -shr 16) -band 255); $s.WriteByte(($v -shr 8) -band 255); $s.WriteByte($v -band 255) }
function Write-Chunk([IO.Stream]$s, [byte[]]$type, [byte[]]$data, [int]$off, [int]$len) {
    Write-BE $s $len
    $crc = [Activator]::CreateInstance($tCrc)
    $crc.Update($type)
    if ($len -gt 0) { $crc.Update([ArraySegment[byte]]::new($data, $off, $len)) }
    $s.Write($type, 0, 4); if ($len -gt 0) { $s.Write($data, $off, $len) }
    Write-BE $s ([uint32]$crc.Value)
}

$done = 0; $skipped = 0; $failed = 0; [long]$before = 0; [long]$after = 0
foreach ($f in Get-ChildItem -LiteralPath $Folder -Filter *.png -File) {
    try {
        if ($f.LastWriteTime -gt (Get-Date).AddMinutes(-1)) { $skipped++; continue }   # may still be being written
        $b = [IO.File]::ReadAllBytes($f.FullName)
        if ($b.Length -lt 8 -or $b[0] -ne 0x89 -or $b[1] -ne 0x50) { $skipped++; continue }
        # Chunks: offset of the data, length, type
        $chunks = New-Object System.Collections.ArrayList
        $p = 8
        while ($p + 12 -le $b.Length) {
            $len = [int](Get-BE $b $p)
            [void]$chunks.Add([pscustomobject]@{ Off = $p + 8; Len = $len; Type = [Text.Encoding]::ASCII.GetString($b, $p + 4, 4) })
            $p += 12 + $len
        }
        $idats = @($chunks | Where-Object { $_.Type -eq 'IDAT' })
        if ($idats.Count -eq 0) { $skipped++; continue }
        if (-not $Force -and $b[$idats[0].Off] -eq 0x78 -and $b[$idats[0].Off + 1] -eq 0xDA) { $skipped++; continue }

        $z = New-Object IO.MemoryStream
        foreach ($c in $idats) { $z.Write($b, $c.Off, $c.Len) }
        $z.Position = 0
        $raw = New-Object IO.MemoryStream
        $inf = [Activator]::CreateInstance($tInflate, @([IO.Stream]$z)); $inf.CopyTo($raw); $inf.Dispose()
        $rawBytes = $raw.ToArray()

        $comp = New-Object IO.MemoryStream
        $def = [Activator]::CreateInstance($tDeflate, @([IO.Stream]$comp, [Activator]::CreateInstance($tDeflater, @(9)), 65536))
        $def.IsStreamOwner = $false
        $def.Write($rawBytes, 0, $rawBytes.Length); $def.Dispose()
        $compBytes = $comp.ToArray()

        # Check: the new data inflates to the same bytes
        $chk = New-Object IO.MemoryStream
        $inf2 = [Activator]::CreateInstance($tInflate, @([IO.Stream](New-Object IO.MemoryStream (,$compBytes)))); $inf2.CopyTo($chk); $inf2.Dispose()
        $chkBytes = $chk.ToArray()
        if ($chkBytes.Length -ne $rawBytes.Length -or -not [Linq.Enumerable]::SequenceEqual([byte[]]$chkBytes, [byte[]]$rawBytes)) { throw 'verify failed' }

        $out = New-Object IO.MemoryStream
        $out.Write($b, 0, 8)
        $wrote = $false
        foreach ($c in $chunks) {
            $type = [Text.Encoding]::ASCII.GetBytes($c.Type)
            if ($c.Type -eq 'IDAT') {
                if (-not $wrote) {
                    for ($o = 0; $o -lt $compBytes.Length; $o += 1048576) { Write-Chunk $out $type $compBytes $o ([Math]::Min(1048576, $compBytes.Length - $o)) }
                    $wrote = $true
                }
            } else { Write-Chunk $out $type $b $c.Off $c.Len }
        }
        $before += $b.Length
        if ($out.Length -ge $b.Length) { $after += $b.Length; $skipped++; continue }
        $after += $out.Length
        if (-not $WhatIf) {
            $c0 = $f.CreationTimeUtc; $w0 = $f.LastWriteTimeUtc; $a0 = $f.LastAccessTimeUtc
            $tmp = $f.FullName + '.tmp'
            [IO.File]::WriteAllBytes($tmp, $out.ToArray())
            [IO.File]::Copy($tmp, $f.FullName, $true); [IO.File]::Delete($tmp)
            $g = Get-Item -LiteralPath $f.FullName
            $g.CreationTimeUtc = $c0; $g.LastWriteTimeUtc = $w0; $g.LastAccessTimeUtc = $a0
        }
        $done++
    } catch {
        $failed++
        Write-Host "failed: $($f.Name): $($_.Exception.Message)"
    }
}
"recompressed $done, skipped $skipped, failed $failed, {0:N1} MB -> {1:N1} MB" -f ($before / 1MB), ($after / 1MB)
