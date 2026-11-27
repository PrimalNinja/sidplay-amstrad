# tools/alltest.sh - every tune (build/tunes, build/discs) run all soft and all lazy in Caprice32 for 50 s: tempo, interrupts, the SID registers against py65 (tools/tunetest.sh) into build/alltest.txt
# (c) 2026 Cyborg Unicorn Pty Ltd
cd "$(dirname "$0")/.."
rm -f build/alltest.txt
for t in Sanxion:SANXION Ocean_Loader_5:OCEANLD5 Commando:COMMANDO Warhawk:WARHAWK Cybernoid:CYBERNOI Cybernoid_II:CYBERNO2 Task_III:TASK3; do
  for m in 7 0; do sh tools/tunetest.sh ${t%%:*} ${t##*:} $m 2500 | grep frames >> build/alltest.txt; done
done
echo done >> build/alltest.txt
