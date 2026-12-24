import os

os.makedirs("docs/diagrams", exist_ok=True)

svg = """<svg xmlns="http://www.w3.org/2000/svg" width="820" height="340" viewBox="0 0 820 340">
  <rect width="820" height="340" fill="#0f172a" rx="10"/>
  <text x="410" y="34" fill="#f8fafc" font-size="18" font-family="sans-serif" text-anchor="middle" font-weight="bold">RV32I Parameterized ALU (Verilog-2001)</text>
  <rect x="30" y="75" width="150" height="190" fill="#1e293b" stroke="#38bdf8" rx="8"/>
  <text x="105" y="105" fill="#7dd3fc" font-size="13" font-family="sans-serif" text-anchor="middle" font-weight="bold">Inputs</text>
  <text x="105" y="140" fill="#e2e8f0" font-size="12" font-family="monospace" text-anchor="middle">a [W-1:0]</text>
  <text x="105" y="170" fill="#e2e8f0" font-size="12" font-family="monospace" text-anchor="middle">b [W-1:0]</text>
  <text x="105" y="200" fill="#e2e8f0" font-size="12" font-family="monospace" text-anchor="middle">alu_op [3:0]</text>
  <rect x="255" y="70" width="310" height="205" fill="#1e293b" stroke="#a78bfa" rx="8"/>
  <text x="410" y="98" fill="#c4b5fd" font-size="13" font-family="sans-serif" text-anchor="middle" font-weight="bold">Execution Datapath (W=32)</text>
  <rect x="275" y="116" width="270" height="40" fill="#0f172a" stroke="#64748b" rx="5"/>
  <text x="410" y="141" fill="#f8fafc" font-size="12" font-family="monospace" text-anchor="middle">Shared Adder / Subtractor (ADD/SUB)</text>
  <rect x="275" y="166" width="270" height="36" fill="#0f172a" stroke="#64748b" rx="5"/>
  <text x="410" y="189" fill="#f8fafc" font-size="12" font-family="monospace" text-anchor="middle">Logic (AND/OR/XOR) &amp; Shifters</text>
  <rect x="275" y="212" width="270" height="44" fill="#0f172a" stroke="#64748b" rx="5"/>
  <text x="410" y="239" fill="#f8fafc" font-size="12" font-family="monospace" text-anchor="middle">Comparators (SLT/SLTU) &amp; Flag Gen</text>
  <rect x="640" y="75" width="150" height="190" fill="#1e293b" stroke="#34d399" rx="8"/>
  <text x="715" y="105" fill="#6ee7b7" font-size="13" font-family="sans-serif" text-anchor="middle" font-weight="bold">Outputs &amp; Flags</text>
  <text x="715" y="138" fill="#e2e8f0" font-size="12" font-family="monospace" text-anchor="middle">result [W-1:0]</text>
  <text x="715" y="164" fill="#e2e8f0" font-size="12" font-family="monospace" text-anchor="middle">zero, carry</text>
  <text x="715" y="190" fill="#e2e8f0" font-size="12" font-family="monospace" text-anchor="middle">negative, overflow</text>
  <text x="715" y="216" fill="#fde047" font-size="12" font-family="monospace" text-anchor="middle">invalid_op</text>
  <line x1="180" y1="170" x2="255" y2="170" stroke="#38bdf8" stroke-width="2"/>
  <line x1="565" y1="170" x2="640" y2="170" stroke="#34d399" stroke-width="2"/>
  <text x="410" y="310" fill="#94a3b8" font-size="12" font-family="sans-serif" text-anchor="middle">Yosys 0.71 Techmapped: 1,561 cells (AND 525, MUX 438, OR 384, XOR 164, NOT 50)</text>
</svg>
"""
with open("docs/diagrams/alu_block_diagram.svg", "w") as f:
    f.write(svg)

counts = [
    ("AND", 525, "#38bdf8"),
    ("MUX", 438, "#a78bfa"),
    ("OR", 384, "#34d399"),
    ("XOR", 164, "#fbbf24"),
    ("NOT", 50, "#f87171"),
]
max_c = max(c[1] for c in counts)
bars = []
for i, (name, val, col) in enumerate(counts):
    y = 75 + i * 44
    w = int((val / max_c) * 460)
    bars.append(f'<text x="115" y="{y+20}" fill="#e2e8f0" font-size="13" font-family="monospace" text-anchor="end">{name}</text>')
    bars.append(f'<rect x="130" y="{y+4}" width="{w}" height="24" fill="{col}" rx="4"/>')
    bars.append(f'<text x="{138+w}" y="{y+21}" fill="#f8fafc" font-size="12" font-family="monospace">{val}</text>')

chart_svg = f"""<svg xmlns="http://www.w3.org/2000/svg" width="700" height="315" viewBox="0 0 700 315">
  <rect width="700" height="315" fill="#0f172a" rx="10"/>
  <text x="350" y="36" fill="#f8fafc" font-size="17" font-family="sans-serif" text-anchor="middle" font-weight="bold">Yosys 0.71 Post-Opt Cell Breakdown (Total: 1,561)</text>
  {''.join(bars)}
</svg>
"""
with open("docs/diagrams/yosys_cell_breakdown.svg", "w") as f:
    f.write(chart_svg)

print("Generated SVG diagrams in docs/diagrams/")
