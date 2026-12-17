#!/bin/bash
# usage : lancer_dev_v3.sh NOM [avec_crochet]   : la commande de mesure des bancs de développement avec K (216 cas, 1494 textes) :
# outils/bancs/mesurer_moteur.pl (la commande de mesurer_moteur.py sans son habillage), K = iconclass_04_aat202612, comme c5 de la
# campagne mesure_noyau04_6f09031 (swipl --stack-limit=3g, ulimit -v 9 Go, LANG=C.UTF-8). Avec le crochet : F-26 (hook_f26.pl).
set -u
R=/home/user/donnees/mesures/f26_f2_1712
DEPOT=/home/user/oedipamaas
N=$1; MODE=${2:-sans}
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v $((9*1024*1024))
cd $DEPOT
T0=$(date +%s); echo "debut $(date -u +%FT%TZ)" > $R/journaux/duree_$N.txt
ARGS=(/home/user/donnees/base $R/donnees_entree/entree_dev_v3.json $R/brut/brut_$N.json --k /home/user/donnees/k/iconclass_04_aat202612)
if [ "$MODE" = avec_crochet ]; then
  export F26_TOUT=1 F26_DEPOT=$DEPOT F26_SORTIE=$R/brut/f26_$N.jsonl F26_COMPTES=$R/brut/f26_comptes_$N.json
  swipl --stack-limit=3g $R/outils/hook_f26.pl outils/bancs/mesurer_moteur.pl "${ARGS[@]}" > $R/journaux/journal_$N.out 2> $R/journaux/journal_$N.err
else
  swipl --stack-limit=3g outils/bancs/mesurer_moteur.pl "${ARGS[@]}" > $R/journaux/journal_$N.out 2> $R/journaux/journal_$N.err
fi
C=$?; echo "code $C" >> $R/journaux/journal_$N.out; echo "fin $(date -u +%FT%TZ) mur_s $(( $(date +%s) - T0 )) code $C" >> $R/journaux/duree_$N.txt
