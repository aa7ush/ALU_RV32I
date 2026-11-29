# 32-Bit RV32I-Compliant Arithmetic Logic Unit (ALU)

Synthesizable 32-bit combinational ALU designed in Verilog HDL, supporting all arithmetic, logical, shift, and comparison operations required by the RISC-V RV32I base integer instruction set.

## Supported Operations

| `alu_ctrl` | Operation | Description | Flags Affected |
| :--- | :--- | :--- | :--- |
| `4'b0000` | `ADD` | `a + b` | `zero`, `lt`, `ltu` |
| `4'b0001` | `SUB` | `a - b` | `zero`, `lt`, `ltu` |
| `4'b0010` | `SLL` | `a << b[4:0]` (Logical Left Shift) | `zero`, `lt`, `ltu` |
| `4'b0011` | `SLT` | `(signed)a < (signed)b ? 1 : 0` | `zero`, `lt`, `ltu` |
| `4'b0100` | `SLTU` | `(unsigned)a < (unsigned)b ? 1 : 0` | `zero`, `lt`, `ltu` |
| `4'b0101` | `XOR` | `a ^ b` | `zero`, `lt`, `ltu` |
| `4'b0110` | `SRL` | `a >> b[4:0]` (Logical Right Shift) | `zero`, `lt`, `ltu` |
| `4'b0111` | `SRA` | `(signed)a >>> b[4:0]` (Arithmetic Right Shift) | `zero`, `lt`, `ltu` |
| `4'b1000` | `OR` | `a | b` | `zero`, `lt`, `ltu` |
| `4'b1001` | `AND` | `a & b` | `zero`, `lt`, `ltu` |

## Verification & Synthesis Flow

1. **RTL Simulation:** Verified using Icarus Verilog (`iverilog`) and GTKWave with a self-checking testbench (`tb/alu_tb.v`) covering signed/unsigned boundary conditions, arithmetic sign-extension, and overflow wrap-around.
2. **Logic Synthesis:** Synthesized via Yosys (`synth/alu_stat.txt`) confirming purely combinational gate mapping with zero inferred latches (`$dlatch = 0`).
3. **Gate-Level Simulation (GLS):** Re-simulated the post-synthesis netlist (`synth/alu_netlist.v`) against `simcells.v` using the identical self-checking testbench with 100% pass rate.

![RTL Simulation Waveform](docs/alu_waveform.png)

## Quick Start

```bash
# Run RTL Simulation
iverilog -o alu_sim rtl/alu.v tb/alu_tb.v
vvp alu_sim

# Run Yosys Synthesis
yosys -p "read_verilog rtl/alu.v; synth -top alu; write_verilog synth/alu_netlist.v; stat"