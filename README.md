# RV32I Parameterized ALU (Verilog-2001)

Parameterized **Verilog-2001** RV32I-aligned ALU verified with `iverilog` + `GTKWave` and synthesized with **Yosys 0.71**.

![ALU Block Diagram](docs/diagrams/alu_block_diagram.svg)

- **Datapath:** Parameterized width `W` (default `32`), shared adder/subtractor, logic ops, shifters, comparators, flags (`zero`, `carry`, `negative`, `overflow`, `invalid_op`).
- **Waveforms:** `docs/waveforms/alu_waves.gtkw` (paired with `sim/alu.vcd`).
- **Files:** `rtl/alu.v`, `sim/tb_alu.v`, `synthesis/netlist/alu_synth.v`, `synthesis/reports/yosys_stat.txt`, `scripts/gen_docs.py`.

## Synthesis Summary (Yosys 0.71)

![Yosys Cell Breakdown](docs/diagrams/yosys_cell_breakdown.svg)

- **Cells:** 1,561 (`$_AND_` 525, `$_MUX_` 438, `$_OR_` 384, `$_XOR_` 164, `$_NOT_` 50)
- **Wires / Ports:** 606 wires (1,872 bits), 9 ports (105 bits), **0 latches**
