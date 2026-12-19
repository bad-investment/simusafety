import { useEffect, useState } from 'react'
import GpsStatus from './components/GpsStatus'
import MetricCards from './components/MetricCards'
import TimeSeriesChart from './components/TimeSeriesChart'
import TrajectoryChart from './components/TrajectoryChart'
import { DATA_CONFIG } from './config'
import { loadFlightData } from './utils/loadFlight'
import './App.css'

// Main SimuSafety dashboard screen:
// loads the flight CSV once and passes the data to each component
export default function App() {
  const [flight, setFlight] = useState(null)
  const [error, setError] = useState('')
  const [selectedIndex, setSelectedIndex] = useState(0)

  useEffect(() => {
    let active = true

    loadFlightData()
      .then((data) => {
        if (!active) return
        setFlight(data)
        setSelectedIndex(0)
      })
      .catch((err) => {
        if (!active) return
        setError(err.message || 'Failed to read flight data')
      })

    return () => {
      active = false
    }
  }, [])

  if (error) {
    return (
      <main className="page">
        <div className="card message-card error">{error}</div>
      </main>
    )
  }

  if (!flight) {
    return (
      <main className="page">
        <div className="card message-card">Loading flight data...</div>
      </main>
    )
  }

  const { rows, faultRanges, hasAiAlert, duration } = flight
  const currentRow = rows[selectedIndex] || rows[0]
  const currentTime = currentRow?.[DATA_CONFIG.columns.time] ?? 0

  return (
    <main className="page">
      <header className="page-header">
        <div>
          <h1 className="page-title">SimuSafety — Flight Monitoring Dashboard</h1>
          <p className="page-subtitle">
            Fixed-wing UAV safety simulation · GPS Signal Loss ({rows.length} samples ·{' '}
            {duration.toFixed(1)} s)
          </p>
        </div>

        {/* Simple time slider to inspect GPS status and aircraft position over time */}
        <div className="time-scrubber">
          <label htmlFor="time-slider">
            Selected time: <strong>{currentTime.toFixed(1)} s</strong>
          </label>
          <input
            id="time-slider"
            type="range"
            min={0}
            max={Math.max(rows.length - 1, 0)}
            value={selectedIndex}
            onChange={(e) => setSelectedIndex(Number(e.target.value))}
          />
        </div>
      </header>

      {/* Top row: GPS status + metric cards */}
      <section className="summary-grid" aria-label="Status and metrics summary">
        <GpsStatus currentRow={currentRow} faultRanges={faultRanges} />
        <MetricCards rows={rows} hasAiAlert={hasAiAlert} />
      </section>

      {/* Bottom row: Trajectory + Time Series charts */}
      <section className="charts-grid" aria-label="Charts">
        <TrajectoryChart rows={rows} currentRow={currentRow} />
        <TimeSeriesChart
          rows={rows}
          faultRanges={faultRanges}
          hasAiAlert={hasAiAlert}
          currentTime={currentTime}
        />
      </section>
    </main>
  )
}
