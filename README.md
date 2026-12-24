# UART Transmitter and Receiver in Verilog

A simple UART (Universal Asynchronous Receiver/Transmitter) written in Verilog. It includes a transmitter, a receiver with 16x oversampling, a baud rate generator, and a self-checking loopback testbench.

## Specifications

| Parameter | Value |
|---|---|
| Frame format | 8N1 (8 data bits, no parity, 1 stop bit) |
| Bit order | Least significant bit first |
| Baud rate | 9600 |
| Clock frequency | 50 MHz |
| Receiver oversampling | 16x |
| Reset | Synchronous, active high |

## Architecture

The top module connects the transmitter output directly to the receiver input (loopback), so each byte sent should come back on `data_out`.

```
              +---------------------+
   clk, rst ->| baud_rate_generator |
              +---------------------+
                 | tx_ena      | rx_ena
                 v             v
            +-------------+  temp_tx  +----------+
 data_in -->| transmitter |---------->| reciever |--> data_out
      wr -->|             |  (serial) |          |--> done
            +-------------+           +----------+
```

### Modules

| Module | Description |
|---|---|
| `uart_top` | Top level, connects the three modules in loopback |
| `baud_rate_generator` | Generates one-clock enable pulses: `tx_ena` once per bit and `rx_ena` 16 times per bit |
| `transmitter` | Converts a parallel byte into a serial frame |
| `reciever` | Samples the serial line and rebuilds the byte |
| `tb_uart_top` | Self-checking testbench |

### Top-level ports

| Port | Direction | Width | Description |
|---|---|---|---|
| `clk` | Input | 1 | System clock |
| `rst` | Input | 1 | Synchronous reset, active high |
| `wr` | Input | 1 | Write request, hold HIGH until `done` |
| `data_in` | Input | 8 | Byte to transmit |
| `done` | Output | 1 | One-clock pulse when a byte has been received |
| `data_out` | Output | 8 | Received byte |

## How it works

### Frame

The line is HIGH when idle. Example for `0x41`:

```
Idle | Start | D0 D1 D2 D3 D4 D5 D6 D7 | Stop | Idle
  1  |   0   |  1  0  0  0  0  0  1  0 |  1   |  1
```

### State machines

The transmitter and receiver use the same four states:

```
IDLE -> START -> DATA (8 bits) -> STOP -> IDLE
```

- **Transmitter:** saves `data_in` when `wr` is HIGH, then sends one bit on each `tx_ena` pulse.
- **Receiver:** detects the LOW start bit, waits one bit period, then samples each data bit near its middle by counting `rx_ena` pulses.

### Baud rate calculation

```
tx_ena period = 50,000,000 / 9600        = 5208 clocks
rx_ena period = 50,000,000 / (9600 x 16) = 326 clocks (rounded)
```

For a different clock or baud rate, change the counter limits in `baud_rate_generator`.

## Simulation

The testbench sends `0x41`, `0x55` and `0xA3` and compares each received byte with the one sent.

1. Create a project in Xilinx Vivado.
2. Add the design modules as design sources and `tb_uart_top` as a simulation source.
3. Select **Run Simulation > Run Behavioral Simulation**.
4. Click **Run All**. One byte takes about 1.04 ms, so the default 1000 ns run is too short.

Expected output:

```
PASS: sent 41, got 41
PASS: sent 55, got 55
PASS: sent a3, got a3
```

If `done` never goes HIGH, the testbench stops at 20 ms and prints a timeout message.

## Limitations

- `wr` must stay HIGH while a byte is being sent.
- The receiver does not reject short glitches on the line.
- There is no parity or framing error detection.
- The receiver input has no synchronizer. Add a two flip-flop synchronizer before connecting it to an external device.

## Possible improvements

- Start bit verification to reject glitches
- Framing and parity error flags
- Parameters for clock frequency and baud rate
- A `busy` output on the transmitter
- Transmit and receive FIFOs
