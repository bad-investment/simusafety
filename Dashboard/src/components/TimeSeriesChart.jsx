import { useState } from 'react'
import {
  CartesianGrid,
  Legend,
  Line,
  LineChart,
  ReferenceArea,
  ReferenceLine,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts'
import {
  AXIS_LABELS,
  COLORS,
  DATA_CONFIG,
  TIME_SERIES_GROUPS,
} from '../config'

// Time-series plot for Velocity or Position vs Time, with shaded fault intervals from FaultLabel
export default function TimeSeriesChart({
  rows,
  faultRanges,
  hasAiAlert,
  currentTime,
}) {
  const [groupKey, setGroupKey] = useState('velocity')
  const group = TIME_SERIES_GROUPS[groupKey]
  const timeCol = DATA_CONFIG.columns.time
  const aiCol = DATA_CONFIG.columns.aiAlert

  return (
    <section className="card chart-card">
      <div className="chart-header">
        <div>
          <h2 className="chart-title">Time Series</h2>
          <p className="chart-subtitle">
            Shaded region shows the fault interval ({DATA_CONFIG.columns.faultLabel} = 1)
          </p>
        </div>

        {/* Toggle between Velocity and Position */}
        <div className="segmented-toggle" role="tablist" aria-label="Select measurement">
          {Object.entries(TIME_SERIES_GROUPS).map(([key, item]) => (
            <button
              key={key}
              type="button"
              role="tab"
              aria-selected={groupKey === key}
              className={groupKey === key ? 'toggle-btn active' : 'toggle-btn'}
              onClick={() => setGroupKey(key)}
            >
              {item.label}
            </button>
          ))}
        </div>
      </div>

      <div className="chart-box">
        <ResponsiveContainer width="100%" height={320}>
          <LineChart data={rows} margin={{ top: 16, right: 24, bottom: 24, left: 16 }}>
            <CartesianGrid strokeDasharray="3 3" stroke="rgba(14, 116, 204, 0.16)" />
            <XAxis
              dataKey={timeCol}
              type="number"
              domain={['dataMin', 'dataMax']}
              tick={{ fontSize: 12, fill: '#4b6b8a' }}
              stroke="rgba(14, 116, 204, 0.3)"
              label={{
                value: 'Time (s)',
                position: 'insideBottom',
                offset: -14,
                fontSize: 12,
                fill: '#0f2b4c',
              }}
            />
            <YAxis
              yAxisId="main"
              tick={{ fontSize: 12, fill: '#4b6b8a' }}
              stroke="rgba(14, 116, 204, 0.3)"
              label={{
                value: group.unit,
                angle: -90,
                position: 'insideLeft',
                offset: 4,
                fontSize: 12,
                fill: '#0f2b4c',
              }}
            />

            {/* Secondary axis reserved for ai_alert (0 or 1), shown only when present */}
            {hasAiAlert && (
              <YAxis
                yAxisId="alert"
                orientation="right"
                domain={[0, 1]}
                ticks={[0, 1]}
                tick={{ fontSize: 11, fill: COLORS.aiAlert }}
                stroke="rgba(14, 116, 204, 0.3)"
              />
            )}

            {/* Shaded fault intervals derived from FaultLabel */}
            {faultRanges.map((range, index) => (
              <ReferenceArea
                key={index}
                yAxisId="main"
                x1={range.start}
                x2={range.end}
                fill={COLORS.faultFill}
                fillOpacity={COLORS.faultFillOpacity}
                stroke={COLORS.faultFill}
                strokeOpacity={0.4}
                label={{
                  value: 'GPS Loss',
                  position: 'insideTop',
                  fill: '#b91c1c',
                  fontSize: 11,
                }}
              />
            ))}

            {/* Vertical marker for the selected timestamp */}
            {typeof currentTime === 'number' && (
              <ReferenceLine
                yAxisId="main"
                x={currentTime}
                stroke="#0f2b4c"
                strokeDasharray="4 4"
                strokeWidth={1.5}
              />
            )}

            <Tooltip
              contentStyle={{
                backgroundColor: 'rgba(255, 255, 255, 0.96)',
                border: '1px solid rgba(14, 116, 204, 0.25)',
                borderRadius: 12,
                color: '#0f2b4c',
                boxShadow: '0 8px 24px rgba(9, 77, 145, 0.16)',
              }}
              labelStyle={{ color: '#0284c7', fontWeight: 600 }}
              labelFormatter={(value) => `Time: ${Number(value).toFixed(1)} s`}
              formatter={(value, name) => [
                typeof value === 'number' ? value.toFixed(2) : '— (GPS lost)',
                name,
              ]}
            />
            <Legend wrapperStyle={{ paddingTop: 12, fontSize: 12, color: '#0f2b4c' }} />

            {/* connectNulls={false} renders fault rows as gaps instead of dropping to zero */}
            {group.keys.map((colKey) => {
              const meta = AXIS_LABELS[colKey]
              return (
                <Line
                  key={colKey}
                  yAxisId="main"
                  type="monotone"
                  dataKey={colKey}
                  name={meta.name}
                  stroke={meta.color}
                  strokeWidth={2}
                  dot={false}
                  connectNulls={false}
                  isAnimationActive={false}
                />
              )
            })}

            {/* Optional ai_alert line — ignored completely if the column is missing */}
            {hasAiAlert && (
              <Line
                yAxisId="alert"
                type="stepAfter"
                dataKey={aiCol}
                name="AI Alert (0/1)"
                stroke={COLORS.aiAlert}
                strokeWidth={1.8}
                strokeDasharray="5 4"
                dot={false}
                isAnimationActive={false}
              />
            )}
          </LineChart>
        </ResponsiveContainer>
      </div>
    </section>
  )
}
