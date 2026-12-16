#!/bin/bash
# Lance UNE passe de la COMMANDE PUBLIQUE aux réglages de production (budget 300 000, délai 30 000 ms, garde dure 65 s : les défauts), sur les 600 textes
# de la sélectivité c5 (docs_production.jsonl : un document par texte, genre « description » comme outils/vertical/coder.pl), K iconclass_04.
#   usage : lancer_commande.sh NOM POLITIQUE        sortie : brut/NOM.jsonl, brut/NOM.manifeste.json, NOM.ressources.json, NOM.out, NOM.err
O=/home/user/donnees/bancs_phase1/v3/mesure_preference_c5f8ca7
D=$O/scripts
N=$1; PREF=$2
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
cd /home/user/oedipamaas-pref-wt
mkdir -p $O/brut
echo "debut $(date -u +%FT%TZ) charge: $(cat /proc/loadavg)" > $O/brut/$N.out
python3 -I $D/chrono.py $O/brut/$N.ressources.json -- swipl --stack-limit=3g oedipamaas/socle/commande.pl --base /home/user/donnees/base_pref \
  --entree $O/docs_production.jsonl --sortie $O/brut/$N.jsonl --k /home/user/donnees/k/iconclass_04 --preference $PREF >> $O/brut/$N.out 2> $O/brut/$N.err
echo "code $? fin $(date -u +%FT%TZ) charge: $(cat /proc/loadavg)" >> $O/brut/$N.out
