# Chantier B : prototypes O1, O2, O3-A, spécification (16/12)

Auteur : orchestrateur. Cadre : F-16 (O1 et O2 en variante expérimentale ; O3 prioritaire ; comparaison parallèle sur
précision des couples, couverture lexicale, précision du codage libre, omissions ; distinguer « réfuté » et « incertain »),
F-17 (gloses et liens de sens de DBnary : diagnostiques, toujours en ablation), VIII (2) des priorités du 15/12.
Source : `ETUDE_O3_copie.md` (copie de `etudes_1512/o3_alignement_sens/ETUDE_O3.md`, branche de données), § 3 et § 5.A,
qui fait foi sauf là où ce document tranche.

## 1. Ce que l'orchestrateur tranche ici (choix techniques, révisables ; aucun n'est une question O3.Q*)

- **T1. Rien n'entre en production.** Les prototypes produisent des **vues** de mesure (ensembles de couples retenus et
  classes), dans un dossier de données. K, son statut `proposee`, la chaîne de la base et le moteur ne changent pas.
  Les questions O3.Q1 (« démontré »), Q2 (statut K), Q7 (rétention) restent à la propriétaire : la mesure les éclaire.
- **T2. Vocabulaire.** Classes d'appui `corrobore`, `refute`, `incertain(Raison)` ; classes de couple `couple_corrobore`,
  `couple_non_soutenu`, `couple_incertain`. Le mot « démontré » n'apparaît dans aucune sortie.
- **T3. Noms seulement** (le transformateur n'aligne que les noms ; verbes et adjectifs : O7, à part).
- **T4. Pas de signal F-17 dans la voie principale.** S2 se calcule **au niveau de l'entrée** (W(e)). La variante
  **A+** (S2 au niveau du sens par les liens `sens-Ss`, et R-F3) est calculée en ablation et toujours rapportée à côté.
- **T5. Aucune ressource nouvelle** : DBnary français (dump local de K), WordNet 3.0, WOLF, tels que K les lit.

## 2. Les variantes (toutes sur la même population de couples nominaux de K)

| id | définition | retire ? |
|---|---|---|
| K0 | K actuel : tous les couples | non |
| O1 | K0 + classe de preuve par couple : source (D, W, DW), nombre de synsets du pivot **en clé repliée et en casse exacte**, rang WordNet du sens, casse (exacte / repliée seule), nombre de traductions convergentes ; un **ordre** total déterministe des sens d'un lemme (clé : DW < W < D-pivot-exact-monosémique < D-autre ; puis nombre de familles ; puis rang WordNet ; puis offset) | non (ordre seul) |
| O2-r | règle de WOLF, clé repliée (comme au bilan) : un couple D seul n'est retenu que si la clé repliée du pivot n'a qu'un synset nominal | oui (vue) |
| O2-e | idem en casse exacte | oui (vue) |
| O3-A | ETUDE_O3 § 3.3 à 3.6 et § 5.A : N1 (sans retrait d'articles tant que leur fréquence n'est pas mesurée), N2, N3, N4, R-F1, R-F2 ; signaux S1 (monosémie exacte), S2 (entrée), S7 (WOLF) ; `corrobore` = S2 (n2 ≥ 2) + S7, ou S2 + S1 ; sinon `incertain` avec sa raison ; agrégation au couple § 3.6 ; politiques R1, R2, R3 (§ 3.7) | R2, R3 (vues) |
| O3-A+ | O3-A avec S2 au niveau du sens et R-F3 (F-17, ablation) | idem |

Indépendance des familles T (S2) et W (S7) : recalculer le rapport « part des erreurs de A reprises par B / part des
corrects de A repris par B » sur les unités de calibrage de P2b (ETUDE_O3 § 3.4) et le publier ; s'il dépasse 0,5, la
règle `S2 + S7` est rapportée mais marquée « familles non indépendantes ».

## 3. Protocole contre le sur-ajustement (ETUDE_O3 § 4.3)

1. Ce document, le code des règles et le fichier des seuils sont **figés et empreints (SHA-256) avant** tout score sur
   la moitié `evaluation`. O3-A n'a qu'un seuil (n2 ≥ 2), fixé ici.
2. Découpage par lemme : `calibrage` si le premier octet du SHA-256 de la clé de recherche du lemme français est pair,
   sinon `evaluation`. Tous les chiffres sont donnés sur `evaluation`, et sur `calibrage` à part.
3. Aucune référence (P1, P2a, P2b, 152 éléments, X7.1, c5) n'est modifiée d'après une sortie. Les désaccords se
   rapportent.
4. Mesures défavorables conservées.

## 4. Mesures (sur `evaluation`, puis `calibrage`)

M1 précision des couples (part pondérée de faux, P1, par strate, avec intervalle par grappes sur le lemme) ; M1b table
classe × étiquette (P1, P2b) avec bornes de Wilson, en particulier la précision de `refute(casse)` et de
`refute(categorie)` ; M2 couverture lexicale (lemmes du vocabulaire de mesure sans aucun sens retenu, types et
occurrences si disponibles) ; M3 omissions (couples P1 = oui perdus ; E1 = oui perdus sur les 152 éléments) ; M4 effet
sur les appuis réels (152 éléments et appuis X7.1 : E1 ≠ oui écartés / rétrogradés, appuis corrects gardés en tête) ;
pour O1 : précision du premier sens et des deux premiers par lemme (P1), contre l'ordre actuel. M1, M2, M3 se donnent
ensemble, en courbe précision/couverture. M5 (codage libre c5 rejoué) : seconde étape, après la mesure F-27 + F-5 (a)
(un seul chargement de K Iconclass à la fois), sur les variantes retenues par la première.

## 5. Langages

Classement en Prolog (défaut). Évaluation en Python dans `outils/`, justifiée par l'indépendance de l'oracle : le code
qui classe et celui qui mesure sont écrits par deux agents différents, sans partage de code.
