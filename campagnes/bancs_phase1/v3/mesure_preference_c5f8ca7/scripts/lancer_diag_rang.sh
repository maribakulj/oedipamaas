#!/bin/bash
# Rejoue sous rang_traduction_cumule les 250 textes qui portent un lien « meilleur rang à coût égal non retenu » (diag_rang.pl) ; un seul chargement de K.
O=/home/user/donnees/bancs_phase1/v3/mesure_preference_c5f8ca7
export LANG=C.UTF-8 LC_ALL=C.UTF-8 OEDIPAMAAS_DELAI=300
ulimit -v 7300000
cd /home/user/oedipamaas-pref-wt
echo "debut $(date -u +%FT%TZ) charge: $(cat /proc/loadavg)" > $O/brut/diag_rang/diag.out
python3 -I $O/scripts/chrono.py $O/brut/diag_rang/diag.ressources.json -- swipl --stack-limit=3g $O/scripts/diag_rang.pl /home/user/donnees/base_pref /home/user/donnees/vertical/textes.json \
  $O/brut/diag_rang/liste_textes.json $O/brut/diag_rang/diag.jsonl --k /home/user/donnees/k/iconclass_04 >> $O/brut/diag_rang/diag.out 2> $O/brut/diag_rang/diag.err
echo "code $? fin $(date -u +%FT%TZ) charge: $(cat /proc/loadavg)" >> $O/brut/diag_rang/diag.out
