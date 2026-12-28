#!/bin/bash
# Builds the web app and starts the API, which serves it on http://localhost:5082
#   ./parceltrail/run-app.sh        start the app
#   ./parceltrail/run-app.sh test   run the API tests instead
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -f .env ]; then set -a; . ./.env; set +a; fi
case "${PARCEL_APP_PASSWORD:-<}" in "<"*) echo "Set PARCEL_APP_PASSWORD in .env, then run ./parceltrail/run-all.sh again."; exit 1;; esac
export ConnectionStrings__ParcelTrail="Server=${PARCEL_DB_SERVER:-localhost,14335};Database=ParcelTrail;User ID=parceltrail_app;Password=$PARCEL_APP_PASSWORD;TrustServerCertificate=True"
if [ "${1:-}" = test ]; then exec dotnet test parceltrail/tests/Api.Tests; fi
(cd parceltrail/web && npm ci && npm run build)
exec dotnet run --project parceltrail/api --launch-profile api
