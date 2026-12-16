#!/bin/bash
# REPRISE (arrêt du conteneur pendant le lot 17) de lancer_commande_souslots.sh : lots 17 à 21 seulement, un lot déjà terminé (manifeste présent) est sauté.
# Suite de lancer_commande_lots.sh après l'échec du lot 4 (H : « Stack limit (3.0Gb) exceeded » après 700 s, brut/commande_production/H/lot_4.err ; R : voir R/lot_4.err) :
# les lots 4, 5 et 6 (100 documents chacun) sont refaits en SOUS-LOTS de 20 documents, numérotés lot_7 à lot_21 (lot_4 -> 7..11, lot_5 -> 12..16, lot_6 -> 17..21),
# toujours dans les deux politiques, ordre alterné d'un sous-lot à l'autre (impair : R puis H ; pair : H puis R). Les lots 1 à 3 (réussis dans les deux politiques) sont conservés.
O=/home/user/donnees/bancs_phase1/v3/mesure_preference_c5f8ca7
D=$O/scripts
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
cd /home/user/oedipamaas-pref-wt
python3 -I - <<PY
for src, base in ((4, 7), (5, 12), (6, 17)):
    ls = [l for l in open("$O/brut/commande_production/entrees/lot_%d.jsonl" % src, encoding="utf-8") if l.strip()]
    for k in range(5):
        open("$O/brut/commande_production/entrees/lot_%d.jsonl" % (base + k), "w", encoding="utf-8").writelines(ls[k::5])   # tournant : fr et en mêlés
PY
for K in $(seq 17 21); do
  if [ $((K % 2)) = 1 ]; then ORD="R H"; else ORD="H R"; fi
  for P in $ORD; do
    if [ $P = R ]; then POL=rang_traduction_cumule; else POL=historique; fi
    S=$O/brut/commande_production/$P/lot_$K
    [ -e $S.manifeste.json ] && continue   # déjà fait et vérifié (reprise après arrêt du conteneur)
    echo "debut $(date -u +%FT%TZ) charge: $(cat /proc/loadavg)" > $S.out
    python3 -I $D/chrono.py $S.ressources.json -- swipl --stack-limit=3g oedipamaas/socle/commande.pl --base /home/user/donnees/base_pref \
      --entree $O/brut/commande_production/entrees/lot_$K.jsonl --sortie $S.jsonl --k /home/user/donnees/k/iconclass_04 --preference $POL >> $S.out 2> $S.err
    echo "code $? fin $(date -u +%FT%TZ) charge: $(cat /proc/loadavg)" >> $S.out
  done
done
echo fini > $O/brut/fini_commande_lots
