# Generate Mango2 narration tracks via ElevenLabs.
# Voice spec is locked in docs/07_revision-plan.md. Track texts: scripts/narration-tracks.json (source: docs/08).
# Usage: powershell -File scripts\generate-narration.ps1 [-Only n08]
param([string]$Only)

$root = Split-Path $PSScriptRoot -Parent
$raw = Get-Content (Join-Path $root ".env.local") -Raw
$key = ($raw -split '"')[1]
if (-not $key) { Write-Error "API key not found in .env.local"; exit 1 }

$tracks = Get-Content (Join-Path $root "scripts\narration-tracks.json") -Raw -Encoding UTF8 | ConvertFrom-Json
$outDir = Join-Path $root "assets\audio"
New-Item -ItemType Directory -Force $outDir | Out-Null

$voiceId = "Xb7hH8MSUJpSbSDYk0k2"  # Alice (locked 2026-06-12)
$uri = "https://api.elevenlabs.io/v1/text-to-speech/$voiceId" + "?output_format=mp3_44100_128"

foreach ($p in $tracks.PSObject.Properties) {
    if ($Only -and $p.Name -ne $Only) { continue }
    $body = @{
        text = $p.Value
        model_id = "eleven_multilingual_v2"
        voice_settings = @{ stability = 0.5; similarity_boost = 0.75; style = 0.3; speed = 0.93 }
    } | ConvertTo-Json -Depth 3
    $out = Join-Path $outDir "$($p.Name).mp3"
    try {
        Invoke-RestMethod -Uri $uri -Method Post `
            -Headers @{ "xi-api-key" = $key; "Content-Type" = "application/json" } `
            -Body ([System.Text.Encoding]::UTF8.GetBytes($body)) -OutFile $out
        Write-Output ("OK   {0}  {1:N0} bytes" -f $p.Name, (Get-Item $out).Length)
    } catch {
        Write-Output ("FAIL {0}: {1}" -f $p.Name, $_.Exception.Message)
    }
}
