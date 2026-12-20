#!/bin/bash
# Prépare la base d'un état pour R-A2 : des liens vers les fichiers communs, puis la chaîne (libelles_lus, definitions_index, requetes_index)
# refaite par le CODE de l'état, en réemployant les analyses de base_1512/libelles_lus.pl. Même recette que
# campagnes_1912/c5_ablations/etats/scripts_communs/preparer_base.sh (seuls les chemins changent).
# usage : preparer_base.sh NOM WORKTREE      (NOM = E10 ; WORKTREE = /home/user/wt/E10)
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
E=$1; WT=$2; Q=/home/user/donnees/campagnes_2012/c5_suivante/rappel_ra; B=$Q/etats/$E/base
mkdir -p $B $Q/etats/$E/logs; cd $WT || exit 3
for f in iconclass.pl iconclass.qlf wordnet.pl wordnet.qlf manifeste-iconclass.json manifeste-wordnet.json \
         lexique_index.pl lexique_index.qlf propres_index.pl propres_index.qlf cles_index.pl cles_index.qlf \
         alternatives_index.pl alternatives_index.qlf gabarits_index.pl gabarits_index.qlf cadres_index.pl cadres_index.qlf; do
  ln -sfn /home/user/donnees/base/$f $B/$f
done
for f in ressources.pl ressources.qlf manifeste-ressources.json defauts_ressource.pl; do ln -sfn /home/user/donnees/base_1512/$f $B/$f; done
ulimit -v 12000000
t0=$(date +%s)
OEDIPAMAAS_BASE=$B swipl outils/base/reconstruire_chaine.pl $B --tout --analyses=/home/user/donnees/base_1512/libelles_lus.pl \
   > $Q/etats/$E/logs/chaine.out 2> $Q/etats/$E/logs/chaine.err
code=$?
echo "reconstruire_chaine code=$code duree=$(( $(date +%s) - t0 ))s" > $Q/etats/$E/logs/chaine.code
exit $code
