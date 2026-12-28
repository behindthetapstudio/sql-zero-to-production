#!/bin/bash
# Runs every ClinicDesk script, in order, inside the sql-course container, then the checks.
# Needs MSSQL_SA_PASSWORD from .env. CLINIC_APP_PASSWORD is needed from Episode 6.
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -f .env ]; then set -a; . ./.env; set +a; fi
export SQLCMDPASSWORD="${MSSQL_SA_PASSWORD:?copy .env.example to .env and set a password}"
case "$SQLCMDPASSWORD" in "<"*) echo "Open .env and replace the example password with your own."; exit 1;; esac
APP="${CLINIC_APP_PASSWORD:-}"; case "$APP" in "<"*) APP="";; esac
sql() { docker exec -i -e SQLCMDPASSWORD sql-course /opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -W -I "$@"; }

echo "Waiting for SQL Server..."
for i in $(seq 1 60); do sql -b -Q "SELECT 1" >/dev/null 2>&1 && break; [ "$i" = 60 ] && { echo "SQL Server didn't start."; exit 1; }; sleep 2; done

for f in clinicdesk/sql/*.sql; do
  echo; echo "=== $(basename "$f")"
  case "$f" in
    *04-*|*08-*) sql < "$f" ;;     # these two files contain inserts that are meant to fail
    *10-*)       if [ -n "$APP" ]; then sql -b -v AppPassword="$APP" < "$f"
                 else echo "Skipped for now. Set CLINIC_APP_PASSWORD in .env when you reach Episode 6."; fi ;;
    *)           sql -b < "$f" ;;       # any error stops here
  esac
done
echo; echo "=== checks"; sql -b < clinicdesk/tests/check.sql
