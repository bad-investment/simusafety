import { DATA_CONFIG } from '../config'

const { time: timeCol, faultLabel: faultCol, aiAlert: aiCol } = DATA_CONFIG.columns

// Compute Detection Time and False Alarms from the cleaned flight rows
function computeAiMetrics(rows) {
  const firstFaultRow = rows.find((row) => row[faultCol] === 1)

  let detectionTime = '—'
  let detectionSub = 'No fault recorded'

  if (firstFaultRow) {
    const faultStart = firstFaultRow[timeCol]
    const firstAlertRow = rows.find(
      (row) => row[timeCol] >= faultStart && row[aiCol] === 1,
    )

    if (firstAlertRow) {
      const delay = firstAlertRow[timeCol] - faultStart
      detectionTime = `${delay.toFixed(2)} s`
      detectionSub = `Fault at ${faultStart.toFixed(1)} s · Alert at ${firstAlertRow[timeCol].toFixed(1)} s`
    } else {
      detectionTime = 'Missed'
      detectionSub = `No ai_alert = 1 at or after ${faultStart.toFixed(1)} s`
    }
  }

  const falseAlarmCount = rows.filter(
    (row) => row[aiCol] === 1 && row[faultCol] === 0,
  ).length

  return {
    detectionTime,
    detectionSub,
    falseAlarms: String(falseAlarmCount),
    falseAlarmsSub: 'Rows with ai_alert = 1 and FaultLabel = 0',
  }
}

// AI performance metric cards (Detection Time and False Alarms).
// Display "—" when the ai_alert column is absent from the CSV.
export default function MetricCards({ rows = [], hasAiAlert }) {
  const metrics = hasAiAlert
    ? computeAiMetrics(rows)
    : {
      detectionTime: '—',
      detectionSub: 'Waiting for ai_alert column',
      falseAlarms: '—',
      falseAlarmsSub: 'Waiting for ai_alert column',
    }

  const cards = [
    {
      title: 'Detection Time',
      value: metrics.detectionTime,
      sub: metrics.detectionSub,
    },
    {
      title: 'False Alarms',
      value: metrics.falseAlarms,
      sub: metrics.falseAlarmsSub,
    },
  ]

  return (
    <>
      {cards.map((card) => (
        <div className="card metric-card" key={card.title}>
          <div className="card-label">{card.title}</div>
          <div className="metric-value">{card.value}</div>
          <div className="metric-sub">{card.sub}</div>
        </div>
      ))}
    </>
  )
}
