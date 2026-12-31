# UART Receiver Clock Mismatch Experiment

## 1. Objective
Evaluate UART receiver reliability when its actual clock frequency differs from the nominal clock frequency.

## 2. Test Configuration
- Nominal clock frequency: 50 MHz
- Baud rate: 11520
- Data bits: 8
- Stop bits: 1
- Bytes tested per experiment: 256
- TX and RX use independent physical clocks.
- TX uses the nominal 50 MHz clock.
- RX uses the nominal clock setting while its physical clock is varied.

## 3. Results

| Clock mismatch | Passed | Failed | Timeouts |
|---|---:|---:|---:|
| 1% | 256 | 0 | 0 |
| 2% | 256 | 0 | 0 |
| 3% | 256 | 0 | 0 |
| 4% | 256 | 0 | 0 |
| 4.5% | 256 | 0 | 0 |
| 4.75% | 256 | 0 | 0 |
| 4.875% | 256 | 0 | 0 |
| 5% | 256 | 0 | 0 |
| 5.5% | 256 | 0 | 0 |
| 5.75% | 128 | 128 | 0 |
| 6% | 128 | 128 | 0 |

## 4. Analysis
The receiver successfully decoded all 256 bytes through the tested 5.5% mismatch condition.

At 5.75%, only 128 of 256 bytes passed. At 6%, the same partial-failure pattern occurred.

The diagnostic output at 5.75% showed the transmitter entering its stop state while the receiver was still processing its final data bit. This is evidence of accumulated sampling-time drift.

## 5. Conclusion
Under this specific simulation configuration, the tested receiver passed all bytes at 5.5% clock mismatch but did not reliably decode all bytes at 5.75%.

This is an experimentally observed boundary, not a universal UART tolerance specification.

## 6. Limitations
- Results depend on the selected baud rate, clock frequencies, data patterns, and testbench.
- The original UART RTL was not modified.
- No baud-rate recovery or adaptive sampling fix was implemented.
- Further testing is needed to establish behavior across other configurations.
