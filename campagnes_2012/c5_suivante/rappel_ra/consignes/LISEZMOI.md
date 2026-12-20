# rappel_ra : R-A1 et R-A2 (protocole PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.1)

Rôle : `python-engineer`, délégation rappel-ra-2, 20/12/2026. Lire `RAPPEL_RA.md` (résultats), `rappel_ra.json` (nombres), `MANIFESTE_ETATS.json` (identité des états : commit, `git status` vide,
empreintes de K et de la base fichier par fichier, analyseurs, machine, réglages). Python justifié en tête de chaque script : outil de mesure indépendant du moteur (§ 12 du protocole).
Rien n'est écrit dans le dépôt ni sur une branche ; aucun commit. Rien sous `campagnes_1912/` n'est modifié. Aucune référence scellée, aucun jeu indépendant.
Les worktrees `/home/user/wt/E7` (853b607a) et `/home/user/wt/E10` (d6c41d5d, créé pour cette tâche : `git worktree add --detach /home/user/wt/E10 origin/main`) ont un `git status` vide avant et après.

## Contenu
- `scripts/` : `ra1_depouillement.py`, `ra1_parents.sh`, `ra1_entree_requete_fermee.py`, `ra1_lancer_requete_fermee.sh`, `ra1_causes.py`, `lire_index.py`, `causes.py`, `ra2_lancer.sh`, `ra2_complement.sh`, `ra2_causes.py`,
  `preparer_base.sh`, `manifeste_etats.py`, `assembler_rapport.py`, `bin/swipl`, `tests/` ; `scripts/origine/` : les scripts de la mesure NOYAU 0.4 réemployés **sans modification** (`complement.pl`, `entree_complement.py`, `lancer.sh`, `lancer_complement.sh`, `chrono.py`,
  copiés de `campagnes/bancs_phase1/v3/mesure_noyau04_6f09031/scripts/` de la branche de données).
- `entrees/` : les 216 cas de développement (`cas/`) et `reference_dev_v3_2.json` (SHA-256 `6c7e243d…`, contrôlé), copiés de la branche de données ; `SHA256SUMS_entrees.txt`.
- `ra1/` : `ra1.json` (dépouillement), `requete_fermee/` (entrée, index des requêtes, sortie de la requête fermée, ressources), `ra1_causes_E7.json`, `parents_fr.tsv`.
- `ra2/E7/`, `ra2/E10/` : `resultats_*.json`, `tableaux_*.md`, `complement_*.json`, `causes_*.json`, `brut/` (journaux et ressources : durée, CPU, pic de mémoire) ; `ra2/comparaison_E7_E10.json`.
- `etats/E10/` : base de E10 (liens, plus `libelles_lus.pl`, `definitions_index.pl`, `requetes_index.pl` refaits par le code de E10) et journaux de la chaîne.

## Prérequis de l'environnement (Stanza, pour les définitions du banc seulement)
Stanza n'était pas installé (l'ancien dossier `/home/user/donnees/stanza` a disparu). Installation faite pour cette tâche :
```
python3 -m venv /home/user/scratch/rappel-ra/venv_stanza
/home/user/scratch/rappel-ra/venv_stanza/bin/pip install "stanza==1.10.1" "torch==2.5.1" "numpy<2.3" --index-url https://download.pytorch.org/whl/cpu --extra-index-url https://pypi.org/simple
/home/user/scratch/rappel-ra/venv_stanza/bin/python -c "import stanza; stanza.download('en', model_dir='/home/user/donnees/stanza', processors='tokenize,pos,lemma,depparse')"
```
(torch 2.16, installé d'abord, ne lit pas les modèles : `weights_only` et format ancien.) R-A1 n'a pas besoin de Stanza.

## R-A1 (fiches de P-comp)
```
R=/home/user/donnees/campagnes_2012/c5_suivante/rappel_ra ; cd $R
scripts/ra1_parents.sh $R/ra1                                   # parents canoniques (03_arbre_parents.pl de la campagne du 19/12, inchangé)
python3 -I scripts/ra1_depouillement.py /home/user/donnees/campagnes_1912/c5_ablations/etats ra1/parents_fr.tsv ra1/ra1.json
scripts/ra1_lancer_requete_fermee.sh $R/ra1/requete_fermee       # entrée depuis l'index de E7, copie de complement.pl (chemins de E7), requête fermée : 77 s
python3 -I scripts/ra1_causes.py ra1/ra1.json ra1/requete_fermee/index_E7.json ra1/requete_fermee/requete_fermee_E7.json ra1/ra1_causes_E7.json
```
Rejoué une seconde fois dans ce dossier : `ra1.json`, `requete_fermee_E7.json` et `ra1_causes_E7.json` sont identiques octet pour octet à la première exécution (brouillon).

## R-A2 (banc de développement, requête fermée)
```
R=/home/user/donnees/campagnes_2012/c5_suivante/rappel_ra ; E7=/home/user/donnees/campagnes_1912/c5_ablations/etats/E7
scripts/preparer_base.sh E10 /home/user/wt/E10                    # base de E10 (chaîne refaite par le code de E10 : 965 s, 0 texte à analyser)
scripts/ra2_lancer.sh  E7  /home/user/wt/E7  $E7/base $E7/k          # mesurer_moteur.py --k …/E7/k, comme lancer.sh de 0.4 (ulimit -v 9 Go, --stack-limit=3g) : 337 s
scripts/ra2_lancer.sh  E10 /home/user/wt/E10 $R/etats/E10/base $E7/k  # même K (celui de E7) : 191 s
scripts/ra2_complement.sh E7  /home/user/wt/E7  $E7/base $E7/k          # entree_complement.py puis complement.pl (de 0.4), atomes manquants et éléments d'attribution
scripts/ra2_complement.sh E10 /home/user/wt/E10 $R/etats/E10/base $E7/k
python3 -I scripts/ra2_causes.py E7  ra2/E7/resultats_E7.json   ra2/E7/complement_E7.json   ra2/E7/causes_E7.json
python3 -I scripts/ra2_causes.py E10 ra2/E10/resultats_E10.json ra2/E10/complement_E10.json ra2/E10/causes_E10.json
python3 -I scripts/ra2_causes.py --comparer E7 ra2/E7/causes_E7.json E10 ra2/E10/causes_E10.json ra2/E7/resultats_E7.json ra2/E10/resultats_E10.json ra2/comparaison_E7_E10.json
OEDIPAMAAS_STANZA=/home/user/donnees/stanza python3 -I scripts/manifeste_etats.py MANIFESTE_ETATS.json E7=/home/user/wt/E7=$E7/base=$E7/k E10=/home/user/wt/E10=$R/etats/E10/base=$E7/k
python3 -I scripts/assembler_rapport.py $R                         # rappel_ra.json et RAPPEL_RA.md (nombres lus, jamais saisis)
cd scripts && python3 -m pytest -q tests/                          # 5 tests
```
`ra2_lancer.sh` met `scripts/bin` (swipl --stack-limit=3g) puis le venv de Stanza en tête du PATH, et fixe `OEDIPAMAAS_STANZA` et `OEDIPAMAAS_BASE` (base de l'état).
Réglages non définis : `OEDIPAMAAS_ANALYSEUR` (UDPipe 1 pour les textes, comme 0.4), `OEDIPAMAAS_INFERENCES` (10⁹), `OEDIPAMAAS_TEMPS` (120 s par paire).

## Écarts à la lettre des outils de 0.4, tous consignés
- `complement.pl` : copie par `sed` dont seules deux lignes (chemins absolus du worktree de 0.4, qui n'existe plus) changent ; diff, pour E7 :
```
19c19
< :- asserta(user:file_search_path(socle, '/home/user/oedipamaas-n04-wt/oedipamaas/socle')).
---
> :- asserta(user:file_search_path(socle, '/home/user/wt/E7/oedipamaas/socle')).
24c24
< :- use_module('/home/user/oedipamaas-n04-wt/outils/noyau/choix_k').
---
> :- use_module('/home/user/wt/E7/outils/noyau/choix_k').
```
- `complement.pl` appelle `satisfaction:satisfaire/5` et `assertions:admissible/2` : l'interface est celle de 0.4, elle fonctionne sans modification sur E7 et E10 (statut recalculé = statut de la mesure sur les 1 494 paires, 0 désaccord, pour chacun).
- Le script `analyser.py` de 0.4 (attribution des omissions) n'est pas conservé : `causes.py` applique les règles du protocole (§ 10.3) en reprenant la fonction `cause_atome` de `etude_compilation_ceae221/causes.py`.
  Contrôle : en lecture littérale, les 14 nombres de la première cause de E7 sont ceux du bilan 0.4 (c5).
