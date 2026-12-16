#!/bin/bash
# Lance UNE passe de mesure (un seul chargement du K Iconclass, sous ulimit -v 7300000 et --stack-limit=3g), un processus lourd à la fois.
#   usage : lancer_mesure.sh NOM MODE POLITIQUE REGLAGE        MODE : paires | codage ; REGLAGE : complet | production
#   sortie : brut/NOM/ (paires.jsonl ou codage.jsonl, alternatives.jsonl, passe.json) ; brut/NOM.ressources.json, NOM.out, NOM.err
# Même environnement que la mesure c5 (mesure_noyau04_6f09031/scripts/lancer_codage.sh) : LANG=C.UTF-8, garde-fou de mur de 300 s par texte.
O=/home/user/donnees/bancs_phase1/v3/mesure_preference_c5f8ca7
D=$O/scripts
N=$1; MODE=$2; PREF=$3; REG=$4
export LANG=C.UTF-8 LC_ALL=C.UTF-8
export OEDIPAMAAS_DELAI=300
ulimit -v 7300000
cd /home/user/oedipamaas-pref-wt
if [ "$MODE" = paires ]; then ENTREE=$O/entree_paires_c5.json; else ENTREE=/home/user/donnees/vertical/textes.json; fi
mkdir -p $O/brut
echo "debut $(date -u +%FT%TZ) charge: $(cat /proc/loadavg)" > $O/brut/$N.out
python3 -I $D/chrono.py $O/brut/$N.ressources.json -- swipl --stack-limit=3g $D/mesure_pref.pl $MODE /home/user/donnees/base_pref $ENTREE $O/brut/$N \
  --k /home/user/donnees/k/iconclass_04 --preference $PREF --reglage $REG >> $O/brut/$N.out 2> $O/brut/$N.err
echo "code $? fin $(date -u +%FT%TZ) charge: $(cat /proc/loadavg)" >> $O/brut/$N.out
