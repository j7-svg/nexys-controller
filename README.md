# nexys-controller - stage 1 - switches to LEDs

## What I did
- Created an RTL project for xc7a100tcsg324-1 in Vivado 2026.1
- Wrote top.v: 16 switches drive 16 LEDs (assign LED = SW)
- Uncommented the SW and LED lines in Nexys-A7-100T-Master.xdc

![Board_working](stage1_upload/board_working.jpeg)

## What I changed from the book's code (and why)
- Listing 4.6 targets the Basys 3; I used the Nexys A7 part and pin file

## Problems and fixes
| Problem | Cause | Fix |
| --- | --- | --- |
| "Failed to create the directory" | Project folder on the Desktop was blocked by Windows | Moved the project to C:\FPGA\Nexys_A7 |

## Result
- Done when: each switch lights the LED above it
- Utilization: __ LUTs, __ flip-flops, __ I/O pins

# nexys-controller - Stage 2: Clock divider (blink an LED at 1 Hz)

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

## The circuit

![Schematic with a comment for each block](stage2_clock_divider/clock_divider_schematic.png)

## Problem and fix

| Problem | Cause | Fix |
| --- | --- | --- |
| The LED never toggled in simulation | `count` was `[1:0]` (2 bits), so it wrapped at 3 and never reached 4 | Made `count` 26 bits: `[25:0]` |

**Before the fix:** `count` wraps at 3 and `led[0]` stays flat.

![Waveform before the fix](stage2_clock_divider/waveform-before-fix.png)

**After the fix:** `led[0]` changes every 50 ns (5 ticks × 10 ns).

![Waveform after the fix](stage2_clock_divider/waveform-after-fix.png)

## Results

| Test | Expected | Result |
| --- | --- | --- |
| Simulation, `HALF = 5` | Changes every 50 ns | Changes every 50 ns |
| Board, 10 seconds | 10 flashes | ___ flashes |
| Flip-flops | About 27 | ___ |
| LUTs | | ___ |
| Timing (WNS) | Above 0 ns | ___ ns |

An demo of the following: 


https://github.com/user-attachments/assets/871c4b57-5464-479e-98cc-7de5283584fa



## What I changed from the book, and why

- The book's Listing 10.17 divides by 2, 4 and 8. Mine counts to an exact number, to get exactly 1 Hz.
- `HALF` is a parameter, so the simulation can use a small number.
- I used the Nexys A7 clock pin (E3) instead of the book's board.

## Sources and help

- C. Ünsalan and B. Tar, *Digital System Design with FPGA: Implementation Using Verilog and VHDL*. McGraw-Hill Education, 2017.
- I used Claude (AI) for guidance and to add the comments to the images.
