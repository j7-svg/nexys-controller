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

![Labelled schematic: 16 switches joined by wires to 16 LEDs](images/schematic-labelled.png)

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

![Nexys A7 with all 16 LEDs on, with labels](images/board-labelled.jpg)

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

## Reference

C. Ünsalan and B. Tar, *Digital System Design with FPGA: Implementation Using Verilog and VHDL*. New York, NY, USA: McGraw-Hill Education, 2017.

The labels on the pictures were added with the help of AI.
