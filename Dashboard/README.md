# SimuSafety Dashboard

A simple web interface (React + Vite + Recharts) for visualizing fixed-wing UAV flight-safety simulation data as part of the **SimuSafety** project. The dashboard currently shows a GPS signal-loss scenario on a single screen:

- **Trajectory:** `Position_1` vs `Position_2`, with a visible gap during the GPS signal loss.
- **Time Series:** toggle between velocity (`Velocity`) and position (`Position`) over time, with the fault interval shaded using `FaultLabel`, plus an optional `ai_alert` line.
- **GPS Status:** an `Available / Lost` indicator that changes with the time slider, along with the recorded fault window.
- **Metric Cards:** *Detection Time* and *False Alarms*, computed from the `FaultLabel` and `ai_alert` columns. Both show `—` if the `ai_alert` column is missing.

## How to Run

```bash
cd Dashboard
npm install
npm run dev
```

Then open the link shown in the terminal (usually `http://localhost:5173`).

To build for production or lint the code:

```bash
npm run build
npm run lint
```

## Metric Definitions

- **Detection Time** = time of the first `ai_alert = 1` at or after the fault start, minus the time of the first `FaultLabel = 1`.
- **False Alarms** = number of rows where `ai_alert = 1` and `FaultLabel = 0`.

## File Structure

| File | Purpose |
| --- | --- |
| `public/data/GPS_Signal_Loss_Dataset.csv` | Original flight data file from the Navigation track (101 rows, 10 s, 10 Hz). |
| `public/data/GPS_test_with_alerts.csv` | Test copy of the original file with an artificial `ai_alert` column, used to test the metric cards. |
| `src/config.js` | All column names, NED axis settings, colors, chart groups, and the CSV path (edit these here only). |
| `src/utils/loadFlight.js` | Reads the CSV and cleans it: rows with `GPS_Available = 0` become gaps in the lines, fault intervals are extracted from `FaultLabel`, and `ai_alert` is optional. |
| `src/components/GpsStatus.jsx` | GPS status indicator (`Available` / `Lost`) at the selected time, with a fault-window summary. |
| `src/components/MetricCards.jsx` | *Detection Time* and *False Alarms* cards, computed from `FaultLabel` and `ai_alert`. |
| `src/components/TrajectoryChart.jsx` | Trajectory plot (`Position_1` vs `Position_2`) with a gap during the GPS signal loss and markers for fault start, fault end, and the selected time. |
| `src/components/TimeSeriesChart.jsx` | Time-series plot of velocity or position, with the fault interval shaded and an optional `ai_alert` line. |
| `src/App.jsx` | Loads the data and passes it to the components, with a time slider to control the displayed second. |
| `src/App.css` / `src/index.css` | Styling for the single-screen layout, cards, and charts. |

## Note About the Data

`GPS_test_with_alerts.csv` is a **test file** with an artificial `ai_alert` column (set to `1` from 4.3 s up to, but not including, 6.0 s). It is used only to test the metric cards and is **not** real AI output.

When the AI team delivers their output file, change `csvPath` in `src/config.js` only. No other code changes are needed.