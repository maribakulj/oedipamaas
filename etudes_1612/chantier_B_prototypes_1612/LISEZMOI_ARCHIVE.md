# Archive publique : chantier_B_prototypes_1612

## Contenu
Racine `chantier_B_prototypes_1612/` copiée depuis `etudes/chantier_B_prototypes_1612/` (sans modification) :
- `ETUDE_O3_copie.md`, `SPEC_PROTOTYPES.md`, `evaluation/` (les 16 fichiers copiés sont 7 json, 5 md, 4 tsv) ;
- `sorties/` : seuls `comptes.tsv`, `comptes_classes.tsv` et les `MANIFESTE.json` (courant et `anciennes_2026-12-16_avant_corrections/`) sont copiés.

## Règles appliquées
- Classe a : aucun fichier présent.
- Classe b : `sorties/appuis.tsv`, `sorties/couples.tsv`, leurs copies `anciennes_2026-12-16_avant_corrections/`, et
  `sorties/entrees/synsets_nominaux_k0.txt` exclus (identifiants de synsets WordNet `wn30:…`, liens DBnary).
  Les `MANIFESTE.json` ne contiennent que des noms de fichiers : copiés (exception nom de fichier).
- Sorties de moteur portant des sens : exclues (les sorties ci-dessus ; les comptes, sans identifiant de sens, sont copiés).
- Mention « DBnary » ou « OMW » sans identifiant dans `ETUDE_O3_copie.md` et `SPEC_PROTOTYPES.md` : copié, signalé.
- Adresses électroniques : aucune. Textes tiers : aucun marqueur trouvé.
- Liens symboliques : aucun.

## Comptes
- Copiés : 16 fichiers, 827 656 octets (≈ 0,8 Mo).
- Exclus : 5 fichiers de classe b, 164 441 818 octets (≈ 157 Mio).

## Contrôle
`SHA256SUMS.txt` couvre les 16 fichiers copiés ; `sha256sum -c` exécuté dans ce dossier : tous OK.
Liste des exclusions : `EXCLUSIONS.tsv` (chemin, sha256, classe, motif).

## Ajout de l'orchestrateur (19/12)

`ETUDE_O3_copie.md` est retenu hors de la branche, comme le dit `EXCLUSIONS.tsv`, parce qu'il mentionne une partition scellée. L'étude O3 elle-même est déjà archivée sous `etudes_1512/o3_alignement_sens/`.
