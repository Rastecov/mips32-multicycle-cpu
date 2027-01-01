# 32-bit Multicycle MIPS CPU in VHDL

A multicycle MIPS32 processor written in VHDL and run on a PYNQ-Z1 (Xilinx Zynq-7020). It executes 20 instructions, including hardware multiply and count-leading-ones. Programs are loaded over AXI by the Zynq's ARM core, which then checks the results in memory.

## At a glance

| | |
|---|---|
| ISA | 20-instruction subset of MIPS32, big-endian |
| Control | 25-state finite state machine |
| Cycles per instruction | 4 to 7 |
| Registers | 32 × 32-bit, two read ports and one write port, `$0` fixed at zero |
| Target | PYNQ-Z1, `xc7z020clg400-1` |
| Clock | 100 MHz, timing met with 0.354 ns of slack |
| Tools | Vivado and Xilinx SDK 2018.3 |

Resource use for the complete design, including the AXI interconnect and memory controller:

| Resource | Used | Available | Share |
|---|---|---|---|
| Slice LUTs | 1,828 | 53,200 | 3.44% |
| Slice registers | 2,208 | 106,400 | 2.08% |
| Block RAM tiles | 2 | 140 | 1.43% |
| DSP blocks | 4 | 220 | 1.82% |

## Instructions

| Group | Instructions | Cycles |
|---|---|---|
| Arithmetic and logic | `ADDU` `SUB` `AND` `ADDI` `ORI` `SLTI` | 5 |
| Shifts | `SLL` `SRA` `SLLV` | 5 |
| Count leading ones | `CLO` | 5 |
| Load upper immediate | `LUI` | 4 |
| Loads | `LW` `LH` | 7 |
| Store | `SW` | 5 |
| Branch and jump | `BNE` `J` `JR` | 4 |
| Multiply | `MULTU` | 7 |
| Move from HI and LO | `MFHI` `MFLO` | 4 |

Cycle counts were measured in simulation, from one instruction fetch to the next.

## Architecture

```mermaid
flowchart LR
    ARM[ARM core<br/>C testbench] -->|AXI| BC[AXI BRAM<br/>controller]
    ARM -->|AXI| RM[Register map<br/>CPU reset]
    BC --> BRAM[(Dual-port<br/>block RAM)]
    RM -->|reset| CPU
    BRAM <--> CPU
    subgraph CPU
        CU[Control unit<br/>FSM] -->|control signals| DP[Datapath]
        DP -->|opcode, funct, done| CU
    end
```

Instructions and data share one memory port, so the design reuses a single memory and a single ALU across cycles.

- **Datapath.** Intermediate results are held in the instruction, memory data, A, B and ALUOut registers. An eight-input multiplexer picks the write-back source: ALU, memory, CLO, LUI, HI or LO.
- **Control unit.** Every instruction starts with fetch and decode, then follows its own path through the state machine.
- **ALU.** Separate logic, arithmetic, comparator and shifter units feed a result multiplexer. The shifter is a five-stage barrel shifter.

### Instruction flow

```mermaid
stateDiagram-v2
    [*] --> Fetch_Wait
    Fetch_Wait --> Fetch
    Fetch --> Decode
    Decode --> Execute: ALU, shift, CLO
    Execute --> Writeback
    Decode --> Address: LW, LH, SW
    Address --> Memory_Write: SW
    Address --> Memory_Wait: LW, LH
    Memory_Wait --> Memory_Read
    Memory_Read --> Writeback
    Decode --> Multiply: MULTU
    Multiply --> Multiply: until done
    Multiply --> Write_HI_LO
    Decode --> Branch_or_Jump: BNE, J, JR
    Decode --> Writeback: LUI, MFHI, MFLO
    Writeback --> Fetch_Wait
    Memory_Write --> Fetch_Wait
    Write_HI_LO --> Fetch_Wait
    Branch_or_Jump --> Fetch_Wait
```

This view groups similar states. `rtl/Control_Unit.vhd` has all 25.

## Design notes

- **Synchronous memory.** Block RAM returns data one clock after the address. `Fetch_Wait` and `Memory_Wait` absorb that delay, which is why loads take 7 cycles.
- **Restarting the multiplier.** The multiplier holds its result until it is reset. The control unit keeps it in reset except during `MULTU`, so each multiply starts fresh.
- **Early branch target.** The branch address is computed during decode, which leaves the ALU free to compare registers in the next state.
- **Halfword loads.** `LH` selects the upper or lower half using address bit 1, then sign-extends it.

## Verification

### Simulation

`sim/programs/` holds Tcl scripts that load a program into memory, run the clock and note the expected memory contents. They cover every instruction, plus a signed-division program with all four sign combinations.

### Hardware

`sw/cpu_tests.c` runs on the ARM core. For each of 12 programs it:

1. Holds the CPU in reset
2. Writes the program to block RAM
3. Releases the CPU for 1 ms, then resets it again so the result cannot change
4. Compares memory with the expected values and prints PASS or FAIL over UART

| Result | Programs passing |
|---|---|
| The 12 programs in `cpu_tests.c`, run in simulation | 12 of 12 |
| Signed division, four sign combinations, in simulation | 4 of 4 |

### Example: signed division in software

The CPU has no divide instruction, so `sw/division_by_subtraction.txt` divides by repeated subtraction and fixes the signs afterward. The remainder takes the sign of the dividend.

| Dividend | Divisor | Quotient | Remainder |
|---|---|---|---|
| 100 | 7 | 14 | 2 |
| -100 | 7 | -14 | -2 |
| 100 | -7 | -14 | 2 |
| -100 | -7 | 14 | -2 |

## Building it

These steps are for Vivado and Xilinx SDK 2018.3 with a PYNQ-Z1.

1. Install the PYNQ-Z1 board files, then create an RTL project for that board (part `xc7z020clg400-1`).
2. Add every `.vhd` file in `rtl/`, `rtl/alu/` and `supplied/` as a design source. `supplied/CPU_memory.vhd` is for simulation only.
3. In **Settings > IP > Repository**, add `supplied/axi_regmap`.
4. In the Tcl console, run `source hw/design_1_bd.tcl` to create the block design.
5. Create the HDL wrapper, generate the bitstream, and export the hardware with the bitstream included.
6. In the SDK, create an application with `sw/cpu_tests.c`, program the FPGA and run it. Results print over UART at 115200 baud.

To simulate, add the files in `sim/`, set `CPU_tb` as the top module, start a behavioral simulation and source a script from `sim/programs/`.

## Files

```
rtl/             CPU top level, control unit, datapath and supporting units
rtl/alu/         ALU and its logic, comparator, shifter and multiplexer units
hw/              Vivado block design script
sim/             VHDL testbenches
sim/programs/    Tcl scripts that load and run test programs
sw/              C testbench for the ARM core, and the division program
supplied/        Files provided by the instructor (see below)
```

## Credits

Designed and built by Eraste Yacov as a course project, except for the files in `supplied/`. **Those were provided by the instructor:**

| File | Author | Role |
|---|---|---|
| `Arith_Unit.vhd` | Dr. Amr Mahmoud | 32-bit adder/subtractor inside the ALU |
| `Multiplier_AM.vhd` | Provided by the instructor | 32 × 32-bit unsigned multiplier |
| `CPU_memory.vhd` | Dr. Amr Mahmoud | Memory model for simulation |
| `axi_regmap/` | Sebastian Sabogal, SHREC | AXI register map, used by the ARM core to reset the CPU |

`sw/cpu_tests.c` follows the load, run and read-back structure of a template from the instructor.

`axi_regmap` is free software under the GNU General Public License, version 3 or later. Its license is in `supplied/axi_regmap/LICENSE`.
