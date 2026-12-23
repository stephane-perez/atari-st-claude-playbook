# 19. Freezer cartridge: looking at the RAM of a real machine

Use case: a program behaves differently on the real machine and in Hatari (black screen,
crash after a loading step) and nobody can see why. A freezer cartridge stops the program
at the moment of a reset and lets the owner read the RAM, the palette and the video
registers of the real machine, so they can be compared with a Hatari run.

The notes below come from one cartridge of this kind (Ultimate Ripper 1.2, French edition,
1991), its manual (supplied by the user, not in the repository) and a few Hatari runs.
Nothing of the cartridge or of the manual is kept here: only what was learned.

## How such a cartridge works (what the manual says)

- The cartridge plugs in the ROM port, with a switch. Switch ON, press the RESET button
  while the program runs: the cartridge takes control before TOS starts, so the RAM of the
  running program is still there. Never insert or remove it with the power on.
- At the reset it waits for a function key. In this one: F1 and F2 open the tool box, F7 is a
  "ring indicator" mode (needs a wire on the modem port), F9 jumps to the address held in
  the vector at `$30`, F10 does a normal reset.
- The reset only destroys the RAM from `$4` to `$17D00` (the cartridge's own code, stack and
  screen live there). Everything above stays intact, so almost the whole RAM can be read.
- F1 first moves `$0..$17D00` to `$60000` (512 KB machine) or `$80000` (more RAM), then opens
  the menu. F2 opens it without saving: the low RAM is lost.
- Its RAM editor can go to an address, search a byte/word/long/text, fill, copy a zone,
  show it as hex/ASCII/disassembly and save a zone to a floppy (F9, binary or hex).
  The menu also has an image ripper, a sample/music ripper and a sector editor.

## What it gives for a bug that only shows on the real machine

- Palette and video base at the moment of the freeze: the cartridge copies them into the low
  RAM before the menu: palette at `$140` (32 bytes), video base at `$160`, also with F1, since
  the copy is made after the low RAM has been moved (read in the cartridge code, not checked in
  a run). A black screen can then be told
  apart: palette all zero, or the program not drawing.
- Data a loader just brought in (is the area non-zero, does it end where expected).
- The vectors (`$0..$400`) and the RAM above `$80000` that the program should have written.
- Save the zones to a floppy, then compare with the same zones dumped from Hatari at the
  same point (`hatari-debug savebin`, see docs/04).

## Using the cartridge in Hatari (verified)

- `--cartridge FILE` loads the ROM image (a 128 KB dump with a 4 byte header was accepted).
- Hatari **disables the cartridge** when GEMDOS hard-disk emulation is on (message
  `Cartridge disabled! It can't be used with VDI mode, GEMDOS HD emulation nor their
  tracing`). Boot from a floppy image (`--disk-a`) instead, never from a GEMDOS folder.
- Hatari has no "switch": the cartridge is active from the start. Send the reset with the
  `warmreset` shortcut (`hatari_run.py --shortcut warmreset@SEC`).
- Seen: after the warm reset the tool menu (F1..F10 list) appeared, on TOS 1.62 STE 4 MB.
  It took about 40 s of wall time after the reset in that bench, so a key sent too early
  is lost: take a screenshot first and send the key only once the menu is on screen.
- NOT verified: the RAM editor itself (the F2 key was sent too early in the runs), and the
  behaviour on a demo that programs the video chip. Treat the Hatari behaviour as a bench
  for the procedure, not as proof for the real machine.

## Pitfalls

- A freezer uses the low RAM and the screen below `$18000`: do not trust what it shows there
  unless F1 was used. Do not edit RAM below `$10000` from its editor.
- Read the manual of the specific cartridge: the keys differ from one product to another.
- A cartridge may be copyrighted software: keep the image outside the repository (rule 5).
