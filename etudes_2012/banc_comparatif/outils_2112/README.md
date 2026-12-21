# Archives publiques du banc comparatif (codage libre) : lots 1, 3, 3b et 4

Dossier : `etudes_2012/banc_comparatif/outils_2112/`. Source : `banc_comparatif/` du conteneur de données du 20 et 21/12/2026
(archive privée complète `banc_comparatif_prive.tar.xz`, conservée hors de cette branche par la propriétaire du projet).

Contenu : 241 fichiers, 168 Mo. Chaque fichier publié est une copie octet à octet de la source (somme SHA-256 vérifiée à la
copie). `SHA256SUMS` donne les sommes des fichiers publiés, chemins relatifs à ce dossier ; contrôle : `sha256sum -c SHA256SUMS`
depuis ce dossier. `EXCLUSIONS.tsv` liste les 113 fichiers non publiés, avec leur somme, leur taille, leur motif et leur recette.

Statut : données de mesure et journaux. Rien ici n'est une certification ni une conclusion du banc : les rapports et les
journaux portent leurs propres limites (voir `lot3/rapport.md` dans l'archive privée et les journaux des lots).

## Ce qui est publié

- Lot 1 : sorties L0, L1a, L1b (`*.jsonl`) et leurs `*.textes.jsonl` ; `MANIFESTE.json`, `rapport.md`, `univers_tout.txt`.
- Lot 3 : sorties O (`O*.jsonl`, `O*.resume.json`, `O*.textes.jsonl`, `O.hors_univers.jsonl`) ; univers K (`univers_k*.txt`,
  `univers_k.comptes.json`) ; comparaisons E7 et de déterminisme ; vérifications croisées ; `MANIFESTE.json` ; sorties brutes de
  codage (`brut_300/`, `brut_3600/`, `brut_determinisme/`, sauf le fichier exclu ci-dessous).
- Lot 3b : `JOURNAL.md`, `commandes.log`, `SHA256SUMS` ; résumés (`rapport.json`, `tableau.md`), paramètres, journaux
  d'exécution et manifestes par exécution (`s.manifeste.json`, `s.mesures_etapes.jsonl`, temps, sorties standard) ; sorties des variantes.
- Lot 4 : répartition (`lot4/essai_e7/repartition.json`).
- `FORMAT_SORTIE.md`.

## Contrôles faits avant publication

- Texte de notice : chaque fichier publié a été contrôlé par recherche de séquences de 8 mots communes avec les 400 textes
  de `textes_c5.json`, et de leurs préfixes de 40 caractères, sous leur forme brute et sous leur forme JSON échappée.
  Résultat : aucune occurrence dans les fichiers publiés. Ce contrôle est mécanique ; il ne couvre pas une reprise plus courte.
- Mots : les champs `mots_apparies` des sorties contiennent des mots isolés des descriptions, jamais de suite de 8 mots.
- Nom de modèle : trois fichiers contenant un nom de modèle ont été exclus (voir ci-dessous) ; aucun autre fichier publié n'en contient.
- Les notations (Iconclass, CC0) et les scores sont publiés tels quels ; les licences des ressources tierces restent celles de `NOTICES.md`.

## Exclusions (détail dans `EXCLUSIONS.tsv`)

| motif | nombre | ce qui est exclu |
|---|---|---|
| texte de notice | 2 | `textes/textes_c5.json`, `textes/textes_exclus_E7_300s.json` |
| entrée contenant les textes | 27 | fichiers `entree*.jsonl` des lots 3b (entrées de mesure) |
| sortie par description | 26 | `s.jsonl` des lots 3b (contenu par texte) |
| fichier de plus de 50 Mo | 1 | `lot3/brut_300/alternatives.jsonl` (64,8 Mo) |
| licence non vérifiée | 3 | `lot1/cache_lemmes/*` (lemmes produits par un modèle UDPipe) |
| licence non vérifiée | 9 | `lot3b/mesures_60/base_sans_qlf/*` (base lexicale : WordNet, WOLF, DBnary) |
| nom de modèle dans le fichier | 3 | `lot3/rapport.md`, `lot3/JOURNAL.md`, `lot3b/JOURNAL.md` (arbitrage en attente) |
| hors liste du contrat | 42 | `lot3/scripts/*` (27) et `lot4/essai_e7/*` (15, sauf répartition) |

Le texte intégral de chaque fichier exclu est dans l'archive privée, à son chemin d'origine (sa somme figure dans `EXCLUSIONS.tsv`).

## Recette de régénération

1. Pour chaque fichier publié : copier le fichier de même chemin depuis l'archive privée, puis contrôler `sha256sum -c SHA256SUMS`.
2. Pour chaque fichier exclu : extraire le membre de même chemin, puis contrôler sa somme dans `EXCLUSIONS.tsv`.
3. Les bases compilées et le K du lot 3 ne sont pas dans l'archive privée : leur reconstruction (étapes 2 et 3 du journal du lot 3,
   code du moteur au commit `6aabd9f430137b9a40467e79acc63a7e6149c501`) est décrite dans `RECETTE_BASE_K.md` de l'archive privée.
   Les empreintes attendues figurent dans `lot3/MANIFESTE.json`.

Les sorties publiées ne se régénèrent pas sans les textes de notices, qui ne sont pas publics. Les rapports sont à lire avec leurs journaux.
