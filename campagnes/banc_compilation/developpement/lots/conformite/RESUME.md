# Conformité structurelle R-F1 : fiches initiales E, F, G, H (lots 01 et 02, guide v2.1)

Outil : `banc_compilation/outils_controle/controle_conformite.py` (règle, limites et usage : `LISEZMOI.md` du même dossier), lancé sur chacun des quatre fichiers `annotations_initiales/{E,F,G,H}/fiches.json`, sans modifier les entrées. Règle R-F1 : une construction dont la fonction choisie est `enumeration` ou `variante_alternative` doit produire, dans Φ, une union d'au moins deux termes ou une disjonction qui lie les éléments de ses termes (guide v2.1, § 3.1, § 3.2, § 5.12 ; `CHANGEMENTS_V2_1.md`, § 6 F1). Cette mesure est distincte de l'accord entre annotateurs : elle ne dit rien de la justesse du reste de Φ.

Empreintes : outil `59ceee4edb7c3b9771c7a708f38147b7705153e175a0af3b157a284f41be3e37` ; fiches : E `301b9097f6f3c3e3529462026768c3eb2c26917fcd533f270e9270fb148f3b40` ; F `8ed36435ec7c25cac7acd8dcb7358df54c2a9131b30ab59b6870360f661ff327` ; G `bf0bb9b33ee01d243ddae2bcc2b50b1eec325900ecfb65d7e61dd559e4d8d5bd` ; H `c8955bc46a94a4a2ad1550614d6f50d6d757fcb56c2681c84f4340226e2da896`.

## Comptes par verdict (unités)

| annotateur | lot | unités | conforme | non_conforme | indetermine | sans_objet |
|---|---|---|---|---|---|---|
| E | lot_01 | 100 | 26 | 2 | 0 | 72 |
| F | lot_01 | 100 | 26 | 2 | 0 | 72 |
| G | lot_02 | 100 | 11 | 2 | 1 | 86 |
| H | lot_02 | 100 | 10 | 2 | 2 | 86 |
| total |  | 400 | 73 | 8 | 3 | 316 |

Constructions évaluées (une par couple construction et lecture dont la fonction choisie est visée) : E : 32 conforme, 2 non_conforme ; F : 32 conforme, 2 non_conforme ; G : 12 conforme, 1 indetermine, 2 non_conforme, 1 sans_objet ; H : 11 conforme, 2 indetermine, 2 non_conforme, 1 sans_objet.

Exceptions du guide jouées (unités `sans_objet` dont la raison cite l'exception) : § 3.10 : G : 84(LITTLE RED RIDING-HOOD), H : 84(LITTLE RED RIDING-HOOD).

## Croisement des verdicts des deux annotateurs d'un lot (mêmes unités)

lot_01 (lignes E, colonnes F) :

| E \ F | conforme | non_conforme | indetermine | sans_objet |
|---|---|---|---|---|
| conforme | 25 |  |  | 1 |
| non_conforme |  | 2 |  |  |
| indetermine |  |  |  |  |
| sans_objet | 1 |  |  | 71 |

lot_02 (lignes G, colonnes H) :

| G \ H | conforme | non_conforme | indetermine | sans_objet |
|---|---|---|---|---|
| conforme | 10 |  | 1 |  |
| non_conforme |  | 2 |  |  |
| indetermine |  |  | 1 |  |
| sans_objet |  |  |  | 86 |

## Non conformes

| annotateur | unité | notation | langue | construction@lecture | fonction choisie | verdict de l'autre annotateur du lot | raison de l'outil |
|---|---|---|---|---|---|---|---|
| E | d072781f | 92L16 | en | c1@l1 | enumeration | non_conforme | aucune union ni disjonction de Φ ne correspond à l'étendue « Bacchus (Dionysus), Liber » (1 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |
| E | a7057432 | 92L211 | fr | c1@l1 | variante_alternative | non_conforme | aucune union ni disjonction de Φ ne correspond à l'étendue « Cybèle, Rhéa Cybèle, Grande Déesse, Mère des Dieux » (0 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |
| F | d072781f | 92L16 | en | c1@l1 | variante_alternative | non_conforme | aucune union ni disjonction de Φ ne correspond à l'étendue « Bacchus (Dionysus), Liber » (1 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |
| F | a7057432 | 92L211 | fr | c1@l1 | variante_alternative | non_conforme | aucune union ni disjonction de Φ ne correspond à l'étendue « Cybèle, Rhéa Cybèle, Grande Déesse, Mère des Dieux (Berecyntia) » (0 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |
| G | 90315b94 | 92E51 | fr | c1@l1 | enumeration | non_conforme | aucune union ni disjonction de Φ ne correspond à l'étendue « Borée (Aquilo), le vent du nord; 'Boreo overo Aquilone' » (0 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |
| G | f7c30164 | 92N1 | fr | c1@l1 | variante_alternative | non_conforme | aucune union ni disjonction de Φ ne correspond à l'étendue « Pluton (Hadès), Dis Pater, Orcus » (0 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |
| H | 90315b94 | 92E51 | fr | c1@l1 | enumeration | non_conforme | aucune union ni disjonction de Φ ne correspond à l'étendue « Borée (Aquilo), le vent du nord; 'Boreo overo Aquilone' » (0 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |
| H | f7c30164 | 92N1 | fr | c1@l1 | variante_alternative | non_conforme | aucune union ni disjonction de Φ ne correspond à l'étendue « Pluton (Hadès), Dis Pater, Orcus » (0 union(s) et 0 disjonction(s) dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; CHANGEMENTS_V2_1 F1). |

## Indéterminés

| annotateur | unité | notation | langue | construction@lecture | fonction choisie | verdict de l'autre annotateur du lot | raison de l'outil |
|---|---|---|---|---|---|---|---|
| G | 92514278 | 11Q611 | en | c2@l1 | variante_alternative | indetermine | union de 3 termes sur e1 dont les mots « 'ex voto', votive image or object » englobent l'étendue : le schéma ne dit pas si elle porte sur les termes de la construction. |
| H | 92514278 | 11Q611 | en | c2@l1 | variante_alternative | indetermine | union de 3 termes sur e1 dont les mots « 'ex voto', votive image or object » englobent l'étendue : le schéma ne dit pas si elle porte sur les termes de la construction. |
| H | 7d2828ca | 12A6363 | en | c1@l1 | enumeration | conforme | union de 2 termes sur e1 dont les mots « card and dice games » englobent l'étendue : le schéma ne dit pas si elle porte sur les termes de la construction. |

## Remarques

- Le verdict d'une unité est le plus grave de ses constructions évaluées ; le détail par construction et lecture est dans `<annotateur>/<id>.json`. Les contrôles de ce rapport (listes recoupées avec `_RESUME.json` de chaque dossier) sont faits par le script.
- Aucun verdict n'est modifié ni tranché ici : les non conformes et les indéterminés sont rapportés tels que l'outil les rend.

