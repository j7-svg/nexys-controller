# Stage 3: LOAd on the 7-segment display

This stage shows the word **LOAd** on the right-hand four digits of the Nexys A7-100T. It was simulated first, then tested on the board, and it works.

- **Board:** Nexys A7-100T (`xc7a100tcsg324-1`)
- **Tool:** Vivado 2026.1
- **Language:** Verilog

## The idea

All eight digits share the same segment wires. If every digit were on, they would all show the same letter. So the design lights **one digit at a time**, for 1 ms each. This is too fast to see, so the word looks steady.

## The circuit

This is the Vivado schematic of my Verilog, with each part labelled.

![Labelled schematic of the display circuit](schematic-labelled.png)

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

![Labelled simulation waveform](waveform-labelled.png)

- `an` has one 0 at a time, so one digit is on at a time.
- `seg` changes with it, so each digit gets its own letter.
- Digit 0 is on the right. The letters appear as d, A, O, L in time, but read **LOAd** from left to right.
- The simulation uses 4 ticks per digit (40 ns) to keep it short. The board uses 100,000 ticks (1 ms).

## Result on the board

| No. | What you see | What it means |
| --- | --- | --- |
| 1 | Green DONE LED | The FPGA has loaded the design |
| 2 | LOAd on the right-hand four digits | The four letters look steady, even though only one digit is lit at a time |
| 3 | Left-hand four digits are blank | Digits 4 to 7 get the blank pattern `1111111` |

![Nexys A7 showing LOAd on the right-hand four digits, with labels](stage3_7segement/board-labelled.jpg)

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

C. Ünsalan and B. Tar, *Digital System Design with FPGA: Implementation Using Verilog and VHDL*. New York, NY, USA: McGraw-Hill Education, 2017.





The labels on the pictures were added with the help of AI.
