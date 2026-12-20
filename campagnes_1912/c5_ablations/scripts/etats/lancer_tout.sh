#!/bin/bash
# Refait toute la production des états E0 à E7 (campagne c5 du 19/12) : worktrees, textes, scripts adaptés, puis, pour chaque état, la chaîne de la base,
# le K, le rejeu de la phase B et la normalisation (au plus deux états en parallèle : deux fils), puis le contrôle de rejeu, la synthèse et les empreintes.
# Durée mesurée : environ 5 h (4 cœurs). Rien dans /home/user/oedipamaas n'est écrit hors des worktrees /home/user/wt/Ei (git worktree add --detach).
# usage : ./lancer_tout.sh
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
R=/home/user/donnees/campagnes_1912/c5_ablations/etats; S=$R/scripts_communs
SRC=/home/user/donnees/campagnes_1912/sources_1412/bancs_phase1/v3
COMMITS=(6c9eadb 467c586 c6745e4 bdfba75 0a36e4d 9c5aa55 d883734 853b607)
mkdir -p /home/user/wt; cd /home/user/oedipamaas || exit 3
for i in 0 1 2 3 4 5 6 7; do [ -d /home/user/wt/E$i ] || git worktree add --detach /home/user/wt/E$i ${COMMITS[$i]}; done
# 1. les textes : les entrées de la mesure de préférence ; les fiches et leurs notations visées : codage_c5_iconclass_pas1.json de la mesure 6f09031 (branche de données)
git show origin/donnees/banc-graphes:campagnes/bancs_phase1/v3/mesure_noyau04_6f09031/selectivite/codage_c5_iconclass_pas1.json > $R/textes/codage_c5_iconclass_pas1.6f09031.json
python3 -I $S/construire_textes.py $SRC/mesure_preference_c5f8ca7/brut/commande_production/entrees $R/textes/codage_c5_iconclass_pas1.6f09031.json $R/textes/textes.json $R/textes/rapport_textes.json
# 2. les copies adaptées de rejeu_phase_b.pl
python3 -I $S/generer_scripts.py
# 3. deux fils (au plus deux états en parallèle)
$S/fil.sh E0 E2 E4 E6 > $R/logs_fil_A.log 2>&1 &
$S/fil.sh E1 E3 E5 E7 > $R/logs_fil_B.log 2>&1 &
wait
# 4. contrôle de rejeu (§ 4.1), synthèse, empreintes
python3 -I $S/controle_rejeu.py $R/E0 $R/textes/codage_c5_iconclass_pas1.6f09031.json $R
python3 -I $S/synthese.py
(cd $R && python3 -m pytest -q tests/test_normalisation.py > logs_tests.txt 2>&1)
# SHA256SUMS : tout sauf les dossiers base/, k/, graines/ (leurs empreintes sont dans E?/passe.json) et SHA256SUMS lui-même
(cd $R && find . -type f ! -name SHA256SUMS ! -path './*/base/*' ! -path './*/k/*' ! -path './*/graines/*' -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS)
