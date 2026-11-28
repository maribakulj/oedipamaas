#!/usr/bin/env bash
# Point 4 : identifiants et séparateurs textuels. Chaque cas : un wolf.tab (ou wonef.xml) minuscule, construire dans les deux
# langages, contrôle du K produit, compilation. Le pivot contient les identifiants 00001740-n et 00001930-n.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
mini_echantillon $WORK/base_e
n=0
# cas NOM DESCRIPTION CONTENU_WOLF(printf) [CONTENU_XML_LITERAUX]
cas() {
  n=$((n+1)); local nom=$1 desc=$2 d=$WORK/c$n
  mkdir -p $d; cp $WORK/base_e/* $d/; ECH=$d
  printf "$3" > $d/wolf.tab
  [ -n "${4:-}" ] && printf '<?xml version="1.0" encoding="UTF-8"?>\n<WN>\n<SYNSET><ID>eng-30-00001740-n</ID><SYNONYM>%b</SYNONYM><POS>n</POS></SYNSET>\n</WN>\n' "$4" > $d/wonef.xml
  titre "$nom : $desc"
  echo "  wolf.tab (octets) : $(head -c 200 $d/wolf.tab | od -An -c | tr -s ' ' | head -3 | tr '\n' ' ')"
  construire_deux $d $d/k
  for l in py pl; do [ -f $d/k.$l.tsv ] && { echo "  -- controler le K du langage $l, par les deux langages"; controler_deux $d/k.$l.tsv $d/wn30_ids.txt | grep -vE '^\s+\[' ; } ; done
  if [ -f $d/k.py.tsv ]; then echo "  -- compiler (K de Python) :"; echo "  [Python]"; exec_ $PY compiler $d/k.py.tsv $d/wn30_ids.txt $d/f.py.pl; echo "  [Prolog]"; exec_ $PL compiler $d/k.py.tsv $d/wn30_ids.txt $d/f.pl.pl
     [ -f $d/f.py.pl ] && [ -f $d/f.pl.pl ] && { swipl $PILOTE/commun/comparer_faits.pl -- $d/f.py.pl $d/f.pl.pl 2>&1 | head -3 | sed 's/^/  comparer_faits : /'; cmp -s $d/f.py.pl $d/f.pl.pl && echo "  faits identiques (octets)" || echo "  faits : octets différents"; }
  fi
}
L='00001740-n\tfra:lemma\t'
cas 4a "TAB dans un lemme WOLF (4 colonnes)"                     "${L}pomme\tde terre\n"
cas 4b "« | » et « ; » dans des lemmes (cas réels : 67 et 33 dans WOLF complet)" "${L}cour|cours\n${L}capitainerie ; capitainerie\n"
cas 4c "« : » dans un lemme (51 cas réels) et espace insécable U+00A0 (« pomme de terre » avec et sans NBSP)" "${L}loi : coup\n${L}pomme\xc2\xa0de terre\n${L}pomme de terre\n"
cas 4d "virgule dans un lemme (forme composée « Dupont, Jean » ; 0 cas dans WOLF/WoNeF complets)" "${L}Dupont, Jean\n"
cas 4e "deux lemmes qui ne diffèrent que par la casse (Chose / chose), même synset" "${L}Chose\n${L}chose\n"
cas 4f "deux lemmes qui ne diffèrent que par la normalisation (NFC « été » / NFD « e+U+0301 té »)" "${L}\xc3\xa9t\xc3\xa9\n${L}e\xcc\x81te\xcc\x81\n"
cas 4g "U+0085 (NEL) dans un lemme : Python str.splitlines() coupe la ligne, Prolog ne coupe qu'à \\\\n" "${L}a\xc2\x85b\n"
cas 4h "U+2028 dans un lemme" "${L}a\xe2\x80\xa8b\n"
cas 4i "fichier en fins de ligne CRLF" "${L}chose\r\n${L}objet\r\n"
cas 4j "guillemet et antislash dans un lemme (échappement à la compilation)" "${L}a\"b\\\\c\n"
cas 4k "ordre de tri : majuscule, minuscule, accent, plan astral (le K canonique doit être identique)" "${L}z\n${L}Z\n${L}é\n${L}É\n${L}\xf0\x9d\x92\x9c\n${L}\xef\xbc\xa1\n"
cas 4l "WoNeF : tabulation dans un LITERAL (le K contient alors une colonne de trop)" "" '<LITERAL lnote="x">a\tb</LITERAL>'
cas 4l2 "WoNeF : retour ligne dans un LITERAL (le K contient alors une ligne cassée)" "" '<LITERAL lnote="x">c\nd</LITERAL>'
cas 4m "WoNeF : virgule dans un LITERAL" "" '<LITERAL lnote="wonef-uniq(1)">Dupont, Jean</LITERAL>'
cas 4n "WoNeF : LITERAL vide <LITERAL lnote=\"x\"></LITERAL> et LITERAL d'espaces" "" '<LITERAL lnote="x"></LITERAL><LITERAL lnote="x">  </LITERAL>'
cas 4n2 "WoNeF : seul un LITERAL d'espaces" "" '<LITERAL lnote="x">  </LITERAL>'
echo; echo "--- K produit par Prolog pour 4n (LITERAL vide + espaces) :"; grep -E '^(E|V)' $WORK/c$((n-1))/k.pl.tsv | cut -c1-120 | cat -A | head
