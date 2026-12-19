import { Fragment, useMemo } from 'react'
import {
  CartesianGrid,
  ReferenceDot,
  ResponsiveContainer,
  Scatter,
  ScatterChart,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts'
import { AXIS_LABELS, COLORS, DATA_CONFIG, TRAJECTORY_AXES } from '../config'
import { splitIntoSegments } from '../utils/loadFlight'

// Small dots for normal flight samples so the gap and fault markers stand out
function SampleDot({ cx, cy, fill }) {
  if (typeof cx !== 'number' || typeof cy !== 'number') return null
  return <circle cx={cx} cy={cy} r={2.4} fill={fill} fillOpacity={0.75} />
}

// Horizontal flight trajectory (Position_1 vs Position_2)
// Data is split into separate segments so GPS loss appears as a clear open gap
export default function TrajectoryChart({ rows, currentRow }) {
  const { x: xKey, y: yKey } = TRAJECTORY_AXES
  const xLabel = AXIS_LABELS[xKey]
  const yLabel = AXIS_LABELS[yKey]

  const segments = useMemo(
    () => splitIntoSegments(rows, xKey, yKey),
    [rows, xKey, yKey],
  )

  // Each gap pairs the last valid point before GPS loss with the first point after recovery
  const gaps = useMemo(() => {
    const list = []
    for (let i = 0; i < segments.length - 1; i++) {
      const before = segments[i]
      const after = segments[i + 1]
      list.push({
        start: before[before.length - 1],
        end: after[0],
      })
    }
    return list
  }, [segments])

  const currentX = currentRow?.[xKey]
  const currentY = currentRow?.[yKey]
  const showCurrentDot =
    currentRow?.[DATA_CONFIG.columns.gpsAvailable] === 1 &&
    currentX !== null &&
    currentX !== undefined &&
    currentY !== null &&
    currentY !== undefined

  return (
    <section className="card chart-card">
      <div className="chart-header">
        <div>
          <h2 className="chart-title">Trajectory</h2>
          <p className="chart-subtitle">
            {yLabel.name} vs {xLabel.name} — open gap marks GPS signal loss
          </p>
        </div>
        <div className="chart-badge">
          NED · {xKey} / {yKey}
        </div>
      </div>

      <div className="chart-box">
        <ResponsiveContainer width="100%" height={320}>
          <ScatterChart margin={{ top: 22, right: 26, bottom: 24, left: 16 }}>
            <CartesianGrid strokeDasharray="3 3" stroke="rgba(14, 116, 204, 0.16)" />
            <XAxis
              type="number"
              dataKey="x"
              name={xLabel.short}
              domain={['auto', 'auto']}
              tick={{ fontSize: 12, fill: '#4b6b8a' }}
              stroke="rgba(14, 116, 204, 0.3)"
              label={{
                value: xLabel.short,
                position: 'insideBottom',
                offset: -14,
                fontSize: 12,
                fill: '#0f2b4c',
              }}
            />
            <YAxis
              type="number"
              dataKey="y"
              name={yLabel.short}
              domain={['auto', 'auto']}
              tick={{ fontSize: 12, fill: '#4b6b8a' }}
              stroke="rgba(14, 116, 204, 0.3)"
              label={{
                value: yLabel.short,
                angle: -90,
                position: 'insideLeft',
                offset: 4,
                fontSize: 12,
                fill: '#0f2b4c',
              }}
            />
            <Tooltip
              cursor={{ strokeDasharray: '3 3', stroke: 'rgba(2, 132, 199, 0.45)' }}
              contentStyle={{
                backgroundColor: 'rgba(255, 255, 255, 0.96)',
                border: '1px solid rgba(14, 116, 204, 0.25)',
                borderRadius: 12,
                color: '#0f2b4c',
                boxShadow: '0 8px 24px rgba(9, 77, 145, 0.16)',
              }}
              itemStyle={{ color: '#0f2b4c' }}
              labelStyle={{ color: '#0284c7', fontWeight: 600 }}
              formatter={(value, name) => [
                typeof value === 'number' ? value.toFixed(2) : '—',
                name,
              ]}
              labelFormatter={(_label, payload) => {
                const time = payload?.[0]?.payload?.time
                return typeof time === 'number' ? `Time: ${time.toFixed(1)} s` : ''
              }}
            />

            {/* Draw each valid segment separately so no line bridges the GPS outage */}
            {segments.map((segment, index) => (
              <Scatter
                key={index}
                data={segment}
                fill={COLORS.trajectory}
                shape={<SampleDot />}
                line={{ stroke: COLORS.trajectory, strokeWidth: 2.6 }}
                lineType="joint"
                isAnimationActive={false}
              />
            ))}

            {/* Mark fault start (red) and fault end (green) around each open gap */}
            {gaps.map((gap, index) => (
              <Fragment key={index}>
                <ReferenceDot
                  x={gap.start.x}
                  y={gap.start.y}
                  r={7.5}
                  fill={COLORS.faultStart}
                  stroke="#ffffff"
                  strokeWidth={2.5}
                  label={{
                    value: `Start (${gap.start.time.toFixed(1)}s)`,
                    position: 'bottom',
                    offset: 10,
                    fill: COLORS.faultStart,
                    fontSize: 11,
                    fontWeight: 700,
                  }}
                />
                <ReferenceDot
                  x={gap.end.x}
                  y={gap.end.y}
                  r={7.5}
                  fill={COLORS.faultEnd}
                  stroke="#ffffff"
                  strokeWidth={2.5}
                  label={{
                    value: `End (${gap.end.time.toFixed(1)}s)`,
                    position: 'top',
                    offset: 10,
                    fill: COLORS.faultEnd,
                    fontSize: 11,
                    fontWeight: 700,
                  }}
                />
              </Fragment>
            ))}

            {/* Highlight aircraft position at the selected timestamp */}
            {showCurrentDot && (
              <ReferenceDot
                x={currentX}
                y={currentY}
                r={5.5}
                fill="#0f2b4c"
                stroke="#ffffff"
                strokeWidth={2}
              />
            )}
          </ScatterChart>
        </ResponsiveContainer>
      </div>

      {/* Simple legend explaining the trajectory markers and gap */}
      <div className="trajectory-legend">
        <span className="legend-item">
          <span className="legend-line" style={{ backgroundColor: COLORS.trajectory }} />
          Flight Path
        </span>
        {gaps.length > 0 && (
          <>
            <span className="legend-item">
              <span className="legend-dot" style={{ backgroundColor: COLORS.faultStart }} />
              Fault Start (last valid)
            </span>
            <span className="legend-item">
              <span className="legend-dot" style={{ backgroundColor: COLORS.faultEnd }} />
              Fault End (signal back)
            </span>
          </>
        )}
        <span className="legend-item">
          <span className="legend-dot" style={{ backgroundColor: '#0f2b4c' }} />
          Selected Time
        </span>
      </div>
    </section>
  )
}
