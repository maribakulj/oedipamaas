#!/usr/bin/env bash
# Construction de /home/user/donnees/base_main_1912 depuis main (docs/INSTALLATION.md + outils/ci/construire_base_ci.sh), ressources intégrales.
set -euo pipefail
export LC_ALL=C.UTF-8 LANG=C.UTF-8
B=/home/user/donnees/base_main_1912
R=/home/user/brouillons/prolog-engineer_diagnostic_noms_b/ressources_src
export PYTHONPATH=/home/user/brouillons/prolog-engineer_diagnostic_noms_b/pylib:/home/user/oedipamaas
export OEDIPAMAAS_UDPIPE=/home/user/donnees/udpipe-src/src/udpipe OEDIPAMAAS_MODELES=/home/user/donnees/udpipe-modeles
cd /home/user/oedipamaas
t() { echo "== $(date -u +%T) $*"; }
t iconclass;  python3 -m oedipamaas.socle.compiler_iconclass /home/user/donnees/iconclass-data $B
t wordnet;    python3 -m oedipamaas.socle.compiler_wordnet /home/user/donnees/prolog /home/user/donnees/WordNet-3.0/dict $B
t ressources; python3 -m oedipamaas.socle.compiler_ressources $R $B
t qcompile;   (cd $B && swipl -g "qcompile('iconclass.pl'), qcompile('wordnet.pl'), qcompile('ressources.pl')" -t halt)
t indexes;    python3 -m oedipamaas.socle.construire_base $B
t chaine;     swipl outils/base/reconstruire_chaine.pl $B --tout --udpipe --sans-registre
t controle;   swipl outils/base/reconstruire_chaine.pl $B --controle
t fin
