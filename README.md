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
