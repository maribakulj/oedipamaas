#!/usr/bin/env bash
# Point 3 : les empreintes. Le pilote vérifie-t-il le sha256 des fichiers lus, ou recopie-t-il celui du manifeste ?
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
M=$ICI/modif.py
SRC=$PILOTE/echantillon/s400
cp -r "$SRC" $WORK/s400; E=$WORK/s400
titre "3.0 base : l'échantillon s400 (copie) et son manifeste"
for f in wolf.tab wonef.xml wn30_ids.txt; do
  decl=$(python3 -I -c "import json,sys;print(json.load(open('$E/MANIFESTE.json'))['sorties_sha256']['$f'])")
  reel=$(sha256sum < $E/$f | cut -d' ' -f1)
  echo "  $f : déclaré(sorties_sha256)=${decl:0:12} réel=${reel:0:12} $([ "$decl" = "$reel" ] && echo identiques || echo DIFFERENTS)"
done
construire_deux $E $WORK/base
titre "3a : on modifie UN octet de wolf.tab (dernière lettre d'un lemme : a -> b) APRÈS le calcul du manifeste"
python3 -I - "$E/wolf.tab" <<'PYX'
import sys
p = sys.argv[1]; b = bytearray(open(p, "rb").read()); i = b.index(b"temp\xc3\xa9rant")      # « tempérant », 1re ligne
b[i + len("tempérant".encode()) - 1] ^= 0x03                                                    # t(0x74) -> w(0x77)
open(p, "wb").write(b)
PYX
decl=$(python3 -I -c "import json;print(json.load(open('$E/MANIFESTE.json'))['sorties_sha256']['wolf.tab'])")
echo "  wolf.tab : déclaré=${decl:0:12} réel=$(sha256sum < $E/wolf.tab | cut -c1-12)  -> le fichier lu n'est plus celui du manifeste"
construire_deux $E $WORK/mod
echo "  lignes S (empreintes) avant / après la modification :"
grep '^S' $WORK/base.py.tsv | cut -f2,5 | cut -c1-30 | sed 's/^/    avant /'; grep '^S' $WORK/mod.py.tsv | cut -f2,5 | cut -c1-30 | sed 's/^/    après /'
echo "  entrée modifiée dans K :"; diff <(cut -f1-3 $WORK/base.py.tsv) <(cut -f1-3 $WORK/mod.py.tsv) | head -6 | sed 's/^/    /'
titre "3b : on modifie un octet de wonef.xml (un lemme) après le manifeste"
cp "$SRC/wolf.tab" $E/wolf.tab
python3 -I - "$E/wonef.xml" <<'PYX'
import sys
p = sys.argv[1]; b = bytearray(open(p, "rb").read()); i = b.index(b"<LITERAL"); j = b.index(b">", i) + 1
b[j] ^= 0x03; open(p, "wb").write(b)
PYX
construire_deux $E $WORK/mod2
echo "  lignes S après :"; grep '^S' $WORK/mod2.py.tsv | cut -f2,5 | cut -c1-30 | sed 's/^/    /'
titre "3c : le contrôle ne recalcule rien : une empreinte quelconque (non hexadécimale, 1 caractère) passe INV1"
python3 -I $M set $WORK/base.py.tsv $WORK/c.tsv S src:wolf sha256 "x"
controler_deux $WORK/c.tsv $E/wn30_ids.txt
titre "3d : empreinte vide -> INV1 (seule contrainte : non vide)"
python3 -I $M set $WORK/base.py.tsv $WORK/d.tsv S src:wolf sha256 ""
controler_deux $WORK/d.tsv $E/wn30_ids.txt | cut -c1-90 | head -8
titre "3e : le pivot lu par controler/compiler (wn30_ids.txt) n'a aucune empreinte dans K : un pivot altéré change le verdict sans alerte d'intégrité"
printf '' > $WORK/pivot_vide.txt
echo "  pivot vide : verdict explicite (tous les alignements en INV3) :"
controler_deux $WORK/base.py.tsv $WORK/pivot_vide.txt | grep -E 'Python|Prolog|rc=' 
head -1 $E/wn30_ids.txt > $WORK/pivot_1.txt
echo "  pivot réduit à 1 identifiant (altération silencieuse du pivot, aucune alerte d'intégrité, seulement des INV3) :"
controler_deux $WORK/base.py.tsv $WORK/pivot_1.txt | grep -E 'Python|Prolog|rc='
titre "3f : source de l'empreinte : le manifeste décrit les fichiers d'ORIGINE (OMW, bz2 WoNeF, dict WordNet), pas les fichiers lus (wolf.tab, wonef.xml extraits)"
python3 -I -c "
import json; m=json.load(open('$SRC/MANIFESTE.json'))['entrees']
print('  S.sha256(WOLF)  =', m['wolf_sha256'][:12], '(fichier d origine ' + m['wolf'].rsplit('/',1)[1] + ')')
"
echo "  sha256 de wolf.tab effectivement lu = $(sha256sum < $SRC/wolf.tab | cut -c1-12)"
