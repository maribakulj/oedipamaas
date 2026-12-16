# Conformité structurelle R-F1 : fiches initiales R à Z (lots 07 à 10, guide v2.1)

Outil : `banc_compilation/outils_controle/controle_conformite.py`, lancé sans option sur chaque `annotations_initiales/<annotateur>/fiches.json` (empreintes dans `annotations_initiales/SHA256SUMS.txt`). Mesure distincte de l'accord : elle ne dit rien de la justesse du reste de Φ. Aucun verdict n'est tranché ici.

## Comptes par verdict (unités)

| annotateur | lot | unités | conforme | non_conforme | indetermine | sans_objet |
|---|---|---|---|---|---|---|
| R | lot_07 | 100 | 23 | 0 | 0 | 77 |
| T | lot_07 | 100 | 21 | 0 | 2 | 77 |
| U | lot_08 | 100 | 16 | 0 | 2 | 82 |
| V | lot_08 | 100 | 16 | 0 | 2 | 82 |
| W | lot_09 | 100 | 19 | 0 | 2 | 79 |
| X | lot_09 | 100 | 18 | 0 | 2 | 80 |
| Y | lot_10 | 93 | 20 | 4 | 3 | 66 |
| Z | lot_10 | 93 | 21 | 2 | 4 | 66 |
| total |  | 786 | 154 | 6 | 17 | 609 |

## Non conformes

| annotateur | unité | notation | langue | construction@lecture | fonction | verdict de l'autre annotateur | raison de l'outil |
|---|---|---|---|---|---|---|---|
| Y | e0d0f3be | 11H(FRANCIS) | fr | c1@l1 | variante_alternative | conforme | aucune union ni disjonction de Φ ne correspond à l'étendue « Mineurs, ou Franciscains » (0 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |
| Y | 2360d434 | 53A22 | fr | c2@l1 | enumeration | non_conforme | aucune union ni disjonction de Φ ne correspond à l'étendue « 'Fermezza', 'Stabilimento', 'Stabilità' » (1 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |
| Y | 3ef17b5c | 57A7 | en | c2@l1 | enumeration | non_conforme | aucune union ni disjonction de Φ ne correspond à l'étendue « 'Beneficio', 'Benevolenza o Affettione' » (1 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |
| Y | d8ae936d | 92E55 | en | c1@l1 | enumeration | sans_objet | aucune union ni disjonction de Φ ne correspond à l'étendue « Aeolus, guardian of the winds; 'Eolo' » (0 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |
| Z | 2360d434 | 53A22 | fr | c2@l1 | enumeration | non_conforme | aucune union ni disjonction de Φ ne correspond à l'étendue « 'Fermezza', 'Stabilimento', 'Stabilità' » (1 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |
| Z | 3ef17b5c | 57A7 | en | c2@l1 | enumeration | non_conforme | aucune union ni disjonction de Φ ne correspond à l'étendue « 'Beneficio', 'Benevolenza o Affettione' » (1 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |

## Indéterminés

| annotateur | unité | notation | langue | construction@lecture | fonction | verdict de l'autre annotateur | raison de l'outil |
|---|---|---|---|---|---|---|---|
| T | ec91069e | 11I72(MALEFACTORS)7 | fr | c4@l1 | enumeration | conforme | union de 2 termes sur e10 dont les mots « activités, relations » n'occupent qu'une partie de l'étendue : elle ne porte pas sûrement tous les termes. |
| T | 4c8ff123 | 12H13(VISHNU)9 | fr | c3@l1 | enumeration | conforme | union de 3 termes sur e7 dont les mots « descendants, compagnons, suite » n'occupent qu'une partie de l'étendue : elle ne porte pas sûrement tous les termes. |
| U | 0e0d2552 | 11P110 | en | c1@l1 | variante_alternative | conforme | union de 2 termes sur e2 dont les mots « Church (or Religion) » n'occupent qu'une partie de l'étendue : elle ne porte pas sûrement tous les termes. |
| U | 940705a5 | 71P34 | fr | c1@l1 | variante_alternative | indetermine | union de 2 termes sur e1 dont les mots « châtiment et la libération » n'occupent qu'une partie de l'étendue : elle ne porte pas sûrement tous les termes. |
| V | 22e9d437 | 11HH(MYRRHOPHORES)83 | en | c3@l1 | enumeration | conforme | union de 2 termes sur e6 dont les mots « deeds, appearances » n'occupent qu'une partie de l'étendue : elle ne porte pas sûrement tous les termes. |
| V | 22e9d437 | 11HH(MYRRHOPHORES)83 | en | c3@l2 | enumeration | conforme | union de 2 termes sur e5 dont les mots « deeds, appearances » n'occupent qu'une partie de l'étendue : elle ne porte pas sûrement tous les termes. |
| V | 940705a5 | 71P34 | fr | c1@l1 | enumeration | indetermine | union de 2 termes sur e2 dont les mots « châtiment et la libération » n'occupent qu'une partie de l'étendue : elle ne porte pas sûrement tous les termes. |
| W | 23c93ab6 | 12S72 | en | c1@l1 | variante_alternative | indetermine | union de 3 termes sur e4 dont les mots « Australian and Polynesian/Melanesian » englobent l'étendue : le schéma ne dit pas si elle porte sur les termes de la construction. |
| W | 30a13c77 | 97O | fr | c1@l1 | enumeration | conforme | union de 3 termes sur e2 dont les mots « objets, de plantes et de fleurs » n'occupent qu'une partie de l'étendue : elle ne porte pas sûrement tous les termes. |
| X | df168233 | 11H(MARTIAL)59 | fr | c3@l2 | enumeration | conforme | union de 2 termes sur e1 dont les mots « activités et événements miraculeux » englobent l'étendue : le schéma ne dit pas si elle porte sur les termes de la construction. |
| X | 23c93ab6 | 12S72 | en | c3@l1 | variante_alternative | indetermine | union de 3 termes sur e4 dont les mots « Australian and Polynesian/Melanesian » englobent l'étendue : le schéma ne dit pas si elle porte sur les termes de la construction. |
| Y | 068a3c26 | 11Q7112 | fr | c1@l1 | variante_alternative | conforme | union de 2 termes sur e6 dont les mots « église (ou de chapelle) » n'occupent qu'une partie de l'étendue : elle ne porte pas sûrement tous les termes. |
| Y | 8735e83f | 12U(THEOSOPHY)10 | en | c2@l1 | enumeration | indetermine | union de 3 termes sur e1 dont les mots « religions, cults and doctrines » n'occupent qu'une partie de l'étendue : elle ne porte pas sûrement tous les termes. |
| Y | fedfa01a | 43C715 | fr | c1@l1 | enumeration | indetermine | union de 2 termes sur e1 dont les mots « jeux de doigts et de poings » englobent l'étendue : le schéma ne dit pas si elle porte sur les termes de la construction. |
| Z | b118c166 | 11P110 | fr | c1@l1 | variante_alternative | conforme | union de 2 termes sur e2 dont les mots « Église (ou de la Religion) » n'occupent qu'une partie de l'étendue : elle ne porte pas sûrement tous les termes. |
| Z | 8735e83f | 12U(THEOSOPHY)10 | en | c3@l1 | enumeration | indetermine | union de 3 termes sur e1 dont les mots « religions, cults and doctrines » n'occupent qu'une partie de l'étendue : elle ne porte pas sûrement tous les termes. |
| Z | fedfa01a | 43C715 | fr | c1@l1 | enumeration | indetermine | union de 2 termes sur e1 dont les mots « jeux de doigts et de poings » englobent l'étendue : le schéma ne dit pas si elle porte sur les termes de la construction. |
| Z | d8d489e7 | 46C1595 | fr | c1@l1 | enumeration | conforme | union de 2 termes sur e2 dont les mots « une gare, à un abri » n'occupent qu'une partie de l'étendue : elle ne porte pas sûrement tous les termes. |

## Remarques

- Le verdict d'une unité est le plus grave de ses constructions évaluées ; le détail est dans `<annotateur>/<id>.json`.
- Les unités non conformes ou indéterminées chez au moins un annotateur vont à l'arbitre, même quand les deux annotateurs s'accordent (décision E-5 de l'orchestrateur).
