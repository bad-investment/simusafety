# Flight Dynamics

## Project
AI-Enabled Virtual Flight-Test and Aviation Safety Assessment Platform

## Scope
Provide aircraft true-state data for integration with the Navigation subsystem.

## Model
- MATLAB R2022b
- Simulink Drone Reference Application
- Fixed-Wing UAV model

## Exported States

| Signal | Description | Unit |
|---|---|---|
| Position | X_e | m |
| Velocity | V_e | m/s |
| Euler Angles | Roll, Pitch, Yaw | rad |
| Angular Rates | p, q, r | rad/s |
| Acceleration | A_b | m/s^2 |

## Simulation
- Duration: 10 seconds
- Samples: 1015
- Time step: Variable-step

## Files
- Flight_Dynamics_Delivery.mat
- Flight_Dynamics_Interface.txt

## Integration
Navigation uses the exported true states as input for GPS measurement modeling and GPS signal-loss testing.

Coordinate-frame axis directions are pending verification.
