#!/bin/bash
# Lance le rejeu (phases A, B, C) une fois qu'aucun processus swipl lourd ne tourne (règle : un seul chargement du K Iconclass, ~4,3 Go).
S=/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/python-engineer_hypotheses_kic
OUT=/home/user/donnees/bancs_phase1/v3/etude_hypotheses_kic/rejeu
mkdir -p $OUT
export LANG=C.UTF-8 LC_ALL=C.UTF-8
# attente : aucun swipl de plus de 1 Go de RSS (hors le nôtre)
while true; do
  lourd=$(ps -C swipl -o rss= | awk '$1>1000000{n++} END{print n+0}')
  if [ "$lourd" = "0" ]; then break; fi
  echo "$(date +%T) attente : $lourd processus swipl lourd(s)" >> $S/attente.log
  sleep 120
done
# recontrôle après une pause (un processus qui démarre)
sleep 60
lourd=$(ps -C swipl -o rss= | awk '$1>1000000{n++} END{print n+0}')
if [ "$lourd" != "0" ]; then echo "$(date +%T) reprise de l'attente" >> $S/attente.log; exec "$0"; fi
echo "$(date +%T) lancement" >> $S/attente.log
ulimit -v 7300000
cd /home/user/oedipamaas-mesk-wt
OEDIPAMAAS_DELAI=300 OEDIPAMAAS_ATTENTE_MAX=28800 swipl --stack-limit=3g $S/scripts/rejeu_preuves.pl /home/user/donnees/base /home/user/donnees/vertical/textes.json \
   $S/essai/paires_c5_cond.json $OUT --phases abc --k /home/user/donnees/k/iconclass_04_3dbbbbf > $OUT/rejeu.out 2> $OUT/rejeu.err
echo "code $?" >> $OUT/rejeu.out
echo "$(date +%T) fin" >> $S/attente.log
