#!/bin/bash
# Crea (una volta) gli account AD vulnerabili per i lab CEH.
set +e
SAM=/usr/local/samba/private/sam.ldb

if ! samba-tool user list 2>/dev/null | grep -q svc_backup; then
  echo "[*] Creo account vulnerabili..."
  samba-tool user create svc_backup 'Summer2024!'
  samba-tool user create svc_mssql  'P@ssw0rd1'
  samba-tool user create jdoe       'Welcome1'

  # svc_backup: AS-REP roastable (NORMAL_ACCOUNT|DONT_EXPIRE|DONT_REQ_PREAUTH = 4260352)
  cat > /tmp/preauth.ldif <<'EOF'
dn: CN=svc_backup,CN=Users,DC=cehlab,DC=local
changetype: modify
replace: userAccountControl
userAccountControl: 4260352
EOF
  ldbmodify -H "$SAM" /tmp/preauth.ldif

  # svc_mssql: SPN per Kerberoasting
  samba-tool spn add MSSQLSvc/dc.cehlab.local:1433 svc_mssql
  echo "[*] Account vulnerabili pronti."
fi
