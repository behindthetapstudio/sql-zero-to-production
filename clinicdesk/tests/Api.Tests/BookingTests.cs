using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Mvc.Testing;
using Xunit;

// These tests talk to a real SQL Server, because the rules they check live in the database.
// They book far in the future, and cancel what they booked.
public class BookingTests(WebApplicationFactory<Program> factory) : IClassFixture<WebApplicationFactory<Program>>
{
    readonly HttpClient api = factory.CreateClient();

    record Created(int AppointmentId);

    static DateTime FreeSlot() =>
        new DateTime(2040, 1, 1, 9, 0, 0).AddDays(Random.Shared.Next(20_000)).AddMinutes(30 * Random.Shared.Next(14));

    Task<HttpResponseMessage> Book(int doctor, int patient, DateTime at) =>
        api.PostAsJsonAsync("/api/appointments", new { doctorId = doctor, patientId = patient, startsAt = at });

    async Task Cancel(HttpResponseMessage booked)
    {
        var id = (await booked.Content.ReadFromJsonAsync<Created>())!.AppointmentId;
        Assert.Equal(HttpStatusCode.NoContent, (await api.PostAsync($"/api/appointments/{id}/cancel", null)).StatusCode);
    }

    [Fact]
    public async Task A_taken_slot_is_refused_and_free_again_after_a_cancellation()
    {
        var at = FreeSlot();
        var first = await Book(1, 1, at);
        Assert.Equal(HttpStatusCode.Created, first.StatusCode);
        Assert.Equal(HttpStatusCode.Conflict, (await Book(1, 2, at)).StatusCode);

        await Cancel(first);
        var second = await Book(1, 2, at);
        Assert.Equal(HttpStatusCode.Created, second.StatusCode);
        await Cancel(second);
    }

    [Fact]
    public async Task Twenty_people_click_at_once_and_exactly_one_gets_the_slot()
    {
        var at = FreeSlot();
        var answers = await Task.WhenAll(Enumerable.Range(0, 20).Select(i => Book(2, 1 + i % 6, at)));

        var winner = Assert.Single(answers, a => a.StatusCode == HttpStatusCode.Created);
        Assert.Equal(19, answers.Count(a => a.StatusCode == HttpStatusCode.Conflict));
        await Cancel(winner);
    }

    [Fact]
    public async Task An_unknown_patient_is_refused() =>
        Assert.Equal(HttpStatusCode.BadRequest, (await Book(1, 9999, FreeSlot())).StatusCode);

    [Fact]
    public async Task A_time_between_slots_is_refused() =>
        Assert.Equal(HttpStatusCode.BadRequest, (await Book(1, 1, FreeSlot().AddMinutes(7))).StatusCode);

    [Fact]
    public async Task Search_treats_sql_as_text()
    {
        var found = await api.GetFromJsonAsync<object[]>("/api/patients?search=" + Uri.EscapeDataString("' OR 1=1 --"));
        Assert.Empty(found!);
    }
}
