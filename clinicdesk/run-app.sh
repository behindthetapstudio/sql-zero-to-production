#!/bin/bash
# Builds the web app and starts the API, which serves it on http://localhost:5080
#   ./clinicdesk/run-app.sh        start the app
#   ./clinicdesk/run-app.sh test   run the API tests instead
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -f .env ]; then set -a; . ./.env; set +a; fi
case "${CLINIC_APP_PASSWORD:-<}" in "<"*) echo "Set CLINIC_APP_PASSWORD in .env, then run clinicdesk/sql/10-app-login.sql. The README shows how."; exit 1;; esac
export ConnectionStrings__ClinicDesk="Server=${CLINIC_DB_SERVER:-localhost,14335};Database=ClinicDesk;User ID=clinicdesk_app;Password=$CLINIC_APP_PASSWORD;TrustServerCertificate=True"
if [ "${1:-}" = test ]; then exec dotnet test clinicdesk/tests/Api.Tests; fi
(cd clinicdesk/web && npm ci && npm run build)
exec dotnet run --project clinicdesk/api --launch-profile api
