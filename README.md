# SQL from Zero to Production

Code for the Behind the Tap course. Three systems, each with a SQL Server database, a .NET API and a React app, taken from an empty folder to Azure.

| Folder | System | Status |
|---|---|---|
| `clinicdesk` | Clinic appointments | Database, API and web app |
| `ledgerline` | Bank ledger | Database, API, web app, release and restore |
| `parceltrail` | Courier tracking | One million parcels, indexes, reports, live changes, API and web app |

## Run it

1. Install Docker Desktop. On Apple Silicon, turn on Rosetta emulation in its settings.
2. Copy `.env.example` to `.env` and set two different strong passwords.
3. Start SQL Server: `docker compose up -d`
4. Run every script and the checks: `./clinicdesk/run-all.sh`

To run the scripts yourself, connect to `localhost,14335` as `sa` (for example with the SQL Server extension in VS Code) and open the files in `clinicdesk/sql` in number order.

## Run the app

You also need the .NET 10 SDK and Node 24. Run the scripts above first, then:

```bash
./clinicdesk/run-app.sh
```

If you ran the scripts before setting `CLINIC_APP_PASSWORD`, set it now and run only the last script:

```bash
set -a; . ./.env; set +a
docker exec -i -e SQLCMDPASSWORD="$MSSQL_SA_PASSWORD" sql-course /opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -b -v AppPassword="$CLINIC_APP_PASSWORD" < clinicdesk/sql/10-app-login.sql
```

Open http://localhost:5080 and choose 5 January 2027. To run the API tests: `./clinicdesk/run-app.sh test`

Some inserts in `04-try-double-booking.sql` and `08-cancellations.sql` are meant to fail. That's the lesson.

Each system has a database diagram in its `docs` folder.

## LedgerLine, the bank (from Episode 9)

1. Add `LEDGER_APP_PASSWORD` to your `.env`, as in `.env.example`.
2. Create the database and run the checks: `./ledgerline/run-all.sh`. It starts from an empty database every time.
3. Start the app on http://localhost:5081: `./ledgerline/run-app.sh`. For the tests, add `test`.
4. Release a change, trying it on a copy first: `./ledgerline/release.sh ledgerline/releases/001-add-category.sql`

The two-window demos from Episode 10 are in `ledgerline/demos`, and the restore from Episode 14 is in `ledgerline/restore`. The app's sign-in is a demo: you choose a customer from a list. Don't use it for real accounts.

All people and data here are fictional.

## ParcelTrail, the courier (from Episode 15)

1. Add `PARCEL_APP_PASSWORD` to your `.env`, as in `.env.example`.
2. Create the data and run everything: `./parceltrail/run-all.sh`. It makes one million parcels and four million scans, so give it a few minutes and about 2 GB of disk space.
3. Start the app on http://localhost:5082: `./parceltrail/run-app.sh`. Try `PT4819514896`, a parcel that waited too long. For the tests, add `test`.

For Episode 20, run `parceltrail/demos/app-is-running.sql` in one window and the change in another. The staff page in the app has no sign-in, because this is a demo. Page counts should match the videos closely. Times depend on your computer.
