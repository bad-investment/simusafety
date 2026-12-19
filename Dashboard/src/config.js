// All column names and dashboard settings live here only.
// If column names or the NED axis order changes, edit this file only.

export const DATA_CONFIG = {
  // Path inside public/
  csvPath: '/data/GPS_test_with_alerts.csv',

  // Actual column names in the CSV file
  columns: {
    time: 'Time',
    position1: 'Position_1',
    position2: 'Position_2',
    position3: 'Position_3',
    velocity1: 'Velocity_1',
    velocity2: 'Velocity_2',
    velocity3: 'Velocity_3',
    gpsAvailable: 'GPS_Available',
    faultLabel: 'FaultLabel',
    // Future AI fault detection column (0 or 1) — ignored automatically if missing
    aiAlert: 'ai_alert',
  },
}

// NED axis labels (easy to update if another order is confirmed)
export const AXIS_LABELS = {
  Position_1: { name: 'Position 1 (North - N)', short: 'North (m)', unit: 'm', color: '#0284c7' },
  Position_2: { name: 'Position 2 (East - E)', short: 'East (m)', unit: 'm', color: '#0d9488' },
  Position_3: { name: 'Position 3 (Down - D)', short: 'Down (m)', unit: 'm', color: '#4f46e5' },
  Velocity_1: { name: 'Velocity 1 (North - Vn)', short: 'Vn (m/s)', unit: 'm/s', color: '#0284c7' },
  Velocity_2: { name: 'Velocity 2 (East - Ve)', short: 'Ve (m/s)', unit: 'm/s', color: '#0d9488' },
  Velocity_3: { name: 'Velocity 3 (Down - Vd)', short: 'Vd (m/s)', unit: 'm/s', color: '#4f46e5' },
}

// Axes used in the trajectory chart (Position_1 vs Position_2)
export const TRAJECTORY_AXES = {
  x: DATA_CONFIG.columns.position2, // East (horizontal)
  y: DATA_CONFIG.columns.position1, // North (vertical)
}

// Available groups in the time-series chart
export const TIME_SERIES_GROUPS = {
  velocity: {
    label: 'Velocity',
    unit: 'm/s',
    keys: [
      DATA_CONFIG.columns.velocity1,
      DATA_CONFIG.columns.velocity2,
      DATA_CONFIG.columns.velocity3,
    ],
  },
  position: {
    label: 'Position',
    unit: 'm',
    keys: [
      DATA_CONFIG.columns.position1,
      DATA_CONFIG.columns.position2,
      DATA_CONFIG.columns.position3,
    ],
  },
}

// Shared status colors
export const COLORS = {
  trajectory: '#0284c7',
  faultStart: '#dc2626',
  faultEnd: '#16a34a',
  faultFill: '#ef4444',
  faultFillOpacity: 0.14,
  gpsOk: '#16a34a',
  gpsLost: '#dc2626',
  aiAlert: '#d97706',
}
