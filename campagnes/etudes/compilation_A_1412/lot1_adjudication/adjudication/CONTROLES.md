# Contrôles de `preparer_adjudication.py`

## 1. Déterminisme

Deux exécutions de `preparer` en processus séparés (PYTHONHASHSEED = 1 puis 2) : 44 fichiers ; sorties identiques entre elles : **oui** ; identiques aux sorties publiées : **oui**.

## 2. Sommes des sorties (`SHA256SUMS.txt`)

43 fichiers vérifiés ; non conformes : aucun.

## 3. Anonymat : aucune lettre d'annotateur dans `paquets/`

Contrôles : champ `annotateur` des 18 fiches (X ou Y seulement) ; mentions « annotateur <lettre> » et « fiche <lettre> » dans leur texte ; étiquettes `annotateur_<lettre>` ; jetons d'une seule majuscule (lettres des annotateurs des lots 01 à 10, hors X et Y) dans le texte propre des `releve.md` (titre et citations entre « » exclus : initiales de la notation) et des index. Problèmes : aucun.

## 4. Mots interdits dans `paquets/` (`strate`, `quota`, `F11`, `compilee`, `partielle`)

Recherche sans casse. Origine `feuille` : copie verbatim de `feuille_1.md` (libellé Iconclass) ; `fiche` : texte écrit par un annotateur, conservé tel quel ; `outil` : texte produit par l'outil. Occurrences : 0, dont **mot entier : 0** ; anomalies (origine `outil`, hors identifiant d'unité) : **0**.

Aucune occurrence.

## 5. Sommes de `annotations_initiales/SHA256SUMS.txt`

2 fichiers vérifiés ; non conformes : aucun.

## 6. Fiches X et Y, feuilles et tirage

Pour les 9 unités de `correspondance_xy.tsv` : fiche X et fiche Y identiques à la fiche de l'annotateur désigné, au champ `annotateur` près ; feuille de phase 1 identique à la section de `feuille_1.md` ; tirage X/Y conforme à la règle du premier octet de sha256("xy-" + id). Écarts : aucun.

## 7. Comparateur d'inclusion : les traductions écrites sont celles qui ont été comparées

Pour les 2 paires traduites (`inclusion/paires_evaluees.json`), les formules nr-1 écrites en JSON sont relues par `json_concret.lire_formule` et recomparées dans les deux sens : verdicts identiques pour 2 paires ; écarts : aucun.

## 8. Cohérence avec les sorties d'avant le comparateur (`avant_inclusion/`)

`avant_inclusion/` est absent : la cohérence n'est PAS vérifiée.

## 9. Contrôle de sûreté : 2 paires équivalentes par inclusion, tirées au sort, pour la relecture de l'orchestrateur

Tirage : parmi les 2 paires appariées par inclusion, tri croissant par sha256("controle-inclusion-v1|" + lot|unité|lecture X|lecture Y), les 2 premières (graine fixe, reproductible). Pour chacune : Φ de X, Φ de Y (en clair, sans les `mots`), les `q_ref` de X et de Y, leur traduction (la formule nr-1 passée à l'interpréteur : `?v` une variable, `pred(args):type=valeur`, `type(?e):evt:…` un événement), les sortes, et le verdict. « Φ identique hors sorte » : les deux Φ ne diffèrent que par la `sorte` des référents, que les `q_ref` ne disent pas. Les noms ne portent que X et Y.

### 1. unité L038 (lot 01, 71E544) : X l1, Y l1 ; l'unité reste à adjuger (autre motif)

- Φ X :
  - `e1 referent [difference] sorte="entite" type="lex:city"`
  - `e2 referent [difference] sorte="concept" type="lex:refuge"`
  - `e3 relation [difference] de="e1" relation="lex:of" vers="e2"`
- Φ Y :
  - `e1 referent [difference] sorte="entite" type="lex:city"`
  - `e2 referent [difference] sorte="individu" type="lex:refuge"`
  - `e3 relation [difference] de="e1" relation="lex:of" vers="e2"`
- `q_ref` X : `et([type(v(x), city), type(v(y), refuge), relation(v(x), of, v(y))])`
- `q_ref` Y : `et([type(v(x), city), type(v(y), refuge), relation(v(x), of, v(y))])`
- traduction X : `et(type(?x):lex:city, type(?y):lex:refuge, relation(?x,?y):lex:of)` ; sortes : {"x": "entite", "y": "entite"}
- traduction Y : `et(type(?x):lex:city, type(?y):lex:refuge, relation(?x,?y):lex:of)` ; sortes : {"x": "entite", "y": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 2. unité L002 (lot 01, 71E544) : X l1, Y l1 ; l'unité reste à adjuger (autre motif)

- Φ X :
  - `e1 referent [difference] sorte="entite" type="lex:ville"`
  - `e2 referent [difference] sorte="concept" type="lex:refuge"`
  - `e3 relation [difference] de="e1" relation="lex:de" vers="e2"`
- Φ Y :
  - `e1 referent [difference] sorte="entite" type="lex:ville"`
  - `e2 referent [difference] sorte="individu" type="lex:refuge"`
  - `e3 relation [difference] de="e1" relation="lex:de" vers="e2"`
- `q_ref` X : `et([type(v(x), ville), type(v(y), refuge), relation(v(x), de, v(y))])`
- `q_ref` Y : `et([type(v(x), ville), type(v(y), refuge), relation(v(x), de, v(y))])`
- traduction X : `et(type(?x):lex:ville, type(?y):lex:refuge, relation(?x,?y):lex:de)` ; sortes : {"x": "entite", "y": "entite"}
- traduction Y : `et(type(?x):lex:ville, type(?y):lex:refuge, relation(?x,?y):lex:de)` ; sortes : {"x": "entite", "y": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

## 10. Unités à adjuger : avant le comparateur, après, sorties (par lot)

| lot | unités | à adjuger avant le comparateur | à adjuger après | sorties | dont à adjuger par le seul motif sorte | dont par le seul motif écart `q_ref`/Φ | dont par les deux seuls | à adjuger sans ces deux motifs (état précédent) |
|---|---|---|---|---|---|---|---|---|
| 01 | 52 | 9 | 9 | 0 | 2 | 0 | 0 | 7 |
| total | 52 | 9 | 9 | 0 | 2 | 0 | 0 | 7 |

Une unité sort quand elle était à adjuger avant le comparateur et que tous ses motifs tombent (aucun motif, aucune conformité). Les unités qui sortent, par lot :

- lot 01 (0) : aucune

## 11. Information : variables d'événement employées comme référents (non retenu)

`SORTES_MIXTES_ADMISES = False` (décision de l'orchestrateur : les `q_ref` qui emploient une variable d'événement comme référent restent « à juger » ; noté pour la version 2.2 du guide). Mesure, à titre d'information seulement, avec l'option activée sur les 6 paires éligibles : 4 paire(s) passeraient de « a_juger » à « differente ».

## Résultat

**ÉCHEC** (anonymat, déterminisme, sommes, absence de mot interdit produit par l'outil, traductions relues, cohérence avec les sorties d'avant). Les occurrences d'origine `feuille` ou `fiche` sont signalées, non corrigées : les feuilles et les fiches sont conservées telles quelles.

