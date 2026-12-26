
# Stage 2: Clock divider (blink an LED at 1 Hz)

Part of my Nexys A7 controller. The design counts ticks of the 100 MHz board clock and flips LED0 every half second, so it blinks once per second.

- **Board:** Digilent Nexys A7-100T (`xc7a100tcsg324-1`)
- **Tool:** Vivado 2026.1, Verilog

## Files

| File | What it is |
| --- | --- |
| `top.v` | The clock divider |
| `testBench_clk.v` | Testbench, run with `HALF = 5` |
| `Nexys-A7-100T-Master.xdc` | Pin file: clock, LED0 and LED1 switched on |

## The maths

- Half a second = 0.5 × 100,000,000 = 50,000,000 ticks (`HALF`)
- The counter runs from 0 to 49,999,999
- 2^26 = 67,108,864 is the first power of two that is big enough, so the counter is 26 bits: `[25:0]`

## The code

### `top.v`: blink LED0 once per second

```verilog
module top #(parameter HALF = 50_000_000) (   // ticks in half a blink
    input  wire CLK100MHZ,    // 100 x 10^6 = 100 million ticks a second
    output reg  [1:0] LED = 2'b00   // 2 LEDs, both start off
    //The LED must remember if it's on or off between ticks as we are using reg instead of wire. 
    );
    
    reg [25:0] count = 0;//this is the counter, starting at 0, the memory that holds the current count. 

    always @(posedge CLK100MHZ) begin
        if (count == HALF - 1) begin
            count  <= 0;                  // start counting again
            LED[0] <= ~LED[0];            // toggle the LED
        end else begin
            count  <= count + 1;          // one more tick
        end
    end

endmodule
```

| Part of the code | What it does |
| --- | --- |
| `HALF` | Number of clock ticks in half a second |
| `count` | Remembers how many ticks have passed (26 bits) |
| `count == HALF - 1` | Checks if half a second is up |
| `count <= 0` | Starts counting again |
| `LED[0] <= ~LED[0]` | Flips the LED: on to off, or off to on |

## The simulation code

### `testBench_clk.v`: test the blink without the board

```verilog
`timescale 1ns / 1ps

module testBench_clk;
    reg clk = 0;
    wire [1:0] led;

    always #5 clk = ~clk;                 // half of a 10 ns period

    top #(.HALF(5)) uut (.CLK100MHZ(clk), .LED(led));   // tiny HALF for simulation

    initial #500 $finish;                 // stop after 500 ns
endmodule
```

| Part of the code | What it does |
| --- | --- |
| `always #5 clk = ~clk` | Makes a pretend 100 MHz clock: 5 ns low, 5 ns high |
| `.HALF(5)` | Uses 5 ticks instead of 50,000,000, so the simulation is short |
| `uut` | "Unit under test": my real `top.v` |
| `#500 $finish` | Stops after 500 ns |

**Expected result:** `led[0]` flips every 50 ns (5 ticks x 10 ns).

## The pin file

These are the 4 lines I switched on in `Nexys-A7-100T-Master.xdc`:

```tcl
set_property -dict { PACKAGE_PIN E3    IOSTANDARD LVCMOS33 } [get_ports { CLK100MHZ }];
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports {CLK100MHZ}];
set_property -dict { PACKAGE_PIN H17   IOSTANDARD LVCMOS33 } [get_ports { LED[0] }];
set_property -dict { PACKAGE_PIN K15   IOSTANDARD LVCMOS33 } [get_ports { LED[1] }];
```

- The first line says where the clock enters the chip (pin E3).
- `create_clock` tells Vivado the clock period is 10 ns, so it can check the timing.

## The circuit

![Schematic with a comment for each block](clock_divider_schematic.png)

## Problem and fix

| Problem | Cause | Fix |
| --- | --- | --- |
| The LED never toggled in simulation | `count` was `[1:0]` (2 bits), so it wrapped at 3 and never reached 4 | Made `count` 26 bits: `[25:0]` |

**Before the fix:** `count` wraps at 3 and `led[0]` stays flat.

![Waveform before the fix](waveform-before-fix.png)

**After the fix:** `led[0]` changes every 50 ns (5 ticks × 10 ns).

![Waveform after the fix](waveform-after-fix.png)

## Results

| Test | Expected | Result |
| --- | --- | --- |
| Simulation, `HALF = 5` | Changes every 50 ns | Changes every 50 ns |
| Board, 10 seconds | 10 flashes | ___ flashes |
| Flip-flops | About 27 | ___ |
| LUTs | | ___ |
| Timing (WNS) | Above 0 ns | ___ ns |

-- here --

## What I changed from the book, and why

- The book's Listing 10.17 divides by 2, 4 and 8. Mine counts to an exact number, to get exactly 1 Hz.
- `HALF` is a parameter, so the simulation can use a small number.
- I used the Nexys A7 clock pin (E3) instead of the book's board.

| Stage | What it does | Full details |
| --- | --- | --- |
| 3 | Shows LOAd on the 7-segment display | [Open Stage 3](stage3_7segement/README.md) |

## Sources and help

- C. Ünsalan and B. Tar, *Digital System Design with FPGA: Implementation Using Verilog and VHDL*. McGraw-Hill Education, 2017.
- I used Claude (AI) for guidance and to add the comments to the images.
