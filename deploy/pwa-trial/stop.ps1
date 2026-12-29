# Ends the trial: closes the public address and deletes the trial's demo data. Nothing else on this computer is touched.
Set-Location "$PSScriptRoot\..\.."
& docker compose -f deploy/docker-compose.yml -f deploy/pwa-trial/docker-compose.yml -f deploy/pwa-trial/tunnel.yml down -v --remove-orphans
