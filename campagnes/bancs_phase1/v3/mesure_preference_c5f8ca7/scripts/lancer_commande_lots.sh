#!/bin/bash
# La COMMANDE PUBLIQUE aux réglages de production (budget 300 000, délai 30 000 ms, garde dure 65 s : les défauts) sur les 600 documents de docs_production.jsonl,
# en LOTS de 100 documents, ordre ALTERNÉ à l'intérieur de chaque lot : lot 1 R puis H, lot 2 H puis R, lot 3 R puis H, etc. (la dérive de la machine partagée se répartit sur les deux politiques).
# Raison des lots : la commande garde les lignes de sortie de TOUT le lot en mémoire (oedipamaas.pl, lancer/4 : traiter/5 puis ecrire) ; sur 600 documents en un lot,
# les deux passes uniques (brut/commande_R_production.err, commande_H_production.err) ont échoué par « Stack limit (3.0Gb) exceeded » (--stack-limit=3g, ulimit -v 7300000).
#   usage : lancer_commande_lots.sh        sortie : brut/commande_production/{R,H}/lot_K.jsonl, lot_K.manifeste.json, lot_K.out/.err/.ressources.json
O=/home/user/donnees/bancs_phase1/v3/mesure_preference_c5f8ca7
D=$O/scripts
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
cd /home/user/oedipamaas-pref-wt
mkdir -p $O/brut/commande_production/R $O/brut/commande_production/H $O/brut/commande_production/entrees
python3 -I - <<PY
import itertools
ls = [l for l in open("$O/docs_production.jsonl", encoding="utf-8") if l.strip()]
n = 6
for k in range(n):
    open("$O/brut/commande_production/entrees/lot_%d.jsonl" % (k + 1), "w", encoding="utf-8").writelines(ls[k::n])   # répartition tournante : chaque lot mêle fr, en et les genres
PY
for K in 1 2 3 4 5 6; do
  if [ $((K % 2)) = 1 ]; then ORD="R H"; else ORD="H R"; fi
  for P in $ORD; do
    if [ $P = R ]; then POL=rang_traduction_cumule; else POL=historique; fi
    S=$O/brut/commande_production/$P/lot_$K
    echo "debut $(date -u +%FT%TZ) charge: $(cat /proc/loadavg)" > $S.out
    python3 -I $D/chrono.py $S.ressources.json -- swipl --stack-limit=3g oedipamaas/socle/commande.pl --base /home/user/donnees/base_pref \
      --entree $O/brut/commande_production/entrees/lot_$K.jsonl --sortie $S.jsonl --k /home/user/donnees/k/iconclass_04 --preference $POL >> $S.out 2> $S.err
    echo "code $? fin $(date -u +%FT%TZ) charge: $(cat /proc/loadavg)" >> $S.out
  done
done
echo fini > $O/brut/fini_commande_lots
