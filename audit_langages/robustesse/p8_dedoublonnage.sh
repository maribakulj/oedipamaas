#!/usr/bin/env bash
# Point 8 : déduplication silencieuse. Deux entrées identiques ; deux entrées de même clé (identifiant) et de contenus différents.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
mini_echantillon $WORK/base_e
n=0
nouveau() { n=$((n+1)); D=$WORK/c$n; mkdir -p $D; cp $WORK/base_e/* $D/; ECH=$D; titre "$1 : $2"; }
xml() { printf '<?xml version="1.0"?>\n<WN>\n%b\n</WN>\n' "$1" > $D/wonef.xml; }
suite() {
  construire_deux $D $D/k
  for l in py pl; do [ -f $D/k.$l.tsv ] && { echo "  entrées E de $l :"; grep '^E' $D/k.$l.tsv | cut -f2,7,9 | sed 's/^/    /'; echo "  contrôle du K ($l), par Python puis Prolog :"; controler_deux $D/k.$l.tsv | grep -E '\|' | sed 's/^  //'; }; done
}
nouveau 8a "wolf.tab : deux lignes strictement identiques (même synset, même lemme)"
printf '00001740-n\tfra:lemma\tchose\n00001740-n\tfra:lemma\tchose\n' > $D/wolf.tab; xml ''; suite
nouveau 8b "wolf.tab : même (synset, lemme) à deux endroits du fichier : seule la ligne diffère (localisateur « ligne 1 » / « ligne 3 »)"
printf '00001740-n\tfra:lemma\tchose\n00001740-n\tfra:lemma\tentité\n00001740-n\tfra:lemma\tchose\n' > $D/wolf.tab; xml ''; suite
nouveau 8c "wonef.xml : même lemme deux fois dans un SYNSET avec deux sélecteurs différents (uniq / simsyn) : une information (le sélecteur) est perdue ou dupliquée"
printf '' > $D/wolf.tab; xml '<SYNSET><ID>eng-30-00001740-n</ID><SYNONYM><LITERAL lnote="wonef-uniq(1)">chose</LITERAL><LITERAL lnote="wonef-simsyn(2)">chose</LITERAL></SYNONYM></SYNSET>'; suite
nouveau 8d "wonef.xml : le même <ID> dans deux SYNSET, avec des littéraux différents"
printf '' > $D/wolf.tab; xml '<SYNSET><ID>eng-30-00001740-n</ID><SYNONYM><LITERAL lnote="a">chose</LITERAL></SYNONYM></SYNSET>\n<SYNSET><ID>eng-30-00001740-n</ID><SYNONYM><LITERAL lnote="b">être</LITERAL></SYNONYM></SYNSET>'; suite
nouveau 8e "wonef.xml : deux <ID> distincts (…-b et …-r) qui donnent le même synset OMW « 00001740-r » (alignement : de_id gardé ?)"
printf '' > $D/wolf.tab; xml '<SYNSET><ID>eng-30-00001740-b</ID><SYNONYM><LITERAL lnote="a">chose</LITERAL></SYNONYM></SYNSET>\n<SYNSET><ID>eng-30-00001740-r</ID><SYNONYM><LITERAL lnote="b">être</LITERAL></SYNONYM></SYNSET>'; suite
echo "  alignements (id | de_id) :"; for l in py pl; do grep '^A' $D/k.$l.tsv | cut -f2,5 | sed "s/^/    $l: /"; done
nouveau 8f "(témoin) lemmes ne différant que par la casse : aucune fusion au niveau des entrées, une fusion voulue au niveau du vote"
printf '00001740-n\tfra:lemma\tChose\n00001740-n\tfra:lemma\tchose\n' > $D/wolf.tab; xml ''; construire_deux $D $D/k
grep -E '^(E|V)' $D/k.py.tsv | cut -f1,2,4,6 | sed 's/^/    /'
