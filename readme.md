
# EE 705 - VLSI Design Lab

Spring Semester, 2026
Course Instructor: Prof. Laxmeesha Somappa

This repository contains the solutions for the given assignments with the required documents.

For the given assignment, verilog design along with the testbench to be designed and tested. In the lab session the generated bitstream file should be programmed and verified in the Pynq-Z2 board.

## Pre-requisites

- Icarus Verilog (for local simulation)
- GTKWave
- Vivado

## Resources

- [Vivado Installation 🔗](https://ee705-vlsi-design-lab.readthedocs.io/en/latest/Vivado_Installtion/index.html)
- [Vivado on mac 🔗](https://github.com/ichi4096/vivado-on-silicon-mac)
- [Pynq-Z2 Manual 🔗](https://www.mouser.com/datasheet/2/744/pynqz2_user_manual_v1_0-1525725.pdf)

## simulation script

For quick verilog design verification, utilize the `simulate.sh` script. The script will identify all the required design files in the same directory, no need to include it in the design.

The usage of the script is as follows.

```
    ./simulate.sh testbench [wave]
```

### Example

If you want to open gtkwave, use wave as argument

```
    ./simulate.sh multiplier_tb wave
```

## Repository Structure

- **a1_adders** - Assignment 1: Design of Adders like Brent Kung, Carry Look Ahead Adder.
- **a2_shift_mult** - Assignment 2: Design of Logarithmic Barrel Shifter and Dadda Multiplier.
- **a3_axi_bram** - Assignment 3: Design of AXI4 Lite protocol and AXI-BRAM interface.
- **cp1_riscv_soc** - Course Project 1: Design of Mini RISC-V SoC with a Hardware Accelerator.
- **xx/docs/** - This folder contains the assignment problem statement and the detailed report about the solutions.