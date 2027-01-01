# Stage 1: Switches to LEDs

Each of the 16 switches on the Nexys A7-100T turns on the LED above it. This is the simplest possible design. Its job is to prove that the whole Vivado flow works, from Verilog to a working board.

- **Board:** Nexys A7-100T (`xc7a100tcsg324-1`)
- **Tool:** Vivado 2026.1
- **Language:** Verilog

## Contents

- [How to use it](#how-to-use-it)
- [The code](#the-code)
- [The circuit](#the-circuit)
- [The pin file](#the-pin-file)
- [Result on the board](#result-on-the-board)
- [Files](#files)
- [What I changed from the book](#what-i-changed-from-the-book)
- [Problems and fixes](#problems-and-fixes)
- [Next step](#next-step)
- [Reference](#reference)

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

**Then build it:**

1. Open the project in Vivado.
2. Click **Run Synthesis**, then **OK**, and wait for it to finish.
3. Click **Generate Bitstream**, then **Yes**, then **OK**. Wait a few minutes.
4. When it finishes, choose **Open Hardware Manager** and click **OK**.

Vivado saves the file as `top.bit`, inside the project folder: `nexys_ctrl_01.runs\impl_1\top.bit`.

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

Follow the numbers 1 to 4.

![Board demo: 1 power light, 2 DONE light, 3 push SW0 up, 4 LD0 lights](board-demo.jpg)

*In this photo all 16 switches are up, so all 16 LEDs are on.*

| No. | Do this | You should see | If not |
| --- | --- | --- | --- |
| 1 | Look at the power light | Red | Check the USB cable, JP3 on USB, and the power switch |
| 2 | Look at DONE | Green | The design is not loaded. Repeat Step 2 |
| 3 | Put all switches down, then push **SW0** up (towards the display) | Only SW0 is up | Check that it is the switch on the far right |
| 4 | Look at **LD0**, just above SW0 | It lights | Check that the `SW` and `LED` lines are switched on in the pin file, then build again |

Then finish the demo:

1. Push SW0 down. LD0 goes off.
2. Push the switches up one by one. Each one lights its own LED.

### Good to know

| If you do this | This happens | Why |
| --- | --- | --- |
| Push several switches up | Each lights its own LED | The design is 16 separate wires |
| Look at the 7-segment display | Every segment glows red | This design does not use the display. Vivado pulls unused pins to 0, and 0 means on for this display |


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

![Labelled schematic: 16 switches joined by wires to 16 LEDs](schematic-labelled.png)

| No. | Part | What it does | Why it is connected |
| --- | --- | --- | --- |
| 1 | `SW[15:0]` | Reads the 16 switches: up = 1, down = 0 | The input to the design |
| 2 | Wires | Carry each switch value across | No logic is needed, because the LED copies the switch |
| 3 | `LED[15:0]` | Drives the 16 LEDs: 1 = on, 0 = off | The output of the design |

There is no clock and no memory in this design. Those start in Stage 2.

## The pin file

`Nexys-A7-100T-Master.xdc` links the names in the code to the real pins on the board. I switched on 32 lines by removing the `#`: 16 for the switches and 16 for the LEDs.

For example, `SW[0]` is pin J15 and `LED[0]` is pin H17. The names must match the code exactly, including capital letters.

## How Vivado turns my Verilog into hardware

![Animation of Verilog becoming LUT bits inside an FPGA](verilog-to-fpga_1.gif)

[Watch the full-quality video](verilog-to-fpga_1.mp4)

*Simplified: a real LUT on the Nexys A7 has 6 inputs and 64 cells. This drawing shows 2 inputs and 4 cells.*

## Result on the board

![Nexys A7 with all 16 LEDs on, with labels](board-labelled.jpg)

| No. | What you see | What it means |
| --- | --- | --- |
| 1 | Red power LED | The board is switched on |
| 2 | Green DONE LED | The FPGA has loaded the design |
| 3 | Switches SW15 to SW0 | The inputs |
| 4 | All 16 LEDs on | Every switch reaches its own LED |

**The numbers from Vivado**

| Measure | Result | What it means |
| --- | --- | --- |
| LUTs | 0 of 63,400 | There is no logic, only wires |
| Flip-flops | 0 of 126,800 | There is no memory |
| Pins | 32 of 210 | 16 switches and 16 LEDs |
| Timing (WNS) | None | There is no clock, so there is nothing to time |

## Files

| File | What it is |
| --- | --- |
| `top.v` | The Verilog design |
| `Nexys-A7-100T-Master.xdc` | Pin file with the switches and LEDs switched on |
| `report utilization` | Vivado's report of how much of the chip is used |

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

[Stage 2](../stage2_clock_divider/README.md): use the 100 MHz clock and a counter to blink an LED once per second.

## Reference

C. Ünsalan and B. Tar, *Digital System Design with FPGA: Implementation Using Verilog and VHDL*. New York, NY, USA: McGraw-Hill Education, 2017.

The labels on the pictures were added with the help of AI.

