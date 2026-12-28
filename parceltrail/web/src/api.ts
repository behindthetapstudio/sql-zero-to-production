export type Scan = { scannedAt: string; city: string; event: string; hoursSinceLastScan: number | null }
export type Tracked = { parcel: { trackingNo: string; status: string; toCity: string; createdAt: string }; scans: Scan[] }
export type Depot = { depotId: number; city: string }
export type Board = {
  summary: { parcels: number; onTheWay: number; newestParcel: string | null }
  waiting: { trackingNo: string; recipient: string; lastSeenIn: string; lastScan: string }[]
}

async function call<T>(path: string, body?: unknown): Promise<T> {
  const response = await fetch('/api' + path, body
    ? { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) } : undefined)
  const data = response.status === 204 ? null : await response.json().catch(() => null)
  if (!response.ok) throw new Error(data?.detail ?? 'Something went wrong. Please try again.')
  return data
}

export const track = (no: string) => call<Tracked>(`/track/${encodeURIComponent(no)}`)
export const getDepots = () => call<Depot[]>('/depots')
export const getBoard = (id: number) => call<Board>(`/depots/${id}`)
export const recordScan = (trackingNo: string, depotId: number, event: string) => call('/scans', { trackingNo, depotId, event })
