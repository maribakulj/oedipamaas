# Spécification : outil de tirage des codes de qualification, plan P1 (25/12/2026)

Référence : docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 7.3, alinéa « Plan du jeu indépendant (rectificatif du 24/12) », plan (P1).
Langage : Python, justifié (docs/ARCHITECTURE_LANGAGES.md § 5) : outil statistique de qualification, hors moteur, indépendant
de lui, comme outils/comparaisons/estimation_pool.py. Bibliothèque standard seulement.

Fichier : outils/qualification/tirer_codes_qualification.py

## Entrée
`--codes FICHIER.tsv` : TSV avec en-tête, colonnes obligatoires id_code, id_texte, vue, famille, langue (autres colonnes ignorées
mais recopiées non). id_code unique dans le fichier ; aucune valeur vide. La cellule d'un code est le triplet (vue, famille, langue).
`--n K` : nombre de codes à tirer dans chaque cellule (entier ≥ 1).
`--graine G` : chaîne publiée avant le tirage (obligatoire, non vide).
`--sortie DOSSIER` : dossier à créer (refus s'il existe déjà).
`--commit C` (facultatif) : commit du dépôt, recopié au résumé.

## Plan (P1) : tirage aléatoire simple sans remise, cellule par cellule
Pour chaque cellule c de N_c codes : rang(code) = sha256(G + ":" + id_code) en hexadécimal ; on trie par rang croissant
(égalité impossible en pratique ; si elle survient, refus) et on retient les n_c = min(K, N_c) premiers.
Probabilité d'inclusion de chaque code de c : π = n_c / N_c (exactement 1 si K ≥ N_c). Le résultat ne dépend ni de l'ordre
des lignes, ni de PYTHONHASHSEED, ni de la version de Python. Aucun arrondi, aucune troncature, aucune stratification autre
que la cellule. Aucun tirage par texte.

## Sorties (dans DOSSIER)
- `tirage.tsv` : une ligne par code tiré, triée par (vue, famille, langue, rang) : id_code, id_texte, vue, famille, langue,
  N_cellule, n_cellule, pi (fraction écrite en décimal à 12 chiffres, et `pi_fraction` « n/N »), rang.
- `cellules.tsv` : par cellule : vue, famille, langue, N_cellule, T_cellule (textes distincts), n_cellule, pi, max_M_t.
- `resume.json` : plan "P1", graine, K, sha256 du fichier d'entrée, nombre de lignes, commit, version de Python, date UTC,
  sha256 de tirage.tsv et de cellules.tsv, nombre de cellules, total tiré.
Écrits de façon atomique (fichiers temporaires puis renommage) ; code de sortie 0 en cas de succès.

## Refus (code de sortie 2, message en français, rien n'est écrit)
en-tête incomplet ; valeur vide ; id_code en double ; K < 1 ; graine vide ; dossier de sortie existant ; fichier vide (aucun code).

## Interdits
Ne lit aucun fichier hors de `--codes`. N'importe rien du moteur. Ne s'applique à aucune donnée réelle dans ce chantier.
