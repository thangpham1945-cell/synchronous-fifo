# Synchronous FIFO

A parameterized synchronous FIFO implemented in Verilog HDL.

The design uses a single clock for read and write operations and follows the First-In, First-Out principle.

## Features

- Parameterized data width and FIFO depth
- Single-clock synchronous operation
- Independent read and write enable signals
- Full and empty flags
- Data counter
- Circular read and write pointers
- Simultaneous read and write support
- Self-checking Verilog testbench
- Simulation using Questa/ModelSim

## Interface

| Signal | Direction | Description |
|---|---|---|
| `clk` | Input | System clock |
| `rst_n` | Input | Active-low asynchronous reset |
| `wr_en` | Input | Write enable |
| `rd_en` | Input | Read enable |
| `din` | Input | Input data |
| `dout` | Output | Output data |
| `full` | Output | FIFO full flag |
| `empty` | Output | FIFO empty flag |
| `data_count` | Output | Number of valid entries |

## Project Structure

```text
synchronous-fifo/
├── rtl/
│   └── synchronous_fifo.v
├── tb/
│   └── synchronous_fifo_tb.v
├── images/
│   ├── fifo_single_write_read.png
│   ├── fifo_ordering.png
│   ├── fifo_simultaneous_rw.png
│   └── fifo_full_empty.png
├── README.md
└── .gitignore
```

## Design Description

A write is accepted when:

```verilog
wr_en && !full
```

A read is accepted when:

```verilog
rd_en && !empty
```

The status flags are generated from `data_count`:

```verilog
assign full  = (data_count == DEPTH);
assign empty = (data_count == 0);
```

When a valid read and write occur in the same clock cycle, both pointers advance while `data_count` remains unchanged.

## Test Cases

The testbench verifies:

1. Reset state
2. Single write and read
3. FIFO ordering
4. Simultaneous read and write
5. FIFO full condition
6. Write attempt while full
7. Reading all stored data
8. FIFO empty condition

## Simulation Results

### Single Write and Read

The FIFO stores `8'hA5` and returns the same value during the next valid read.

![Single Write and Read](images/fifo_single_write_read.png)

### FIFO Ordering

The testbench writes `11, 22, 33, 44` and reads back the same sequence.

![FIFO Ordering](images/fifo_ordering.png)

### Simultaneous Read and Write

The FIFO initially contains `55, 66`. During one cycle, it reads `55` and writes `77`. The remaining data is `66, 77`.

![Simultaneous Read and Write](images/fifo_simultaneous_rw.png)

### Full and Empty Conditions

The FIFO is filled with values from `00` to `0F`. The `full` flag is asserted at 16 entries. After all entries are read, the `empty` flag is asserted.

![FIFO Full and Empty](images/fifo_full_empty.png)

## Tools

- Verilog HDL
- Visual Studio Code
- Questa/ModelSim

## How to Run

```tcl
vlog rtl/synchronous_fifo.v
vlog tb/synchronous_fifo_tb.v
vsim synchronous_fifo_tb
add wave -r /*
run -all
```

## Expected Result

```text
FAIL COUNT = 0
ALL TESTS PASSED
```

## Author

Pham Minh Thang
