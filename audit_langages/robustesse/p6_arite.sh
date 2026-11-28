#!/usr/bin/env bash
# Point 6 : arité des lignes lues par lire_k (Python) / lire_k/1 (Prolog). Une ligne d'arité inattendue est-elle rejetée ou ignorée ?
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
M=$ICI/modif.py
mini_echantillon $WORK/e; ECH=$WORK/e
$PY construire $ECH $WORK/base.tsv
cas() { titre "$1 : $2"; controler_deux "$3"; echo "  -- compiler :"; echo "  [Python]"; exec_ $PY compiler "$3" $ECH/wn30_ids.txt $WORK/out.py.pl; echo "  [Prolog]"; exec_ $PL compiler "$3" $ECH/wn30_ids.txt $WORK/out.pl.pl; }
python3 -I $M dropcol $WORK/base.tsv $WORK/a.tsv V vote:00001740-n:entité 7
cas 6a "une ligne V (vote « entité ») avec 6 champs au lieu de 7 (colonne statut retirée). Attendu : rejet explicite" $WORK/a.tsv
python3 -I $M addcol $WORK/base.tsv $WORK/b.tsv V vote:00001740-n:entité
cas 6b "une ligne V avec un champ de trop" $WORK/b.tsv
python3 -I $M dropcol $WORK/base.tsv $WORK/c.tsv E lex:src:wolf:00001930-n:objet 11
cas 6c "une ligne E (objet) avec 10 champs au lieu de 11 : l'entrée disparaît-elle sans bruit ? (le vote qui la cite est conservé)" $WORK/c.tsv
python3 -I $M dropcol $WORK/base.tsv $WORK/d0.tsv E lex:src:wolf:00001930-n:objet 11
python3 -I $M del $WORK/d0.tsv $WORK/d.tsv V vote:00001930-n:objet
cas 6d "idem 6c, et le vote qui la cite est retiré aussi : l'entrée ET son vote disparaissent, plus aucune trace" $WORK/d.tsv
python3 -I $M dropcol $WORK/base.tsv $WORK/e.tsv S src:wolf 6
cas 6e "une ligne S (source WOLF) avec 5 champs : la source disparaît (INV1 attendu sur les entrées WOLF, c'est tout)" $WORK/e.tsv
python3 -I $M add $WORK/base.tsv $WORK/f.tsv "X\tinconnu\tligne"
cas 6f "un code de type inconnu « X »" $WORK/f.tsv
python3 -I $M add $WORK/base.tsv $WORK/g.tsv "E"
cas 6g "une ligne réduite au code « E »" $WORK/g.tsv
python3 -I $M dropcol $WORK/base.tsv $WORK/h.tsv A aln:src:wolf:00001740 10
cas 6h "une ligne A (WOLF, 00001740-n) avec 9 champs : INV7 attendu sur les entrées de ce synset, et signalement de la ligne" $WORK/h.tsv
