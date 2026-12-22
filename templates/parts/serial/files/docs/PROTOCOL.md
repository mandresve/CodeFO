# The serial protocol

What a board and a program on a computer say to each other. The `firmware`, `hmi` and `webhmi` templates of CodeFO share it, so they work
together as they are. Change it here first, and on both sides in the same commit.

- 115200 baud, 8N1. One message is one line of ASCII that ends with `\n`; a `\r` before it is ignored. At most 64 characters without the end.
- A line is `BODY*HH`. `HH` is the XOR of every character of `BODY`, as two capital hexadecimal digits.
- Numbers are whole, in decimal, with `-` when negative, and fit in 32 bits. **Values are in thousandths**: `23750` is 23.750.
- A line that is too long, or has a bad sum or an unknown shape, is counted and dropped, and never changes anything.

| From | Body | Meaning | Example |
|---|---|---|---|
| board | `T,<ms>,<value>` | a reading: milliseconds since the start (unsigned, goes back to 0 after 49 days), and the value | `T,1500,23750*63` |
| computer | `S,<value>` | set the target | `S,25000*48` |
| computer | `P` | I am here; at least once a second | `P*50` |
| board | `A,<letter>` | that order was done | `A,S*3E` |
| board | `E,<reason>` | that order was refused, and nothing changed: `range` or `format` | `E,range*16` |

**When the computer goes silent.** After 3 seconds without a valid line from it, the board puts its output in the safe state (off) by itself, until the
next valid `S`. A screen that hangs or a cable that comes out must never leave something running.
