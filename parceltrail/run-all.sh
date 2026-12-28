#!/bin/bash
# Creates a fresh ParcelTrail database inside the sql-course container, then runs the checks.
# Needs MSSQL_SA_PASSWORD from .env. It makes four million rows, so give it a few minutes. PARCEL_APP_PASSWORD is needed too.
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -f .env ]; then set -a; . ./.env; set +a; fi
export SQLCMDPASSWORD="${MSSQL_SA_PASSWORD:?copy .env.example to .env and set a password}"
case "$SQLCMDPASSWORD" in "<"*) echo "Open .env and replace the example password with your own."; exit 1;; esac
APP="${PARCEL_APP_PASSWORD:-<}"; case "$APP" in "<"*) echo "Set PARCEL_APP_PASSWORD in .env first, as in .env.example."; exit 1;; esac
sql() { docker exec -i -e SQLCMDPASSWORD sql-course /opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -W -I "$@"; }

echo "Waiting for SQL Server..."
for i in $(seq 1 60); do sql -b -Q "SELECT 1" >/dev/null 2>&1 && break; [ "$i" = 60 ] && { echo "SQL Server didn't start."; exit 1; }; sleep 2; done

for f in parceltrail/sql/*.sql; do
  echo; echo "=== $(basename "$f")"
  case "$f" in
    *08-*) sql -b -v AppPassword="$APP" < "$f" ;;
    *)     sql -b < "$f" ;;            # any error stops here
  esac
done
echo; echo "=== checks"; sql -b < parceltrail/tests/check.sql
