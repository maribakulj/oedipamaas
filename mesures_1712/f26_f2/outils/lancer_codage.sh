#!/bin/bash
# usage : lancer_codage.sh NOM [avec_crochet]
# La commande de codage du banc vertical de développement (outils/vertical/coder.pl, comme la passe c5 de mesure_noyau04_6f09031 :
# OEDIPAMAAS_DELAI=300, ulimit -v 9 Go, --stack-limit=3g, K = iconclass_04_aat202612) sur le SEUL sous-échantillon disponible (une fiche
# sur cinq : 40 fiches, 120 textes, depuis la branche de données). Avec le crochet : F-26.
set -u
R=/home/user/donnees/mesures/f26_f2_1712
DEPOT=/home/user/oedipamaas
N=$1; MODE=${2:-sans}
export LANG=C.UTF-8 LC_ALL=C.UTF-8
export OEDIPAMAAS_DELAI=300
ulimit -v $((9*1024*1024))
cd $DEPOT
echo "debut $(date -u +%FT%TZ)" > $R/journaux/duree_$N.txt; T0=$(date +%s)
ARGS=(/home/user/donnees/base $R/donnees_entree/fiches_vertical_1sur5.json $R/brut/codage_$N.json 1 --k /home/user/donnees/k/iconclass_04_aat202612)
if [ "$MODE" = avec_crochet ]; then
  export F26_DEPOT=$DEPOT F26_SORTIE=$R/brut/f26_$N.jsonl F26_COMPTES=$R/brut/f26_comptes_$N.json
  swipl --stack-limit=3g $R/outils/hook_f26.pl outils/vertical/coder.pl "${ARGS[@]}" > $R/journaux/journal_$N.out 2> $R/journaux/journal_$N.err
else
  swipl --stack-limit=3g outils/vertical/coder.pl "${ARGS[@]}" > $R/journaux/journal_$N.out 2> $R/journaux/journal_$N.err
fi
C=$?; echo "code $C" >> $R/journaux/journal_$N.out; echo "fin $(date -u +%FT%TZ) mur_s $(( $(date +%s) - T0 )) code $C" >> $R/journaux/duree_$N.txt
