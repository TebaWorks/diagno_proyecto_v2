# Reemplaza colores fijos de layouts y drawables por la paleta Diagno
$res = "android\app\src\main\res"
$archivos = Get-ChildItem "$res\layout\*.xml", "$res\drawable\*.xml", "$res\color\*.xml" -ErrorAction SilentlyContinue
$bg = '(android:background|app:cardBackgroundColor|android:backgroundTint|app:backgroundTint|android:color|app:strokeColor)'
$reglas = @(
  @("$bg=""(@android:color/white|@color/white|#FFFFFF|#FFFFFFFF|#F3F4F8|#EEF1F5|#F0F6FF|#F4F6FA)""", '$1="@color/diagno_superficie"'),
  @('android:textColor="(#FF1B2430|#1B2430|#111826|#2B3340|@android:color/black|#FF000000|@color/black)"', 'android:textColor="@color/texto"'),
  @('#1E7CF2|#1F7AF5|#1E6FE8|#2F8CFF|#3B8BFF|#5B8DEF', '@color/diagno_naranja'),
  @('#7FB2F0', '@color/diagno_naranja_claro'),
  @('#1B2D4F|#111826|#2B3340|#12304F|#0B1B33|#1E3A66|#1B2A40', '@color/diagno_superficie_elevada'),
  @('#E8F0FE', '@color/azul_claro'),
  @('#EAF7F0', '@color/diagno_verde_tenue'),
  @('#D5DAE1|#C9D3E3', '@color/borde'),
  @('#8A94A6|#A9B4C6|#9AA3B2|#4A5568', '@color/texto_sec')
)
$utf8 = New-Object System.Text.UTF8Encoding($false)
$total = 0
foreach ($f in $archivos) {
  $s = [IO.File]::ReadAllText($f.FullName)
  $orig = $s
  foreach ($r in $reglas) { $s = [regex]::Replace($s, $r[0], $r[1]) }
  if ($s -ne $orig) { [IO.File]::WriteAllText($f.FullName, $s, $utf8); $total++; Write-Host "Actualizado: $($f.Name)" }
}
Write-Host "Archivos modificados: $total"