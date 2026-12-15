#requires -Version 5
# CEHv13 lab launcher — avvio facile della rete di lab (Docker).
#   .\lab.ps1 up       avvia attaccante Kali + target vulnerabili
#   .\lab.ps1 attack   apre la shell nel Kali attaccante (target per nome: metasploitable, dvwa, mutillidae, juice)
#   .\lab.ps1 status   stato dei container
#   .\lab.ps1 down     ferma e rimuove il lab
#   .\lab.ps1 app      apre l'app dei quiz/laboratori nel browser
param([Parameter(Position=0)][string]$cmd = "help")

function Assert-Docker {
  if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "Docker non trovato. Installa Docker Desktop: https://www.docker.com/products/docker-desktop/" -ForegroundColor Red
    exit 1
  }
}

switch ($cmd.ToLower()) {
  "up" {
    Assert-Docker
    Write-Host "Avvio della rete di lab (la prima volta scarica le immagini, puo' richiedere qualche minuto)..." -ForegroundColor Cyan
    docker compose up -d --build
    if ($LASTEXITCODE -eq 0) {
      Write-Host "`nLab attivo. Target web dal browser: http://localhost:8081 (DVWA), :8082 (Juice), :8083 (Mutillidae)" -ForegroundColor Green
      Write-Host "Shell attaccante:  .\lab.ps1 attack" -ForegroundColor Green
    }
  }
  "full" {
    Assert-Docker
    Write-Host "Avvio del lab COMPLETO (incl. SNMP, DNS/AXFR, Log4Shell, OpenVAS). OpenVAS scarica i feed: lungo." -ForegroundColor Cyan
    docker compose --profile full up -d --build
    if ($LASTEXITCODE -eq 0) { Write-Host "`nLab completo attivo. Shell: .\lab.ps1 attack" -ForegroundColor Green }
  }
  "openvas" {
    Assert-Docker
    Write-Host "Avvio OpenVAS (PESANTE: ~2.4 GB + sync feed). UI: https://localhost:9392 (admin/admin)." -ForegroundColor Yellow
    docker compose --profile scan up -d openvas
  }
  "cloud" { Assert-Docker; docker compose --profile cloud up -d --build attacker localstack }
  "ad"    { Assert-Docker; Write-Host "Avvio AD DC Samba (il primo avvio provisiona il dominio, ~1 min)." -ForegroundColor Yellow; docker compose --profile ad up -d --build attacker samba-dc }
  "attack" { Assert-Docker; docker exec -it ceh-attacker bash }
  "status" { Assert-Docker; docker compose ps }
  "down"   { Assert-Docker; docker compose --profile full --profile scan --profile cloud --profile ad down }
  "app"    { Start-Process (Join-Path $PSScriptRoot "ceh-trainer.html") }
  "gui"    { Start-Process powershell -ArgumentList "-NoProfile","-ExecutionPolicy","Bypass","-STA","-File",(Join-Path $PSScriptRoot "lab-gui.ps1") }
  default  {
    Write-Host "Uso: .\lab.ps1 up | full | cloud | ad | openvas | attack | status | down | app | gui" -ForegroundColor Yellow
  }
}
