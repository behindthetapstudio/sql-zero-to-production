import { useCallback, useEffect, useState, type FormEvent } from 'react'
import { getAccounts, getStatement, sendMoney, type Account, type Line } from './api'

// Demo only: a real bank would use a sign-in page here
const customers = [
  { id: 1, name: 'Asha Rao' },
  { id: 2, name: 'Imran Sheikh' },
  { id: 3, name: 'Meenakshi Iyer' },
  { id: 4, name: "Joseph D'Souza" },
]
const money = new Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR' })
const when = new Intl.DateTimeFormat('en-GB', { day: 'numeric', month: 'short', hour: '2-digit', minute: '2-digit' })

export default function App() {
  const [customer, setCustomer] = useState(1)
  return (
    <main>
      <header>
        <h1>LedgerLine</h1>
        <label>Demo: signed in as{' '}
          <select value={customer} onChange={e => setCustomer(Number(e.target.value))}>
            {customers.map(c => <option key={c.id} value={c.id}>{c.name}</option>)}
          </select>
        </label>
      </header>
      <Bank key={customer} customer={customer} />
    </main>
  )
}

function Bank({ customer }: { customer: number }) {
  const [accounts, setAccounts] = useState<Account[]>([])
  const [selected, setSelected] = useState<number | null>(null)
  const [lines, setLines] = useState<Line[]>([])
  const [message, setMessage] = useState<{ text: string; kind: 'ok' | 'bad' | 'wait' } | null>(null)

  const account = accounts.find(a => a.accountId === selected) ?? accounts[0]

  const refresh = useCallback(() => getAccounts(customer).then(setAccounts), [customer])
  useEffect(() => { refresh().catch((e: Error) => setMessage({ text: e.message, kind: 'bad' })) }, [refresh])
  useEffect(() => {
    if (!account) return
    let current = true
    getStatement(customer, account.accountId).then(l => { if (current) setLines(l) }).catch(() => { if (current) setLines([]) })
    return () => { current = false }
  }, [customer, account])

  return (
    <>
      <p role="status" className={message ? `message ${message.kind}` : 'message'}>{message?.text}</p>
      <div className="columns">
        <section aria-label="Accounts">
          {accounts.map(a => (
            <button key={a.accountId} className={a === account ? 'account chosen' : 'account'} onClick={() => setSelected(a.accountId)}>
              <span>{a.name} <small>{a.accountNo}</small></span><b>{money.format(a.balance)}</b>
            </button>
          ))}
          {account && <SendForm customer={customer} from={account} onMessage={setMessage} onDone={refresh} />}
        </section>
        <section>
          <h2>Statement</h2>
          <table>
            <thead><tr><th>When</th><th>Note</th><th className="n">Amount</th><th className="n">Balance</th></tr></thead>
            <tbody>
              {lines.map(l => (
                <tr key={l.entryId}>
                  <td>{when.format(new Date(l.createdAt + 'Z'))}</td><td>{l.note}</td>
                  <td className={l.amount < 0 ? 'n' : 'n in'}>{money.format(l.amount)}</td><td className="n">{money.format(l.balanceAfter)}</td>
                </tr>
              ))}
              {lines.length === 0 && <tr><td colSpan={4}>Nothing yet</td></tr>}
            </tbody>
          </table>
        </section>
      </div>
    </>
  )
}

function SendForm({ customer, from, onMessage, onDone }: {
  customer: number; from: Account
  onMessage: (m: { text: string; kind: 'ok' | 'bad' | 'wait' }) => void; onDone: () => Promise<void>
}) {
  const [to, setTo] = useState('')
  const [amount, setAmount] = useState('')
  const [note, setNote] = useState('')
  const [requestId, setRequestId] = useState(() => crypto.randomUUID())   // one ID for one payment
  const [sending, setSending] = useState(false)

  // Changing the payment makes it a new payment, so it gets a new ID
  const edit = (set: (v: string) => void) => (v: string) => { set(v); setRequestId(crypto.randomUUID()) }

  async function onSubmit(e: FormEvent) {
    e.preventDefault()
    setSending(true)
    try {
      const transfer = { requestId, fromAccountId: from.accountId, toAccountNo: to.trim().toUpperCase(), amount: Number(amount), note }
      await sendMoney(customer, transfer, () => onMessage({ text: 'No answer. Trying again…', kind: 'wait' }))
      onMessage({ text: `${money.format(transfer.amount)} sent to ${transfer.toAccountNo}.`, kind: 'ok' })
      setTo(''); setAmount(''); setNote(''); setRequestId(crypto.randomUUID())
    } catch (e) {
      const lost = e instanceof TypeError
      onMessage({ text: lost ? "We don't know yet if this payment went through. Press Send again to check: it can't be paid twice." : (e as Error).message, kind: 'bad' })
    }
    setSending(false)
    await onDone().catch(() => {})
  }

  return (
    <form onSubmit={onSubmit}>
      <h2>Send money</h2>
      <label>To account <input required maxLength={6} placeholder="AC1002" value={to} onChange={e => edit(setTo)(e.target.value)} /></label>
      <label>Amount (₹) <input required type="number" min="0.01" step="0.01" value={amount} onChange={e => edit(setAmount)(e.target.value)} /></label>
      <label>Note <input maxLength={100} value={note} onChange={e => edit(setNote)(e.target.value)} /></label>
      <button className="send" disabled={sending}>{sending ? 'Sending…' : 'Send'}</button>
    </form>
  )
}
