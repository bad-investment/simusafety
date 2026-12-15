# GPS Signal Loss Dataset

## 1. Overview

This folder contains the extracted dataset for the GPS Signal Loss fault scenario in the UAV navigation system.

The dataset is generated using MATLAB from Flight Dynamics simulation data after GPS measurement generation and fault injection.

## 2. Data Generation Configuration

| Parameter                         | Value                      |
| --------------------------------- | -------------------------- |
| Source                            | Flight Dynamics simulation |
| Original flight samples           | 1015                       |
| Simulation duration               | 10 seconds                 |
| GPS sampling rate                 | 10 Hz                      |
| GPS sampling interval             | 0.1 seconds                |
| Total GPS samples                 | 101                        |
| Position noise standard deviation | 2.5 m                      |
| Velocity noise standard deviation | 0.1 m/s                    |
| Fault type                        | GPS Signal Loss            |
| Fault start time                  | 4 seconds                  |
| Fault end time                    | 6 seconds                  |
| Affected samples                  | 20                         |

The fault interval is defined as [4, 6), meaning that GPS measurements are unavailable from 4.0 seconds through 5.9 seconds.

## 3. Dataset Structure

**File:** `dataset/GPS_Signal_Loss_Dataset.csv`

The dataset contains 101 rows and 10 columns.

| Column             | Description                                         |
| ------------------ | --------------------------------------------------- |
| Time               | GPS timestamp (seconds)                             |
| Position_1         | First position component (m)                        |
| Position_2         | Second position component (m)                       |
| Position_3         | Third position component (m)                        |
| Velocity_1         | First velocity component (m/s)                      |
| Velocity_2         | Second velocity component (m/s)                     |
| Velocity_3         | Third velocity component (m/s)                      |
| GPS_Available      | GPS measurement availability                        |
| TimeSinceLastValid | Time since the last valid GPS measurement (seconds) |
| FaultLabel         | Fault classification label                          |

Position component names are kept generic because the coordinate-axis convention has not yet been confirmed.

## 4. Fault Labels

| Label | Meaning         | Samples |
| ----- | --------------- | ------: |
| 0     | Healthy GPS     |      81 |
| 1     | GPS Signal Loss |      20 |

## 5. Important Notes for AI Integration

- Missing GPS position and velocity measurements are represented by NaN during signal loss.
- `GPS_Available` directly indicates whether a GPS measurement is available.
- `FaultLabel` is derived directly from GPS availability.
- `TimeSinceLastValid` also reflects the signal-loss condition.

The AI team should carefully select input features according to the intended detection objective. Using `GPS_Available` as an input to predict `FaultLabel` would cause direct target leakage.

## 6. Dataset Limitations

- This dataset represents one simulation run and one GPS Signal Loss scenario.
- It contains 101 samples and is intended as an initial data-generation and integration sample.
- It is not sufficient by itself to establish robust AI training or generalization performance.
- Position and velocity noise values are simulation parameters and have not been validated against a specific GPS receiver.

## 7. Folder Structure

```text
GPS_Signal_Loss/
├── README.md
├── scripts/
│   └── extractGPSSignalLossFeatures.m
└── dataset/
    └── GPS_Signal_Loss_Dataset.csv
```

## 8. Responsibility

The Navigation track is responsible for GPS simulation, GPS Signal Loss fault injection, analysis, and dataset extraction.

AI model design, training, and evaluation are outside the scope of this delivery.
