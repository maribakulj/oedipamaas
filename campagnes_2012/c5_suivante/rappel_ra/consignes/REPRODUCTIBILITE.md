# REPRODUCTIBILITE : rappel_ra (rappel de bout en bout R-A, campagne c5 suivante)

Document d'archive (docs/ARCHIVAGE_CAMPAGNES.md, § 2 et § 3 ; docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.1 et § 11).
Le manifeste `CAMPAGNE.json` de cette archive donne l'empreinte de l'archive publique ; l'archive privée complète est
citée dans `CAMPAGNE.json` (champ `exclus`, recettes) et dans le manifeste d'empreintes privées.

## Identité des états

| état | commit moteur | rôle dans cette archive |
|---|---|---|
| E7 | `853b607a4821d882ad3d7e9085162223fb8c5e98` | état de référence de la chaîne du 19/12 ; requête fermée R-A1 et sorties R-A2 |
| E10 | `d6c41d5d0415c4651eca3cc3ae9e0e42e03a25c8` | tête de `main` au gel (protocole § 2) |

Le manifeste `CAMPAGNE.json` ne porte qu'un commit moteur (`moteur`, rôle moteur) : c'est celui de E10. Le commit de E7 est
donné ici et dans `MANIFESTE_ETATS.json`. Protocole : commit `2615f0197ed943c5ae46cea2dae92e415a19bf3a`.

Les empreintes de K, de la base et des ressources de chaque état, avec les réglages lus par le moteur
(`OEDIPAMAAS_STANZA`, `OEDIPAMAAS_BASE`, `OEDIPAMAAS_UDPIPE`, `OEDIPAMAAS_MODELES`) et la machine, sont dans
`MANIFESTE_ETATS.json`.

## Ce qui est reproductible, et comment

| artefact | statut | comment |
|---|---|---|
| `ra1/ra1.json`, `ra1/ra1_causes_E7.json`, `ra1/ra1_depouillement.out`, `ra1/ra1_causes.out` | restaurable seulement pour les fichiers privés ; les `.out` sont publics | `python3 -I scripts/ra1_depouillement.py ...` puis `scripts/ra1_causes.py` (commandes dans `LISEZMOI.md`) |
| `ra1/requete_fermee/*` | fichiers privés restaurables ; `ressources_E7.json` et journaux publics | `scripts/ra1_lancer_requete_fermee.sh` (requête fermée de E7 sur le banc de développement) |
| `ra2/E7/*`, `ra2/E10/*` | fichiers de sorties privés restaurables ; tableaux et logs publics | `scripts/ra2_lancer.sh`, `scripts/ra2_complement.sh`, `scripts/ra2_causes.py` (commandes dans `LISEZMOI.md`) |
| `ra2/comparaison_E7_E10.json`, `rappel_ra.json`, `RAPPEL_RA.md` | reproductible à partir des sorties, avec les scripts | `scripts/ra2_causes.py --comparer`, `scripts/assembler_rapport.py` |
| `MANIFESTE_ETATS.json` | reproductible à partir des bases (empreintes) | `scripts/manifeste_etats.py` |

## Restaurations seulement

- `etats/E10/base/` : 32 fichiers, dont 22 liens symboliques vers `/home/user/donnees/base/` (et `base_1512/` pour
  `ressources.*`, `manifeste-ressources.json`, `defauts_ressource.pl`). Ces liens ne sont pas archivés : leurs cibles
  sont K (WordNet, Iconclass, DBnary, WOLF, AAT compilés). Leurs empreintes et cibles sont dans
  `EMPREINTES_PRIVEES_resultats_bruts.tsv` (contenu de la cible, lu au moment de l'archivage) et dans `MANIFESTE_ETATS.json`.
  La ressource est régénérée depuis K (recette de la déclaration `ressource('K', ...)`).
- L'environnement Stanza (venv `/home/user/scratch/rappel-ra/venv_stanza`) et le modèle Stanza (`/home/user/donnees/stanza`)
  ne sont pas archivés (décrits dans `LISEZMOI.md`).
- `scripts/bin/swipl` : enveloppe qui appelle `/usr/bin/swipl --stack-limit=3g` ; le binaire n'est pas archivé.

## Tests

- `cd scripts && python3 -m pytest -q tests/` (LISEZMOI.md : 5 tests, dans `scripts/tests/test_causes_lire_index.py`), sur la copie restaurée.

## Limites connues

- Le délai de mur, le budget et les variables `OEDIPAMAAS_INFERENCES` et `OEDIPAMAAS_TEMPS` ne sont pas consignés ici
  (valeurs par défaut de `mesurer_moteur.pl` et `complement.pl`, comme dit dans `MANIFESTE_ETATS.json`).
- Les requêtes fermées de R-A1 et les sorties R-A2 ne sont pas publiques : leur rejeu exige la base de E7 et de E10.
