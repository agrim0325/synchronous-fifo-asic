
# Synchronous FIFO: RTL-to-GDSII ASIC Implementation and PPA Optimization

## Overview

A parameterized synchronous FIFO designed in Verilog and implemented through a complete ASIC physical design flow using OpenLane 2, OpenROAD, Yosys and the SkyWater 130nm PDK.

The project explores multi-corner static timing analysis, frequency scaling, power-performance-area trade-offs, RTL-level optimization and physical timing closure.

## Architecture

- Default depth: 8 entries
- Data width: 16 bits
- Storage capacity: 128 bits
- Independent read and write pointers
- Occupancy-based FULL and EMPTY flags
- Synchronous active-low reset
- Simultaneous read and write support subject to FIFO status
- Self-checking functional verification

## Implementation Flow

RTL Design → Functional Simulation → Logic Synthesis → Floorplanning → Power Planning → Placement → Clock Tree Synthesis → Routing → Parasitic Extraction → Static Timing Analysis → Physical Verification → GDSII

## Tools

| Tool | Purpose |
|---|---|
| Verilog | RTL design |
| Icarus Verilog | Functional verification |
| Yosys | Logic synthesis |
| OpenLane 2 | ASIC implementation flow |
| OpenROAD | Physical implementation |
| OpenSTA | Static timing analysis |
| SkyWater SKY130 | 130nm process technology |
| KLayout | GDSII visualization |
| Python | PPA report automation |

## Frequency Exploration

| Frequency | Setup Slack | Hold Slack | Setup Violations | Estimated Power |
|---|---:|---:|---:|---:|
| 50 MHz | +11.339 ns | +0.107 ns | 0 | 1.407 mW |
| 100 MHz | +3.373 ns | +0.105 ns | 0 | 2.800 mW |
| 200 MHz | -0.478 ns | +0.104 ns | 254 | 5.616 mW |
| 200 MHz (RTL optimized) | -0.233 ns | +0.105 ns | 24 | 5.861 mW |
| 181.82 MHz (final) | +0.224 ns | +0.110 ns | 0 | 5.475 mW |

## Timing Closure and Optimization

Post-route STA identified a critical path originating from the synchronous reset input, involving a high-fanout buffer network and memory write-control logic.

The memory-write process was separated from resettable control logic, eliminating unnecessary direct reset gating. Reset continues to invalidate stored contents by resetting the occupancy counter and read/write pointers.

At the same 200 MHz target, the optimization achieved:

- 90.55% reduction in reported setup violations
- 94.56% reduction in total negative setup slack magnitude
- 51.2% reduction in the worst setup timing deficit
- Positive hold slack maintained

Subsequent clock-target adjustment and physical slew optimization achieved setup, hold and electrical constraint closure at 181.82 MHz across nine analyzed IPVT corners.

## Final Implementation Results

| Parameter | Result |
|---|---:|
| Technology | SKY130, 130nm |
| Clock period | 5.5 ns |
| Target frequency | 181.82 MHz |
| Standard-cell count | 1,175 |
| Standard-cell area | 9,210.08 µm² |
| Die area | 40,000 µm² |
| Core utilization | 27.62% |
| Routed wirelength | 18,378 µm |
| Estimated total power | 5.475 mW |
| Worst setup slack | +0.2235 ns |
| Worst hold slack | +0.1097 ns |
| Setup and hold violations | 0 |
| Maximum slew violations | 0 |
| Maximum capacitance violations | 0 |
| DRC errors | 0 |
| LVS errors | 0 |

## Functional Verification

The self-checking testbench uses a reference FIFO model to verify:

- FIFO ordering
- Overflow and underflow prevention
- Zero-valued data
- Simultaneous read and write operations
- Randomized transactions
- Reset during active traffic

The optimized design passed 531 checked FIFO cycles, including the directed reset stress test.

## Automation

`compare_ppa.py` extracts implementation metrics from OpenLane JSON reports and generates a consolidated CSV comparison across available experiments.

## Reproducing the Final Design

Install OpenLane 2, Docker and the compatible SKY130 PDK.

Functional verification commands:

    iverilog -g2012 -s sync_fifo_tb -o fifo_test rtl/sync_fifo_opt.v testbench/sync_fifo_reset_tb.sv
    vvp fifo_test

Final ASIC implementation:

    openlane --dockerized --pdk sky130A --run-tag final_5p5ns config_final_5p5ns.json

PPA comparison:

    python compare_ppa.py

## Limitations

The reported results are tool-derived implementation estimates, not measurements from fabricated silicon. Timing checks use OpenLane-generated constraints. Chip-level IR-drop modeling is limited because explicit power-source locations are not provided.

## Reference

The initial project concept was inspired by an existing synchronous FIFO RTL-to-GDSII repository: https://github.com/Prachi-1511/synchronous-fifo. The RTL, verification, implementation runs and optimization experiments in this project were developed separately.

## Final GDSII Layout

![Final ASIC layout](layout.png)
