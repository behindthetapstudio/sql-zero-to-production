using System.Data;
using Dapper;
using Microsoft.Data.SqlClient;

var builder = WebApplication.CreateBuilder(args);

var connectionString = builder.Configuration.GetConnectionString("ClinicDesk")
    ?? throw new InvalidOperationException("Set ConnectionStrings__ClinicDesk. The README shows how.");

builder.Services.AddScoped<IDbConnection>(_ => new SqlConnection(connectionString));
builder.Services.AddProblemDetails();

var app = builder.Build();
app.UseExceptionHandler();
app.UseDefaultFiles();
app.UseStaticFiles();

app.MapGet("/api/doctors", async (IDbConnection db) =>
    await db.QueryAsync<Doctor>("""
        SELECT DoctorId, FullName
        FROM dbo.Doctors
        ORDER BY FullName;
        """));

app.MapGet("/api/patients", async (string? search, IDbConnection db) =>
    await db.QueryAsync<Patient>("""
        SELECT TOP (20) PatientId, FullName, Phone
        FROM dbo.Patients
        WHERE @search IS NULL OR FullName LIKE '%' + @search + '%'
        ORDER BY FullName;
        """, new { search }));

app.MapGet("/api/day/{date}", async (DateOnly date, IDbConnection db) =>
    await db.QueryAsync<DayItem>("""
        SELECT a.AppointmentId, a.DoctorId, p.FullName AS Patient, p.Phone, a.StartsAt, a.Status
        FROM dbo.Appointments AS a
        JOIN dbo.Patients AS p ON p.PatientId = a.PatientId
        WHERE a.StartsAt >= @from AND a.StartsAt < @to
          AND a.Status <> 'Cancelled'
        ORDER BY a.StartsAt;
        """, new { from = date.ToDateTime(TimeOnly.MinValue), to = date.AddDays(1).ToDateTime(TimeOnly.MinValue) }));

app.MapPost("/api/appointments", async (NewAppointment request, IDbConnection db) =>
{
    if (request.StartsAt.TimeOfDay.Ticks % TimeSpan.FromMinutes(30).Ticks != 0)
        return Results.Problem("Appointments start on the hour or the half hour.", statusCode: 400);

    try
    {
        var id = await db.ExecuteScalarAsync<int>("""
            INSERT INTO dbo.Appointments (DoctorId, PatientId, StartsAt)
            OUTPUT inserted.AppointmentId
            VALUES (@DoctorId, @PatientId, @StartsAt);
            """, request);

        return Results.Created($"/api/appointments/{id}", new { appointmentId = id });
    }
    catch (SqlException e) when (e.Number is 2601 or 2627)   // the unique index said no
    {
        return Results.Problem("Somebody has just taken that time. Please choose another.", statusCode: 409);
    }
    catch (SqlException e) when (e.Number == 547)            // a foreign key said no
    {
        return Results.Problem("That doctor or patient doesn't exist.", statusCode: 400);
    }
});

app.MapPost("/api/appointments/{id:int}/cancel", async (int id, IDbConnection db) =>
{
    var rows = await db.ExecuteAsync("""
        UPDATE dbo.Appointments
        SET Status = 'Cancelled'
        WHERE AppointmentId = @id AND Status = 'Booked';
        """, new { id });

    return rows == 1
        ? Results.NoContent()
        : Results.Problem("There's no booked appointment with that number.", statusCode: 404);
});

app.MapFallbackToFile("index.html");
app.Run();

record Doctor(int DoctorId, string FullName);
record Patient(int PatientId, string FullName, string Phone);
record DayItem(int AppointmentId, int DoctorId, string Patient, string Phone, DateTime StartsAt, string Status);
record NewAppointment(int DoctorId, int PatientId, DateTime StartsAt);

public partial class Program;
