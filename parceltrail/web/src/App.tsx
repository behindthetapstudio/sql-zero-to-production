import { useCallback, useEffect, useState, type FormEvent } from 'react'
import { getBoard, getDepots, recordScan, track, type Board, type Depot, type Tracked } from './api'

const when = new Intl.DateTimeFormat('en-GB', { day: 'numeric', month: 'short', hour: '2-digit', minute: '2-digit' })
const time = (t: string) => when.format(new Date(t + 'Z'))
const words: Record<string, string> = { Collected: 'Collected', Sorted: 'Sorted', OutForDelivery: 'Out for delivery', Delivered: 'Delivered', OnTheWay: 'On the way' }

export default function App() {
  const [page, setPage] = useState<'track' | 'depot'>('track')
  return (
    <main>
      <header>
        <h1>ParcelTrail</h1>
        <nav>
          <button aria-pressed={page === 'track'} onClick={() => setPage('track')}>Track a parcel</button>
          <button aria-pressed={page === 'depot'} onClick={() => setPage('depot')}>Depot (demo staff page)</button>
        </nav>
      </header>
      {page === 'track' ? <Track /> : <DepotPage />}
    </main>
  )
}

function Track() {
  const [no, setNo] = useState('')
  const [found, setFound] = useState<Tracked | null>(null)
  const [error, setError] = useState('')

  async function onSubmit(e: FormEvent) {
    e.preventDefault()
    setError(''); setFound(null)
    try { setFound(await track(no.trim().toUpperCase())) } catch (e) { setError((e as Error).message) }
  }

  return (
    <>
      <form onSubmit={onSubmit} className="search">
        <label>Tracking number <input required minLength={12} maxLength={12} placeholder="PT0000000000" value={no} onChange={e => setNo(e.target.value)} /></label>
        <button className="go">Track</button>
      </form>
      <p role="status" className={error ? 'message bad' : 'message'}>{error}</p>
      {found && (
        <section>
          <h2>{words[found.parcel.status]} · to {found.parcel.toCity}</h2>
          <ol className="trail">
            {found.scans.map(s => (
              <li key={s.scannedAt + s.event} className={(s.hoursSinceLastScan ?? 0) > 48 ? 'late' : ''}>
                <b>{words[s.event]}</b> {s.city}
                <small>{time(s.scannedAt)}{s.hoursSinceLastScan !== null && `, ${s.hoursSinceLastScan} hours after the scan before`}</small>
              </li>
            ))}
          </ol>
        </section>
      )}
    </>
  )
}

function DepotPage() {
  const [depots, setDepots] = useState<Depot[]>([])
  const [depot, setDepot] = useState(1)
  const [board, setBoard] = useState<Board | null>(null)
  const [message, setMessage] = useState<{ text: string; ok: boolean } | null>(null)

  const refresh = useCallback(() => getBoard(depot).then(setBoard), [depot])
  const fail = (e: Error) => setMessage({ text: e.message, ok: false })
  useEffect(() => { getDepots().then(setDepots).catch(fail) }, [])
  useEffect(() => { setMessage(null); refresh().catch(fail) }, [refresh])

  async function onDelivered(trackingNo: string) {
    try {
      await recordScan(trackingNo, depot, 'Delivered')
      setMessage({ text: `${trackingNo} is delivered.`, ok: true })
    } catch (e) { fail(e as Error) }
    await refresh().catch(fail)
  }

  return (
    <>
      <div className="search">
        <label>Depot <select value={depot} onChange={e => setDepot(Number(e.target.value))}>
          {depots.map(d => <option key={d.depotId} value={d.depotId}>{d.city}</option>)}
        </select></label>
        {board && <p className="numbers"><b>{board.summary.parcels.toLocaleString('en-IN')}</b> parcels, <b>{board.summary.onTheWay.toLocaleString('en-IN')}</b> on the way</p>}
      </div>
      <p role="status" className={message ? (message.ok ? 'message ok' : 'message bad') : 'message'}>{message?.text}</p>
      <section>
        <h2>Waiting longest</h2>
        <table>
          <thead><tr><th>Tracking number</th><th>For</th><th>Last seen in</th><th>Last scan</th><th></th></tr></thead>
          <tbody>
            {board?.waiting.map(w => (
              <tr key={w.trackingNo}>
                <td className="no">{w.trackingNo}</td><td>{w.recipient}</td><td>{w.lastSeenIn}</td><td>{time(w.lastScan)}</td>
                <td><button className="small" onClick={() => onDelivered(w.trackingNo)} aria-label={`Mark ${w.trackingNo} as delivered`}>Delivered</button></td>
              </tr>
            ))}
          </tbody>
        </table>
      </section>
    </>
  )
}
