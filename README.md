# RV32I Parameterized ALU (Verilog-2001)

Parameterized **Verilog-2001** RV32I-aligned ALU verified with `iverilog` + `GTKWave` and synthesized with **Yosys 0.71**.

## Architecture
![ALU Block Diagram](docs/diagrams/alu_block_diagram.png)

## Simulation Waveform
![GTKWave Simulation](docs/waveforms/alu_waves.png)

## Synthesis Summary (Yosys 0.71)
![Yosys Cell Breakdown](docs/diagrams/yosys_cell_breakdown.png)

- **Cells:** 1,561 (`$_AND_` 525, `$_MUX_` 438, `$_OR_` 384, `$_XOR_` 164, `$_NOT_` 50)
- **Wires / Ports:** 606 wires (1,872 bits), 9 ports (105 bits), **0 latches**
- **Layout file:** `docs/waveforms/alu_waves.gtkw`
- **Report:** `synthesis/reports/yosys_stat.txt`

## Reproduce
```bash
iverilog -g2001 -o sim/tb_alu.vvp rtl/alu.v sim/tb_alu.v && vvp sim/tb_alu.vvp
gtkwave sim/alu.vcd docs/waveforms/alu_waves.gtkw
```
