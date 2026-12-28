using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Mvc.Testing;
using Xunit;

// These tests move small amounts between Asha (customer 1) and Imran (customer 2) on a real SQL Server,
// and send the money back when they finish.
public class TransferTests(WebApplicationFactory<Program> factory) : IClassFixture<WebApplicationFactory<Program>>
{
    const int Asha = 1, Imran = 2, AshaSavings = 2, ImranSavings = 3;
    const string AshaNo = "AC1001", ImranNo = "AC1002";

    record Account(int AccountId, string AccountNo, string Name, decimal Balance);
    record Line(long EntryId, decimal Amount, decimal BalanceAfter);
    record Sent(long TransferId, bool AlreadyDone);

    HttpClient As(int customer)
    {
        var client = factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Demo-Customer", customer.ToString());
        return client;
    }

    Task<HttpResponseMessage> Send(int customer, int from, string to, decimal amount, Guid? requestId = null) =>
        As(customer).PostAsJsonAsync("/api/transfers",
            new { requestId = requestId ?? Guid.NewGuid(), fromAccountId = from, toAccountNo = to, amount, note = "test" });

    async Task<decimal> Balance(int customer, int account) =>
        (await As(customer).GetFromJsonAsync<Account[]>("/api/accounts"))!.Single(a => a.AccountId == account).Balance;

    [Fact]
    public async Task Each_customer_sees_only_their_own_accounts()
    {
        var asha = await As(Asha).GetFromJsonAsync<Account[]>("/api/accounts");
        Assert.Equal(["AC1001", "AC1005"], asha!.Select(a => a.AccountNo));
        Assert.Empty((await As(Asha).GetFromJsonAsync<Line[]>($"/api/accounts/{ImranSavings}/statement"))!);
        Assert.Equal(HttpStatusCode.Unauthorized, (await factory.CreateClient().GetAsync("/api/accounts")).StatusCode);
    }

    [Fact]
    public async Task The_same_payment_sent_ten_times_at_once_moves_the_money_once()
    {
        var before = await Balance(Asha, AshaSavings);
        var id = Guid.NewGuid();
        var answers = await Task.WhenAll(Enumerable.Range(0, 10).Select(_ => Send(Asha, AshaSavings, ImranNo, 1, id)));
        var sent = await Task.WhenAll(answers.Select(a => a.Content.ReadFromJsonAsync<Sent>()));

        Assert.All(answers, a => Assert.Equal(HttpStatusCode.OK, a.StatusCode));
        Assert.Single(sent, s => !s!.AlreadyDone);
        Assert.Single(sent.Select(s => s!.TransferId).Distinct());
        Assert.Equal(before - 1, await Balance(Asha, AshaSavings));
        await Send(Imran, ImranSavings, AshaNo, 1);
    }

    [Fact]
    public async Task Two_hundred_transfers_in_both_directions_leave_the_balances_right()
    {
        decimal asha = await Balance(Asha, AshaSavings), imran = await Balance(Imran, ImranSavings);
        var answers = await Task.WhenAll(Enumerable.Range(0, 200).Select(i =>
            i % 2 == 0 ? Send(Asha, AshaSavings, ImranNo, 0.01m) : Send(Imran, ImranSavings, AshaNo, 0.01m)));

        Assert.All(answers, a => Assert.Equal(HttpStatusCode.OK, a.StatusCode));
        Assert.Equal(asha, await Balance(Asha, AshaSavings));
        Assert.Equal(imran, await Balance(Imran, ImranSavings));
    }

    [Fact]
    public async Task Refusals()
    {
        Assert.Equal(HttpStatusCode.Conflict,   (await Send(Asha, AshaSavings, ImranNo, 1_000_000)).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden,  (await Send(Asha, ImranSavings, AshaNo, 1)).StatusCode);       // not her account
        Assert.Equal(HttpStatusCode.BadRequest, (await Send(Asha, AshaSavings, "AC9999", 1)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await Send(Asha, AshaSavings, "CASH01", 1)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await Send(Asha, AshaSavings, ImranNo, -5)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await Send(Asha, AshaSavings, ImranNo, 0.001m)).StatusCode);
    }
}
