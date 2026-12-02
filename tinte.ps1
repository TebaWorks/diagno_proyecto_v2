$base = "C:\diagno_proyecto_v2\android\app\src\main\res\layout"
$n = 0
Get-ChildItem $base -Filter *.xml | ForEach-Object {
    $txt = Get-Content $_.FullName -Raw -Encoding UTF8
    $nuevo = [regex]::Replace($txt, '<ImageView\b[^>]*?>', {
        param($m) $m.Value -replace 'app:tint=', 'android:tint='
    }, 'Singleline')
    if ($nuevo -ne $txt) {
        [IO.File]::WriteAllText($_.FullName, $nuevo, (New-Object Text.UTF8Encoding $false))
        $n++; Write-Host "Actualizado: $($_.Name)"
    }
}
Write-Host "Archivos cambiados: $n"