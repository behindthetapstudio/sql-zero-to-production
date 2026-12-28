#!/bin/bash
# Releases one change:  ./ledgerline/release.sh ledgerline/releases/001-add-category.sql
# It backs up the real database, tries the change on a copy, and asks before it touches the real one.
set -Eeuo pipefail
cd "$(dirname "$0")/.."
set -a; . ./.env; set +a
export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"
sql() { docker exec -i -e SQLCMDPASSWORD sql-course /opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -W -I -b "$@"; }
change="$1"; backup=/var/opt/mssql/data/LedgerLine-before-$(date +%Y%m%d-%H%M%S).bak
trap 'echo; echo "Stopped. The real database was not changed."' ERR

echo "1. Back up the real database"
sql -Q "BACKUP DATABASE LedgerLine TO DISK = '$backup' WITH CHECKSUM, STATS = 100;" </dev/null | tail -1

echo "2. Restore it as a copy: LedgerLine_Staging"
sql -Q "RESTORE DATABASE LedgerLine_Staging FROM DISK = '$backup' WITH REPLACE, CHECKSUM,
        MOVE 'LedgerLine' TO '/var/opt/mssql/data/LedgerLine_Staging.mdf',
        MOVE 'LedgerLine_log' TO '/var/opt/mssql/data/LedgerLine_Staging.ldf';" </dev/null | tail -1

echo "3. Try the change on the copy, and run the checks"
sql -v Database=LedgerLine_Staging < "$change"
sed 's/^USE LedgerLine;/USE LedgerLine_Staging;/' ledgerline/tests/check.sql | sql

trap - ERR
read -r -p "4. It works on the copy. Release to the real database? Type yes: " answer
[ "$answer" = yes ] || { echo "Stopped. The real database was not changed."; exit 1; }

sql -v Database=LedgerLine < "$change"
sql < ledgerline/tests/check.sql
echo "Released. Backup kept at $backup"
