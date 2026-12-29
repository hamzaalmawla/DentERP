# Shows the photos that reached the trial's server (step 12 of docs/pwa-trial.md).
Set-Location "$PSScriptRoot\..\.."
$lines = & docker compose -f deploy/docker-compose.yml -f deploy/pwa-trial/docker-compose.yml logs --no-log-prefix pwa
$photos = @($lines | Where-Object { $_ -match ' 201 POST /api/v1/media/ ' })
$photos
Write-Host "Photos received: $($photos.Count)"
