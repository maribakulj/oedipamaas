#!/bin/bash
# Prépare etats/Ei/base : des liens vers les fichiers communs, puis la chaîne (libelles_lus, definitions_index, requetes_index) refaite
# par le CODE de l'état, en réemployant les analyses de base_1512/libelles_lus.pl (aucun texte nouveau ne doit être analysé : Stanza absent).
# usage : preparer_base.sh Ei     (E0 ... E7)
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
E=$1; RACINE=/home/user/donnees/campagnes_1912/c5_ablations/etats; WT=/home/user/wt/$E; B=$RACINE/$E/base
mkdir -p $B $RACINE/$E/logs; cd $WT || exit 3
for f in iconclass.pl iconclass.qlf wordnet.pl wordnet.qlf manifeste-iconclass.json manifeste-wordnet.json \
         lexique_index.pl lexique_index.qlf propres_index.pl propres_index.qlf cles_index.pl cles_index.qlf \
         alternatives_index.pl alternatives_index.qlf gabarits_index.pl gabarits_index.qlf cadres_index.pl cadres_index.qlf; do
  ln -sfn /home/user/donnees/base/$f $B/$f
done
for f in ressources.pl ressources.qlf manifeste-ressources.json; do ln -sfn /home/user/donnees/base_1512/$f $B/$f; done
# defauts_ressource.pl : celui de base_1512, pour les états dont le code le lit (E3 et suivants : #42, C14)
case $E in E0|E1|E2) ;; *) ln -sfn /home/user/donnees/base_1512/defauts_ressource.pl $B/defauts_ressource.pl ;; esac
ulimit -v 12000000
t0=$(date +%s)
OEDIPAMAAS_BASE=$B swipl outils/base/reconstruire_chaine.pl $B --tout --analyses=/home/user/donnees/base_1512/libelles_lus.pl \
   > $RACINE/$E/logs/chaine.out 2> $RACINE/$E/logs/chaine.err
code=$?
echo "reconstruire_chaine code=$code duree=$(( $(date +%s) - t0 ))s" > $RACINE/$E/logs/chaine.code
exit $code
