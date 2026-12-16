# Contrôles de `preparer_adjudication.py`

## 1. Déterminisme

Deux exécutions de `preparer` en processus séparés (PYTHONHASHSEED = 1 puis 2) : 1144 fichiers ; sorties identiques entre elles : **oui** ; identiques aux sorties publiées : **oui**.

## 2. Sommes des sorties (`SHA256SUMS.txt`)

1143 fichiers vérifiés ; non conformes : aucun.

## 3. Anonymat : aucune lettre d'annotateur dans `paquets/`

Contrôles : champ `annotateur` des 564 fiches (X ou Y seulement) ; mentions « annotateur <lettre> » et « fiche <lettre> » dans leur texte ; étiquettes `annotateur_<lettre>` ; jetons d'une seule majuscule (lettres des annotateurs des lots 01 à 10, hors X et Y) dans le texte propre des `releve.md` (titre et citations entre « » exclus : initiales de la notation) et des index. Problèmes : aucun.

## 4. Mots interdits dans `paquets/` (`strate`, `quota`, `F11`, `compilee`, `partielle`)

Recherche sans casse. Origine `feuille` : copie verbatim de `feuille_1.md` (libellé Iconclass) ; `fiche` : texte écrit par un annotateur, conservé tel quel ; `outil` : texte produit par l'outil. Occurrences : 80, dont **mot entier : 0** ; anomalies (origine `outil`, hors identifiant d'unité) : **0**.

| origine | mot interdit | nature | mot ou identifiant contenant | fichiers |
|---|---|---|---|---|
| feuille | F11 | identifiant d'unité | df117a4f | 1 |
| feuille | partielle | fragment d'un mot plus long | partiellement | 1 |
| feuille | strate | fragment d'un mot plus long | Pisistrate | 2 |
| feuille | strate | fragment d'un mot plus long | Praemonstratense | 18 |
| feuille | strate | fragment d'un mot plus long | Praemonstratensians | 18 |
| feuille | strate | fragment d'un mot plus long | Stratelate | 18 |
| feuille | strate | fragment d'un mot plus long | Stratelates | 18 |
| fiche | F11 | identifiant d'unité | df117a4f | 2 |
| outil | F11 | identifiant d'unité | df117a4f | 2 |

## 5. Sommes de `annotations_initiales/SHA256SUMS.txt`

24 fichiers vérifiés ; non conformes : aucun.

## 6. Fiches X et Y, feuilles et tirage

Pour les 282 unités de `correspondance_xy.tsv` : fiche X et fiche Y identiques à la fiche de l'annotateur désigné, au champ `annotateur` près ; feuille de phase 1 identique à la section de `feuille_1.md` ; tirage X/Y conforme à la règle du premier octet de sha256("xy-" + id). Écarts : aucun.

## Résultat

**OK** (anonymat, déterminisme, sommes, absence de mot interdit produit par l'outil). Les occurrences d'origine `feuille` ou `fiche` sont signalées, non corrigées : les feuilles et les fiches sont conservées telles quelles.

