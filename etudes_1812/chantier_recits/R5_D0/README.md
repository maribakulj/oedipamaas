# R5_D0 : mesure X0-titre du lot D0, partie titre (F-37)

Archive publique de la mesure qui accompagne la PR maribakulj/oedipamaas#62. Elle suit les règles de l'archive
`etudes_1812/chantier_recits` : rien de la partie scellée, aucun texte tiers, aucune sortie de moteur contenant des
dérivés de WordNet ou de WOLF, aucun texte d'entrée. Les fichiers exclus sont listés, avec leur sha256, dans
`EXCLUSIONS.tsv`.

## Code du moteur mesuré

- **Avant :** 16e54e63e5e9a9a5ded9e12fd32c8f1044573f44 (main), sur `base_mesure_r3`.
- **Après :** e0935dc4e0e7d240e3bf29b4d6a402cdbad9be54 (`claude/r-d0-titre`), sur `base_mesure_d0`.
- Provenance et sha256 des deux bases : `bases/`. Les index sont identiques ; seules les empreintes de code diffèrent.

## Ce qu'on trouve ici

- **`PROTOCOLE_X0_TITRE.md`** : le protocole, figé avant toute exécution, et ses cinq amendements datés (A1 à A5).
  `EMPREINTES_AVANT_EXECUTION.txt` donne l'empreinte de chaque version.
- **`SPEC_D0_TITRE.md`** : la spécification de D0 (R1 à R7) et ses amendements A1 et A2.
- **`RESULTATS_X0_TITRE.md`** : les verdicts K1 à K6, tous atteints, les incidents et les limites.
  Rapports du comparateur : `comparaison/rapport_x0.md` (final) et `rapport_x0_v1.md` (premier rapport, faussé par une
  regex du comparateur ; voir RESULTATS).
- **Outils :**
  - `outil/r3-1/executer.py` et `outil/r3-1/lire_graphe.pl` : outil d'exécution de R3, version r3-1. Leurs sha256 sont
    ceux inscrits dans chaque `manifeste.json`.
  - `outil/lire_graphe_d0.pl` : la variante de l'amendement A5.
  - `outil/comparer_x0.py`, avec ses tests.
  - Le comparateur appelle `../R3_mesures/comparaison/comparer_etalon.py`, déjà archivé, pour K5.
- **Commandes exactes :** `lancer_*.sh`, avec leurs journaux `lancer_*.log`.
- **Exécutions :** `avant/<passage>/` et `apres/<passage>/` contiennent chacun `manifeste.json` (outil, code, base,
  entrée, réglages effectifs, empreintes) et `resultats_developpement.jsonl` (statut, complétude et interruption par
  document). Les sorties brutes, les graphes et les entrées sont exclus et hachés.
- **Entrées dérivées :** elles contiennent des textes et sont exclues. Pour les reconstruire :
  1. partir de `R3_mesures/entree_developpement.jsonl`, exclue de `R3_mesures` (même règle), sha256 85a693af… ;
  2. lancer `outil/reconstruire_entrees.py` avec `permutation_titres.tsv` (C2-perm, graine 20261218) ou
     `titre_autre_langue.tsv` (C2-langue) ;
  3. vérifier le sha256 obtenu avec `EXCLUSIONS.tsv`. L'égalité octet pour octet a été vérifiée pour les deux fichiers.

## Reproduire

1. Construire `base_mesure_d0` comme indiqué dans `bases/base_mesure_d0_PROVENANCE.md`. Les ressources ne sont pas
   redistribuées.
2. Lancer `lancer_avant.sh`, `lancer_avant_suite.sh`, `lancer_apres.sh`, `lancer_sans_delai.sh` (sa partie « avant »),
   `lancer_sans_delai_apres.sh` et `lancer_graphes_d0.sh`.
3. Lancer `python3 -I outil/comparer_x0.py --racine <chantier_recits> --sortie <dossier>`.

## Statut

Mesure faite par des agents, non validée humainement. Les écarts de reproduction sont publiés et non corrigés :
- les deux exécutions tuées par la limite de temps de l'orchestrateur sont exclues ;
- le script d'origine qui a dérivé les entrées permutées n'a pas été conservé. `outil/reconstruire_entrees.py` et les
  correspondances publiées reproduisent ces entrées à l'octet près, mais ne refont pas le tirage aléatoire.
