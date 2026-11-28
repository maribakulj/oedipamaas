#!/bin/bash
# mesure.sh NOM DELAI_S COMMANDE... : exécute la commande avec garde-fous mémoire/temps,
# écrit resultats/NOM.{out,err,time} (temps réel, CPU, RSS maximal via chrono_proc.py).
set -u
ICI="$(cd "$(dirname "$0")" && pwd)"
NOM="$1"; DELAI="$2"; shift 2
R="${RESULTATS:-$ICI/resultats}"
mkdir -p "$R"
export LC_ALL=C.UTF-8
ulimit -v 12000000
python3 -I "$ICI/chrono_proc.py" "$DELAI" "$R/$NOM.time" "$@" > "$R/$NOM.out" 2> "$R/$NOM.err" < /dev/null
