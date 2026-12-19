import { COLORS, DATA_CONFIG } from '../config'

// GPS status indicator for the selected timestamp + recorded fault window summary
export default function GpsStatus({ currentRow, faultRanges }) {
  const isAvailable = currentRow?.[DATA_CONFIG.columns.gpsAvailable] === 1
  const currentTime = currentRow?.[DATA_CONFIG.columns.time]
  const statusColor = isAvailable ? COLORS.gpsOk : COLORS.gpsLost

  return (
    <div className="card status-card">
      <div className="card-label">GPS Signal Status</div>

      <div className="status-row">
        <span
          className="status-dot"
          style={{ backgroundColor: statusColor }}
          aria-hidden="true"
        />
        <span className="status-text" style={{ color: statusColor }}>
          {isAvailable ? 'Available' : 'Lost'}
        </span>
        {currentTime !== undefined && (
          <span className="status-time">t = {currentTime.toFixed(1)} s</span>
        )}
      </div>

      <div className="status-sub">
        {faultRanges.length > 0 ? (
          <>
            Recorded fault window:{' '}
            {faultRanges.map((r) => `${r.start.toFixed(1)}–${r.end.toFixed(1)} s`).join(', ')}
          </>
        ) : (
          'No faults recorded in dataset'
        )}
      </div>
    </div>
  )
}
