# Stage 0: Board and project setup

This stage gets the Nexys A7 board and an empty Vivado project ready. No Verilog is written here. The first design is in Stage 1 (switches to LEDs).

- **Board:** Nexys A7-100T
- **Chip (part):** `xc7a100tcsg324-1`
- **Tool:** Vivado 2026.1 on Windows 11

## Where this fits in the project

![System design: Nexys A7 as SPI leader, PYNQ-Z2 as SPI follower](stage0_fpga_setup/01-system-design.png)

This is the planned design for the full project:

- The **Nexys A7** is the controller (SPI leader). Switches pick a command, BTNC sends it, and the 7-segment display shows the status.
- The **PYNQ-Z2** is the SPI follower. It waits for a command, processes the image and sends a reply byte back.

This repository covers the Nexys A7 side.

## What you need

- Nexys A7-100T board
- Micro-USB data cable (a charge-only cable will not work)
- Vivado 2026.1 with **Artix-7** device support
- Pin file: [Nexys-A7-100T-Master.xdc](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-A7-100T-Master.xdc)

## Part 1: Set up the board

![Nexys A7 with each jumper and connector labelled](stage0_fpga_setup/02-board-setup.png)

| No. | Part | Setting | Why |
| --- | --- | --- | --- |
| 1 | MODE jumper (JP1) | JTAG (middle two pins) | Vivado programs the board over JTAG |
| 2 | PROG UART (J6) | USB cable to the PC | Carries the bitstream and powers the board |
| 3 | POWER select (JP3) | USB | No wall adapter is needed |
| 4 | Power switch | ON | The red LED (LD22) lights |
| 5 | JP2 | Leave on SD | Not used for JTAG |

The labels on the photo were added with the help of AI.

## Part 2: Get the pin file

The `.xdc` file links the names in the Verilog code to the real pins on the board. Every pin line starts with `#`, which means it is switched off. Each stage switches on only the pins it uses.

1. Open the [pin file on Digilent's GitHub](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-A7-100T-Master.xdc).
2. Download it and save it in the FPGA folder.

![Nexys A7 pin file on GitHub](stage0_fpga_setup/03-pin-file.png)

## Part 3: Create the Vivado project

1. Open Vivado and click **Create Project**, then **Next**.
2. Enter the project name and location. Keep **Create project subdirectory** ticked. Click **Next**.

   ![Project name and location](stage0_fpga_setup/04-project-name.png)

3. Select **RTL Project** and tick **Do not specify sources at this time**. Click **Next**.

   ![Project type](stage0_fpga_setup/05-project-type.png)

4. In the **Parts** tab, search for `xc7a100tcsg324-1`. Select the row and click **Next**.

   If it shows 0 matches, see "Part not found" below.

   ![Choosing the part](stage0_fpga_setup/06-choose-part.png)

5. Check that the summary shows Artix-7 and `xc7a100tcsg324-1`. Click **Finish**.

   ![Project summary](stage0_fpga_setup/07-summary.png)

6. The empty project opens, ready for Stage 1.

   ![Empty Vivado project](stage0_fpga_setup/08-project-ready.png)

## Problems and fixes

| Problem | Cause | Fix |
| --- | --- | --- |
| Part search shows 0 matches | Artix-7 support was not installed with Vivado | Added Artix-7 (steps below) |
| "Failed to create the directory" | Windows blocked the first project folder | Moved the project to another folder |
| Board was not in JTAG mode | JP1 was in another position | Moved JP1 to JTAG |

### Part not found

![Part search with 0 matches](stage0_fpga_setup/09-part-missing.png)

1. In the Vivado main window, click **Help**, then **Add Design Tools or Devices**.
2. Sign in with your AMD account.
3. Under **Devices**, then **7 Series**, tick **Artix-7 FPGAs**. Click **Next** and finish the install. The download was about 9.3 GB.

   ![Adding Artix-7 in the installer](stage0_fpga_setup/10-add-artix7.png)

4. Restart Vivado and search for the part again.

## Done when

- [ ] The red power LED is on
- [ ] JP1 is set to JTAG
- [ ] The pin file is saved
- [ ] The Vivado project opens with part `xc7a100tcsg324-1`

## Next step

Stage 1: switches to LEDs.

# Stage 1: Switches to LEDs

Each of the 16 switches on the Nexys A7-100T turns on the LED above it. This is the simplest possible design. Its job is to prove that the whole Vivado flow works, from Verilog to a working board.

- **Board:** Nexys A7-100T (`xc7a100tcsg324-1`)
- **Tool:** Vivado 2026.1
- **Language:** Verilog

## The code

```verilog
module top(
    input  wire [15:0] SW,
    output wire [15:0] LED
);
    assign LED = SW;
endmodule
```

- `[15:0]` means 16 wires, numbered 15 down to 0.
- `assign LED = SW;` joins each switch straight to its LED, all the time.

## The circuit

This is the Vivado schematic of the code, with each part labelled.

![Labelled schematic: 16 switches joined by wires to 16 LEDs](stage1_upload/schematic-labelled.png)

| No. | Part | What it does | Why it is connected |
| --- | --- | --- | --- |
| 1 | `SW[15:0]` | Reads the 16 switches: up = 1, down = 0 | The input to the design |
| 2 | Wires | Carry each switch value across | No logic is needed, because the LED copies the switch |
| 3 | `LED[15:0]` | Drives the 16 LEDs: 1 = on, 0 = off | The output of the design |

There is no clock and no memory in this design. Those start in Stage 2.

## The pin file

`Nexys-A7-100T-Master.xdc` links the names in the code to the real pins on the board. I switched on 32 lines by removing the `#`: 16 for the switches and 16 for the LEDs.

For example, `SW[0]` is pin J15 and `LED[0]` is pin H17. The names must match the code exactly, including capital letters.

## Result on the board

![Nexys A7 with all 16 LEDs on, with labels](stage1_upload/board-labelled.jpg)

| No. | What you see | What it means |
| --- | --- | --- |
| 1 | Red power LED | The board is switched on |
| 2 | Green DONE LED | The FPGA has loaded the design |
| 3 | Switches SW15 to SW0 | The inputs |
| 4 | All 16 LEDs on | Every switch reaches its own LED |

## Steps

1. Create an RTL project for `xc7a100tcsg324-1` (see Stage 0).
2. Write `top.v`.
3. Add the pin file and switch on the SW and LED lines.
4. Generate the bitstream.
5. Program the board over USB and test the switches.

## Files

| File | What it is |
| --- | --- |
| `top.v` | The Verilog design |
| `Nexys-A7-100T-Master.xdc` | Pin file with the switches and LEDs switched on |

## What I changed from the book

Listing 4.6 is written for the Basys 3. I used the Nexys A7 part number and pin file, with 16 switches and 16 LEDs.

## Problems and fixes

| Problem | Cause | Fix |
| --- | --- | --- |
| "Failed to create the directory" | Windows blocked the first project folder | Moved the project to another folder |
| Part `xc7a100tcsg324-1` not found | Artix-7 support was not installed | Added Artix-7 to Vivado |
| Names did not match the pin file | The code used `sw`, the pin file uses `SW` | Changed the code to `SW` |
| Board was not in JTAG mode | JP1 was in another position | Moved JP1 to JTAG |

## Next step

Stage 2: use the 100 MHz clock and a counter to blink an LED once per second.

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

## The circuit

![Schematic with a comment for each block](stage2_clock_divider/clock_divider_schematic.png)

## Problem and fix

| Problem | Cause | Fix |
| --- | --- | --- |
| The LED never toggled in simulation | `count` was `[1:0]` (2 bits), so it wrapped at 3 and never reached 4 | Made `count` 26 bits: `[25:0]` |

**Before the fix:** `count` wraps at 3 and `led[0]` stays flat.

![Waveform before the fix]((stage2_clock_divider/waveform-before-fix.png)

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

[![clock_divider_video](stage2_clock_divider/clock-divider-video.MOV)](https://github.com/user-attachments/assets/871c4b57-5464-479e-98cc-7de5283584fa)

## What I changed from the book, and why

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

## Result on the board

![Nexys A7 showing LOAd on the right-hand four digits, with labels](stage3_7segement/board-labelled.jpg)

| No. | What you see | What it means |
| --- | --- | --- |
| 1 | Green DONE LED | The FPGA has loaded the design |
| 2 | LOAd on the right-hand four digits | The four letters look steady, even though only one digit is lit at a time |
| 3 | Left-hand four digits are blank | Digits 4 to 7 get the blank pattern `1111111` |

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




## Sources and help

- C. Ünsalan and B. Tar, *Digital System Design with FPGA: Implementation Using Verilog and VHDL*. New York, NY, USA: McGraw-Hill Education, 2017.
- Digilent, [digilent-xdc pin files](https://github.com/Digilent/digilent-xdc).
- I used Claude (AI) for guidance and to add the comments to the images.
