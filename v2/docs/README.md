# CPC SID v2

C64 SID tunes played on the Amstrad 6128 Plus's AY, with the ASIC's DMA doing the work. The
tune's own 6502 player is translated to Z80 and runs 50 times a second; Simon Owen's 6510
emulation (from his SAM Coupe SID Player v1.4) is kept for anything the translation didn't
cover. Each of the three SID voices is played one of two ways, picked per voice:

- lazy - the AY's own square wave (or its noise) at the voice's pitch, the voice's ADSR on
  the channel's volume. Cheap: the DMA loads the volume twice a third and the tone periods,
  noise period and mixer once a third.
- soft - the voice's wave made as samples at 7812.5 Hz or 15625 Hz (saw, triangle, pulse with its width,
  noise, and the combined waves - each its own unrolled loop), its ADSR envelope on top, each
  sample written as its AY channel's volume by the DMA. That AY channel's tone and noise are
  off, so it acts as a 4-bit DAC for that one voice.

So there are three methods in the one player: all lazy, all soft, or any mix (a hybrid - e.g.
the bass and lead soft, the drums lazy).

v1 ran the tune in Simon's emulation all the time; v2 translates it, about 2.7 times faster, so
heavy tunes (Task III, Cybernoid, Cybernoid II) play at full tempo, all soft too.

## Running it

Any tune, translated on the CPC itself - two versions, each on its own disc with the seven
tunes (copy your own .SID files on - with or without an AMSDOS header). Both need 128K.

    RUN"SIDXLAT2          (build/discs/SIDXLAT2.DSK: Locomotive BASIC asks, NTC translates)
    RUN"SIDXLAT           (build/discs/SIDXLAT.DSK: all of it in NTC BASIC)

SIDXLAT2: BASIC CATs the disc and asks for the .SID file (the .SID can be left off), loads it and
XTEMPL.BIN into the second 64K, CALLs SIDXLAT2.BIN to translate it, saves TUNE.BIN, then shows the tune's name and author, asks for
the song and L or S for each voice, and plays it. SIDXLAT: the same in one NTC program (it lists
the disc with |DIR, which UniDOS answers with "Bad command"; the rest works).
RUN"PLAY plays the last TUNE.BIN again, with other voices or another song, without translating
it again.

Or one disc per tune, made on the PC (build/discs/NAME.DSK): on a 6128 Plus (or a 464 Plus with
a disc drive)

    RUN"SID

Pick the song (tunes with more than one), then L or S for each of the three voices. It plays
until reset: the tune and the player sit on the firmware's RAM, so there is no going back to
BASIC. CPCSID.BIN loads to &4000-&9FFF, so BASIC's top of memory has to be at least &9FFF (a
6128 has &A67F with AMSDOS alone; each extra ROM with workspace lowers it); SID.BAS checks.

From your own program:

    MEMORY &3FFF:LOAD"CPCSID.BIN",&4000
    POKE &4003,mask:POKE &4004,song:CALL &4000

The stub at &4000 loads TUNE.BIN itself (the firmware's cassette calls, while the firmware is
still there) to &0200.

| Address | What | Values |
|---|---|---|
| &4003 | mask | bit 0 voice 1, bit 1 voice 2, bit 2 voice 3: 1 = soft, 0 = lazy. 0 all lazy, 7 all soft |
| &4004 | song | 0 the tune's own default, else the song number |
| &4005 | border bars | 1 (default) the border red while the DMA interrupt works - the CPU time it takes; 0 off |
| &4006 | rate | 0 (default) the soft voices at 7812.5 Hz; 1 15625 Hz, whatever the mask. Two or three soft voices at 15625 Hz need more than a 4 MHz Z80 has: on a stock Plus the tune hardly moves; a faster Z80 keeps up |

The menus (SID.BAS, PLAY.BAS, SIDXLAT, SIDXLAT2) ask the rate after the voices: 1) 7812Hz
2) 15625Hz (with a note when two or three voices are S at 15625Hz).
TUNE.BIN's header byte +21 can set the rate too (0: &4006's, 1 7812.5 Hz, 2 15625 Hz).

## The ZX Spectrum Next

The same player built for the Next (src/cpcsid.asm with NEXT defined: NEXTSID.BIN), and the
translator for it: SIDXLATN.NEX, made from src/sidxlatn.bas (NTC BASIC, zxn) with the player and
its templates inside the NEX. Put SIDXLATN.NEX and your .SID files in one folder on the card
(build/next/SIDXLATN has it with the seven tunes) and run SIDXLATN.NEX from the browser.

It lists the folder's .SID files and asks for one (the .SID can be left off), translates it in
RAM, shows the tune's name and author, asks for the song and L or S for each voice, and plays it
until reset. Nothing is saved to the card.

- The CPU at 28 MHz. The 64K the player runs in is four of NTC's 16K pages (the tune and its Z80
  at &0200, the player at &4000-&BFFF, the rest cleared); SIDXLATN puts their eight MMU pages in
  the stub's table (&4008-&400F) and the stub maps them.
- Soft voices: always 15625 Hz, made as on the CPC (64 AY volume steps a voice), mixed through
  the AY's volume curve into an 8-bit sample (0-85 a voice) and played by the zxnDMA from a 1K
  ring to the DAC (port &DF, left and right), prescaler 56, auto restart. Any mix of soft voices
  is fine at 28 MHz.
- The ULA's 50 Hz interrupt (IM 2) fills the ring a half (64 samples) at a time up to 768 samples
  ahead of where the DMA is (its address read back), and counts the 6502 frames due: one every
  312.5 samples.
- Lazy voices: the AY (chip 1, &FFFD / &BFFD): volumes written as each half is made, periods,
  noise and mixer each frame. The Next's AY runs at 1.75 MHz, so a lazy voice's period is
  1862495/F.

## The translation (6502 to Z80)

tools/sid2z80.js, with the templates from tools/mkxlat.js.

- The templates are made from Simon's own handlers (src/m6510.asm), by program: his operand
  fetches (`ld a,(de) / inc de`, the absolute address pattern) become constants, his
  `jp (ix)` becomes falling on to the next instruction, his stores' `jp write_loop` becomes a
  $D4xx check only where the address could be the SID's. So the translated code keeps his
  registers (B = A, C = N/Z, AF' carry, IYH X, IYL Y, HL' the 6502 stack, D' P, E' V) and his
  flag handling exactly, and can hand over to his emulation at any 6502 address. Each template
  is assembled three times (different placeholder values, a different origin) and the bytes
  that differ are its fields and its own jumps.
- The code is found from init, play and the addresses a profile run saw executed
  (tools/sidprof.py: every song, in py65), like a two pass assembler: each instruction from its
  template, jumps forward fixed up at the end.
- Self-modifying code: an operand byte the tune writes (an absolute store to it, or a write the
  profile saw) is read from the 6502 byte at run time instead of being a constant; an opcode it
  writes is checked before use, and if it has changed, the emulation runs from there. The six
  tunes measured write 0-34 code bytes a frame, almost all operands (table pointers, compared
  limits, computed JMPs); only Cybernoid II writes opcodes (4 places, the same values back).
- The map: where RTS and JMP can go (init, play, every JSR's return, every branch's and jump's
  target - the starts of blocks, where computed jumps and RTS tricks almost always go - and
  where the profile saw RTS, RTI and JMP go) in a 256-slot hash table (src/xrt.asm: x_jmpde);
  an address not in it is run by the emulation.
- Without a profile (as SIDXLAT does it): the code from init and play only, every indexed store
  taken to reach the 256 bytes from its address. Checked the same way for all seven tunes:
  every frame equal to py65's, the emulation never needed.
- Decimal mode (SED) and RTI hand over to the emulation.

Checked on the PC (tools/xtest.py: the translated Z80 run in a Z80 emulator, Simon's emulation
at &D000 beside it): every tune's SID registers equal py65's for every frame of 20 seconds, the
emulation never needed. Z80 time a frame (on a CPC, roughly):

| Tune | Translated | v1 (emulated) |
|---|---|---|
| Commando | 2.4 ms | |
| Ocean Loader 5 | 2.4 ms | 5.7-7.2 ms |
| Sanxion | 3.1 ms (song 2: 4.2) | |
| Warhawk | 4.3 ms | |
| Cybernoid | 5.3 ms | |
| Task III | 6.7 ms | 17.9 ms |
| Cybernoid II | 6.9 ms | about 19 ms |

On the 6128 Plus (Caprice32), all seven at full tempo (249-250 frames each 5 seconds) all soft
and all lazy, the SID registers consistent with py65's at every check (tools/alltest.sh).

## One player for every tune

CPCSID.BIN is the same for every tune. Tunes sit at fixed addresses all over memory
(Commando &5000, Task III &E5C9-&FECD, Warhawk &1000), so where the player's parts run is
chosen for each tune, round the memory the tune uses (tools/sidmem.py): the code, the tables,
the noise table, the rings, the level page, the ASIC code, the translated tune and its map.
TUNE.BIN's header gives those places and the moves; the stub first adds each place's change to
the player's references to it (the relocation table: tools/mkrel.js assembles the player once
for each place moved on by one and keeps the bytes that change - 222 of them; it checks that
three other layouts, assembled for real, equal the relocated player byte for byte), then makes
the moves in an order where nothing is moved over what is still to move.

TUNE.BIN: init, play, load address, length, song (words); from +10 the places (a byte each:
CODE_RUN / 256, TAB_PG, NOISEPAGE, RING_PG, LVLNOW, ASICCODE / 256, XMAP_H, XCODE / 256,
NPAIRS); +19 the mask (&FF: use &4003's), +20 the song (0: use &4004's); from +24 the moves
(source, destination, length; a 0 length ends them); from +&50 the tune, then the translation
(the map's pairs, then the Z80 code).

## SIDXLAT: the translation on the CPC

Two versions of the same translation:

- SIDXLAT (src/sidxlat.bas): all of it in NTC BASIC, RUN" (it starts the disc ROMs again:
  Option ROM Enable All). Built at #0040.
- SIDXLAT2 (src/sidxlat2.bas + src/sidxlat2_loader.bas, SIDXLAT2.BAS): Locomotive BASIC does the
  asking (CAT, the file, the song, the voices, the rate), all the disc work and the playing;
  SIDXLAT2.BIN, built at #1000 above BASIC's program (MEMORY &E7F), makes no disc calls itself.
  BASIC's LOAD and SAVE want 4K free below HIMEM, more than there is, so 115 bytes of machine code
  at #0E80 do the files through the firmware (its 2K buffer in the screen at #C000): #0E80 a file
  with a header (CAS IN DIRECT), #0E83 any file byte by byte (a #1A in a file with no header is
  data), #0E86 a binary file saved; #0FF0 status, #0FF1 address, #0FF3 length, #0F60 the name.
  BASIC loads XTEMPL.BIN into the second 64K's &C4 page and the .SID into &C5 (OUT &7F00,&C4 /
  &C5, at #4000), puts the name and the .SID's length in the block at #0F80 and CALLs SIDXLAT2.BIN.
  It takes its five pages from the Memory class, finds XTEMPL.BIN and the .SID in two of them by
  what they start with, translates, and leaves TUNE.BIN in main RAM at #4000. BASIC saves it, then
  loads CPCSID.BIN over it. The block: +0 0 done / 1 failed, +2 the name's length, +3 the name,
  +32 name, +64 author, +96 songs, +98 default song, +100 load, +102 length, +104 init, +106 play,
  +108 TUNE.BIN's length; in: +110 the .SID's length. It ends at #9A60.

src/sidxlat.bas, in NTC BASIC (cpcfw: the firmware kept for the disc), the same steps as
tools/tunebuild.js without a profile, so its TUNE.BIN is byte for byte tools/sidxlat_ref.js's.
XTEMPL.BIN (tools/mkxtbin.js) carries the templates and the player's sizes.

- Memory: the program below &4000 and from &8000 (it ends at &9FE3); the Memory class's pages
  through the window at &4000: TUNE.BIN being made, XTEMPL.BIN, the flags (a byte for each byte
  of the tune: instruction, written, map target, operand written, stub, its length; then a copy
  of the tune when there is room, the walk's stack, the list of instructions, the stubs, the
  pages taken), and the Z80 address of each byte of the tune (two pages).
- The walk (from init and play), the list of instructions in order, the marks (the stores into
  the tune, the map's targets, the pages its absolute operands reach); pass 1: where each
  instruction goes and the size, the stubs in the order first needed; the layout and the moves
  (as tools/tunebuild.js); pass 2: each instruction's Z80 built in a small buffer, then copied
  into TUNE.BIN's page; the map's pairs, the header; TUNE.BIN saved.
- Then CPCSID.BIN goes over SIDXLAT itself: a few bytes copied to &0100 load it with the
  firmware and start it, with the mask and song.
- Three small asm keywords for loops that were too slow in BASIC (the next instruction's flags,
  a bit set in a range of bytes, a word found in a list); the rest is BASIC.
- A file without an AMSDOS header is read to its last 128-byte record, so its tune is a little
  longer than the real one (the extra bytes are never run).

Translating (NTC's test host, test/ntcrun.py, tools/sxharness.sh: the Z80's time at 4 MHz, from
the moment the voices are picked to TUNE.BIN made):

| Tune | Instructions | Translating |
|---|---|---|
| Task III | 455 | 9.6 s |
| Commando | 506 | 10.4 s |
| Sanxion | 469 | 11.4 s |
| Warhawk | 565 | 11.5 s |
| Ocean Loader 5 | 609 | 11.7 s |
| Cybernoid | 704 | 13.6 s |
| Cybernoid II | 844 | 17.2 s |

(SIDXLAT2 about a tenth longer: its tables are read from a page.) On the 6128 Plus (Caprice32)
Cybernoid II takes about 19 s with SIDXLAT, the CPC's memory waits included.
Then saving TUNE.BIN, loading CPCSID.BIN and TUNE.BIN take the disc's time. On the 6128 Plus
(Caprice32, tools/sxcpc.sh: SIDXLAT run from its disc, keys typed), the tunes tried play at
full tempo with the SID registers consistent with py65's at every check.

## How it runs

- The DMA plays three rings (AY registers 8, 9 and 10), each 192 entries of LOAD R,volume then
  a slot, one entry every two scan lines (7812.5 Hz), in three thirds of 64 entries. Ring 0's
  slots carry the lazy voices' periods, noise and mixer (LOAD R,v where there would be a NOP).
- Channel 0's DMA interrupt comes at the end of each third. It makes that third again, a half
  (32 samples) at a time, voice by voice: the voice's envelope ticks, then a lazy voice's ring
  gets its volume, a soft voice's ring its 32 samples from an unrolled loop (tools/mksynth.js)
  writing straight into the ring. A silent soft voice writes zeros until its ring is all zeros,
  then only keeps its phase moving.
- The interrupt also counts the time: one 6502 frame due every 156.25 samples (50 Hz). The main
  loop runs the frames due with interrupts on: the tune's play routine (translated), then the
  SID's registers turned into each voice's step, period, wave, width and ADSR.
- 3 frames behind, the soft voices' samples are left as they were for a half (at most one half
  in 8); no more than 4 frames wait, so a tune too heavy for 50 a second plays slower rather
  than falling ever further behind. None of the seven tunes needs it now.
- The DMA's REPEAT counts at most 4095 loops (100 seconds of these rings): every 3840 loops the
  player stops the three channels and starts them again at their REPEAT.
- 15625 Hz: each ring entry is just its LOAD, one a scan line, 127 a third and
  the third's flags last, so a third is still 128 lines and a page, and everything timed by
  thirds is the same. The unrolled loops make every other entry: each half is made twice - the
  even entries from half a step back (the phase and the noise position, then put back), the odd
  ones from where the voice is (kept). The second half's odd samples are made in a scratch page
  first and the first 31 copied, so the third's flags (its last entry) are never written over
  (a volume there reads as a LOOP: the DMA would lose its place). The lazy voices' periods,
  noise and mixer go into the first lazy voice's ring, whose in-between entries are NOPs.
  The CPU it takes (the DMA interrupt, three a frame): a soft voice's samples double; with two
  or three soft voices a fill takes 6.7-8.1 ms of the third's 8.2.
- Frequencies: a soft voice's phase step is (F>>1)-(F>>7) a sample; a lazy voice's AY period
  is 1064283/F from a 512-entry reciprocal table.
- Noise: a 2K table of the SID's own noise output (its 23-bit shift register), made at the
  start, stepped at the SID's noise clock.
- The envelope follows the SID's rates and its exponential decay and release, the steps
  pre-shifted in a table; a voice at its sustain (or at 0) isn't ticked until the next frame.

## Making a disc for a tune

    python3 tools/sidmem.py tune.sid build/tunes/NAME.json 10      (the memory it uses)
    python3 tools/sidprof.py tune.sid build/tunes/NAME_prof.json 20 (what runs, where RTS/JMP go, what it writes)
    node tools/mkplayer.js tune.sid build/tunes/NAME.json build/discs/NAME.DSK [--static]

(--static: as SIDXLAT, no profile.)

PSID only, with a play address, 50 Hz. A tune that doesn't fit round the player says so.

## Building

    node tools/sidmodel.js --tables=build/TABLES.BIN      (the tables, and build/tables.inc)
    node tools/mksynth.js build/synth.inc                 (the unrolled sample loops)
    node tools/mkxlat.js                                  (the translation templates: build/xtempl.json)
    node tools/mkrel.js                                   (CPCSID.BIN, its relocation table, build/player.json)
    node tools/mksidxlat.js build/discs/SIDXLAT.DSK NAME.SID=tune.sid ... --only1
    node tools/mksidxlat.js build/discs/SIDXLAT2.DSK NAME.SID=tune.sid ... --only2
                                                          (XTEMPL.BIN, SIDXLAT.BIN - NTC beside this
                                                          project, or NTC=its folder - and the disc)
    node tools/mksidxlatn.js                              (the Next: NEXTSID.BIN, XTEMPLN.BIN, SIDXLATN.NEX
                                                          and build/next/SIDXLATN for the card)

Checking:

    node tools/xbuild.js tune.sid build/tunes/NAME.json build/tunes/NAME_prof.json
    python3 tools/xtest.py NAME tune.sid 20 [song]        (the translation against py65, frame by frame)
    python3 tools/xdbg.py NAME [frames]                   (the first 6502 instruction where they part)
    sh tools/tunetest.sh NAME DISC mask frames            (on the Plus in Caprice32)
    sh tools/alltest.sh                                   (every tune, all soft and all lazy)
    python3 tools/zprof.py dump.ram                       (where the Z80's time goes, pip z80)
    tools/sxharness.sh [NAME ...]                         (SIDXLAT's TUNE.BIN against the reference, NTC's test host;
                                                          V=2: SIDXLAT2's)
    tools/sxcpc.sh NAME keys mask frames [keysframe]      (SIDXLAT from its disc on the Plus in Caprice32; V=2: SIDXLAT2)
    tools/sxnharness.sh [NAME ...]                        (SIDXLATN's TUNE.BIN against sidxlat_ref.js --next, NTC's Next test host)
    python3 tools/sxnimage.py NTC out.bin file.bas keys --platform=zxn
                                                          (a SIDXLATN test build run: the 64K its stub would map)
    tools/nexttest.sh NAME mask [frames] [song]           (the Next player in tools/nextrun.py, checked by tools/nextcheck.py)

## Files

- src/cpcsid.asm - the player (and its stub, relocator and loader)
- src/xrt.asm - the translated tune's run time (x_exec, the map, RTS, the SID writes, the hand over)
- src/sidxlat.bas - SIDXLAT, the translator on the CPC (NTC BASIC); src/play.bas - PLAY.BAS
- src/sidxlatn.bas - SIDXLATN, the translator on the ZX Spectrum Next (NTC BASIC, zxn); tools/mksidxlatn.js builds it
- src/sidxlat2.bas, src/sidxlat2_loader.bas - SIDXLAT2: the translation CALLed from BASIC, and the BASIC
- src/m6510.asm - Simon Owen's 6510 emulation (SID Player v1.4, http://simonowen.com/sam/sidplay/), the SAM parts taken out
- tools/mkxlat.js - the translation templates, from Simon's handlers
- tools/sid2z80.js - the translator (walk, emit, the map)
- tools/mkrel.js - CPCSID.BIN and its relocation table
- tools/tunebuild.js - a tune's layout, translation, moves and TUNE.BIN (mkplayer's and SIDXLAT's steps)
- tools/mkplayer.js - a tune's TUNE.BIN, the layout checked, its disc
- tools/mkxtbin.js - XTEMPL.BIN; tools/mksidxlat.js - SIDXLAT.BIN and its disc
- tools/sidxlat_ref.js - TUNE.BIN as SIDXLAT makes it; tools/xtport.js - SIDXLAT's steps in plain JS
- tools/sxharness.sh, tools/sxcpc.sh, tools/keys.js - SIDXLAT checked
- tools/sidmem.py, tools/sidprof.py, tools/siddump.py - a tune's memory, what runs, its SID writes (py65)
- tools/sidsmc.py, tools/sidsmcwhat.py, tools/sidwrites.py - its self-modifying code, its SID writes in a frame
- tools/xbuild.js, tools/xharness.asm, tools/xtest.py, tools/xdbg.py - the translation tested on the PC
- tools/sidmodel.js - the player's exact model and its tables; tools/mksynth.js - the sample loops
- tools/tunetest.sh, tools/alltest.sh, tools/runcheck.py, tools/longcheck.sh, tools/zprof.py, tools/cpccheck.py, tools/likeness.py - checks
- tools/cpcrun.py, tools/mkdsk.js - Caprice32 runs, disc images
- tools/nextrun.py, tools/nextcheck.py, tools/nexttest.sh - the Next player run and checked; tools/sxnharness.sh, tools/sxnimage.py - SIDXLATN checked
- tools/sidtrace.py, tools/sidrender.js - a tune's SID writes with cycle times (py65), rendered to a WAV by a 6581 model
- tools/sid2ay.js, tools/softsid.js - the first JS renders (lazy, soft)
- assets/*.sid - the tunes; assets/sidplay_sam_simon_owen.asm - Simon Owen's original source

(c) 2026 Cyborg Unicorn Pty Ltd. The 6510 emulation is Simon Owen's.
