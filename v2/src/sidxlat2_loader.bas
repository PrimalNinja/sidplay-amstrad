1 ' SIDXLAT2 (c) 2026 Cyborg Unicorn Pty Ltd
5 ON ERROR GOTO 900:MEMORY &9FFF:ON ERROR GOTO 0
10 MODE 1:PRINT"SIDXLAT2 - SID tune to Z80 for CPC SID":PRINT
20 CAT
30 MEMORY &EFF:FOR i=0 TO 32:READ a$:POKE &F00+i,VAL("&"+a$):NEXT
40 PRINT:INPUT"SID file";f$:f$=UPPER$(f$):IF f$="" THEN END
50 IF INSTR(f$,".")=0 THEN f$=f$+".SID"
60 IF LEN(f$)>14 THEN PRINT"That name is too long":GOTO 40
70 POKE &F82,LEN(f$):FOR i=1 TO LEN(f$):POKE &F82+i,ASC(MID$(f$,i,1)):NEXT
80 n$="SIDXLAT2.BIN":a=&1000:GOSUB 600:CLS:CALL &1000
90 IF PEEK(&F80)<>0 THEN END
100 PRINT:a=&FA0:GOSUB 500:PRINT t$:a=&FC0:GOSUB 500:PRINT t$
110 n=PEEK(&FE0)+256*PEEK(&FE1):s=PEEK(&FE2)+256*PEEK(&FE3)
120 IF n>1 THEN PRINT"Song (1-";MID$(STR$(n),2);", Return for";s;")";:INPUT s$:IF s$<>"" THEN s=VAL(s$)
130 PRINT"Each SID voice can be:"
140 PRINT" L lazy - an AY tone or noise channel"
150 PRINT" S soft - its wave made by DMA, 7812Hz"
160 m=0:FOR v=1 TO 3:PRINT"Voice";v;"(L/S)? ";
170 a$=UPPER$(INKEY$):IF a$<>"L" AND a$<>"S" THEN 170
180 PRINT a$:IF a$="S" THEN m=m+2^(v-1)
190 NEXT
200 PRINT"Playing - reset to stop":PRINT"(RUN""PLAY plays TUNE.BIN again)"
210 n$="CPCSID.BIN":a=&4000:GOSUB 600:POKE &4003,m:POKE &4004,s:CALL &4000
500 t$="":FOR i=0 TO 31:c=PEEK(a+i):IF c>31 AND c<127 THEN t$=t$+CHR$(c) ELSE i=31
510 NEXT:RETURN
600 ' a file loaded by the firmware (BASIC's LOAD wants 4K free below HIMEM: there isn't)
610 POKE &F60,LEN(n$):FOR i=1 TO LEN(n$):POKE &F60+i,ASC(MID$(n$,i,1)):NEXT:POKE &F6E,a AND 255:POKE &F6F,INT(a/256)
620 CALL &F00:IF PEEK(&F5F)<>0 THEN PRINT n$;" did not load":END
630 RETURN
800 DATA 3E,1,32,5F,F,21,61,F,3A,60,F,47,11,0,C0,CD,77,BC,D0,2A,6E,F,CD,83,BC,CD,7A,BC,AF,32,5F,F,C9
900 PRINT"CPC SID needs memory up to &9FFF:":PRINT"too many ROMs?":END
