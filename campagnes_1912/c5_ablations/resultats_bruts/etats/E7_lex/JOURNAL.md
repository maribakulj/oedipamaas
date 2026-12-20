# A-lex sur E7 : journal (campagne c5 du 19/12 ; spécification : CAMPAGNE_C5_1912.md, § 3 ; PR #50)

Rôle : python-engineer (Sonnet). Aucun commit ni push. `/home/user/wt/PR50` : worktree détaché sur `origin/claude/b-prototypes-o123` (3dfd71e), `git status` vide avant et après ; aucun fichier de la PR n'est modifié.
Langage : voir l'en-tête de `scripts/filtre_a_lex.py` (outillage de mesure en Python ; le classement est l'outil Prolog de la PR ; les clés de mot viennent de `E7_pref/scripts/rangs_des_appuis.pl`).

## L'outil s'applique au K de E7 sans modification
1. Synsets nominaux de K : commande du manifeste de la PR sur `E7/k/k.pl` (grep, sans chargement) -> `sorties/entrees/synsets_nominaux_k0.txt` : 26 521 synsets.
2. `lancer_classement.sh` : `swipl --stack-limit=3g outils/k/classer_alignements.pl --k etats/E7/k --sortie etats/E7_lex/sorties --date 2026-12-20` (cwd PR50, `ulimit -v 7300000`) : **50 s, code 0**. Les intermédiaires de K sont conformes à l'empreinte du manifeste (contrôle de l'outil).
   82 000 appuis, 74 013 couples (O3-A-R1 : 74 013 retenus ; `comptes.tsv`, `MANIFESTE.json`). Seuils : `outils/k/seuils_o3a_0_1.pl` de la PR (n2 >= 2). WordNet 3.0 et WOLF aux défauts de l'outil (`/home/user/donnees/WordNet-3.0/dict`, `ressources/omw/omw-1.4/fra`).
3. `filtre_a_lex.py appuis` (6 702 appuis lexicaux français distincts des preuves de E7), `rangs_des_appuis.pl` (clés de recherche de chaque mot), `filtre_a_lex.py filtre` -> `filtre_a_lex.jsonl` (70 532 couples fr de E7), `filtre_a_lex.comptes.json`.
4. Tests : `python3 -m pytest -q tests/` : 3 passés (petit cas construit à la main ; couverture exacte des couples fr de E7).

## Lectures (consignées ; chacune a son champ)
- Un appui de preuve = le couple (clé du mot, synset du sens témoin) du classement ; « deux signaux indépendants » = `couple_corrobore` de O3-A-R1 (= un appui `corrobore` : S2 et (S1 ou S7)). S1+S7 sans S2 = `incertain / deux_signaux_non_independants` : non indépendant, comme dans la PR. O3-A+ est noté à part.
- Les appuis non nominaux (verbes 3 276, relations 1 013, adjectifs 177 occurrences d'appui) et 13 appuis nominaux repliés `mot(…)` sont HORS du périmètre du classement (nominal) : jamais corroborés. Champ `a_lex` : ils font échouer la preuve ; `a_lex_nominaux_seuls` : variante qui les ignore.
- `a_lex` est `null` quand aucune preuve ne satisfait la condition et que l'une n'a aucun appui lexical français (vacuité non tranchée ; 163 couples S1) ; `a_lex_avec_vacuite` : lecture où elle est vraie. À confirmer.
- Aucun appui nominal n'est « absent du classement » (K0 couvre tous les couples).
