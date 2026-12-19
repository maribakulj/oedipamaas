#!/bin/bash
# X0-titre, amendement A5 : graphes du chemin du noyau D0 (lire_graphe_d0.pl), pour chaque passage « après »
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
cd /home/user/donnees/etudes/chantier_recits/R5_D0
G=/home/user/scratch/orchestrateur_d0/outil/lire_graphe_d0.pl
C=/home/user/oedipamaas-d0-wt
test "$(git -C $C rev-parse HEAD)" = e0935dc4e0e7d240e3bf29b4d6a402cdbad9be54 || { echo "code inattendu" >&2; exit 1; }
test -z "$(git -C $C status --porcelain)" || { echo "worktree modifié" >&2; exit 1; }
SUR=$(mktemp -d /home/user/scratch/orchestrateur_d0/surcouche.XXXX)
for f in /home/user/donnees/base_mesure_d0/*; do ln -s "$f" "$SUR/$(basename $f)"; done
for d in apres/*/; do
  test -d "$d/entrees" || continue
  mkdir -p "$d/graphes_d0/M0"
  for e in "$d"/entrees/*.jsonl; do
    c=$(basename "$e")
    test -s "$d/graphes_d0/M0/$c" && continue
    echo "$(date -u +%FT%TZ) $d $c"
    env -u OEDIPAMAAS_BASE swipl "$G" "$C" "$SUR" "$e" "$d/graphes_d0/M0/$c" || echo "ECHEC $d $c"
  done
done
echo FIN
