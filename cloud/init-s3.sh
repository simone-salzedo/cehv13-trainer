#!/bin/bash
# Provisioning automatico di LocalStack: bucket S3 esposto + utente IAM con policy mal configurata.
# Eseguito da LocalStack all'avvio (hook ready.d). Usa awslocal (incluso nell'immagine).
set +e

printf 'id,nome,ssn,stipendio\n1,Mario Rossi,123-45-6789,54000\n2,Lucia Bianchi,987-65-4321,61000\n' > /tmp/employees.csv
printf -- '-- backup DB di test\nCREATE TABLE users(id int, pass varchar);\n' > /tmp/db_backup.sql

# Bucket "esposto"
awslocal s3 mb s3://target-backups
awslocal s3 cp /tmp/employees.csv s3://target-backups/employees.csv
awslocal s3 cp /tmp/db_backup.sql s3://target-backups/db_backup.sql

# Utente IAM a basso privilegio ma con policy mal configurata (puo' modificare le proprie policy)
awslocal iam create-user --user-name lowpriv
awslocal iam put-user-policy --user-name lowpriv --policy-name self-manage --policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Action":["iam:PutUserPolicy","iam:ListUserPolicies","iam:ListAttachedUserPolicies","iam:GetUser"],"Resource":"*"}]}'
awslocal iam create-access-key --user-name lowpriv > /tmp/lowpriv-key.json 2>/dev/null

echo "LocalStack provisioning completato: bucket target-backups + utente lowpriv"
