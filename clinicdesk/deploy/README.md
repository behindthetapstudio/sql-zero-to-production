# Put ClinicDesk on Azure

Run these in [Azure Cloud Shell](https://shell.azure.com) (Bash), from an empty session. They use the free database offer and the free web app plan. **Do the last step when you finish**, so nothing is left running.

## 1. Get the code and choose names

```bash
git clone -q https://github.com/behindthetapstudio/sql-zero-to-production.git && cd sql-zero-to-production
RG=clinicdesk-rg; LOC=centralindia; NAME=clinicdesk-$RANDOM$RANDOM
```

If a region is full, delete the group and try another one, such as `southeastasia`.

## 2. The database

```bash
az group create -n $RG -l $LOC -o table

ME=$(az ad signed-in-user show --query id -o tsv)
az sql server create -n $NAME -g $RG -l $LOC --enable-ad-only-auth --external-admin-principal-type User \
  --external-admin-name clinic-admin --external-admin-sid $ME --query state

az sql db create -n ClinicDesk -s $NAME -g $RG -e GeneralPurpose -f Gen5 -c 2 --compute-model Serverless \
  --use-free-limit --free-limit-exhaustion-behavior AutoPause --backup-storage-redundancy Local \
  --query '{status:status, free:useFreeLimit, atLimit:freeLimitExhaustionBehavior}'
```

## 3. The tables

The firewall opens for this session's address only.

```bash
IP=$(curl -s https://api.ipify.org)
az sql server firewall-rule create -g $RG -s $NAME -n my-shell --start-ip-address $IP --end-ip-address $IP --query name

curl -sL https://github.com/microsoft/go-sqlcmd/releases/latest/download/sqlcmd-linux-amd64.tar.bz2 | tar xj sqlcmd
sql() { ./sqlcmd -S $NAME.database.windows.net -d ClinicDesk --authentication-method ActiveDirectoryAzCli "$@"; }

for f in clinicdesk/sql/0[2-9]*.sql; do echo "== $f"; sql -i $f; done
sql -i clinicdesk/tests/check.sql
```

## 4. The web app

```bash
az appservice plan create -n clinicdesk-plan -g $RG -l $LOC --sku F1 --is-linux --query sku.tier
az webapp create -n $NAME -g $RG -p clinicdesk-plan --runtime DOTNETCORE:10.0 --assign-identity '[system]' --https-only true --query state
az webapp config connection-string set -n $NAME -g $RG -t SQLAzure -o none --settings \
  ClinicDesk="Server=$NAME.database.windows.net;Database=ClinicDesk;Authentication=Active Directory Default;Connect Timeout=60"

az sql server firewall-rule create -g $RG -s $NAME -n azure-services --start-ip-address 0.0.0.0 --end-ip-address 0.0.0.0 --query name
sql -v AppName=$NAME -i clinicdesk/deploy/app-user.sql
```

## 5. Publish

```bash
(cd clinicdesk/web && npm ci --silent && npm run build)
dotnet publish clinicdesk/api -c Release -o out && (cd out && zip -qr ../app.zip .)
az webapp deploy -n $NAME -g $RG --src-path app.zip --type zip --query status
echo https://$(az webapp show -n $NAME -g $RG --query defaultHostName -o tsv)
```

The free database sleeps when nobody uses it, so the first page after a quiet hour can take a minute.

## 6. Delete everything

```bash
az group delete -n $RG --yes
az group exists -n $RG      # false means nothing is left
```
