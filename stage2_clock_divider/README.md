# Stage 2: Clock divider (blink an LED at 1 Hz)

Part of my Nexys A7 controller. The design counts ticks of the 100 MHz board clock and flips LED0 every half second, so it blinks once per second.

- **Board:** Digilent Nexys A7-100T (`xc7a100tcsg324-1`)
- **Tool:** Vivado 2026.1, Verilog

## Contents

- [Files](#files)
- [How to use it](#how-to-use-it)
- [The maths](#the-maths)
- [The code](#the-code)
- [The simulation code](#the-simulation-code)
- [The pin file](#the-pin-file)
- [The circuit](#the-circuit)
- [Inside the FPGA](#inside-the-fpga)
- [Problem and fix](#problem-and-fix)
- [Results](#results)
- [What I changed from the book, and why](#what-i-changed-from-the-book-and-why)
- [Next step](#next-step)
- [Sources and help](#sources-and-help)

## Files

| File | What it is |
| --- | --- |
| `top.v` | The clock divider |
| `testBench_clk.v` | Testbench, run with `HALF = 5` |
| `Nexys-A7-100T-Master.xdc` | Pin file: clock, LED0 and LED1 switched on |
| `clock_divider_video.MOV` | Video of LED0 blinking on the board |
| `stage2-clock-divider.gif` and `.mp4` | Animation of the design inside the FPGA |

## How to use it

There are three steps: build the design on the PC, load it onto the board, then demo it.

![Three steps: build top.bit, load it until DONE lights, then demo it on the board](build-load-demo.png)

### Step 1: Build the bitstream (on the PC)

The bitstream is the file that turns the FPGA into this circuit.

**First time only:** create a project as in [Stage 0](../stage0_fpga_setup/README.md). Then click **Add Sources** and add each file in the right place:

| File | Add it as |
| --- | --- |
| `top.v` | Design source |
| `Nexys-A7-100T-Master.xdc` | Constraints |
| `testBench_clk.v` | Simulation source (only needed for the simulation) |

**Then build it:**

1. Open the project in Vivado.
2. Click **Run Synthesis**, then **OK**, and wait for it to finish.
3. Click **Generate Bitstream**, then **Yes**, then **OK**. Wait a few minutes.
4. When it finishes, choose **Open Hardware Manager** and click **OK**.

Vivado saves the file as `top.bit`, inside the project folder: `stage2_clock_divider.runs\impl_1\top.bit`.

Run synthesis again after every change to the code. If you do not, the board can keep showing the old design.

### Step 2: Load it onto the board (over USB)

First set up the board like this:

![Nexys A7 setup with each jumper and connector labelled](../stage0_fpga_setup/02-board-setup.png)

Then, in Vivado's Hardware Manager:

1. Click **Open Target**, then **Auto Connect**. The chip `xc7a100t_0` appears.
2. Click **Program Device**. Check that the file is `top.bit` from this project.
3. Click **Program**.
4. The green **DONE** light comes on. The design is now running on the board.

The board forgets the design when the power goes off. To use it again, repeat Step 2. You do not need to build it again.

### Step 3: Demo it (on the board)

There is nothing to press. Follow the numbers 1 to 3.

![Board demo: 1 power light, 2 DONE light, 3 watch LED0](board-demo.jpg)

| No. | Do this | You should see | If not |
| --- | --- | --- | --- |
| 1 | Look at the power light | Red | Check the USB cable, JP3 on USB, and the power switch |
| 2 | Look at DONE | Green | The design is not loaded. Repeat Step 2 |
| 3 | Watch **LED0**, on the far right | On for half a second, off for half a second | Check that the clock line (E3) and the `LED[0]` line are switched on in the pin file, then build again |

This is the video of it running:

https://github.com/user-attachments/assets/871c4b57-5464-479e-98cc-7de5283584fa

### Good to know

| If you do this | This happens | Why |
| --- | --- | --- |
| Move a switch or press a button | Nothing | The design has only one input, the clock |
| Look at LED1 | It stays off | The code never changes `LED[1]` |
| Look at the 7-segment display | Every segment glows red | This design does not use the display. Vivado pulls unused pins to 0, and 0 means on for this display |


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

## Inside the FPGA

The counter adds 1 on every clock tick. At the last count, it goes back to 0 and flips the LED.

![Animation of the counter flipping LED0](stage2-clock-divider.gif)

[Watch the full-quality video](stage2-clock-divider.mp4)

## Problem and fix

| Problem | Cause | Fix |
| --- | --- | --- |
| The LED never toggled in simulation | `count` was `[1:0]` (2 bits), so it wrapped at 3 and never reached 4 | Made `count` 26 bits: `[25:0]` |

**Why it failed.** Two bits can only hold 0 to 3. The simulation waits for 4 (`HALF - 1`), so the match never happens. A counter must be wide enough for the biggest number it has to reach.

**Before the fix:** `count` wraps at 3 and `led[0]` stays flat.

![Waveform before the fix](waveform-before-fix.png)

**After the fix:** `led[0]` changes every 50 ns (5 ticks × 10 ns).

![Waveform after the fix](waveform-after-fix.png)

## Results

| Test | Expected | Result |
| --- | --- | --- |
| Simulation, `HALF = 5` | Changes every 50 ns | Changes every 50 ns |
| Board, timed from my video | On once every 1 second | On once every 1.00 second, for the full 5 seconds |

These numbers are from Vivado's reports:

| Measure | Result | What it means |
| --- | --- | --- |
| LUTs | 7 of 63,400 | The logic uses about 0.01% of the chip |
| Flip-flops | 27 of 126,800 | 26 for `count` and 1 for `LED[0]`, the same as I worked out by hand |
| Timing (WNS) | 5.721 ns | Above 0, so the design is fast enough for the 100 MHz clock |

`LED[1]` never changes, so Vivado does not use a flip-flop for it.

## What I changed from the book, and why

- The book's Listing 10.17 divides by 2, 4 and 8. Mine counts to an exact number, to get exactly 1 Hz.
- `HALF` is a parameter, so the simulation can use a small number.
- I used the Nexys A7 clock pin (E3) instead of the book's board.

## Next step

[Stage 3](../stage3_7segement/README.md): show LOAd on the 7-segment display.

## Sources and help

- C. Ünsalan and B. Tar, *Digital System Design with FPGA: Implementation Using Verilog and VHDL*. McGraw-Hill Education, 2017.
- I used Claude (AI) for guidance and to add the
