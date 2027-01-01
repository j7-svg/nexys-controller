# Stage 3: LOAd on the 7-segment display

This stage shows the word **LOAd** on the right-hand four digits of the Nexys A7-100T. It was simulated first, then tested on the board, and it works.

- **Board:** Nexys A7-100T (`xc7a100tcsg324-1`)
- **Tool:** Vivado 2026.1
- **Language:** Verilog

## Contents

- [The idea](#the-idea)
- [How to use it](#how-to-use-it)
- [The code](#the-code)
- [The pin file](#the-pin-file)
- [The circuit](#the-circuit)
- [The simulation code](#the-simulation-code)
- [The simulation](#the-simulation)
- [Inside the FPGA](#inside-the-fpga)
- [Result on the board](#result-on-the-board)
- [Letter patterns](#letter-patterns)
- [Files](#files)
- [What I changed from the book](#what-i-changed-from-the-book)
- [Problems and fixes](#problems-and-fixes)
- [Next step](#next-step)
- [Reference](#reference)

## The idea

All eight digits share the same segment wires. If every digit were on, they would all show the same letter. So the design lights **one digit at a time**, for 1 ms each. This is too fast to see, so the word looks steady.

## How to use it

There are three steps: build the design on the PC, load it onto the board, then demo it.

![Three steps: build top.bit, load it until DONE lights, then demo it on the board](build-load-demo.png)

### Step 1: Build the bitstream (on the PC)

The bitstream is the file that turns the FPGA into this circuit.

**First time only:** create a project as in [Stage 0](../stage0_fpga_setup/README.md). Then click **Add Sources** and add each file in the right place:

| File | Add it as |
| --- | --- |
| `Build/top.v` | Design source |
| `Build/letters.v` | Design source |
| `Build/Nexys-A7-100T-Master.xdc` | Constraints |
| `Build/tp_top.v` | Simulation source (only needed for the simulation) |

**Then build it:**

1. Open the project in Vivado.
2. Click **Run Synthesis**, then **OK**, and wait for it to finish.
3. Click **Generate Bitstream**, then **Yes**, then **OK**. Wait a few minutes.
4. When it finishes, choose **Open Hardware Manager** and click **OK**.

Vivado saves the file as `top.bit`, inside the project folder: `stage3_seven_segment.runs\impl_1\top.bit`.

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

![Board demo: 1 power light, 2 DONE light, 3 LOAd on the display](board-demo.jpg)

| No. | Do this | You should see | If not |
| --- | --- | --- | --- |
| 1 | Look at the power light | Red | Check the USB cable, JP3 on USB, and the power switch |
| 2 | Look at DONE | Green | The design is not loaded. Repeat Step 2 |
| 3 | Look at the right-hand four digits | **LOAd**, steady | See the table below |

| If the display shows this | Check this |
| --- | --- |
| Every segment on, on all eight digits | The wrong `top.bit` is loaded. Load the one from this project |
| Nothing at all | The `AN` lines in the pin file |
| Letters with the wrong shape | The order of `CA` to `CG` in `top.v` and in the pin file |

### Good to know

| If you do this | This happens | Why |
| --- | --- | --- |
| Move a switch or press a button | Nothing | The design has only one input, the clock |
| Look closely at the far-left digit | You may see a very faint **d** | The far-left digit is lit just before the **d** on the right. It probably takes a moment to switch off, so a little of the next letter shows. This is called ghosting |


## The code

There are two design files. `top.v` is the main one, and it uses `letters.v` inside it.

### `letters.v`: turn a letter code into segments

```verilog
module letters(
    input  wire [2:0] code,     // which letter?
    output reg  [6:0] seg       // {g,f,e,d,c,b,a}, 0 = lit
);
    always @(*) begin
        case (code)
            3'd1:    seg = 7'b1000111;   // L
            3'd2:    seg = 7'b1000000;   // O
            3'd3:    seg = 7'b0001000;   // A
            3'd4:    seg = 7'b0100001;   // d
            default: seg = 7'b1111111;   // blank: every segment off
        endcase
    end

endmodule
```

`top.v` sends it a letter code, and it sends back the 7 segments to light. It has no clock, so the segments change as soon as the code changes.


### `top.v`: move through the digits and pick each letter

```verilog
//Part A: ports, counter and digit number
module top #(parameter TICKS = 100_000) (      // ticks in 1 ms
    input  wire       CLK100MHZ,
    output wire       CA, CB, CC, CD, CE, CF, CG, DP,
    output wire [7:0] AN
);
    reg [16:0] count = 0;
    reg [2:0]  digit = 0;                       // 0 = right-hand digit

    always @(posedge CLK100MHZ) begin
        if (count == TICKS-1) begin
            count <= 0;                      // start again
            digit <= digit + 1;              // move to the next digit
        end else begin
            count <= count + 1;              // one more tick
        end
    end

//Part B: which letter goes on this digit?
reg [2:0] code;
    always @(*) begin
        case (digit)
            3'd3:    code = 3'd1;   // L
            3'd2:    code = 3'd2;   // O
            3'd1:    code = 3'd3;   // A
            3'd0:    code = 3'd4;   // d
            default: code = 3'd0;    // blank
        endcase
    end

//Part C: connect to the display
    wire [6:0] seg;
    letters u_letters (.code(code), .seg(seg));

    assign {CG, CF, CE, CD, CC, CB, CA} = seg;
    assign DP = 1'b1;                          // decimal point off
    assign AN = ~(8'b0000_0001 << digit);       // one 0 picks one digit

endmodule
```

| Part | What it does |
| --- | --- |
| A | Waits 1 ms, then moves to the next digit |
| B | Picks the letter for that digit |
| C | Sends the letter shape to the segments and switches on one digit |

## The pin file

These are the 18 lines I switched on in `Nexys-A7-100T-Master.xdc`:

```tcl
## Clock
set_property -dict { PACKAGE_PIN E3    IOSTANDARD LVCMOS33 } [get_ports { CLK100MHZ }];
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports {CLK100MHZ}];

## Segments and decimal point
set_property -dict { PACKAGE_PIN T10   IOSTANDARD LVCMOS33 } [get_ports { CA }];
set_property -dict { PACKAGE_PIN R10   IOSTANDARD LVCMOS33 } [get_ports { CB }];
set_property -dict { PACKAGE_PIN K16   IOSTANDARD LVCMOS33 } [get_ports { CC }];
set_property -dict { PACKAGE_PIN K13   IOSTANDARD LVCMOS33 } [get_ports { CD }];
set_property -dict { PACKAGE_PIN P15   IOSTANDARD LVCMOS33 } [get_ports { CE }];
set_property -dict { PACKAGE_PIN T11   IOSTANDARD LVCMOS33 } [get_ports { CF }];
set_property -dict { PACKAGE_PIN L18   IOSTANDARD LVCMOS33 } [get_ports { CG }];
set_property -dict { PACKAGE_PIN H15   IOSTANDARD LVCMOS33 } [get_ports { DP }];

## Digit enables
set_property -dict { PACKAGE_PIN J17   IOSTANDARD LVCMOS33 } [get_ports { AN[0] }];
set_property -dict { PACKAGE_PIN J18   IOSTANDARD LVCMOS33 } [get_ports { AN[1] }];
set_property -dict { PACKAGE_PIN T9    IOSTANDARD LVCMOS33 } [get_ports { AN[2] }];
set_property -dict { PACKAGE_PIN J14   IOSTANDARD LVCMOS33 } [get_ports { AN[3] }];
set_property -dict { PACKAGE_PIN P14   IOSTANDARD LVCMOS33 } [get_ports { AN[4] }];
set_property -dict { PACKAGE_PIN T14   IOSTANDARD LVCMOS33 } [get_ports { AN[5] }];
set_property -dict { PACKAGE_PIN K2    IOSTANDARD LVCMOS33 } [get_ports { AN[6] }];
set_property -dict { PACKAGE_PIN U13   IOSTANDARD LVCMOS33 } [get_ports { AN[7] }];
```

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


## The simulation code

### `tp_top.v`: watch one digit light at a time

```verilog
`timescale 1ns / 1ps

module tp_top;

    reg  clk = 0;
    wire [6:0] seg;
    wire       dp;
    wire [7:0] an;

    always #5 clk = ~clk;               // 10 ns period

    top #(.TICKS(4)) uut (              // use 4, a tiny number
        .CLK100MHZ(clk), .DP(dp), .AN(an),
        .CA(seg[0]), .CB(seg[1]), .CC(seg[2]), .CD(seg[3]),
        .CE(seg[4]), .CF(seg[5]), .CG(seg[6])
    );

    initial #700 $finish;                // about two full loops
endmodule
```

| Part of the code | What it does |
| --- | --- |
| `.TICKS(4)` | Uses 4 ticks per digit instead of 100,000 |
| `.CA(seg[0])` to `.CG(seg[6])` | Joins the 7 segment pins into one signal, `seg`, that is easy to read |
| `an` | Shows which digit is on |
| `#700 $finish` | Stops after 700 ns, about two loops of all 8 digits |

## The simulation

![Labelled simulation waveform](waveform-labelled.png)

- `an` has one 0 at a time, so one digit is on at a time.
- `seg` changes with it, so each digit gets its own letter.
- Digit 0 is on the right. The letters appear as d, A, O, L in time, but read **LOAd** from left to right.
- The simulation uses 4 ticks per digit (40 ns) to keep it short. The board uses 100,000 ticks (1 ms).

## Inside the FPGA

Only one digit is on at a time. It moves so fast that the word LOAd looks steady.

![Animation of one digit lighting at a time to show LOAd](stage3-7-segment.gif)

[Watch the full-quality video](stage3-7-segment.mp4)

## Result on the board

| No. | What you see | What it means |
| --- | --- | --- |
| 1 | Green DONE LED | The FPGA has loaded the design |
| 2 | LOAd on the right-hand four digits | The four letters look steady, even though only one digit is lit at a time |
| 3 | Left-hand four digits are blank | Digits 4 to 7 get the blank pattern `1111111` |

![Nexys A7 showing LOAd on the right-hand four digits, with labels](board-labelled.jpg)

**The numbers from Vivado**

| Measure | Result | What it means |
| --- | --- | --- |
| LUTs | 16 of 63,400 | The logic uses about 0.03% of the chip |
| Flip-flops | 20 of 126,800 | 17 for `count` and 3 for `digit` |
| Timing (WNS) | 6.101 ns | Above 0, so the design is fast enough for the 100 MHz clock |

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
| `Build/top.v` | Counter, digit number and display connections |
| `Build/letters.v` | Letter to 7-segment patterns |
| `Build/tp_top.v` | Testbench for the simulation |
| `Build/Nexys-A7-100T-Master.xdc` | Pin file with the clock and display pins switched on |
| `stage3-7-segment.gif` and `.mp4` | Animation of the design inside the FPGA |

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

[Stage 4](../stage4_Button_%26_FSM/README.md): use the centre button (BTNC) and a state machine to change the word.

## Reference

C. Ünsalan and B. Tar, *Digital System Design with FPGA: Implementation Using Verilog and VHDL*. New York, NY, USA: McGraw-Hill Education, 2017.

The labels on the pictures and the animation were made with the help of AI.
