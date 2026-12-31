![UART Clock Mismatch Results](results/uart_clock_mismatch.png)
# UART Receiver Clock Mismatch Analysis

An experimental verification project investigating how differences between transmitter and receiver clock frequencies affect UART communication reliability.

## Overview

UART communication requires the transmitter and receiver to use compatible baud-rate timing. When their actual clock frequencies differ, the receiver's sampling point gradually shifts, potentially causing incorrect data reception.

This project investigates the behavior of a UART receiver under different clock mismatch conditions using Verilog simulation.

## Objectives

- Evaluate UART receiver reliability under clock frequency mismatch.
- Test multiple mismatch percentages.
- Identify the observed failure boundary.
- Analyze how accumulated sampling drift affects received data.

## Test Configuration

| Parameter | Value |
|---|---:|
| Nominal clock frequency | 50 MHz |
| Baud rate | 11520 |
| Data bits | 8 |
| Stop bits | 1 |
| Bytes per test | 256 |
| Simulation tool | Icarus Verilog |

The transmitter uses its nominal 50 MHz clock. The receiver's physical clock frequency is varied while its nominal configuration remains unchanged.

## Experimental Results

| RX Clock Mismatch | Passed | Failed |
|---:|---:|---:|
| 1% | 256 | 0 |
| 2% | 256 | 0 |
| 3% | 256 | 0 |
| 4% | 256 | 0 |
| 4.5% | 256 | 0 |
| 4.75% | 256 | 0 |
| 4.875% | 256 | 0 |
| 5% | 256 | 0 |
| 5.5% | 256 | 0 |
| 5.75% | 128 | 128 |
| 6% | 128 | 128 |

## Key Findings

- The receiver successfully decoded all 256 bytes at mismatch levels up to 5.5% in these experiments.
- At 5.75%, the receiver began experiencing significant data corruption.
- At 6%, 128 of 256 bytes failed.
- Incorrect sampling positions caused by accumulated timing drift explain the observed failures.

**Important:** These results represent this specific RTL implementation and test configuration. They should not be interpreted as a universal UART clock tolerance specification.

## Repository Structure

```text
uart-clock-mismatch-analysis/
├── rtl/
│   ├── uart_tx.v
│   └── uart_rx.v
├── test/
│   ├── tb_clock_mismatch_1pct_256.v
│   ├── tb_clock_mismatch_2pct_256.v
│   ├── tb_clock_mismatch_3pct_256.v
│   ├── tb_clock_mismatch_4pct_256.v
│   └── ...
├── results/
│   └── uart_clock_mismatch_report.md
└── README.md
```

## Running the Simulations

Install Icarus Verilog:

```bash
sudo apt update
sudo apt install iverilog
```

Example: compile and run the 5% mismatch test.

```bash
iverilog -g2012 -o work/mismatch_5pct.bin \
rtl/uart_tx.v \
rtl/uart_rx.v \
test/tb_clock_mismatch_5pct_256.v

vvp work/mismatch_5pct.bin
```

Create the `work` directory first if it does not exist:

```bash
mkdir -p work
```

## Tools and Technologies

- Verilog HDL
- Icarus Verilog
- GTKWave (optional waveform inspection)
- Linux / WSL
- Git and GitHub

## Future Improvements

- Add waveform-based timing analysis.
- Test additional mismatch values around the observed failure boundary.
- Investigate oversampling and center-of-bit sampling.
- Explore adaptive baud-rate recovery.
- Compare different UART receiver architectures.

## Author

**Henok Demissie**

[GitHub Profile](https://github.com/Henok-Demissie)

---

*This project is an experimental study of UART receiver timing behavior under clock frequency mismatch.*
