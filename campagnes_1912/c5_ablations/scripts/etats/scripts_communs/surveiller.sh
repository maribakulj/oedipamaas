#!/bin/bash
# Relance, au bon pas, les états donnés dont la chaîne n'est pas terminée et qui n'ont plus de processus (après un redémarrage de la machine).
# usage : surveiller.sh E6 E7
R=/home/user/donnees/campagnes_1912/c5_ablations/etats
for e in "$@"; do
  [ -e $R/$e/passe.json ] && [ -e $R/$e/couples.jsonl ] && continue
  pgrep -f "pipeline_etat.sh $e" > /dev/null && continue
  if grep -q "code=0" $R/$e/logs/k.code 2>/dev/null && grep -q "construire.pl code=0" $R/$e/logs/k.code; then d=coder
  elif grep -q "code=0" $R/$e/logs/chaine.code 2>/dev/null; then d=k
  else d=base; fi
  echo "$(date -u +%FT%TZ) relance $e depuis $d" >> $R/$e/logs/relances.log
  nohup $R/scripts_communs/pipeline_etat.sh $e --depuis=$d > /dev/null 2>&1 &
done
