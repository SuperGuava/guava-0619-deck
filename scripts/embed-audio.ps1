# Embed Mango2 narration mp3s as base64 into output/index.html (window.__AUDIO__ map).
# Idempotent: replaces the existing map between window.__AUDIO__={...};/*AUDIO_DATA*/
$root = Split-Path $PSScriptRoot -Parent
$htmlPath = Join-Path $root "output\index.html"
$audioDir = Join-Path $root "assets\audio"

$html = [IO.File]::ReadAllText($htmlPath)
if ($html -notmatch 'window\.__AUDIO__=\{') { Write-Error "AUDIO_DATA marker not found"; exit 1 }

$pairs = @()
Get-ChildItem $audioDir -Filter "n*.mp3" | Sort-Object Name | ForEach-Object {
    $key = [IO.Path]::GetFileNameWithoutExtension($_.Name)
    $b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($_.FullName))
    $pairs += ('"{0}":"{1}"' -f $key, $b64)
}
$map = 'window.__AUDIO__={' + ($pairs -join ',') + '};/*AUDIO_DATA*/'

$pattern = 'window\.__AUDIO__=\{[\s\S]*?\};/\*AUDIO_DATA\*/'
$html = [regex]::Replace($html, $pattern, { param($m) $map })

[IO.File]::WriteAllText($htmlPath, $html, (New-Object System.Text.UTF8Encoding($false)))
Write-Output ("Embedded {0} tracks. File size: {1:N0} bytes" -f $pairs.Count, (Get-Item $htmlPath).Length)
