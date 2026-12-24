

## Next step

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
| Letter | Pattern |
| --- | --- |
| L | `1000111` |
| O | `1000000` |
| A | `0001000` |
| d | `0100001` |
| blank | `1111111` |

## Files

| File | What it is |
| --- | --- |
| `top.v` | The clock divider |
| `testBench_clk.v` | Testbench, run with `HALF = 5` |
| `Nexys-A7-100T-Master.xdc` | Pin file: clock, LED0 and LED1 switched on |

## The maths
| `top.v` | Counter, digit number and display connections |
| `letters.v` | Letter to 7-segment patterns |
| `tp_top.v` | Testbench for the simulation |
| `Nexys-A7-100T-Master.xdc` | Pin file with the clock and display pins switched on |

- Half a second = 0.5 × 100,000,000 = 50,000,000 ticks (`HALF`)
- The counter runs from 0 to 49,999,999
- 2^26 = 67,108,864 is the first power of two that is big enough, so the counter is 26 bits: `[25:0]`
## What I changed from the book

## The circuit
- Listing 8.27 shows 0 to F. Mine shows only the letters I need.
- Listing 10.20 drives 4 digits on the Basys 3. Mine drives 8 digits on the Nexys A7.
- Listing 10.20 uses a counter bit as a second clock. Mine keeps one 100 MHz clock.

![Schematic with a comment for each block](stage2_clock_divider/clock_divider_schematic.png)

## Problem and fix
## Problems and fixes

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

| The letter code was in `top.v` | I typed it into the wrong file | Moved it into its own file, `letters.v` |
| Red underline at the start of `top.v` | The module had no name | Added the name `top` |

## Next step

## What I changed from the book, and why
Stage 4: use the centre button (BTNC) and a state machine to change the word.

- The book's Listing 10.17 divides by 2, 4 and 8. Mine counts to an exact number, to get exactly 1 Hz.
- `HALF` is a parameter, so the simulation can use a small number.
- I used the Nexys A7 clock pin (E3) instead of the book's board.


# Stage 3: LOAd on the 7-segment display

This stage shows the word **LOAd** on the right-hand four digits of the Nexys A7-100T. It was simulated first, then tested on the board, and it works.

- **Board:** Nexys A7-100T (`xc7a100tcsg324-1`)
- **Tool:** Vivado 2026.1
- **Language:** Verilog

## The idea

All eight digits share the same segment wires. If every digit were on, they would all show the same letter. So the design lights **one digit at a time**, for 1 ms each. This is too fast to see, so the word looks steady.

## The circuit

This is the Vivado schematic of my Verilog, with each part labelled.

![Labelled schematic of the display circuit](stage3_7segement/schematic-labelled.png)

| No. | Part | What it does | Why it is connected |
| --- | --- | --- | --- |
| 1 | Clock | Ticks every 10 ns (100 MHz) | Both registers change on the same clock |
| 2 | Counter | Counts from 0 to 99,999, then starts again | 100,000 ticks x 10 ns = 1 ms |
| 3 | Time up? | Checks if the count has reached 99,999 | Tells the digit number when to move on |
| 4 | Digit number | Goes from 0 to 7, then back to 0 | Feeds both 5 and 7, so the letter and the digit always match |
| 5 | Pick the letter | Chooses L, O, A, d or blank for this digit | Sends a letter code to `letters.v` |
| 6 | `letters.v` | Turns the letter code into 7 segments | Drives the shared segment pins |
| 7 | Pick one digit | Sets one bit of `AN` to 0 | 0 means on, so only one digit lights |
| 8 | Display pins | CA to CG, DP and AN | Connect to the real display through the `.xdc` file |

## The simulation

![Labelled simulation waveform](stage3_7segement/waveform-labelled.png)

- `an` has one 0 at a time, so one digit is on at a time.
- `seg` changes with it, so each digit gets its own letter.
- Digit 0 is on the right. The letters appear as d, A, O, L in time, but read **LOAd** from left to right.
- The simulation uses 4 ticks per digit (40 ns) to keep it short. The board uses 100,000 ticks (1 ms).

## Letter patterns

The bits are in the order `g f e d c b a`. 0 = lit, 1 = off.

| Letter | Pattern |
| --- | --- |
| L | `1000111` |
| O | `1000000` |
| A | `0001000` |
| d | `0100001` |
| blank | `1111111` |

## Files

| File | What it is |
| --- | --- |
| `top.v` | Counter, digit number and display connections |
| `letters.v` | Letter to 7-segment patterns |
| `tp_top.v` | Testbench for the simulation |
| `Nexys-A7-100T-Master.xdc` | Pin file with the clock and display pins switched on |

## What I changed from the book

- Listing 8.27 shows 0 to F. Mine shows only the letters I need.
- Listing 10.20 drives 4 digits on the Basys 3. Mine drives 8 digits on the Nexys A7.
- Listing 10.20 uses a counter bit as a second clock. Mine keeps one 100 MHz clock.

## Problems and fixes

| Problem | Cause | Fix |
| --- | --- | --- |
| The letter code was in `top.v` | I typed it into the wrong file | Moved it into its own file, `letters.v` |
| Red underline at the start of `top.v` | The module had no name | Added the name `top` |

## Next step

Stage 4: use the centre button (BTNC) and a state machine to change the word.


## Reference

## Sources and help
C. Ünsalan and B. Tar, *Digital System Design with FPGA: Implementation Using Verilog and VHDL*. New York, NY, USA: McGraw-Hill Education, 2017.

- C. Ünsalan and B. Tar, *Digital System Design with FPGA: Implementation Using Verilog and VHDL*. McGraw-Hill Education, 2017.
- I used Claude (AI) for guidance and to add the comments to the images.
The labels on the pictures were added with the help of AI.
