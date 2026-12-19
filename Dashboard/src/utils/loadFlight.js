import Papa from 'papaparse'
import { DATA_CONFIG } from '../config'

const { columns } = DATA_CONFIG

// Measurement columns (position and velocity)
const SIGNAL_COLUMNS = [
  columns.position1,
  columns.position2,
  columns.position3,
  columns.velocity1,
  columns.velocity2,
  columns.velocity3,
]

// Convert a raw value (string or NaN) into a finite number or null
function toValidNumber(value) {
  if (value === null || value === undefined || value === '') return null
  const num = Number(value)
  return Number.isFinite(num) ? num : null
}

// Extract contiguous fault intervals from FaultLabel for chart shading
function extractFaultRanges(rows) {
  const ranges = []
  let start = null

  for (let i = 0; i < rows.length; i++) {
    const isFault = rows[i][columns.faultLabel] === 1
    if (isFault && start === null) {
      start = rows[i][columns.time]
    } else if (!isFault && start !== null) {
      // End the shaded window where the signal returns (e.g., 4.0 to 6.0 s)
      ranges.push({ start, end: rows[i][columns.time] })
      start = null
    }
  }

  // Handle a fault that continues until the last row
  if (start !== null && rows.length > 0) {
    ranges.push({ start, end: rows[rows.length - 1][columns.time] })
  }

  return ranges
}

// Split trajectory points into separate segments during GPS loss so no line crosses the gap
export function splitIntoSegments(rows, xKey, yKey) {
  const segments = []
  let current = []

  for (const row of rows) {
    const x = row[xKey]
    const y = row[yKey]

    if (row[columns.gpsAvailable] === 1 && x !== null && y !== null) {
      current.push({
        time: row[columns.time],
        x,
        y,
      })
    } else if (current.length > 0) {
      segments.push(current)
      current = []
    }
  }

  if (current.length > 0) {
    segments.push(current)
  }

  return segments
}

// Load and clean the flight CSV file
export async function loadFlightData() {
  const response = await fetch(DATA_CONFIG.csvPath)
  if (!response.ok) {
    throw new Error(`Failed to load dataset (${response.status})`)
  }

  const csvText = await response.text()
  const parsed = Papa.parse(csvText, {
    header: true,
    skipEmptyLines: true,
  })

  if (parsed.errors.length > 0 && parsed.data.length === 0) {
    throw new Error('Dataset file is invalid or empty')
  }

  const fields = parsed.meta.fields || []
  const hasAiAlert = fields.includes(columns.aiAlert)

  // Clean each row (TimeSinceLastValid is ignored automatically because we don't copy it)
  const rows = parsed.data
    .map((raw) => {
      const time = toValidNumber(raw[columns.time])
      if (time === null) return null

      const gpsAvailable = toValidNumber(raw[columns.gpsAvailable]) === 1 ? 1 : 0
      const faultLabel = toValidNumber(raw[columns.faultLabel]) === 1 ? 1 : 0

      const cleanRow = {
        [columns.time]: time,
        [columns.gpsAvailable]: gpsAvailable,
        [columns.faultLabel]: faultLabel,
        // Set ai_alert to null when the column is absent so it is safely ignored
        [columns.aiAlert]: hasAiAlert ? toValidNumber(raw[columns.aiAlert]) : null,
      }

      // When GPS is unavailable, turn all readings into null so charts show a gap
      for (const col of SIGNAL_COLUMNS) {
        cleanRow[col] = gpsAvailable === 1 ? toValidNumber(raw[col]) : null
      }

      return cleanRow
    })
    .filter(Boolean)

  return {
    rows,
    faultRanges: extractFaultRanges(rows),
    hasAiAlert,
    duration: rows.length > 0 ? rows[rows.length - 1][columns.time] : 0,
  }
}
