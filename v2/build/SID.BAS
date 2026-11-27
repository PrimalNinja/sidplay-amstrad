5 IF HIMEM<&9FFF THEN PRINT"CPC SID needs memory up to &9FFF:":PRINT"HIMEM is &";HEX$(HIMEM);" (too many ROMs?)":END
10 MODE 1:INK 0,0:INK 1,24:BORDER 0
20 PRINT"CPC SID - 6128 Plus, DMA":PRINT
30 PRINT"Task III":PRINT"Frank Endler":PRINT
40 PRINT"Each SID voice can be:"
50 PRINT" L lazy - an AY tone or noise channel"
60 PRINT" S soft - its wave made by DMA, 7812Hz"
70 PRINT:m=0:s=1
75 PRINT"Song (1-4, Return for 1)";:INPUT s$:IF s$<>"" THEN s=VAL(s$):IF s<1 OR s>4 THEN 75
80 FOR v=1 TO 3
90 PRINT"Voice";v;"(L/S)? ";
100 a$=UPPER$(INKEY$):IF a$<>"L" AND a$<>"S" THEN 100
110 PRINT a$:IF a$="S" THEN m=m+2^(v-1)
120 NEXT
130 PRINT:PRINT"Playing - reset to stop"
140 MEMORY &3FFF:LOAD"CPCSID.BIN",&4000
150 POKE &4003,m:POKE &4004,s:CALL &4000
