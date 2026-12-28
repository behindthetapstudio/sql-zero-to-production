export type Doctor = { doctorId: number; fullName: string }
export type Patient = { patientId: number; fullName: string; phone: string }
export type DayItem = {
  appointmentId: number; doctorId: number; patient: string; phone: string; startsAt: string; status: string
}

// Every call goes through here, so an error from the API always reaches the screen in its own words.
async function call<T>(url: string, body?: unknown): Promise<T> {
  const response = await fetch(url, body === undefined ? undefined : {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  })
  if (!response.ok) {
    const problem = await response.json().catch(() => null)
    throw new Error(problem?.detail ?? 'Something went wrong. Please try again.')
  }
  return response.status === 204 ? (undefined as T) : response.json()
}

export const getDoctors = () => call<Doctor[]>('/api/doctors')
export const getPatients = (search: string) => call<Patient[]>(`/api/patients?search=${encodeURIComponent(search)}`)
export const getDay = (date: string) => call<DayItem[]>(`/api/day/${date}`)
export const book = (doctorId: number, patientId: number, startsAt: string) =>
  call<{ appointmentId: number }>('/api/appointments', { doctorId, patientId, startsAt })
export const cancel = (id: number) => call<void>(`/api/appointments/${id}/cancel`, {})
