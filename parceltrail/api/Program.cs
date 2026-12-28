using System.Data;
using Dapper;
using Microsoft.Data.SqlClient;

var builder = WebApplication.CreateBuilder(args);

var connectionString = builder.Configuration.GetConnectionString("ParcelTrail")
    ?? throw new InvalidOperationException("Set ConnectionStrings__ParcelTrail. The README shows how.");

builder.Services.AddScoped<IDbConnection>(_ => new SqlConnection(connectionString));
builder.Services.AddProblemDetails();

var app = builder.Build();
app.UseExceptionHandler();
app.UseDefaultFiles();
app.UseStaticFiles();

// TrackingNo is char(12) in the database, so we send it as exactly that, and SQL Server can use the index
static DynamicParameters Tracking(string trackingNo)
{
    var parameters = new DynamicParameters();
    parameters.Add("TrackingNo", trackingNo, DbType.AnsiStringFixedLength, size: 12);
    return parameters;
}

// For everybody who has a tracking number. It doesn't say who the parcel is for.
app.MapGet("/api/track/{trackingNo:length(12)}", async (string trackingNo, IDbConnection db) =>
{
    using var answers = await db.QueryMultipleAsync("dbo.TrackParcel", Tracking(trackingNo), commandType: CommandType.StoredProcedure);
    var parcel = await answers.ReadSingleOrDefaultAsync<Parcel>();
    if (parcel is null) return Results.Problem("There's no parcel with that number.", statusCode: 404);
    return Results.Ok(new { parcel, scans = await answers.ReadAsync<Scan>() });
});

// For the depots. DEMO ONLY: in a real company, everything below needs a staff sign-in.
app.MapGet("/api/depots", async (IDbConnection db) =>
    await db.QueryAsync<Depot>("SELECT DepotId, City FROM dbo.Depots ORDER BY City;"));

app.MapGet("/api/depots/{id:int}", async (int id, IDbConnection db) =>
{
    var summary = await db.QuerySingleAsync<Summary>("dbo.DepotSummary", new { DepotId = id }, commandType: CommandType.StoredProcedure);
    var waiting = await db.QueryAsync<Waiting>("dbo.LongestWaiting", new { DepotId = id }, commandType: CommandType.StoredProcedure);
    return new { summary, waiting };
});

string[] events = ["Collected", "Sorted", "OutForDelivery", "Delivered"];

app.MapPost("/api/scans", async (NewScan scan, IDbConnection db) =>
{
    if (scan.TrackingNo?.Length != 12 || !events.Contains(scan.Event))
        return Results.Problem("Check the tracking number and the event.", statusCode: 400);

    var parameters = Tracking(scan.TrackingNo);
    parameters.Add("DepotId", scan.DepotId);
    parameters.Add("Event", scan.Event, DbType.AnsiString, size: 16);
    try
    {
        await db.ExecuteAsync("dbo.RecordScan", parameters, commandType: CommandType.StoredProcedure);
        return Results.NoContent();
    }
    catch (SqlException e) when (e.Number is 50001 or 50002)
    {
        return Results.Problem(e.Message, statusCode: e.Number == 50001 ? 404 : 409);
    }
    catch (SqlException e) when (e.Number == 547)
    {
        return Results.Problem("There's no depot with that number.", statusCode: 400);
    }
});

app.MapFallbackToFile("index.html");
app.Run();

record Parcel(string TrackingNo, string Status, string ToCity, DateTime CreatedAt);
record Scan(DateTime ScannedAt, string City, string Event, int? HoursSinceLastScan);
record Depot(int DepotId, string City);
record Summary(int Parcels, int OnTheWay, DateTime? NewestParcel);
record Waiting(string TrackingNo, string Recipient, string LastSeenIn, DateTime LastScan);
record NewScan(string? TrackingNo, int DepotId, string Event);

public partial class Program;
