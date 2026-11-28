#!/usr/bin/env bash
# Point 1 : INV7 (et INV3) -- exactitude de la correspondance des versions. Entrées : variantes d'un K sain minuscule.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
M=$ICI/modif.py
mini_echantillon $WORK/e; ECH=$WORK/e
$PY construire $ECH $WORK/base.tsv
cas() { # NOM DESCRIPTION puis fichier K déjà fabriqué
  titre "$1 : $2"; controler_deux "$3"; }
python3 -I $M set $WORK/base.tsv $WORK/a.tsv A aln:src:wolf de_version "OMW 1.5 (fra)"
cas 1a "A(WOLF).de_version = « OMW 1.5 (fra) » (1 caractère de différence avec S.version « OMW 1.4 (fra) »). Attendu spec : INV7 sur les 3 entrées WOLF si « de sa source » inclut la version ; la spec ne le dit pas" $WORK/a.tsv
python3 -I $M set $WORK/base.tsv $WORK/b.tsv A aln:src:wolf de_version "OMW 2.4 (fra)"
cas 1b "A(WOLF).de_version = « OMW 2.4 (fra) » (version majeure seule)" $WORK/b.tsv
python3 -I $M set $WORK/base.tsv $WORK/c.tsv S src:wolf version "OMW 2.4 (fra)"
cas 1c "S(WOLF).version = « OMW 2.4 (fra) » (la source change, les alignements non)" $WORK/c.tsv
python3 -I $M set $WORK/base.tsv $WORK/d.tsv A aln:src:wolf de_ressource "wolf"
cas 1d "A(WOLF).de_ressource = « wolf » (casse) : contrôle de l'égalité exacte du nom de ressource" $WORK/d.tsv
# INV3 : la version du pivot est comparée à la chaîne littérale "3.0"
for v in "3.01" "3.1" "4.0" "3.0 " "3.0 " "3" "3.00"; do
  python3 -I $M set $WORK/base.tsv $WORK/e_.tsv A aln:src:wolf:00001930 vers_version "$v"
  cas 1e "INV3 : A.vers_version = « $v »" $WORK/e_.tsv
done
# la version du pivot dans S n'est comparée à rien
python3 -I $M set $WORK/base.tsv $WORK/f.tsv S src:wn30 version "3.1"
cas 1f "S(src:wn30).version = « 3.1 » alors que tous les alignements visent « 3.0 »" $WORK/f.tsv
# deux versions d'une même ressource : l'alignement de l'une valide les entrées de l'autre
python3 -I $M add $WORK/base.tsv $WORK/g0.tsv "S\tsrc:wonef-p\tWoNeF\t0.1 precision\t$(printf 'f%.0s' {1..64})\tCC-BY-SA\tWoNeF"
python3 -I $M add $WORK/g0.tsv $WORK/g.tsv "E\tlex:src:wonef-p:00001740-n:être\tlexicalisation\têtre\t00001740-n\tsrc:wonef-p\teng-30-00001740-n\talignement_automatique\tx\tnon_attestee\t\tCC-BY-SA"
cas 1g "entrée de la source src:wonef-p (WoNeF 0.1 precision) SANS aucun alignement de cette version ; seul l'alignement de src:wonef-f (autre version de WoNeF) existe pour ce synset. Attendu : INV7 sur l'entrée ajoutée" $WORK/g.tsv
