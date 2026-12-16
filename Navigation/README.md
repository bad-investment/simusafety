# Navigation Track

## Overview

This directory contains the Navigation track implementation for the UAV graduation project.

The main objective is to model navigation sensors, simulate sensor faults, analyze their effects, and prepare datasets for AI-based fault detection.

## Project Structure

```text
Navigation/
├── Common/
├── Data/
│   └── Flight_Dynamics/
├── Data_Extraction/
├── Fault_Analysis/
├── Fault_Injection/
│   └── GPS_Signal_Loss/
├── Reference_Data/
├── Results/
├── Sensor_Modeling/
├── Simulation/
└── Tests/
```

## Data Source

Flight dynamics reference data is provided by the Flight Dynamics track.

The original file is maintained in the `flight-dynamics` branch and is excluded from Git tracking in this branch.

Required local file:

`Data/Flight_Dynamics/Flight_Dynamics_Delivery.mat`

Team members must obtain this file from the Flight Dynamics track before running the Navigation scripts.

## Implementation Workflow

1. Load and validate flight dynamics data.
2. Model healthy GPS measurements.
3. Implement GPS signal loss fault injection.
4. Analyze healthy and faulty GPS behavior.
5. Extract features and generate labels.
6. Export datasets for AI-based fault detection.

## Tools

- MATLAB: Navigation sensor modeling, fault injection, and data processing.
- Python: AI-based fault detection (handled by the AI track).

## Current Development Scope

The initial implementation focuses on GPS Signal Loss. Additional navigation sensor faults may be added later.
