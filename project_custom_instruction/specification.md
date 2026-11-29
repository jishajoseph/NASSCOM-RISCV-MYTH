# XDOTRELU4 instruction specification

`XDOTRELU4 rd, rs1, rs2` computes `max(0, sum(a[i]*w[i] for i=0..3))` with signed 8-bit lanes packed in two 32-bit registers, least significant byte first. Output is a 32-bit integer. No bias or requantization is included.

| Field | Bits | Value |
|---|---|---|
| funct7 | 31:25 | 0000000 |
| rs2 | 24:20 | source register 2 |
| rs1 | 19:15 | source register 1 |
| funct3 | 14:12 | 000 |
| rd | 11:7 | destination register |
| opcode | 6:0 | 0001011 (custom-0) |

Examples: `xdotrelu4 x10,x11,x12` = `0x00C5850B`; `xdotrelu4 x15,x20,x21` = `0x015A078B`. Writes to x0 are suppressed by the RTL. The signed sum ranges from -65024 to 65536; 18 signed bits suffice. RTL uses 16-bit products and 32-bit sign-extended sums.

```mermaid
flowchart TD
 A[PC and instruction fetch] --> B[Decode opcode and register fields]
 B --> C[Register file read]
 C --> D[Unpack and sign extend four byte pairs]
 D --> E[Four parallel multipliers]
 E --> F[Two partial sums]
 F --> G[Final dot product]
 G --> H[ReLU]
 H --> I[Result mux and register writeback]
```

The prototype substitutes machine words at selected PCs; the shell ROM visualization retains NOP placeholders. This is not a complete RV32IM implementation or a toolchain extension. Novelty relative to all existing extensions has not been established. ReLU is valid after the complete dot product, not independently on partial sums of longer convolutions.
