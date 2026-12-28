using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Mvc.Testing;
using Xunit;

// These tests use the million parcels from 03-a-million-parcels.sql on a real SQL Server
public class TrackingTests(WebApplicationFactory<Program> factory) : IClassFixture<WebApplicationFactory<Program>>
{
    readonly HttpClient api = factory.CreateClient();

    record Parcel(string TrackingNo, string Status, string ToCity);
    record Scan(string City, string Event, int? HoursSinceLastScan);
    record Tracked(Parcel Parcel, Scan[] Scans);
    record Waiting(string TrackingNo);
    record Summary(int Parcels, int OnTheWay);
    record Board(Summary Summary, Waiting[] Waiting);

    [Fact]
    public async Task A_parcel_shows_its_whole_journey_and_not_its_owner()
    {
        var text = await api.GetStringAsync("/api/track/PT8748042613");
        Assert.DoesNotContain("Imran", text);

        var tracked = await api.GetFromJsonAsync<Tracked>("/api/track/PT8748042613");
        Assert.Equal("Delivered", tracked!.Parcel.Status);
        Assert.Equal(["Collected", "Sorted", "OutForDelivery", "Delivered"], tracked.Scans.Select(s => s.Event));
        Assert.Null(tracked.Scans[0].HoursSinceLastScan);
    }

    [Fact]
    public async Task An_unknown_number_is_a_404() =>
        Assert.Equal(HttpStatusCode.NotFound, (await api.GetAsync("/api/track/PT0000000000")).StatusCode);

    [Fact]
    public async Task Delivering_a_parcel_takes_it_off_the_board_and_works_once()
    {
        var before = (await api.GetFromJsonAsync<Board>("/api/depots/7"))!;
        var parcel = before.Waiting[0].TrackingNo;
        var answers = await Task.WhenAll(Enumerable.Range(0, 5).Select(_ =>
            api.PostAsJsonAsync("/api/scans", new { trackingNo = parcel, depotId = 7, @event = "Delivered" })));

        Assert.Single(answers, a => a.StatusCode == HttpStatusCode.NoContent);
        Assert.Equal(4, answers.Count(a => a.StatusCode == HttpStatusCode.Conflict));

        var after = (await api.GetFromJsonAsync<Board>("/api/depots/7"))!;
        Assert.Equal(before.Summary.OnTheWay - 1, after.Summary.OnTheWay);
        Assert.DoesNotContain(after.Waiting, w => w.TrackingNo == parcel);
    }

    [Fact]
    public async Task A_bad_event_is_refused() =>
        Assert.Equal(HttpStatusCode.BadRequest,
            (await api.PostAsJsonAsync("/api/scans", new { trackingNo = "PT8748042613", depotId = 1, @event = "Eaten" })).StatusCode);
}
