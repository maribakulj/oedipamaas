# Contrôle de licence v2 (1612) : résumé pour campagnes/

Source : contrôle de licence v2 (RESUME_V2.md), recopié sans la section d'exemples de textes ni les extraits de textes.


Index Iconclass : 13 fichiers de libellés (txt/fr : 6, txt/en : 7) de /home/user/donnees/iconclass-data/txt/, lus en entier, séparateur « | » ; `ressources/iconclass/txt/` est une copie identique (SHA-256 comparés). Empreintes et tailles : ico_info.txt. Index : 12-grammes SHA-1 (8 octets).

## Comptes par corpus (fichiers touchés, sur 12 140 lignes ; 28 archives non mesurées directement)
- joconde : brut 1, hors Iconclass 1 ; textes sources distincts brut 4, hors 4
- rkd : brut 261, hors 2 ; textes brut 7 552, hors 60
- wikidata : brut 165, hors 2 ; textes brut 2 979, hors 16
- chicago : brut 0, hors 0
- cleveland : brut 0, hors 0
- union : brut 262 fichiers, hors 3 fichiers

Lecture : la soustraction des libellés Iconclass retire presque tout le recouvrement RKD et Wikidata (261 -> 2, 165 -> 2). Ce constat ne dit pas la licence des contenus restants, qui reste à juger.

## Classes (CLASSES_V2.tsv), priorité a > b > c > d
- a (extraits de K : donnees_extraites_k/, rel_lex.pl, sens.pl, aln_*.pl) : 3
- b (autres avec marqueurs DBnary/WOLF/AAT) : 444
- c (suites hors Iconclass, hors a et b) : 0 (les 3 fichiers hors Iconclass sont classés b)
- d (le reste) : 11 665
- archives (non classées) : 28
Total : 12 140 lignes.

## Échantillon (ECHANTILLON_V2.tsv)
Population : 92 couples (fichier, corpus, suite) hors Iconclass ; tirage : 20, graine 20261216.
- grep -F exact dans la notice : 14 / 20 ; grep -P tolérant aux séparateurs non alphanumériques : 20 / 20 ; grep -F dans le fichier : 20 / 20.
- Les 6 écarts stricts : les 3 cas examinés montrent une ponctuation (virgules, points-virgules) différente entre le fichier et le corpus, les mots restant identiques. Les 3 autres cas n'ont pas été examinés à la main.

## Anomalie corrigée
Une première exécution de la V2 a produit une erreur mémoire ; la version finale (mesurer_v2.py, relancée) est celle dont les résultats sont cités. La colonne hors_union de la première exécution était fausse ; corrigée dans la relance.

## Reclassification appliquée à campagnes/

Décision de l'orchestrateur, après revue de licence (non décision de la propriétaire) : EXCLUSIONS.tsv, MANIFESTE.tsv et SHA256SUMS, classés b par le contrôle v2, sont reclassés d et restent dans la branche. Raison : leurs occurrences de DBnary, WOLF ou AAT (recompte sensible à la casse insensible : EXCLUSIONS.tsv 18 lignes, MANIFESTE.tsv 11, SHA256SUMS 11) sont des noms de fichiers et des empreintes SHA-256, aucune donnée de ressource.

## Application au contenu de campagnes/

- Fichiers de classe a ou b retirés de la branche : 375 fichiers clairs (dont 19 .gz classés b par leur contenu décompressé) et 69 membres d'archive (dans 28 archives reconstruites) ; détail dans EXCLUSIONS.tsv, copies sous /home/user/donnees/campagnes_retenues_1612/.
- Les 28 archives tar.xz restent dans la branche, reconstruites sans leurs membres a ou b.

## Revue de l'orchestrateur avant publication (16/12)

Le contrôle mécanique ne cherchait ni les textes d'articles ni les adresses électroniques. La revue a trouvé 9 textes
intégraux d'articles scientifiques tiers (`etudes/selection_contextuelle_1412/src/*.txt`, sources de l'étude de
sélection contextuelle ; 3 autres de ce dossier étaient déjà retenus en classe b). Ils sont retirés de la branche,
conservés hors branche, et déclarés dans `EXCLUSIONS.tsv`. Les 8 adresses électroniques repérées étaient toutes dans
ces textes. Recherche complémentaire (noms en `auteurAAAA.txt`, marqueurs « Proceedings of the », « Association for
Computational Linguistics », « arXiv: », lignes « Abstract ») : aucun autre fichier.
