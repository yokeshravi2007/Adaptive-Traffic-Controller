# Adaptive Traffic Controller Using Verilog HDL

## Project Overview

An FPGA-based traffic management system developed using Verilog HDL. The system coordinates two four-way traffic junctions using green-wave synchronization, shared pedestrian arbitration, and emergency override.

## System Features

- Two coordinated traffic junctions (A and B).
- North-South and East-West traffic signal sequencing.
- Green-wave coordination between junctions.
- Round-robin pedestrian request arbitration.
- Emergency override with all-red traffic signals.
- Modular Verilog HDL architecture.

## Project Architecture

| Module | Description |
|:---|:---|
| `junction_a.v` | Junction A traffic controller |
| `junction_b.v` | Junction B traffic controller |
| `green_wave_coordinator.v` | Coordinates green-wave timing |
| `pedestrian_arbiter.v` | Manages pedestrian requests fairly |
| `emergency_controller.v` | Handles emergency override |
| `traffic_controller_top.v` | Integrates all modules |

## Project Structure

```text
Adaptive-Traffic-Controller/
│
├── rtl/
│   ├── junction_a.v
│   ├── junction_b.v
│   ├── green_wave_coordinator.v
│   ├── pedestrian_arbiter.v
│   ├── emergency_controller.v
│   └── traffic_controller_top.v
│
├── testbench and simulation/
│   ├── traffic_controller_tb.v
│   └── adaptive_traffic_signal_waveform.png
│
└── README.md
```

## Simulation

The testbench is intended to verify:

- Normal traffic operation.
- Pedestrian requests from both junctions.
- Simultaneous pedestrian requests.
- Emergency override operation.
- Reset functionality.
- Traffic signal safety.

Simulation waveforms will be included in the `testbench and simulation/` folder.

## Development Tools

- **Verilog HDL** – Hardware description language.
- **Xilinx ISE** – FPGA design and synthesis.
- **ModelSim** – HDL simulation and verification.

## Project Status

RTL development and initial simulation preparation are in progress. Integration and verification are ongoing.

## Author

**YOKESH R**
