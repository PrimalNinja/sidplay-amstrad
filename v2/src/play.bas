5 IF HIMEM<&9FFF THEN PRINT"CPC SID needs memory up to &9FFF:":PRINT"HIMEM is &";HEX$(HIMEM);" (too many ROMs?)":END
10 MODE 1:INK 0,0:INK 1,24:BORDER 0
20 PRINT"CPC SID - 6128 Plus, DMA":PRINT"TUNE.BIN, as SIDXLAT made it":PRINT
30 PRINT"Each SID voice can be:"
40 PRINT" L lazy - an AY tone or noise channel"
50 PRINT" S soft - its wave made by DMA, 7812Hz"
60 PRINT:m=0
70 FOR v=1 TO 3
80 PRINT"Voice";v;"(L/S)? ";
90 a$=UPPER$(INKEY$):IF a$<>"L" AND a$<>"S" THEN 90
100 PRINT a$:IF a$="S" THEN m=m+2^(v-1)
110 NEXT
120 s=0:PRINT"Song (Return for the tune's own)";:INPUT s$:IF s$<>"" THEN s=VAL(s$)
130 PRINT:PRINT"Playing - reset to stop"
140 MEMORY &3FFF:LOAD"CPCSID.BIN",&4000
150 POKE &4003,m:POKE &4004,s:CALL &4000
