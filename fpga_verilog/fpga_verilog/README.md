# FPGA PWM Motor Controller — Intel DE1-SoC (Verilog)

> A synthesisable PWM-based DC motor speed controller implemented in Verilog, targeting the **Intel/Altera DE1-SoC** board using **Quartus Prime**.

---

## Overview

This project implements a closed-loop PWM motor speed controller on an FPGA. A configurable duty-cycle register drives a PWM output signal; an FSM manages operational states (IDLE, RUN, BRAKE, FAULT). The design is fully synthesisable and was verified in both ModelSim simulation and on hardware.

```
50 MHz Clock
     │
     ▼
┌─────────────┐     duty_cycle[7:0]    ┌────────────┐
│  PWM Gen    │◄──────────────────────│  Control   │
│  (1 kHz)   │                        │  FSM       │
└─────┬───────┘                        └────────────┘
      │ pwm_out                              ▲
      ▼                                      │
  H-Bridge                            SW[7:0] / KEY[1:0]
  (Motor)                             (DE1-SoC)
```

---

## Features

- **PWM generator**: configurable frequency (default 1 kHz), 8-bit duty cycle resolution
- **Control FSM**: IDLE → RUN → BRAKE → FAULT with KEY-based transitions
- **7-segment display**: shows current duty cycle in hex on HEX0/HEX1
- **LED indicators**: reflect FSM state on LEDR[3:0]
- **Simulation testbench**: ModelSim-compatible, includes waveform assertions

---

## File Structure

```
fpga_verilog/
├── rtl/
│   ├── pwm_generator.v        # Core PWM module
│   ├── control_fsm.v          # Motor state machine
│   ├── hex_decoder.v          # 7-segment display driver
│   └── top_level.v            # Top-level integration
├── sim/
│   ├── tb_pwm_generator.v     # PWM testbench
│   └── tb_top_level.v         # Full system testbench
├── constraints/
│   └── de1_soc_pins.qsf       # Pin assignments for DE1-SoC
├── quartus/
│   └── motor_ctrl.qpf         # Quartus project file
└── docs/
    ├── block_diagram.png
    └── waveforms.png
```

---

## Tools

| Tool | Version |
|------|---------|
| Quartus Prime Lite | 21.1 |
| ModelSim-Altera | 10.5b |
| Target Device | Cyclone V (5CSEMA5F31C6) |
| Board | Intel DE1-SoC |

---

## How to Use

### Simulate
```bash
# In ModelSim
vlog rtl/pwm_generator.v sim/tb_pwm_generator.v
vsim tb_pwm_generator
run -all
```

### Synthesise & Program
1. Open `quartus/motor_ctrl.qpf` in Quartus Prime
2. Run Analysis & Synthesis → Fitter → Assembler
3. Program `.sof` to DE1-SoC via JTAG using Programmer tool

### On-Board Controls

| Input | Function |
|-------|----------|
| `SW[7:0]` | Set duty cycle (0–255) |
| `KEY[0]`  | Start motor (RUN) |
| `KEY[1]`  | Brake / return to IDLE |
| `SW[9]`   | Simulate fault condition |

---

## Resource Utilisation (Post-Fit)

| Resource | Used | Available |
|----------|------|-----------|
| ALMs | 312 | 32,070 |
| Registers | 48 | — |
| PLLs | 0 | 6 |

---

## Author

Madhav — ECE / Robotics & Mechatronics, Monash University
