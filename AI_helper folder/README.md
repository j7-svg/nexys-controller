# How I used AI in this project

I used **Claude**, an AI assistant made by Anthropic, as a tutor and a writing aid. The chats included the model Claude Opus 5.6.

## What the AI did and what I did

| Task | What the AI did | What I did |
| --- | --- | --- |
| Planning | Suggested the stages and made a checklist page | Chose the project goal and the boards, and worked through each stage |
| Verilog | Gave code outlines with blanks, hints and answers | Typed the code, filled in the blanks and built it in Vivado |
| Errors | Helped find the cause from my screenshots and files | Made the fixes and tested them again |
| Testing | Checked designs in its own simulator | Ran the Vivado simulations and tested the real board |
| Reports | Drafted README text, code comments and picture labels | Supplied the photos and results, and reviewed the text |
| Animations | Helped make the "inside the FPGA" animations | Chose which ones to use |
| Tracker | Wrote the tracker page (`index.html`) | Chose what it should do |

## Checks I made

- Every stage marked "Done" was built in Vivado and tested on my own Nexys A7.
- The LUT, flip-flop and timing numbers come from my Vivado reports.
- The errors in the READMEs are errors I really had.

## Limits

- AI can be wrong. One example: an answer list was unclear, so I put three answers into one line of code. Vivado showed the error, and I fixed it.
- The designs are based on a textbook, and each README lists what was changed from it.

## Recreate it

The prompt is in [PROMPT.md](PROMPT.md), and the tracker opens [here](https://j7-svg.github.io/nexys-controller/AI_helper/). AI answers change each time, so you will not get exactly the same text or code.

## Reference

C. Ünsalan and B. Tar, *Digital System Design with FPGA: Implementation Using Verilog and VHDL*. New York, NY, USA: McGraw-Hill Education, 2017.
