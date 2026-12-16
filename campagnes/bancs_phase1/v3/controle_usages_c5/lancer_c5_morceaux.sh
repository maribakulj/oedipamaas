#!/bin/bash
# les 8 morceaux de 75 textes, l'un après l'autre (un seul chargement de K à la fois) ; un morceau qui échoue est noté, les suivants continuent
S=/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/prolog-engineer_usages
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v $((9*1024*1024))
cd /home/user/oedipamaas-usages-wt
sha256sum /home/user/donnees/k/iconclass_04/k.pl > $S/k_sha.txt
for p in $S/c5p_fr_0?.jsonl $S/c5p_en_0?.jsonl; do
  n=$(basename $p .jsonl)
  swipl --stack-limit=3g oedipamaas/socle/commande.pl --base $S/base --k /home/user/donnees/k/iconclass_04 --entree $p --sortie $S/$n.out.jsonl > $S/$n.stdout 2> $S/$n.stderr
  echo "code $?" >> $S/$n.stdout
done
echo fini > $S/c5_morceaux_fini
