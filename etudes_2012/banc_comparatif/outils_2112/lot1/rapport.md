# Lot 1 : lignes de base lexicales L0, L1a, L1b sur T-c5

Rapport produit par `outils/comparaisons/lancer_lexicales.py` ; détails et empreintes dans `MANIFESTE.json`.
Le temps d'exécution et les temps par texte ne sont pas reproductibles à l'octet ; tous les autres fichiers le sont.

## Textes

| langue | type | textes |
|---|---|---|
| en | indetermine | 100 |
| fr | indetermine | 100 |
| fr | negatif | 100 |
| fr | positif | 100 |
| total | | 400 |

## Couples émis (texte, notation)

| système | langue | type | textes | couples | textes sans sortie | textes en erreur |
|---|---|---|---|---|---|---|
| L0 | en | indetermine | 100 | 21088 | 0 | 0 |
| L0 | fr | indetermine | 100 | 21810 | 0 | 0 |
| L0 | fr | negatif | 100 | 28021 | 0 | 0 |
| L0 | fr | positif | 100 | 29729 | 0 | 0 |
| L0 | total | | 400 | 100648 | 0 | 0 |
| L1a | en | indetermine | 100 | 19423 | 0 | 0 |
| L1a | fr | indetermine | 100 | 18996 | 0 | 0 |
| L1a | fr | negatif | 100 | 19138 | 0 | 0 |
| L1a | fr | positif | 100 | 19390 | 0 | 0 |
| L1a | total | | 400 | 76947 | 0 | 0 |
| L1b | en | indetermine | 100 | 19867 | 0 | 0 |
| L1b | fr | indetermine | 100 | 19725 | 0 | 0 |
| L1b | fr | negatif | 100 | 19562 | 0 | 0 |
| L1b | fr | positif | 100 | 19710 | 0 | 0 |
| L1b | total | | 400 | 78864 | 0 | 0 |

## Textes sans sortie

- L0 : 0 texte(s)
- L1a : 0 texte(s)
- L1b : 0 texte(s)

## Univers U-tout

22478 notations (`univers_tout.txt`) : celles de notations.txt sans « + » ni « ( ».

Singularités de notations.txt : blocs sans N : 0 ; notations répétées (enfants fusionnés) : 31AA22624.

Règle des ancêtres (L1b) : les parents d'une notation sont toutes les notations qui la listent dans leur champ C de notations.txt ; les ancêtres sont la fermeture transitive (plusieurs parents possibles).

## Libellés, mots-clés et appuis par langue

| mesure | en | fr |
|---|---|---|
| libelles_en_double_dans_les_fichiers | 1 | 4 |
| libelles_langue_univers | 22478 | 22474 |
| libelles_repli_anglais_ancetres | 0 | 0 |
| libelles_repli_anglais_univers | 0 | 4 |
| mots_cles | 44409 | 45357 |
| mots_cles_sans_appui_l0 | 542 | 709 |
| notations_avec_ancetres | 22468 | 22468 |
| notations_avec_plusieurs_parents | 2029 | 2029 |
| notations_sans_appui_l0 | 41 | 52 |
| notations_sans_lemme_de_contenu_a | 113 | 58 |
| notations_sans_mot_cle | 2604 | 2627 |
| sans_libelle_ni_repli_ancetres | 0 | 0 |
| sans_libelle_ni_repli_univers | 0 | 0 |
| univers | 22478 | 22478 |

## Temps (CPU du processus Python, hors lemmatisation du texte)

Temps par texte = lemmes de contenu de la requête + appariement/classement + construction des lignes ; la lemmatisation du texte (UDPipe, un appel par langue) et la préparation des index sont comptées à part.

| système | textes | médiane CPU (ms) | 95e centile CPU (ms) | médiane mur (ms) | 95e centile mur (ms) |
|---|---|---|---|---|---|
| L0 | 400 | 0.407 | 1.178 | 0.407 | 1.179 |
| L1a | 400 | 0.708 | 1.283 | 0.709 | 1.284 |
| L1b | 400 | 1.024 | 3.375 | 1.024 | 3.376 |

Préparation (documents, index L0/L1a/L1b, toutes langues, lemmatisation des chaînes Iconclass comprise quand le cache est absent) : 5.1 s CPU Python, 100.6 s mur.
Lemmatisation des 400 textes par UDPipe : 4.67 s mur, 4.65 s CPU (processus enfants) ; soit 11.6 ms CPU par texte en moyenne.
Durée totale : 108.4 s.

## Cache de lemmatisation Iconclass

Dossier : `/home/user/donnees/banc_comparatif/lot1/cache_lemmes` (en-tête avec empreinte du modèle, du binaire et des chaînes ; contenu vérifié par empreinte).

Écarts forme/position à l'alignement UDPipe (jetons dont la forme diffère du texte découpé) : 0.
