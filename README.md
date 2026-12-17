# CEHv13 Trainer

Suite di preparazione all'esame **CEH v13 (AI)**: una web-app di **quiz** (offline) e un **home-lab** di laboratori che girano davvero in container Docker (più opzione VM).

> ⚠️ Solo a scopo **didattico**, in **rete isolata**. I target sono intenzionalmente vulnerabili: non esporli su Internet e attacca solo le macchine del lab o risorse di test tue.

---

## 📝 Voglio solo i quiz

Il quiz è un **unico file autosufficiente**, senza installazione.

- **Scarica solo** [`ceh-trainer.html`](ceh-trainer.html) (su GitHub: tasto *Download raw file*), oppure prendilo dalla [Release](../../releases/latest).
- **Doppio clic** sul file → si apre nel browser.

Contiene: **1103 domande** su 29 aree, modalità **Drill** (allenamento a ciclo) ed **Esame** (125 domande, soglia ~70%), spiegazioni in italiano. Nessun server, nessuna connessione richiesta.

---

## 📱 App Android (quiz + flashcard, offline)

App nativa da **installare sul telefono** per studiare ovunque.

- Scarica **`CEHv13-Study.apk`** dalla [Release](../../releases/latest) → aprilo sul telefono → consenti *"installa da origini sconosciute"*.
- Contiene: **Quiz** (1103 domande + Esame 125), **Flashcard** (387 carte con ripetizione dilazionata tipo Leitner), **Studio** per categoria, **Progressi** con streak. Tutto **offline**.
- Sorgente in `android-app/` (progetto Gradle + WebView). È anche una **PWA** installabile dal browser.

---

## 🧪 Voglio anche i laboratori

### Requisiti
- Windows 10/11 + **Docker Desktop** (WSL2)
- PowerShell (incluso in Windows)
- (opzionale) VirtualBox + Vagrant per la via con VM complete

### Avvio rapido
```powershell
git clone https://github.com/<utente>/cehv13-trainer.git
cd cehv13-trainer
.\CEH-Lab.bat        # apre la GUI: scegli Modulo -> Lab -> "Prepara e avvia"
```
Oppure da riga di comando:
```powershell
.\lab.ps1 up         # Kali attaccante + target base (scanning/enum/web/sqli)
.\lab.ps1 full       # + SNMP, DNS/AXFR, Log4Shell
.\lab.ps1 cloud      # + LocalStack (finto AWS: lab S3/IAM)
.\lab.ps1 ad         # + Samba Domain Controller (lab Active Directory)
.\lab.ps1 attack     # shell nel Kali (target per nome: metasploitable, dvwa, mutillidae, juice, dc...)
.\lab.ps1 down       # ferma tutto
```

**32 laboratori su 73 partono in un clic** (scanning, enumeration, web, SQLi, sniffing, evasion, IoT/CAN, cloud, Active Directory, crypto...). Gli altri richiedono risorse non containerizzabili (hardware Wi-Fi, account cloud reale, emulatore Android, tool solo-GUI/malware Windows): per quelli la GUI apre la risorsa necessaria e mostra i passi.

---

## 📂 Struttura

| File / cartella | A cosa serve |
|---|---|
| `ceh-trainer.html` | **La web-app dei quiz** (standalone). |
| `labs.json` | Catalogo dei 73 lab (generato dall'app); lo legge la GUI. |
| `CEH-Lab.bat` / `lab-gui.ps1` | GUI del lab (Windows). |
| `lab.ps1` | Launcher da riga di comando. |
| `docker-compose.yml` | Rete isolata `cehlab` + target vulnerabili. |
| `Dockerfile.attacker` | Immagine Kali con i tool. |
| `Vagrantfile` | Variante con VM complete (Kali + Metasploitable3). |
| `cloud/`, `dns/`, `samba/` | Provisioning di LocalStack, DNS (AXFR), AD Samba. |
| `lab-setup.md` | Guida di setup completa. |
| `HANDOVER.md` | Stato del progetto e dettagli tecnici. |

---

## Licenza
Uso personale/didattico. Nessuna domanda d'esame reale è inclusa (contenuti originali allineati ai domini CEH v13).
