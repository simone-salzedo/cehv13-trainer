# CEHv13 Trainer — Handover

Ambiente di preparazione all'esame **CEHv13 (AI)**: app di quiz + laboratori eseguibili davvero
su container/VM nella propria macchina. Tutto in `C:\CEHv13`.

Data ultimo aggiornamento: 2026-11-25.

---

## 1. Cosa c'è (file principali)

| File | Cosa fa |
|------|---------|
| `ceh-trainer.html` | App di studio offline (doppio clic). 1019 quiz + 73 schede-lab. |
| `labs.json` | Catalogo dei 73 lab (generato dall'app) con i container necessari a ciascuno. Lo legge la GUI. |
| `CEH-Lab.bat` → `lab-gui.ps1` | **GUI** (PowerShell/WinForms) per avviare/gestire i lab. |
| `lab.ps1` | Launcher da riga di comando (up / full / openvas / attack / status / down / app / gui). |
| `docker-compose.yml` | Rete isolata `cehlab`: Kali attaccante + target vulnerabili. |
| `Dockerfile.attacker` | Immagine Kali con i tool (nmap, sqlmap, hydra, metasploit, impacket, responder…). |
| `Vagrantfile` | Alternativa con VM vere (Kali + Metasploitable3). |
| `lab-setup.md` | Guida di setup completa + mappa modulo→ambiente. |
| `dns/` | Config bind9 per il lab DNS zone transfer (AXFR). |
| `%USERPROFILE%\.wslconfig` | Tetto RAM di WSL2 a 6 GB (si applica al prossimo `wsl --shutdown`/riavvio). |

---

## 2. Come si usa (rapido)

### Quiz
Doppio clic su `ceh-trainer.html` → **Drill** (allenamento a ciclo) o **Esame** (125 domande, soglia ~70%).

### Laboratori (GUI)
1. Doppio clic su **`CEH-Lab.bat`**.
2. **Avvia Docker** (se spento) → attendi ~1 min → **Aggiorna stato**.
3. Scegli **Modulo** → **Lab**. La scheda mostra obiettivo, cosa parte e i comandi.
4. **Prepara e avvia questo lab** (avvia solo i container necessari) → **Apri shell Kali** → incolla i comandi.
5. **Ferma lab** per spegnere tutto.

### Laboratori (riga di comando)
```powershell
.\lab.ps1 up        # base: Kali + Metasploitable + DVWA/Mutillidae/Juice
.\lab.ps1 full      # aggiunge SNMP, DNS/AXFR, Log4Shell
.\lab.ps1 openvas   # avvia OpenVAS a parte (pesante, sync feed lungo)
.\lab.ps1 attack    # shell nel Kali
.\lab.ps1 down      # ferma tutto
```
Dal Kali i target si chiamano per nome: `metasploitable`, `dvwa`, `mutillidae`, `juice:3000`,
`snmptarget`, `dns`, `log4shell:8080`.

---

## 3. Stato verificato (eseguito davvero, output reale)

- **Scanning**: nmap host discovery, SYN+versioni, OS via NSE, evasione → ✅
- **Enumeration**: SMB/condivisioni, SMTP, **SNMP** (snmptarget), **NFS**, **DNS zone transfer** (AXFR cehlab.local) → ✅
- **Web server**: footprint, **FTP brute-force** (trovata msfadmin:msfadmin), **Log4Shell** (callback JNDI) → ✅
- **Web/SQLi**: nikto su DVWA, **SQLi login bypass su Juice Shop** (token admin) → ✅
- **Metasploit**: modulo smb_version su Metasploitable → ✅
- **Trivy**, **Crypto OpenSSL** (hash, RSA, cert self-signed) → ✅
- **OpenVAS**: container healthy; la scansione è disponibile dopo il sync dei feed (lungo) → ⏳

Verifica app: 1019 domande (tutte uniche), 73 lab, 0 malformate, nessun `</script>` spurio, 0 mojibake.

---

## 4. Cosa NON gira in container (per natura) e serve lato utente

Resi "pronti all'uso" ma da eseguire sulla propria macchina/account:
- **System Hacking / Active Directory** (AS-REP, Kerberoast, spraying) → VM Windows + **GOAD** (`github.com/Orange-Cyberdefense/GOAD`) o `vagrant up`.
- **Malware** (njRAT, JPS, analisi) → VM Windows **isolata** con snapshot.
- **Wireless** (WPA2) → adattatore Wi-Fi USB monitor+injection (hardware).
- **Mobile** (ADB, AndroRAT) → emulatore **Android Studio AVD**.
- **Cloud** (S3, IAM, Azure) → **proprio account** free-tier AWS/Azure.
- **Tool solo-GUI** (OWASP ZAP, Burp, Caido/Hetty, SmartScanner, N-Stalker, AD Explorer) e **ShellGPT/ChatGPT** (serve API key).

Questi lab nella GUI sono etichettati **[manuale]** e spiegano cosa serve.

---

## 5. Note / gestione risorse

- `Vmmem` (VM di WSL2) tende a gonfiarsi: il colpevole era **OpenVAS** (~2.4 GB). Ora OpenVAS è on-demand.
- Tetto RAM in `%USERPROFILE%\.wslconfig` (6 GB). Per applicarlo: `wsl --shutdown` poi riavvia Docker Desktop.
- I target sono **intenzionalmente vulnerabili**: usare SOLO in rete isolata, mai esporli su Internet.
- Sicurezza lab: snapshot prima di ogni sessione; malware solo in VM senza rete.

---

## 6. Possibili passi successivi (non fatti)

- Aggiungere il lab **Active Directory** reale (GOAD) e documentarne l'avvio one-command.
- Aggiungere **OWASP ZAP in modalità headless** (zap daemon/API) per i lab ZAP senza GUI.
- Aggiungere **Metasploitable3 Windows** per i lab Windows/servizi senza GOAD completo.
- Tradurre/accentare anche i testi UI residui dell'app, se desiderato.
- Eventuale ribilanciamento della banca quiz (meno domande sui tool, più scenario).

---

## 7. Come rigenerare `labs.json` (se si modifica l'app)

Il catalogo GUI deriva dai lab dentro `ceh-trainer.html`. Dopo aver modificato i lab nell'app,
rigenerare `labs.json` con lo script Node usato in origine (estrae l'array `LABS`, calcola i
servizi Docker per lab). In mancanza dello script, i campi necessari per ogni lab sono:
`id, mod, title, obj, auto, tools, target, setup, ai, services[], profiles[], steps[{t,cmd,out}]`.
