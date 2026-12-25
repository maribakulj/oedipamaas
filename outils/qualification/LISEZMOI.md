# outils/qualification

## Tirage des codes, plan (P1) : `tirer_codes_qualification.py`

Tirage aléatoire simple sans remise de K codes dans chaque cellule (vue, famille, langue)
(`docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md`, § 7.3). Chaque code de la cellule a la probabilité d'inclusion
n/N, avec n = min(K, N).

```
python3 outils/qualification/tirer_codes_qualification.py \
    --codes codes.tsv --n K --graine G --sortie DOSSIER [--commit C]
```

- **Entrée :** TSV en UTF-8, avec en-tête ; colonnes obligatoires `id_code`, `id_texte`, `vue`, `famille`, `langue`.
  Les autres colonnes sont ignorées.
- **Graine :** publiée avant le tirage.
- **Sortie :** dossier nouveau, avec `tirage.tsv`, `cellules.tsv` et `resume.json`. La probabilité exacte est
  `pi_fraction` (« n/N ») ; `pi` en est l'écriture décimale à 12 chiffres après la virgule.
- **Refus** (code 2, rien n'est écrit) : en-tête incomplet ou colonne obligatoire répétée, ligne plus longue que
  l'en-tête, valeur vide, `id_code` en double, K < 1, graine vide, dossier de sortie existant, fichier sans aucun code,
  fichier non UTF-8, erreur d'accès aux fichiers (le dossier parent de la sortie doit exister), rangs égaux.

Les données d'entrée et de sortie ne vont jamais dans une branche de code.
