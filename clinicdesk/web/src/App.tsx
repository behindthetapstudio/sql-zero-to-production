import { useCallback, useEffect, useState } from 'react'
import { book, cancel, getDay, getDoctors, getPatients, type DayItem, type Doctor, type Patient } from './api'

const times = ['09:00', '09:30', '10:00', '10:30', '11:00', '11:30', '12:00', '12:30']
type Slot = { doctor: Doctor; time: string }

export default function App() {
  const [date, setDate] = useState('2027-01-05')
  const [doctors, setDoctors] = useState<Doctor[]>([])
  const [items, setItems] = useState<DayItem[]>([])
  const [slot, setSlot] = useState<Slot | null>(null)
  const [message, setMessage] = useState<{ text: string; ok: boolean } | null>(null)

  const refresh = useCallback(() => getDay(date).then(setItems), [date])
  const fail = (e: Error) => setMessage({ text: e.message, ok: false })

  useEffect(() => { getDoctors().then(setDoctors).catch(fail) }, [])
  useEffect(() => { setSlot(null); refresh().catch(fail) }, [refresh])

  async function onBook(patient: Patient) {
    if (!slot) return
    try {
      await book(slot.doctor.doctorId, patient.patientId, `${date}T${slot.time}:00`)
      setMessage({ text: `${patient.fullName} is booked with ${slot.doctor.fullName} at ${slot.time}.`, ok: true })
    } catch (e) {
      fail(e as Error)          // for example: somebody has just taken that time
    }
    setSlot(null)
    await refresh()             // either way, show what the database says now
  }

  async function onCancel(item: DayItem) {
    try {
      await cancel(item.appointmentId)
      setMessage({ text: `${item.patient}'s appointment is cancelled.`, ok: true })
    } catch (e) {
      fail(e as Error)
    }
    await refresh()
  }

  return (
    <main>
      <header>
        <h1>ClinicDesk</h1>
        <label>Day <input type="date" value={date} onChange={e => e.target.value && setDate(e.target.value)} /></label>
      </header>

      <p role="status" className={message ? (message.ok ? 'message ok' : 'message bad') : 'message'}>{message?.text}</p>

      <table>
        <thead>
          <tr><th scope="col">Time</th>{doctors.map(d => <th scope="col" key={d.doctorId}>{d.fullName}</th>)}</tr>
        </thead>
        <tbody>
          {times.map(time => (
            <tr key={time}>
              <th scope="row">{time}</th>
              {doctors.map(doctor => {
                const item = items.find(i => i.doctorId === doctor.doctorId && i.startsAt.slice(11, 16) === time)
                const chosen = slot?.time === time && slot.doctor.doctorId === doctor.doctorId
                return (
                  <td key={doctor.doctorId}>
                    {item ? (
                      <div className="taken">
                        <span><b>{item.patient}</b><small>{item.phone}</small></span>
                        {item.status === 'Booked' &&
                          <button onClick={() => onCancel(item)} aria-label={`Cancel ${item.patient} at ${time}`}>Cancel</button>}
                      </div>
                    ) : (
                      <button className={chosen ? 'free chosen' : 'free'} onClick={() => { setMessage(null); setSlot({ doctor, time }) }}
                        aria-label={`Book ${doctor.fullName} at ${time}`}>{chosen ? 'Choosing…' : 'Free'}</button>
                    )}
                  </td>
                )
              })}
            </tr>
          ))}
        </tbody>
      </table>

      {slot && <PatientPicker slot={slot} onPick={onBook} onClose={() => setSlot(null)} />}
    </main>
  )
}

function PatientPicker({ slot, onPick, onClose }: { slot: Slot; onPick: (p: Patient) => void; onClose: () => void }) {
  const [search, setSearch] = useState('')
  const [patients, setPatients] = useState<Patient[]>([])

  useEffect(() => {
    let current = true          // ignore an old answer that arrives late
    getPatients(search).then(p => { if (current) setPatients(p) }).catch(() => { if (current) setPatients([]) })
    return () => { current = false }
  }, [search])

  return (
    <aside aria-label="Choose a patient">
      <h2>{slot.time} with {slot.doctor.fullName}</h2>
      <input autoFocus placeholder="Search by name" aria-label="Search patients" value={search} onChange={e => setSearch(e.target.value)} />
      <ul>
        {patients.map(p => (
          <li key={p.patientId}><button onClick={() => onPick(p)}><b>{p.fullName}</b><small>{p.phone}</small></button></li>
        ))}
        {patients.length === 0 && <li className="none">No patient with that name</li>}
      </ul>
      <button className="close" onClick={onClose}>Close</button>
    </aside>
  )
}
