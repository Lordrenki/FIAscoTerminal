# FIAsco Intel Terminal

A retro DOS-era intelligence terminal for Arma Reforger content creation. It is designed as a full-screen 1989 military-style VGA program for a Dell NX20/Phoenix Setup Utility vibe, with login flow, FIA intel reports, an Everon tactical map, briefings, and a random mission generator.

## Build

Requirements on the host machine:

- `nasm`
- DOSBox Staging for testing

```bash
./build.sh
```

This creates:

```text
bin/FIASCO.COM
```

## Run in DOSBox Staging

From this repository on your host:

```bash
dosbox -c "mount c ." -c "c:" -c "FIASCO.COM"
```

Or open DOSBox Staging manually and type:

```dos
MOUNT C /path/to/FIAscoTerminal
C:
FIASCO.COM
```

## Terminal credentials

The program presents the in-universe credentials on the login screen:

- Login: `FIA`
- Passcode: `EVERON89`

Press `1` to authenticate, then use number keys to open modules.

## Controls

- `1` Authenticate / Intel Reports
- `2` Everon Tactical Map
- `3` Operation Briefings
- `4` Random Mission Generator
- `5` Log off
- `Esc` exits from the login or main menu
- Any key returns from a module to the main menu

## Notes for DOSBox Staging

`FIASCO.COM` switches to VGA mode 13h and draws its UI through BIOS video calls. This gives the program the feel of a standalone old 2D terminal/game rather than a modern command-line script.
