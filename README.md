# SQL from Zero to Production

Code for the Behind the Tap course. Three systems, each with a SQL Server database, a .NET API and a React app, taken from an empty folder to Azure.

| Folder | System | Status |
|---|---|---|
| `clinicdesk` | Clinic appointments | Episodes 1 to 4 |

## Run it

1. Install Docker Desktop. On Apple Silicon, turn on Rosetta emulation in its settings.
2. Copy `.env.example` to `.env` and set a strong password.
3. Start SQL Server: `docker compose up -d`
4. Run every script and the checks: `./clinicdesk/run-all.sh`

To run the scripts yourself, connect to `localhost,14335` as `sa` (for example with the SQL Server extension in VS Code) and open the files in `clinicdesk/sql` in number order.

Some inserts in `04-try-double-booking.sql` and `08-cancellations.sql` are meant to fail. That's the lesson.

The database diagram is in `clinicdesk/docs`.

All people and data here are fictional.
