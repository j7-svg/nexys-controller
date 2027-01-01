# Stage 0: Board and project setup

This stage gets the Nexys A7 board and an empty Vivado project ready. No Verilog is written here. The first design is in Stage 1 (switches to LEDs).

- **Board:** Nexys A7-100T
- **Chip (part):** `xc7a100tcsg324-1`
- **Tool:** Vivado 2026.1 on Windows 11

## Where this fits in the project

![System design: Nexys A7 as SPI leader, PYNQ-Z2 as SPI follower](01-system-design.png)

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

![Nexys A7 with each jumper and connector labelled](02-board-setup.png)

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

![Nexys A7 pin file on GitHub](03-pin-file.png)

## Part 3: Create the Vivado project

1. Open Vivado and click **Create Project**, then **Next**.
2. Enter the project name and location. Keep **Create project subdirectory** ticked. Click **Next**.

   ![Project name and location](04-project-name.png)

3. Select **RTL Project** and tick **Do not specify sources at this time**. Click **Next**.

   ![Project type](05-project-type.png)

4. In the **Parts** tab, search for `xc7a100tcsg324-1`. Select the row and click **Next**.

   If it shows 0 matches, see "Part not found" below.

   ![Choosing the part](06-choose-part.png)

5. Check that the summary shows Artix-7 and `xc7a100tcsg324-1`. Click **Finish**.

   ![Project summary](07-summary.png)

6. The empty project opens, ready for Stage 1.

   ![Empty Vivado project](08-project-ready.png)

## Problems and fixes

| Problem | Cause | Fix |
| --- | --- | --- |
| Part search shows 0 matches | Artix-7 support was not installed with Vivado | Added Artix-7 (steps below) |
| "Failed to create the directory" | Windows blocked the first project folder | Moved the project to another folder |
| Board was not in JTAG mode | JP1 was in another position | Moved JP1 to JTAG |

### Part not found

![Part search with 0 matches](09-part-missing.png)

1. In the Vivado main window, click **Help**, then **Add Design Tools or Devices**.
2. Sign in with your AMD account.
3. Under **Devices**, then **7 Series**, tick **Artix-7 FPGAs**. Click **Next** and finish the install. The download was about 9.3 GB.

   ![Adding Artix-7 in the installer](10-add-artix7.png)

4. Restart Vivado and search for the part again.

## Done when

- The red power LED is on
- JP1 is set to JTAG
- The pin file is saved
- The Vivado project opens with part `xc7a100tcsg324-1`

## Next step

Stage 1: switches to LEDs.

## What happens next: Verilog to hardware

This is what Vivado does with the code in every stage after this one.

![Animation of Verilog becoming LUT bits inside an FPGA](verilog-to-fpga_1.gif)

[Watch the full-quality video](verilog-to-fpga_1.mp4)

## References

- C. Ünsalan and B. Tar, *Digital System Design with FPGA: Implementation Using Verilog and VHDL*. New York, NY, USA: McGraw-Hill Education, 2017.
- Digilent, [digilent-xdc pin files](https://github.com/Digilent/digilent-xdc).
