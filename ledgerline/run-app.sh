#!/bin/bash
# Builds the web app and starts the API, which serves it on http://localhost:5081
#   ./ledgerline/run-app.sh        start the app
#   ./ledgerline/run-app.sh test   run the API tests instead
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -f .env ]; then set -a; . ./.env; set +a; fi
case "${LEDGER_APP_PASSWORD:-<}" in "<"*) echo "Set LEDGER_APP_PASSWORD in .env, then run ./ledgerline/run-all.sh again."; exit 1;; esac
export ConnectionStrings__LedgerLine="Server=${LEDGER_DB_SERVER:-localhost,14335};Database=LedgerLine;User ID=ledgerline_app;Password=$LEDGER_APP_PASSWORD;TrustServerCertificate=True"
if [ "${1:-}" = test ]; then exec dotnet test ledgerline/tests/Api.Tests; fi
(cd ledgerline/web && npm ci && npm run build)
exec dotnet run --project ledgerline/api --launch-profile api
