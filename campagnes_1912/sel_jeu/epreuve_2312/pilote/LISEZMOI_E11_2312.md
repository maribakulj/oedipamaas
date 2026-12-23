# Pilote SEL : candidats sur le K de E11 (exécution du 23/12/2026)

Pilote exploratoire, non figé. L'absence de recoupement entre ces textes et ceux de la qualification n'est pas vérifiée (les empreintes côté qualification n'ont pas été calculées).

## Commandes
1. Code : worktree /home/user/wt/E11, commit db3cf034 (propre), outils/sel/candidats_k.pl, sha256 209deaa376e54827e3b966339219ecf9f7360352238a7e8bd888d480b57d371c. Sortie : code 0.
   `LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl --stack-limit=3g outils/sel/candidats_k.pl $SEL/pilote/etape1_textes/mots_a_interroger.tsv $SEL/pilote/etape2_candidats_E11 --k $E11/k --base $E11/base`
   Sans --alternatives (alternatives.jsonl de l'état absent du pilote ; controle_alternatives non fait).
2. Tirage : `cd $SEL/scripts && python3 -I pilote_tirer.py $SEL/pilote/etape1_textes $SEL/pilote/etape2_candidats_E11 $E11/k $SEL/pilote/etape3_tirage_E11` (sans --test). Sortie : code 0.
3. Comptes : `swipl outils/sel/compter_candidats.pl $SEL/pilote/etape1_textes/occurrences_candidates.tsv <dossier> <sortie.json>` (code 0 pour E7 et E11).

Empreinte du K (E11) : c105c5ea16dfc324404c5289b54f9df4c06e9d80c9a3f92e4c3a7c252d3cc895

## Comptes E7 contre E11
| Mesure | E7 | E11 |
|---|---|---|
| Triplets | 1387 | 1387 |
| Lignes de candidats | 11989 | 11989 |
| Triplets à 0 sens | 255 | 255 |
| Occurrences > 30 candidats, fr | 153 / 695 (22,0 %) | 153 / 695 (22,0 %) |
| Occurrences > 30 candidats, en | 20 / 1244 (1,6 %) | 20 / 1244 (1,6 %) |
| Occurrences > 30 candidats, toutes | 173 / 1939 (8,9 %) | 173 / 1939 (8,9 %) |

candidats_k.tsv et mots_k.tsv sont identiques octet pour octet entre E7 et E11.

## Tirage E11
- fr : 36 tirés sur 389 éligibles, 20 textes. Quotas non atteints : catégorie n (4 manquants) et classe 2-3 (4 manquants).
- en : 40 tirés sur 968 éligibles, 21 textes. Quotas atteints.
- Rien n'a été relâché. Le script n'a pas refusé l'exécution.

## Fichiers
- $SEL/pilote/etape2_candidats_E11/ (MANIFESTE_candidats.json, candidats_k.tsv, mots_k.tsv, comptes_occurrences.json)
- $SEL/pilote/etape3_tirage_E11/ (MANIFESTE.json, rapport_tirage.json, feuilles/, cle/)

## Pilote élargi (exécution du 23/12/2026)

Pilote exploratoire, non figé. L'absence de recoupement entre ces textes et ceux de la qualification n'est pas vérifiée (les empreintes côté qualification n'ont pas été calculées).

Réservoir : `reservoir/reservoir.jsonl`, sha256 990ba93ca69edb7aca44ddeed01ac820c73f10afd3635e7406b07ad170e28802 (égal au `reservoir_sha256` de `pilote/etape1_textes/MANIFESTE.json`).
Code : worktree /home/user/wt/E11, commit db3cf034 (propre). Les résultats ci-dessous ne concernent que le dossier retenu `_50`. Le dossier `_40` est conservé : quotas fr non atteints (38 tirées, n 26/28, classe 2-3 12/14), d'où le passage à 50.

### Commandes
1. Étape 1 : `cd $SEL/scripts && LANG=C.UTF-8 python3 -I pilote_textes.py $SEL/reservoir/reservoir.jsonl $SEL/pilote/etape1_textes_40 40`, puis le même avec `$SEL/pilote/etape1_textes_50 50`. Préfixe stable : les 30 premiers textes de chaque langue sont ceux de `etape1_textes/pilote_textes_ids.tsv` (vérifié pour 40 et 50).
2. Candidats : `cd /home/user/wt/E11 && LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl --stack-limit=3g outils/sel/candidats_k.pl $SEL/pilote/etape1_textes_50/mots_a_interroger.tsv $SEL/pilote/etape2_candidats_E11_50 --k $E11/k --base $E11/base` (code 0 ; 2019 triplets, 16283 candidats). Sans --alternatives.
3. Tirage : `cd $SEL/scripts && python3 -I pilote_tirer.py $SEL/pilote/etape1_textes_50 $SEL/pilote/etape2_candidats_E11_50 $E11/k $SEL/pilote/etape3_tirage_E11_50` (sans --test ; code 0).
4. Comptes : `swipl outils/sel/compter_candidats.pl $SEL/pilote/etape1_textes_50/occurrences_candidates.tsv $SEL/pilote/etape2_candidats_E11_50 $SEL/pilote/etape2_candidats_E11_50/comptes_occurrences.json` (code 0 ; 3187 occurrences).

### Comptes (dossier _50)
- Textes : 100 (50 fr, 50 en) ; occurrences : 3187 (fr 1094, en 2093) ; mots distincts : 2019.
- fr : 1094 occurrences candidates, 616 éligibles, 239 rejetées (moins de 2 sens), 239 rejetées (plus de 30 sens) ; 40 tirées sur 26 textes.
- en : 2093 occurrences candidates, 1648 éligibles, 412 rejetées (moins de 2 sens), 33 rejetées (plus de 30 sens) ; 40 tirées sur 25 textes.

### Quotas
- fr : n 28/28, v 8/8, a 4/4 ; 2-3 14/14, 4-9 13/13, 10+ 13/13. Atteints.
- en : n 28/28, v 8/8, a 4/4 ; 2-3 14/14, 4-9 13/13, 10+ 13/13. Atteints.
- Aucun quota relâché. Dossier `_40` : fr non atteint (rapporté, non retenu).

### Contrôle de réservation
- Source : `campagnes_2012/c5_suivante/p_reel/population.jsonl`, seuls les champs identifiant, source et empreinte normalisée ont été lus (200 lignes). Aucun autre fichier de p_reel/ ouvert.
- Résultat : aucun recoupement pour les 100 textes du dossier `_50` (et pour les 80 textes de `_40`). Par identifiant complet : aucun. Par identifiant natif (partie après le préfixe de source) : aucun. Par empreinte normalisée : aucune. Par sha256 du texte : aucun.
- Le champ `source` (aic, cleveland, joconde) est commun aux deux ensembles : c'est le nom du corpus, non un identifiant de texte ; ce n'est pas un recoupement.

### Fichiers
- `$SEL/pilote/etape1_textes_50/`, `$SEL/pilote/etape2_candidats_E11_50/` (dont comptes_occurrences.json), `$SEL/pilote/etape3_tirage_E11_50/` (dont rapport_tirage.json, feuilles/) ; même structure pour `_40` (sans comptes_occurrences.json).
- sha256 de ces fichiers (hors cle/) : SHA256SUMS_E11_2312.

## Sous-ensemble neuf (51-80), feuilles v2

Pilote exploratoire, non figé. L'absence de recoupement entre ces textes et ceux de la qualification n'est pas vérifiée (les empreintes côté qualification n'ont pas été calculées).

117 textes du réservoir v1 appartiennent à P-réel et sont exclus du jeu principal (PROTOCOLE_SEL.md, ajout du 22/12). Mesure complémentaire du 23/12 : le réservoir v2 contient les 200 textes de P-réel sur 200.

### Décision d'orchestration sur les textes de P-réel
Les textes de P-réel sont réservés : ils ne vont dans aucun pilote ni dans aucun jeu SEL. Un texte réservé a été trouvé au rang 71 en français, `joconde:M0301000187` (identifiant, identifiant natif et empreinte normalisée égaux). Il est retiré et remplacé par le texte suivant du rang (PROTOCOLE_SEL.md, § 3.6), le rang 81 : `joconde:03290035509`. Aucun texte anglais n'est concerné (rangs 51-80 inchangés). Les rangs 1-50 n'ont aucun recoupement.
`etape1_textes_51_80/` est abandonné (NOTE.txt). `etape1_textes_80/` et `etape1_textes_90/` sont des sorties intermédiaires de pilote_textes.py : elles contiennent encore le texte réservé et ne doivent servir à aucun pilote.

### Commandes
Code : worktree /home/user/wt/E11, commit db3cf034 (propre). Scripts : $SEL/scripts (pilote_retirer_reserves.py ; pilote_tirer_v2.py ; pilote_exclure_prefixe.py n'a servi qu'au dossier abandonné). $E11 = /home/user/donnees/campagnes_2012/c5_suivante/etats/E11.
1. Étape 1 : `cd $SEL/scripts && LANG=C.UTF-8 python3 -I pilote_textes.py $SEL/reservoir/reservoir.jsonl $SEL/pilote/etape1_textes_90 90` (les 80 premiers textes de chaque langue sont ceux de `etape1_textes_80`, octet pour octet).
2. Retrait des réservés : `cd $SEL/scripts && LANG=C.UTF-8 python3 -I pilote_retirer_reserves.py $SEL/pilote/etape1_textes_90 $SEL/pilote/etape1_textes_50 /home/user/donnees/campagnes_2012/c5_suivante/p_reel/population.jsonl $SEL/pilote/etape1_textes_51_80_sans_reserves` (code 0). De la population, seuls l'identifiant et l'empreinte normalisée sont gardés.
3. Candidats : `cd /home/user/wt/E11 && LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl --stack-limit=3g outils/sel/candidats_k.pl $SEL/pilote/etape1_textes_51_80_sans_reserves/mots_a_interroger.tsv $SEL/pilote/etape2_candidats_E11_51_80 --k $E11/k --base $E11/base` (code 0).
4. Tirage : `cd $SEL/scripts && python3 -I pilote_tirer_v2.py $SEL/pilote/etape1_textes_51_80_sans_reserves $SEL/pilote/etape2_candidats_E11_51_80 $E11/k $SEL/pilote/etape3_tirage_E11_51_80 --max-candidats 60 --prefixe PIL2` (code 0). Sans --prefixe, la sortie ne diffère que par le préfixe PIL (vérifié).
5. Comptes : `cd /home/user/wt/E11 && swipl outils/sel/compter_candidats.pl $SEL/pilote/etape1_textes_51_80_sans_reserves/occurrences_candidates.tsv $SEL/pilote/etape2_candidats_E11_51_80 $SEL/pilote/etape2_candidats_E11_51_80/comptes_occurrences.json --plafond 60` (code 0).

### Contrôle de réservation
60 textes retenus (30 par langue) : 0 recoupement par identifiant, 0 par identifiant natif, 0 par empreinte normalisée. Témoin : les mêmes critères trouvent 117 textes dans le réservoir v1. Les quasi-doublons des textes de P-réel (inclusion de 5-grammes ≥ 0,5) ne sont pas contrôlés : il faudrait lire leurs textes.

### Comptes
- Textes : 60 (30 fr, 30 en) ; occurrences : 2292 (fr 890, en 1402) ; triplets : 1586 ; lignes de candidats : 13609.
- fr : 661 éligibles (2 à 60 sens) ; 201 à moins de 2 sens (173 à 0, 28 à 1) ; 28 au-delà de 60 (maximum 146). 34 tirées sur 17 textes.
- en : 1122 éligibles ; 280 à moins de 2 sens (166 à 0, 114 à 1) ; 0 au-delà de 60 (maximum 49). 40 tirées sur 22 textes.

### Quotas (40 par langue)
- fr : non atteints, 34 sur 40. n 22/28, v 8/8, a 4/4 ; 2-3 8/14, 4-9 13/13, 10 à 60 13/13. Rien n'a été relâché ni élargi.
- en : atteints, 40 sur 40. n 28/28, v 8/8, a 4/4 ; 2-3 14/14, 4-9 13/13, 10 à 60 13/13.

### Longueur des feuilles (sens par occurrence, ligne M non comptée)
| Feuilles | Occurrences | Sens | Lignes (avec M) | Médiane | Maximum |
|---|---|---|---|---|---|
| fr | 34 | 402 | 436 | 6,5 | 45 |
| en | 40 | 387 | 427 | 6 | 49 |
| ensemble | 74 | 789 | 863 | 6 | 49 |

Pour comparaison, `etape3_tirage_E11_50` (plafond 30) : médiane 6, maximum 29.

### Fichiers
`$SEL/pilote/etape1_textes_51_80_sans_reserves/`, `$SEL/pilote/etape2_candidats_E11_51_80/`, `$SEL/pilote/etape3_tirage_E11_51_80/` (feuilles/, rapport_tirage.json) ; sha256 (hors cle/) dans SHA256SUMS_E11_2312.
