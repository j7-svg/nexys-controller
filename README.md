# Nexys A7 Controller

A controller built in Verilog on the Nexys A7-100T, one stage at a time.

- **Board:** Digilent Nexys A7-100T (`xc7a100tcsg324-1`)
- **Tool:** Vivado 2026.1

<div align="center">

| Stage | What it does | Full details |
| :---: | --- | :---: |
| 0 | Board and project setup | [Open Stage 0](stage0_fpga_setup/README.md) |
| 1 | Switches turn on LEDs | [Open Stage 1](stage1_upload/README.md) |
| 2 | Blinks an LED once per second | [Open Stage 2](stage2_clock_divider/README.md) |
| 3 | Shows LOAd on the 7-segment display | [Open Stage 3](stage3_7segement/README.md) |
| 4 | Button changes LOAd to LOAdEd | [Open Stage 4](stage4_Button_%26_FSM/README.md) |

</div>

## Stage 0: Board and project setup

Gets the board and an empty Vivado project ready.

![System design](stage0_fpga_setup/01-system-design.png)

### Verilog to hardware

This is what Vivado does with the code in every stage after this one.

![Animation of Verilog becoming LUT bits inside an FPGA](stage0_fpga_setup/verilog-to-fpga_1.gif)

[Watch the full-quality video](stage0_fpga_setup/verilog-to-fpga_1.mp4)

---

## Stage 1: Switches to LEDs

Each of the 16 switches turns on the LED above it.

![Board with all 16 LEDs on](stage1_upload/board-labelled.jpg)

**Inside the FPGA:** each switch is wired straight to its LED.

![Animation of switches wired straight to LEDs](stage1_upload/stage1-switches-to-leds.gif)

[Watch the full-quality video](stage1_upload/stage1-switches-to-leds.mp4)

---

## Stage 2: Clock divider

Counts the 100 MHz clock to blink LED0 once per second.

![Clock divider schematic](stage2_clock_divider/clock_divider_schematic.png)

**On the board:**

https://github.com/user-attachments/assets/871c4b57-5464-479e-98cc-7de5283584fa

**Inside the FPGA:** the counter adds 1 on every clock tick. At the last count, it goes back to 0 and flips the LED.

![Animation of the counter flipping LED0](stage2_clock_divider/stage2-clock-divider.gif)

[Watch the full-quality video](stage2_clock_divider/stage2-clock-divider.mp4)

---

## Stage 3: 7-segment display

Lights one digit at a time, so fast that the word LOAd looks steady.

![Display circuit schematic](stage3_7segement/schematic-labelled.png)

**On the board:**

![Nexys A7 showing LOAd on the right-hand four digits, with labels](stage3_7segement/board-labelled.jpg)

**Inside the FPGA:** only one digit is on at a time.

![Animation of one digit lighting at a time to show LOAd](stage3_7segement/stage3-7-segment.gif)

[Watch the full-quality video](stage3_7segement/stage3-7-segment.mp4)

---

## Stage 4: Button and state machine

The switches pick a word, and the centre button (BTNC) sends it.

![State diagram: IDLE, SEND, WAIT, SHOW](stage4_Button_%26_FSM/images/state-diagram.png)

**On the board:** put SW0 up to show LOAd. Press BTNC, and after 1 second it changes to LOAdEd.

![Board demo in five numbered steps](stage4_Button_%26_FSM/images/board-demo.jpg)

**Inside the FPGA:** one bouncy press becomes one clean pulse, and the state machine moves through its steps.

![Animation of a button press moving the state machine](stage4_Button_%26_FSM/stage4-button-fsm.gif)

[Watch the full-quality video](stage4_Button_%26_FSM/stage4-button-fsm.mp4)

---

## Next step

Stage 5: send the command to a second board over SPI, and read the reply.


## Build tracker and AI use

- **[Open the build tracker](https://j7-svg.github.io/nexys-controller/AI_helper%20folder/)**
- **[How I used AI](AI_helper%20folder/README.md)**
- **[Prompt to recreate this project](AI_helper%20folder/PROMPT.md)**

---
