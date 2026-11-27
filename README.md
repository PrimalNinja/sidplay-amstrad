# Amstrad 6128 Plus SID Player v20261128 (v2)

(c) 2026 Cyborg Unicorn Pty Ltd

A player for C64 SID tunes (PSID) on the Amstrad CPC 6128 Plus. The tune's own 6502 player runs
in a 6502 emulator, and its SID writes are played on the Plus's AY using the ASIC's DMA.

This is a fork of Simon Owen's SID Player for the SAM Coupe, built on his 6502 emulator. Full
credit to Simon Owen for the SID Player and its emulator.

Simon Owen's SID Player: http://simonowen.com/sam/sidplay/

v1 uses Simon Owen's 6502 emulator exclusively.  v2 does a recompilation of 6502 to Z80 for 
performance reasons and can fall back to the emulator in some cases such as self-modifying code
is detected.

Bundled music files are not under MIT License.

## Licence

The CPC player code by Cyborg Unicorn Pty Ltd is released under the MIT License.

Simon Owen's 6502 emulator is his work and is not covered by the MIT License. His SID Player
source does not state a licence, so its terms are unclear.
