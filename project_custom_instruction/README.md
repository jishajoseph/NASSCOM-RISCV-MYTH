# XDOTRELU4: Custom RISC-V instruction for fused INT8 dot product and ReLU

VSD RISC-V MYTH workshop project. A TL-Verilog educational processor prototype implements a packed four-lane signed INT8 dot product followed by ReLU and compares it with an equivalent scalar RV32IM-subset instruction sequence.

## Reproduce in Makerchip

Open or paste a `.tlv` file into Makerchip, compile with Ctrl+Enter and inspect the simulation log and waveforms. The programs use the external workshop shell library specified in each source. Start with `rtl/baseline_core.tlv`, then `rtl/lui_core.tlv`, then `rtl/custom_xdotrelu4_core.tlv`. Functional and intermediate standard tests are in `tests/`. Run the two final programs in `benchmarks/` for the cycle comparison.

## Architecture and results

See [instruction specification](specification.md) for encoding and datapath and [verification results](results/verification.md) for test vectors and limitations.

| Metric | Standard | Custom |
|---|---:|---:|
| Compute cycles | 24 | 1 |
| Total cycles | 28 | 5 |
| Output | 16 | 16 |

![Custom execution](images/custom_benchmark/custom_benchmark_execution.png)

![Custom counters](images/custom_benchmark/custom_benchmark_instruction_count.png)

![Custom total cycles](images/custom_benchmark/custom_benchmark_cycle_count.png)

![Custom registers](images/custom_benchmark/custom_benchmark_registers.png)

![Custom simulation log](images/custom_benchmark/custom_benchmark_pass.png)

## Scope

The comparison is specific to the simulated instruction sequence. Physical FPGA timing, area and power are not measured. Instruction words are injected at fetch, and the ROM visualization shows placeholders. The design is a workshop prototype, not a claim of research novelty or a complete CNN accelerator.

## Files

- `rtl/`: baseline, LUI and custom processor
- `tests/`: functional and intermediate tests
- `benchmarks/`: final comparison programs
- `images/`: supplied screenshots grouped by experiment
- `results/`: results and original-to-organized file manifest

The top-level TLV copies from the submitted archive are retained byte-for-byte. Nested duplicate code copies are excluded; one nested custom-core copy differs from the top-level custom implementation and is the LUI-stage version. Unidentified screenshot names are retained rather than guessed.
