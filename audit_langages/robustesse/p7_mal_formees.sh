#!/usr/bin/env bash
# Point 7 : données mal formées et ensembles vides. Critère (règle du projet « aucun repli silencieux ») : un échec explicite,
# jamais un code 0 avec une sortie vide ou partielle.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
mini_echantillon $WORK/base_e
n=0
nouveau() { n=$((n+1)); D=$WORK/c$n; mkdir -p $D; cp $WORK/base_e/* $D/; ECH=$D; titre "$1 : $2"; }
lancer() { construire_deux $D $D/k; }
nouveau 7a "wolf.tab vide (0 octet)"; : > $D/wolf.tab; lancer
echo "  contenu du K (Python) : $(grep -c '^E' $D/k.py.tsv) E, $(grep -c '^V' $D/k.py.tsv) V, $(grep -c '^S' $D/k.py.tsv) S"
nouveau 7b "wonef.xml vide (0 octet)"; : > $D/wonef.xml; lancer
nouveau 7c "wonef.xml tronqué juste après le 1er <LITERAL> du 1er SYNSET (le 2e littéral « être » et tout le reste sont perdus)"
python3 -I -c "
import sys; b=open('$WORK/base_e/wonef.xml','rb').read(); i=b.index(b'</LITERAL>')+len(b'</LITERAL>'); open('$D/wonef.xml','wb').write(b[:i])"
echo "  fin du fichier : $(tail -c 60 $D/wonef.xml | tr '\n' ' ')"; lancer
echo "  entrées WoNeF dans le K Python : $(grep -c '^E.lex:src:wonef' $D/k.py.tsv 2>/dev/null) ; Prolog : $(grep -c '^E.lex:src:wonef' $D/k.pl.tsv 2>/dev/null) (attendu en entrée complète : 2)"
nouveau 7d "wonef.xml tronqué APRÈS le premier SYNSET complet (fermeture </WN> absente)"; head -n 4 $WORK/base_e/wonef.xml > $D/wonef.xml; echo "  fin du fichier : $(tail -c 50 $D/wonef.xml | tr '\n' ' ')"; lancer
echo "  entrées WoNeF dans le K Python : $(grep -c '^E.lex:src:wonef' $D/k.py.tsv 2>/dev/null) ; Prolog : $(grep -c '^E.lex:src:wonef' $D/k.pl.tsv 2>/dev/null)"
nouveau 7e "wolf.tab : une ligne à 2 colonnes (colonne lemme manquante)"; printf '00001740-n\tfra:lemma\tchose\n00001740-n\tfra:lemma\n' > $D/wolf.tab; lancer
nouveau 7f "wolf.tab : relation autre que fra:lemma"; printf '00001740-n\tfra:def\tchose\n' > $D/wolf.tab; lancer
nouveau 7g "wolf.tab : UTF-8 invalide (octet isolé 0xE9)"; printf '00001740-n\tfra:lemma\tcaf\xe9\n' > $D/wolf.tab; lancer
nouveau 7h "ressource WoNeF sans aucun SYNSET (<WN></WN>) et WOLF sans ligne : aucune entrée du tout"; : > $D/wolf.tab; printf '<?xml version="1.0"?>\n<WN></WN>\n' > $D/wonef.xml; lancer
echo "  K : $(grep -c '^S' $D/k.py.tsv) S, $(grep -c '^A' $D/k.py.tsv) A, $(grep -c '^E' $D/k.py.tsv) E, $(grep -c '^V' $D/k.py.tsv) V"
echo "  -- puis contrôle et compilation de ce K sans entrée :"; controler_deux $D/k.py.tsv; echo "  [Python] compiler"; exec_ $PY compiler $D/k.py.tsv $D/wn30_ids.txt $D/f.py.pl; echo "  [Prolog] compiler"; exec_ $PL compiler $D/k.py.tsv $D/wn30_ids.txt $D/f.pl.pl; echo "  faits k_sens/k_vote produits : $(grep -c '^k_sens\|^k_vote' $D/f.py.pl)"
nouveau 7i "wonef.xml : SYNSET sans <ID>"; printf '<WN><SYNSET><SYNONYM><LITERAL lnote="x">chose</LITERAL></SYNONYM></SYNSET></WN>\n' > $D/wonef.xml; lancer
nouveau 7j "wonef.xml : ID mal formé (eng-30-xx)"; printf '<WN><SYNSET><ID>eng-30-xx</ID><SYNONYM><LITERAL lnote="x">chose</LITERAL></SYNONYM></SYNSET></WN>\n' > $D/wonef.xml; lancer
nouveau 7k "wonef.xml : balise non fermée au milieu (<LITERAL> jamais fermé), bien que le fichier se termine par </WN>"; printf '<WN><SYNSET><ID>eng-30-00001740-n</ID><SYNONYM><LITERAL lnote="x">chose</SYNONYM></SYNSET></WN>\n' > $D/wonef.xml; lancer
echo "  entrées WoNeF dans le K Python : $(grep -c '^E.lex:src:wonef' $D/k.py.tsv 2>/dev/null) ; Prolog : $(grep -c '^E.lex:src:wonef' $D/k.pl.tsv 2>/dev/null)"
nouveau 7l "MANIFESTE.json absent"; rm $D/MANIFESTE.json; lancer
nouveau 7m "MANIFESTE.json sans la clé wolf_sha256"; printf '{"entrees": {"wonef_sha256": "b", "wordnet_sha256_noun_verb_adj_adv_concatenes": "c"}}\n' > $D/MANIFESTE.json; lancer
nouveau 7n "MANIFESTE.json avec wolf_sha256 = chaîne vide"; printf '{"entrees": {"wolf_sha256": "", "wonef_sha256": "b", "wordnet_sha256_noun_verb_adj_adv_concatenes": "c"}}\n' > $D/MANIFESTE.json; lancer
echo "  -- contrôle du K produit (INV1 attendu : empreinte vide) :"; controler_deux $D/k.py.tsv | head -12
nouveau 7o "wolf.tab absent"; rm $D/wolf.tab; lancer
# --- contrôle / compilation sur un K dégradé
nouveau 7p "k.tsv vide (0 octet), pivot normal"; : > $D/vide.tsv
controler_deux $D/vide.tsv; echo "  -- compiler :"; echo "  [Python]"; exec_ $PY compiler $D/vide.tsv $D/wn30_ids.txt $D/f.py.pl; echo "  [Prolog]"; exec_ $PL compiler $D/vide.tsv $D/wn30_ids.txt $D/f.pl.pl
echo "  fichier de faits écrit : Python $(wc -l <$D/f.py.pl) lignes, Prolog $(wc -l <$D/f.pl.pl) lignes (en-tête seul)"
nouveau 7q "k.tsv inexistant"; controler_deux $D/inexistant.tsv
nouveau 7r "pivot vide (wn30_ids.txt de 0 octet) sur un K sain"; $PY construire $D $D/k.tsv; : > $D/wn30_ids.txt; controler_deux $D/k.tsv | cut -c1-100 | head -10
nouveau 7s "pivot inexistant"; $PY construire $D $D/k.tsv; controler_deux $D/k.tsv $D/pivot_absent.txt
# --- encodage : Prolog dépend de la locale pour LIRE (read_file_to_string sans option encoding)
nouveau 7t "Prolog sous LANG=C (le contrat de rejouer.sh impose LANG=C.UTF-8) : un lemme accentué"; 
echo "  [Prolog, LANG=C] construire"; LANG=C LC_ALL=C exec_ $PL construire $D $D/k_c.tsv
echo "  [Prolog, LANG=C.UTF-8] construire"; exec_ $PL construire $D $D/k_u.tsv
echo "  [Python, LANG=C] construire"; LANG=C LC_ALL=C exec_ $PY construire $D $D/k_pc.tsv
cmp -s $D/k_c.tsv $D/k_u.tsv && echo "  K Prolog LANG=C = K Prolog UTF-8" || { echo "  K Prolog LANG=C DIFFERE du K UTF-8 (rc=0, aucune alerte) :"; diff <(cut -f1-4 $D/k_u.tsv) <(cut -f1-4 $D/k_c.tsv) | head -4 | sed 's/^/    /'; }
cmp -s $D/k_pc.tsv $D/k_u.tsv && echo "  K Python LANG=C = K UTF-8" || echo "  K Python LANG=C DIFFERENT"
