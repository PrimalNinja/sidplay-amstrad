# CPC SID

C64 SID tunes played on the Amstrad 6128 Plus's AY, with the ASIC's DMA doing the work. The
tune's own 6502 player runs in Simon Owen's 6510 emulation (from his SAM Coupe SID Player v1.4),
50 times a second. Each of the three SID voices is played one of two ways, picked per voice:

- lazy - the AY's own square wave (or its noise) at the voice's pitch, the voice's ADSR on
  the channel's volume. Cheap: the DMA loads the volume twice a third and the tone periods,
  noise period and mixer once a third.
- soft - the voice's wave made as samples at 7812.5 Hz (saw, triangle, pulse with its width,
  noise, and the combined waves - each its own unrolled loop), its ADSR envelope on top, each sample written as its AY
  channel's volume by the DMA. That AY channel's tone and noise are off, so it acts as a 4-bit
  DAC for that one voice.

So there are three methods in the one player: all lazy, all soft, or any mix (a hybrid - e.g.
the bass and lead soft, the drums lazy).

## Running it

Disc: `build/CPCSID.dsk` on a 6128 Plus (or a 464 Plus with a disc drive).

    RUN"SID

Answer L or S for each of the three voices. CPCSID.BIN loads to &4000-&9FFF, so BASIC's top
of memory has to be at least &9FFF (a 6128 has &A67F with AMSDOS alone; each extra ROM with
workspace lowers it); SID.BAS checks. It plays until reset: the tune and the player sit
on the firmware's RAM, so there is no going back to BASIC.

From your own program:

    MEMORY &1FFF:LOAD"TUNE.BIN",&2000:LOAD"CPCSID.BIN",&4000
    POKE &4003,mask:CALL &4000

| Address | What | Values |
|---|---|---|
| &4003 | mask | bit 0 voice 1, bit 1 voice 2, bit 2 voice 3: 1 = soft, 0 = lazy. 0 all lazy, 7 all soft |
| &4004 | song | 0 the tune's own default, else the song number |
| &4005 | border bars | 1 (default) the border red while the DMA interrupt works - the CPU time it takes; 0 off |

While it plays the screen is black: its RAM at &D000-&EFFF holds the 6510 emulation and the DMA
rings.

## How it runs

- The DMA plays three rings (AY registers 8, 9 and 10), each 192 entries of LOAD R,volume then
  a slot, one entry every two scan lines (7812.5 Hz), in three thirds of 64 entries. Ring 0's
  slots carry the lazy voices' periods, noise and mixer (LOAD R,v where there would be a NOP).
- Channel 0's DMA interrupt comes at the end of each third. It makes that third again, a half
  (32 samples) at a time, voice by voice: the voice's envelope ticks, then a lazy voice's ring
  gets its volume, a soft voice's ring its 32 samples from an unrolled loop
  (tools/mksynth.js) writing straight into the ring. A silent soft voice writes zeros until its
  ring is all zeros, then only keeps its phase moving.
- The interrupt also counts the time: one 6502 frame due every 156.25 samples (50 Hz). The main
  loop runs the frames due with interrupts on: the tune's play routine in the 6510 emulation,
  then the SID's registers turned into each voice's step, period, wave, width and ADSR. The lazy
  registers are built into one list and swapped in with interrupts off, so a third never
  gets half a frame.
- If the main loop gets 3 or more frames behind, the interrupt leaves the soft voices' rings as
  they are for that third (their last samples play again) so the frames catch up and the tempo
  holds. Ocean Loader 5 all soft needs this for 0.5% of thirds; masks 5 and 6 a handful of times
  in 3 minutes; the rest never.
- The DMA's REPEAT counts at most 4095 loops (100 seconds of these rings), then the channels
  run past their LOOP and stop. Every 3840 loops (94 seconds), straight after the rings' end,
  the player stops the three channels and starts them again at their REPEAT (a slip of a line
  or two).
- Frequencies: a soft voice's phase step is (F>>1)-(F>>7) a sample; a lazy voice's AY period
  is 1064283/F from a 512-entry reciprocal table (F normalised, then shifted back).
- Noise: a 2K table of the SID's own noise output (its 23-bit shift register, the 8 output
  bits; made by the player at its start, at &A000, so CPCSID.BIN stays under BASIC's top of
  memory), stepped at the SID's noise clock (the phase's bit 19 rate: step/4096 a sample).
- The envelope follows the SID's: its attack, decay and release rates, the decay's and
  release's exponential slowing at levels 93, 54, 26, 14 and 6 (the steps pre-shifted in a
  table), sustain as S x 17. A voice sitting at its sustain (or at 0) isn't ticked until the
  next frame.

Where the time goes (tools/zprof.py: a RAM dump run in a Z80 emulator, each instruction rounded
to the CPC's microseconds), Ocean Loader 5 all soft in a busy part:

| | Each | A second |
|---|---|---|
| DMA interrupt (fill), 3 pulse voices | 3.9 ms | 122 x = 48% |
| Frame: the 6510 emulation | 7.2 ms | 50 x = 36% |
| Frame: the voices from the SID | 1.0 ms | 50 x = 5% |

Sample loops, a sample each: saw 11 us, pulse 12, triangle 16, saw+triangle 18, pulse+saw 16,
noise 21, pulse+triangle 23, all three 24.

Ocean Loader 5's play routine averages about 215 6502 instructions a frame (up to 1035) at about
33 microseconds each in the emulation.

## How it compares

tools/sidmodel.js is an exact model of the player (same tables, same arithmetic) on the PC. The
CPC's output (Caprice32, 6128 Plus, 3 minutes 10 seconds a mask) against the model: the spectra
match 0.97-0.99 on all 8 masks, all at full tempo (never more than 1 frame due).

Likeness to a plain SID render of the same 20 seconds (tools/likeness.py, 1 = the same):

| | Likeness |
|---|---|
| Earlier JS lazy conversion | 0.475 |
| Earlier JS soft at 7812 Hz | 0.558 |
| Mask 0, all lazy (L L L) | 0.556 |
| Mask 4 (L L S) | 0.562 |
| Mask 1 (S L L) | 0.581 |
| Mask 5 (S L S) | 0.587 |
| Mask 6 (L S S) | 0.650 |
| Mask 2 (L S L) | 0.651 |
| Mask 7, all soft (S S S) | 0.660 |
| Mask 3 (S S L) | 0.661 |

The samples in samples/cpc are the CPC's own output, a mask each, 3 minutes. samples/ol5_50_sid.mp3
is the SID reference.

## Other tunes

    python3 tools/siddump.py tune.sid build/tune.json 120      (py65: the SID writes each frame)
    node tools/mksid.js tune.sid build/TUNE.BIN [song]

mksid checks the tune's load range against the player's memory. The tune has to fit in
&0200-&0DFF, &1000-&1FFF, &3100-&3DFF (clear of TUNE.BIN as loaded at &2000), &A800-&CFFF or
&ED00-&FFFF; tunes in &4000-&A7FF or &D000-&ECFF don't fit this layout. PSID only, with a play address (tunes
that set their own interrupt aren't handled). Multi-speed tunes (100 Hz etc.) aren't handled yet:
the frame rate is fixed at 50 Hz.

## Building

    node tools/sidmodel.js --tables=build/TABLES.BIN      (the tables, and build/tables.inc)
    node tools/mksynth.js build/synth.inc                 (the unrolled sample loops)
    sjasmplus --nologo --outprefix=build/ --sym=build/CPCSID.sym src/cpcsid.asm
    node tools/mksid.js assets/Ocean_Loader_5.sid build/TUNE.BIN
    node tools/mkdsk.js build/CPCSID.dsk SID.BAS=test/SID.BAS@ascii TUNE.BIN=build/TUNE.BIN@2000 CPCSID.BIN=build/CPCSID.BIN@4000,4000

Checking against the model:

    node tools/sidmodel.js build/ol5.json build/m7.wav --mask=7 --seconds=20
    python3 tools/cpcrun.py build/t7.dsk --model=6128+ --frames=1100 --wav=build/t7.wav
    python3 tools/cpccheck.py build/t7.wav build/m7.wav 12

test/T0.BAS-T7.BAS each run one mask straight away. Long runs and where the time goes:

    python3 tools/cpcrun.py build/t7.dsk --model=6128+ --frames=9500 --dump=500,1000,...,9500 --out=build/Y7
    python3 tools/runcheck.py build/Y7        (frames and interrupts between dumps, restarts)
    python3 tools/zprof.py build/Y7_07500.ram (pip z80)

## Files

- src/cpcsid.asm - the player
- src/m6510.asm - Simon Owen's 6510 emulation (SID Player v1.4, http://simonowen.com/sam/sidplay/), the SAM parts taken out
- tools/sidmodel.js - the player's exact model and its tables
- tools/mksynth.js - the unrolled sample loops
- tools/mksid.js - .sid to TUNE.BIN
- tools/siddump.py - a tune's SID writes, frame by frame (py65)
- tools/sid2ay.js, tools/softsid.js - the first JS renders (lazy, soft)
- tools/likeness.py, tools/cpccheck.py - the comparisons
- tools/runcheck.py, tools/longcheck.sh - long runs checked from RAM dumps
- tools/zprof.py - where the Z80's time goes, by routine
- tools/cpcrun.py, tools/mkdsk.js - Caprice32 runs, disc images
- assets/Ocean_Loader_5.sid - Jonathan Dunn, 1988
- assets/sidplay_sam_simon_owen.asm - Simon Owen's original source

(c) 2026 Cyborg Unicorn Pty Ltd. The 6510 emulation is Simon Owen's.
