#!/usr/bin/env bash
# Point 2 : INV8 -- exhaustivité du vote (toutes les entrées / familles / couples). Variantes d'un K sain minuscule.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
M=$ICI/modif.py
mini_echantillon $WORK/e; ECH=$WORK/e
$PY construire $ECH $WORK/base.tsv
cas() { titre "$1 : $2"; controler_deux "$3"; }
# 2a : le vote « chose » (WOLF + WoNeF, rang 2) perd la citation de l'entrée WoNeF et se déclare rang 1, famille WOLF
python3 -I $M set $WORK/base.tsv $WORK/a0.tsv V vote:00001740-n:chose rang 1
python3 -I $M set $WORK/a0.tsv $WORK/a1.tsv V vote:00001740-n:chose familles WOLF
python3 -I $M set $WORK/a1.tsv $WORK/a.tsv V vote:00001740-n:chose entrees "lex:src:wolf:00001740-n:chose"
cas 2a "vote « chose » : entrée WoNeF existante et du même couple, mais non citée ; rang 1, familles WOLF. Spec V : « les familles qui le proposent » (toutes) -> attendu INV8" $WORK/a.tsv
# 2b : un vote supprimé (le couple (être, 00001740-n) est proposé par WoNeF mais n'a plus de vote)
python3 -I $M del $WORK/base.tsv $WORK/b.tsv V vote:00001740-n:être
cas 2b "le vote du couple (être, 00001740-n) est supprimé, son entrée WoNeF reste. Spec V : « pour chaque couple proposé par au moins une famille » -> attendu INV8" $WORK/b.tsv
# 2c : tous les votes supprimés
python3 -I $M del $WORK/base.tsv $WORK/c.tsv V ""
cas 2c "aucun vote du tout, 5 entrées" $WORK/c.tsv
# 2d : famille de la source incohérente avec le vote (S.famille change : le vote déclare WOLF)
python3 -I $M set $WORK/base.tsv $WORK/d.tsv S src:wolf famille "AUTRE"
cas 2d "S(src:wolf).famille = AUTRE, votes inchangés : attendu INV8 sur les votes citant une entrée WOLF" $WORK/d.tsv
# 2e : une entrée citée deux fois dans le vote
python3 -I $M set $WORK/base.tsv $WORK/e.tsv V vote:00001740-n:entité entrees "lex:src:wolf:00001740-n:entité,lex:src:wolf:00001740-n:entité"
cas 2e "une entrée citée deux fois dans le même vote" $WORK/e.tsv
# 2f : l'identifiant du vote ne correspond plus à son couple
python3 -I $M set $WORK/base.tsv $WORK/f.tsv V vote:00001740-n:entité id "vote:99999999-n:zzz"
cas 2f "l'id du vote (vote:99999999-n:zzz) ne correspond plus à (entité, 00001740-n)" $WORK/f.tsv
# 2g : vote cité vide de familles, rang 0, aucune entrée
python3 -I $M set $WORK/base.tsv $WORK/g0.tsv V vote:00001740-n:entité entrees ""
python3 -I $M set $WORK/g0.tsv $WORK/g1.tsv V vote:00001740-n:entité rang 0
python3 -I $M set $WORK/g1.tsv $WORK/g.tsv V vote:00001740-n:entité familles ""
cas 2g "vote sans entrée, rang 0, familles vides (cohérent en interne)" $WORK/g.tsv
# 2h : conséquence : la compilation accepte les bases 2a et 2b (rang publié faux / vote absent)
for k in a b; do
  titre "2h : compiler la base 2$k"; echo "  [Python]"; exec_ $PY compiler $WORK/$k.tsv $ECH/wn30_ids.txt $WORK/faits_2$k.py.pl; echo "  [Prolog]"; exec_ $PL compiler $WORK/$k.tsv $ECH/wn30_ids.txt $WORK/faits_2$k.pl.pl; grep -c "^k_vote" $WORK/faits_2$k.py.pl $WORK/faits_2$k.pl.pl; grep "^k_vote" $WORK/faits_2$k.py.pl | sed "s/^/    py: /"
done
