# SQL from Zero to Production

Code for the Behind the Tap course. Three systems, each with a SQL Server database, a .NET API and a React app, taken from an empty folder to Azure.

| Folder | System | Status |
|---|---|---|
| `clinicdesk` | Clinic appointments | Database, API and web app |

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

The database diagram is in `clinicdesk/docs`.

All people and data here are fictional.
