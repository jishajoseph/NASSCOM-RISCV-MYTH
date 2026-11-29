# Verification results

| Test | Packed rs1 | Packed rs2 | Dot sum | Expected output |
|---|---|---|---:|---:|
| Positive | 05FC0302 | 04030201 | 16 | 16 |
| Negative | FBFCFDFE | 04030201 | -40 | 0 |
| Zero | FD04FE04 | 04030201 | 0 | 0 |
| Maximum positive | 80808080 | 80808080 | 65536 | 65536 |
| Maximum negative | 80808080 | 7F7F7F7F | -65024 | 0 |
| Alternate registers x20,x21 to x15 | 05FC0302 | 04030201 | 16 | 16 |

These are the expected values checked by the saved testbenches. Earlier user-supplied waveforms support the functional tests; not every test has an archived PASS log. The alternate-register waveform and final standard benchmark evidence were supplied in chat but are not present as dedicated screenshot folders in this archive. Both final benchmarks reported PASS in Makerchip in the conversation. No new simulation was run during packaging.

| Metric | Standard RV32IM subset | Custom |
|---|---:|---:|
| Initialization cycles | 4 | 4 |
| Compute cycles | 24 | 1 |
| Total cycles | 28 | 5 |
| Counted instructions | 28 | 5 |
| Output | 16 | 16 |

Compute cycle reduction: 95.83%; total cycle reduction: 82.14%. Cycle ratios: 24x and 5.6x respectively. Reset and final NOP excluded. These are cycle counts for the specific single-cycle models and instruction sequence, not physical timing, area, power or general application speedup.
