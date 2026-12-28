export type Account = { accountId: number; accountNo: string; name: string; balance: number }
export type Line = { entryId: number; createdAt: string; note: string; amount: number; balanceAfter: number }
export type Transfer = { requestId: string; fromAccountId: number; toAccountNo: string; amount: number; note: string }

async function call<T>(customer: number, path: string, body?: unknown): Promise<T> {
  const response = await fetch('/api' + path, {
    method: body ? 'POST' : 'GET',
    headers: { 'Content-Type': 'application/json', 'X-Demo-Customer': String(customer) },
    body: body ? JSON.stringify(body) : undefined,
  })
  const data = await response.json().catch(() => null)
  if (!response.ok) throw new Error(data?.detail ?? 'Something went wrong. Please try again.')
  return data
}

export const getAccounts = (customer: number) => call<Account[]>(customer, '/accounts')
export const getStatement = (customer: number, account: number) => call<Line[]>(customer, `/accounts/${account}/statement`)

// fetch throws a TypeError when no answer comes back. We can't know if the money moved,
// so we send the same request ID again, and the database makes sure it only happens once.
export async function sendMoney(customer: number, transfer: Transfer, onRetry: () => void) {
  for (let attempt = 1; ; attempt++) {
    try {
      return await call<{ transferId: number; alreadyDone: boolean }>(customer, '/transfers', transfer)
    } catch (e) {
      if (!(e instanceof TypeError) || attempt === 3) throw e
      onRetry()
      await new Promise(done => setTimeout(done, 1500))
    }
  }
}
