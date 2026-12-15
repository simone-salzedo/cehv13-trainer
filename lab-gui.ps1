#requires -Version 5
# CEHv13 Lab Manager - scegli un lab, parte ciò che serve e vedi come usarlo.
# Lancio: doppio clic su CEH-Lab.bat
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$root = $PSScriptRoot
if (-not $root) { $root = Split-Path -Parent $MyInvocation.MyCommand.Path }

$labsPath = Join-Path $root 'labs.json'
if (-not (Test-Path $labsPath)) {
  [System.Windows.Forms.MessageBox]::Show("labs.json non trovato accanto all'app.") | Out-Null
  return
}
$LABS = Get-Content $labsPath -Raw | ConvertFrom-Json
$MODS = $LABS | ForEach-Object { $_.mod } | Select-Object -Unique

# --- Palette ---
$cBg    = [System.Drawing.Color]::FromArgb(13,17,23)
$cPanel = [System.Drawing.Color]::FromArgb(22,27,34)
$cCard  = [System.Drawing.Color]::FromArgb(28,35,48)
$cBord  = [System.Drawing.Color]::FromArgb(48,54,61)
$cText  = [System.Drawing.Color]::FromArgb(230,237,243)
$cMute  = [System.Drawing.Color]::FromArgb(139,148,158)
$cAcc   = [System.Drawing.Color]::FromArgb(47,129,247)
$cOk    = [System.Drawing.Color]::FromArgb(63,185,80)
$cBad   = [System.Drawing.Color]::FromArgb(248,81,73)
$cWarn  = [System.Drawing.Color]::FromArgb(210,153,34)

function Test-Docker {
  if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { return $false }
  docker info *> $null
  return ($LASTEXITCODE -eq 0)
}

# --- Finestra ---
$form = New-Object System.Windows.Forms.Form
$form.Text = "CEHv13 Lab Manager"
$form.Size = New-Object System.Drawing.Size(780, 680)
$form.MinimumSize = New-Object System.Drawing.Size(620, 520)
$form.StartPosition = "CenterScreen"
$form.BackColor = $cBg
$form.ForeColor = $cText
$form.Font = New-Object System.Drawing.Font("Segoe UI", 9.5)

# --- Header ---
$header = New-Object System.Windows.Forms.Panel
$header.Dock = "Top"; $header.Height = 60; $header.BackColor = $cPanel
$form.Controls.Add($header)

$title = New-Object System.Windows.Forms.Label
$title.Text = "CEHv13 Lab Manager"
$title.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)
$title.ForeColor = $cText
$title.Location = New-Object System.Drawing.Point(18, 14); $title.AutoSize = $true
$header.Controls.Add($title)

$status = New-Object System.Windows.Forms.Label
$status.Text = "Stato: —"
$status.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$status.ForeColor = $cMute
$status.AutoSize = $true
$status.Anchor = "Top,Right"
$status.Location = New-Object System.Drawing.Point(380, 22)
$header.Controls.Add($status)
$header.Add_Resize({ $status.Left = $header.Width - $status.Width - 18 })

function Style-Btn($b, $primary) {
  $b.FlatStyle = "Flat"; $b.ForeColor = $cText
  $b.FlatAppearance.BorderColor = $cBord
  $b.FlatAppearance.BorderSize = 1
  $b.Cursor = "Hand"
  $b.Height = 32
  if ($primary) {
    $b.BackColor = $cAcc; $b.ForeColor = [System.Drawing.Color]::White
    $b.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
    $b.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(56,139,253)
  } else {
    $b.BackColor = $cCard
    $b.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(40,48,64)
  }
}
function New-Btn($text, $x, $y, $w, $primary) {
  $b = New-Object System.Windows.Forms.Button
  $b.Text = $text; $b.Location = New-Object System.Drawing.Point($x, $y)
  $b.Size = New-Object System.Drawing.Size($w, 32)
  Style-Btn $b $primary
  $form.Controls.Add($b); return $b
}
function New-Lbl($text, $x, $y, $muted) {
  $l = New-Object System.Windows.Forms.Label
  $l.Text = $text; $l.Location = New-Object System.Drawing.Point($x, $y); $l.AutoSize = $true
  if ($muted) { $l.ForeColor = $cMute }
  $form.Controls.Add($l); return $l
}

# --- Toolbar ---
$btnDocker = New-Btn "Avvia Docker"    18  74 140 $false
$btnStop   = New-Btn "Ferma lab"       166 74 120 $false
$btnApp    = New-Btn "App quiz"        294 74 120 $false
$btnStatus = New-Btn "Aggiorna stato"  422 74 150 $false

# --- Selettori ---
New-Lbl "Modulo" 18 122 $true | Out-Null
$cmbMod = New-Object System.Windows.Forms.ComboBox
$cmbMod.DropDownStyle = "DropDownList"; $cmbMod.FlatStyle = "Flat"
$cmbMod.BackColor = $cCard; $cmbMod.ForeColor = $cText
$cmbMod.Location = New-Object System.Drawing.Point(18, 142)
$cmbMod.Size = New-Object System.Drawing.Size(340, 26)
$form.Controls.Add($cmbMod)

$lblLab = New-Lbl "Laboratorio" 18 176 $true
$cmbLab = New-Object System.Windows.Forms.ComboBox
$cmbLab.DropDownStyle = "DropDownList"; $cmbLab.FlatStyle = "Flat"
$cmbLab.BackColor = $cCard; $cmbLab.ForeColor = $cText
$cmbLab.Location = New-Object System.Drawing.Point(18, 196)
$cmbLab.Size = New-Object System.Drawing.Size(740, 26)
$cmbLab.Anchor = "Top,Left,Right"
$form.Controls.Add($cmbLab)

# --- Azioni lab ---
$btnPrep  = New-Btn "Prepara e avvia questo lab" 18 236 260 $true
$btnShell = New-Btn "Apri shell Kali"            286 236 180 $false
$btnShell.Enabled = $false

# --- Istruzioni ---
$info = New-Object System.Windows.Forms.RichTextBox
$info.Multiline = $true; $info.ReadOnly = $true; $info.BorderStyle = "FixedSingle"
$info.Location = New-Object System.Drawing.Point(18, 280)
$info.Size = New-Object System.Drawing.Size(740, 350)
$info.Anchor = "Top,Bottom,Left,Right"
$info.BackColor = [System.Drawing.Color]::FromArgb(10,12,16)
$info.ForeColor = [System.Drawing.Color]::FromArgb(215,222,230)
$info.Font = New-Object System.Drawing.Font("Consolas", 10)
$form.Controls.Add($info)

$script:curMods = @()
$script:curLab = $null

function Set-Info($txt) { $info.Text = $txt }

function Refresh-Status {
  if (-not (Test-Docker)) {
    $status.Text = "● Docker non in esecuzione — premi « Avvia Docker »"
    $status.ForeColor = $cBad
  } else {
    $ps = (docker compose -f (Join-Path $root 'docker-compose.yml') --profile full --profile scan ps --format "{{.Name}}" 2>$null)
    $n = (@($ps) | Where-Object { $_ }).Count
    $status.Text = "● Docker attivo — $n container in esecuzione"
    $status.ForeColor = $cOk
  }
  $status.Left = $header.Width - $status.Width - 18
}

function Show-Lab($lab) {
  $script:curLab = $lab
  $btnShell.Enabled = [bool]$lab.auto
  $btnPrep.Enabled = $true
  $sb = New-Object System.Text.StringBuilder
  $tipo = if ($lab.auto) { "container (eseguibile qui)" } else { "manuale (serve VM/HW/cloud)" }
  [void]$sb.AppendLine($lab.title)
  [void]$sb.AppendLine("Modulo: $($lab.mod)    Tipo: $tipo")
  [void]$sb.AppendLine("")
  [void]$sb.AppendLine("Obiettivo : $($lab.obj)")
  [void]$sb.AppendLine("Target    : $($lab.target)")
  [void]$sb.AppendLine("Strumenti : $((@($lab.tools)) -join ', ')")
  [void]$sb.AppendLine("------------------------------------------------------------")
  if ($lab.auto) {
    $svc = (@('attacker') + @($lab.services)) -join ', '
    [void]$sb.AppendLine("1) Premi « Prepara e avvia questo lab » — avvia: $svc")
    [void]$sb.AppendLine("2) Premi « Apri shell Kali » ed esegui questi comandi:")
    [void]$sb.AppendLine("")
    $i = 1
    foreach ($s in $lab.steps) {
      [void]$sb.AppendLine("  $i. $($s.t)")
      if ($s.cmd) { [void]$sb.AppendLine("     $ $($s.cmd)") }
      if ($s.out) { [void]$sb.AppendLine("     -> atteso: $($s.out)") }
      [void]$sb.AppendLine("")
      $i++
    }
    if ($lab.ai) { [void]$sb.AppendLine("Nota: ShellGPT richiede una API key (es. OPENAI_API_KEY) nel container.") }
  } else {
    [void]$sb.AppendLine("Questo lab NON parte in container.")
    [void]$sb.AppendLine("Serve: $($lab.setup)")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("Passi di riferimento:")
    [void]$sb.AppendLine("")
    $i = 1
    foreach ($s in $lab.steps) {
      [void]$sb.AppendLine("  $i. $($s.t)")
      if ($s.cmd) { [void]$sb.AppendLine("     $ $($s.cmd)") }
      [void]$sb.AppendLine("")
      $i++
    }
  }
  Set-Info $sb.ToString()
}

foreach ($m in $MODS) { [void]$cmbMod.Items.Add($m) }
$cmbMod.Add_SelectedIndexChanged({
  $cmbLab.Items.Clear()
  $script:curMods = @($LABS | Where-Object { $_.mod -eq $cmbMod.SelectedItem })
  foreach ($l in $script:curMods) {
    $tag = if ($l.auto) { "● container" } else { "○ manuale" }
    [void]$cmbLab.Items.Add("$($l.title)   —   $tag")
  }
  if ($cmbLab.Items.Count -gt 0) { $cmbLab.SelectedIndex = 0 }
})
$cmbLab.Add_SelectedIndexChanged({
  if ($cmbLab.SelectedIndex -ge 0 -and $cmbLab.SelectedIndex -lt $script:curMods.Count) {
    Show-Lab $script:curMods[$cmbLab.SelectedIndex]
  }
})

$btnPrep.Add_Click({
  $lab = $script:curLab
  if (-not $lab) { return }
  if (-not $lab.auto) {
    if ($lab.openUrl) { Start-Process $lab.openUrl }
    $status.Text = "● Lab manuale: segui i passi nel riquadro"
    $status.ForeColor = $cWarn
    $status.Left = $header.Width - $status.Width - 18
    $apri = if ($lab.openUrl) { "Ho aperto la risorsa necessaria nel browser.`n`n" } else { "" }
    [System.Windows.Forms.MessageBox]::Show("Questo lab non puo' partire del tutto da solo (serve hardware/account/VM).`n`nServe: $($lab.setup)`n`n$apri" + "I comandi passo-passo sono nel riquadro: eseguili nell'ambiente indicato.", "Lab manuale") | Out-Null
    return
  }
  if (-not (Test-Docker)) { [System.Windows.Forms.MessageBox]::Show("Docker non è pronto: premi « Avvia Docker ».") | Out-Null; return }
  $prof = ((@($lab.profiles) | Where-Object { $_ }) | ForEach-Object { "--profile $_" }) -join ' '
  $svc  = (@('attacker') + @($lab.services)) -join ' '
  $cmd  = "cd `"$root`"; docker compose $prof up -d --build $svc; Write-Host ''; Write-Host 'Lab pronto. Torna alla GUI e premi « Apri shell Kali ».' -ForegroundColor Green; pause"
  Start-Process powershell -ArgumentList "-NoExit","-NoProfile","-Command",$cmd
  $status.Text = "● Avvio in corso: $svc — attendi, poi « Apri shell Kali »"
  $status.ForeColor = $cWarn
  $status.Left = $header.Width - $status.Width - 18
})

$btnShell.Add_Click({
  if (-not (Test-Docker)) { [System.Windows.Forms.MessageBox]::Show("Docker non è pronto.") | Out-Null; return }
  Start-Process cmd -ArgumentList "/k","docker exec -it ceh-attacker bash"
})

$btnDocker.Add_Click({
  $dd = "C:\Program Files\Docker\Docker\Docker Desktop.exe"
  if (Test-Path $dd) { Start-Process $dd; $status.Text = "● Docker Desktop in avvio… attendi ~1 min, poi « Aggiorna stato »"; $status.ForeColor = $cWarn; $status.Left = $header.Width - $status.Width - 18 }
  else { [System.Windows.Forms.MessageBox]::Show("Docker Desktop non trovato.") | Out-Null }
})
$btnStop.Add_Click({
  $status.Text = "● Arresto del lab…"; $status.ForeColor = $cWarn
  docker compose -f (Join-Path $root 'docker-compose.yml') --profile full --profile scan --profile cloud --profile ad down 2>&1 | Out-Null
  Refresh-Status
})
$btnApp.Add_Click({ Start-Process (Join-Path $root "ceh-trainer.html") })
$btnStatus.Add_Click({ Refresh-Status })

Set-Info "Benvenuto.`r`n`r`n1. Scegli un Modulo e un Laboratorio dai menu in alto.`r`n2. Per i lab « container »: premi « Prepara e avvia », poi « Apri shell Kali » e incolla i comandi mostrati qui.`r`n3. Per i lab « manuale »: qui trovi cosa serve (VM Windows/AD, adattatore Wi-Fi, emulatore Android, account cloud, tool grafici).`r`n`r`nSe Docker non è in esecuzione, premi prima « Avvia Docker »."
if ($cmbMod.Items.Count -gt 0) { $cmbMod.SelectedIndex = 0 }
Refresh-Status
[void]$form.ShowDialog()
