using System.Data;
using Dapper;
using Microsoft.Data.SqlClient;

var builder = WebApplication.CreateBuilder(args);

var connectionString = builder.Configuration.GetConnectionString("LedgerLine")
    ?? throw new InvalidOperationException("Set ConnectionStrings__LedgerLine. The README shows how.");

builder.Services.AddProblemDetails();

var app = builder.Build();
app.UseExceptionHandler();
app.UseDefaultFiles();
app.UseStaticFiles();

// DEMO ONLY: the screen says who the customer is, so that you can switch between them.
// A real bank gets this from a sign-in service, never from something the browser can change.
static int? DemoCustomer(HttpRequest request) =>
    int.TryParse(request.Headers["X-Demo-Customer"], out var id) ? id : null;

// Opens a connection and tells the database who is asking. From here on, it filters the rows by itself.
async Task<SqlConnection> OpenFor(int customerId)
{
    var db = new SqlConnection(connectionString);
    await db.OpenAsync();
    await db.ExecuteAsync("sp_set_session_context",
        new { key = "CustomerId", value = customerId, read_only = true }, commandType: CommandType.StoredProcedure);
    return db;
}

app.MapGet("/api/accounts", async (HttpRequest http) =>
{
    if (DemoCustomer(http) is not int customer) return Results.Unauthorized();
    await using var db = await OpenFor(customer);

    // No WHERE here. The security policy does it.
    return Results.Ok(await db.QueryAsync<Account>("""
        SELECT AccountId, AccountNo, Name, Balance
        FROM dbo.Accounts
        ORDER BY AccountId;
        """));
});

app.MapGet("/api/accounts/{id:int}/statement", async (int id, HttpRequest http) =>
{
    if (DemoCustomer(http) is not int customer) return Results.Unauthorized();
    await using var db = await OpenFor(customer);

    return Results.Ok(await db.QueryAsync<Line>("""
        SELECT TOP (50) EntryId, CreatedAt, Note, Amount, BalanceAfter
        FROM dbo.Statement
        WHERE AccountId = @id
        ORDER BY EntryId DESC;
        """, new { id }));
});

app.MapPost("/api/transfers", async (NewTransfer request, HttpRequest http) =>
{
    if (DemoCustomer(http) is not int customer) return Results.Unauthorized();
    if (request.RequestId == Guid.Empty) return Results.Problem("The request needs an ID.", statusCode: 400);
    if (decimal.Round(request.Amount, 2) != request.Amount)
        return Results.Problem("Use at most two decimal places.", statusCode: 400);

    await using var db = await OpenFor(customer);

    for (var attempt = 1; ; attempt++)
    {
        try
        {
            return Results.Ok(await db.QuerySingleAsync<Sent>("dbo.SendMoney", new
            {
                request.RequestId, request.FromAccountId, request.ToAccountNo, request.Amount, Note = request.Note ?? ""
            }, commandType: CommandType.StoredProcedure));
        }
        catch (SqlException e) when (e.Number == 1205 && attempt < 3)
        {
            // Deadlock victim: nothing was saved, and the request ID makes it safe to try again
        }
        catch (SqlException e) when (e.Number is >= 50001 and <= 50005)      // our own THROW messages
        {
            var status = e.Number switch { 50003 or 50004 => 409, 50005 => 403, _ => 400 };
            return Results.Problem(e.Message, statusCode: status);
        }
    }
});

app.MapFallbackToFile("index.html");
app.Run();

record Account(int AccountId, string AccountNo, string Name, decimal Balance);
record Line(long EntryId, DateTime CreatedAt, string Note, decimal Amount, decimal BalanceAfter);
record NewTransfer(Guid RequestId, int FromAccountId, string ToAccountNo, decimal Amount, string? Note);
record Sent(long TransferId, bool AlreadyDone);

public partial class Program;
