# AVNE
A Visual Novel Engine made entirely in x64 assembly.
Only linux is supported, as it uses linux specific system calls.
![showcase](docs/showcase.png)

## Building
`fasm vne.asm`

## Running
`./vne`

Make sure you have the `main.avne` file in the working directory where you are running this from.

## Features
Reads in `main.avne` file and displays it line by line.

If a new line '\n' is preceded by a backslash '\\', it's still considered the same line, allowing for ascii art to be displayed.

Sources:
- [FASM Manual](https://flatassembler.net/docs.php?article=manual)
- [Wolf ASCII art](https://emojicombos.com/wolf-head-ascii-art)
- [Linux syscalls and docs](https://www.chromium.org/chromium-os/developer-library/reference/linux-constants/syscalls/#tables)