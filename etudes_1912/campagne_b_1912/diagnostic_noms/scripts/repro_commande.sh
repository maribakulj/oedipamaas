#!/usr/bin/env bash
# Reproduit un défaut par la COMMANDE du moteur (noyau 0.4, K historique) : texte, langue, motif de notation à relever.
#   repro_commande.sh BASE LANGUE "TEXTE" 'REGEX_NOTATION'
# Sortie : une ligne par code dont la notation correspond : notation, statut de compilation, statut de satisfaction, exploitabilité, hypothèses.
set -euo pipefail
export LC_ALL=C.UTF-8 OEDIPAMAAS_UDPIPE=${OEDIPAMAAS_UDPIPE:-/home/user/donnees/udpipe-src/src/udpipe} OEDIPAMAAS_MODELES=${OEDIPAMAAS_MODELES:-/home/user/donnees/udpipe-modeles}
DEPOT=${OEDIPAMAAS_DEPOT:-/home/user/oedipamaas}
cd "$DEPOT"
swipl oedipamaas/socle/commande.pl --base "$1" --texte "$3" --langue "$2" 2>/dev/null \
 | jq -r --arg re "$4" '.codes[] | select(.notation | test($re)) | [.notation, .compilation.statut, .satisfaction.statut, .exploitabilite.raison, ([.hypotheses[].contenu] | join(" ; "))] | @tsv'
