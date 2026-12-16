# Chantier A : inventaire empirique de la fidélité de la compilation Iconclass -> requêtes (14/12/2026)

Rôle : chercheur. Cette étude ne propose aucune décision ; elle mesure et inventorie. La typologie formelle des pertes
est le travail de l'architecte formel (non lu ici). L'inventaire des règles est dans `INVENTAIRE_REGLES.md`.

## 1. Sources, licence, fraîcheur

- Dépôt (lecture seule) : `/home/user/oedipamaas-mesure-wt`, HEAD 545b12c. Index : `/home/user/donnees/base/requetes_index.pl` (81 394 compilations).
- Données Iconclass : `/home/user/donnees/iconclass-data/`, commit `0595358b0e6e1635f254124ca37db49091102614`. **Licence : CC0-1.0**
  (fichiers `LICENSE` et `CITATION.cff` du dépôt). Le `CITATION.cff` (type dataset, titre ICONCLASS, url https://iconclass.org/) donne pour auteurs E. Posthumus et J. P. J. Brandhorst ; l'année et la mention de van de Waal ne sont pas dans ce fichier tel que lu ici et ne sont donc pas reprises (non vérifié, aucune requête web faite).
- **Fraîcheur de l'index (vérifiée).** L'empreinte `requetes_index.code.empreinte` a été comparée aux sha256 des sources de main : tout concorde
  **sauf `oedipamaas/socle/noms_propres.pl`** (commit 9fbb87a du 14/12, retrait d'une coupure dans `sens_de_lieu/1`).
  Conformément à la consigne, l'index a été recompilé en entier **sur une copie** (`outils/requetes/compiler_tout.pl`, ~76 s, `base_copie/` du brouillon) :
  le résultat est **identique octet à octet** à `/home/user/donnees/base/requetes_index.pl`. L'index est donc frais en substance ; l'écart d'empreinte est strict mais sans effet sur ces 81 394 lignes.
- Contenu des données : `notations.txt` n'a que les champs N, C, R, K, T (une occurrence parasite `T 97DD16`). **Il n'y a pas de notes Iconclass** dans les données (point 4). Le K Iconclass n'a pas été chargé.
- Doublons : 4 lignes françaises exactement dupliquées dans l'index (libellé en double dans les données : 25G3(ORANGE-TREE), 48A7211, 49G359, 49G359(...)) ; écartées, comptées dans `resultats/01.stderr`.
- Notations : en 40 711 ; fr 40 679 ; 32 notations seulement en anglais ; 40 679 paires comparables.

## 2. Méthode et rejeu

Scripts Prolog (SWI-Prolog), rejouables : `scripts/rejouer.sh DEPOT BASE DATA SORTIE` (~75 s ; deux exécutions donnent `diff -r` identique).
Python n'a servi à aucune mesure. Ordre déterministe des échantillons : sha256(graine | N | langue) croissant, graine `oedipamaas-compilation-A-20261214`.

| script | rôle |
|---|---|
| `01_mesure_par_notation.pl` | une ligne par notation et langue : statut, forme, drapeaux de construction, mots pleins perdus -> `par_notation.tsv` |
| `02_agreger.pl` | statuts, constructions, mots perdus, familles, divergences -> `csv/*.csv` |
| `06_croisements.pl` | croisements (classe/scène x coordination x tête, gabarit, genre, notes...) |
| `03_echantillon.pl` | 60 cas (30 fr + 30 en) tirés au sort parmi les compilee à construction à risque |
| `05_divergences.pl` | raisons des cellules fr/en, 6 exemples par catégorie |
| `04_ressources.pl` | point 4 : autres langues, mots-clés, hiérarchie |
| `07_csv_en_md.pl` | `tableaux.md` |

**Définition du « mot plein perdu »** : jeton de classe ouverte (NOUN, PROPN, VERB, ADJ, ADV, NUM, INTJ, X, SYM), non fermé, hors titre et métalangage,
dont la forme, le lemme ou un singulier naïf (sans accent ni casse) n'est mot d'aucun atome de la requête suffisante (avec soudure des composés ; radical verbal pour les verbes).
La catégorie avant « : » d'une classe (`perdu_cat_*`) et le segment « e.g. » (`perdu_ex_*`) sont comptés à part car écartés à dessein ; les prépositions non rendues sont comptées à part (`perdu_prep`).
Cette mesure est **indépendante de `mots_non_couverts`** du compilateur (qui ne regarde que NOUN/VERB/ADJ).
**Construction « à risque »** : coord_et, coord_ou, virgule, point-virgule, possessif, as/comme, en (fr), with/avec, relatif, négation lexicale, nombre, quantificateur, adverbe, référence numérique, parenthèses jetées (exclusion, alternative, résiduel, qualificatif, type, facultatif vide) et mot plein perdu. Les constructions of/de, lieu, participe, apposition, guillemets, « : » sont mesurées mais exclues de la liste.

## 3. Statuts (point 2a) : `resultats/csv/statuts.csv`

| statut | en | fr |
|---|---|---|
| compilee | 9 244 | 9 007 |
| partielle | 23 244 | 23 450 |
| non_prise_en_charge | 7 997 | 8 089 |
| invalide | 226 | 133 |
| total | 40 711 | 40 679 |

Compilee par type de libellé (en / fr) : classe 3 313 / 4 015 ; scène 2 575 / 3 095 ; gabarit 2 151 / 675 ; individu 508 / 518 ; récit 498 / 505 ; genre 199 / 199.

## 4. Compilee et constructions (point 2b) : `resultats/csv/constructions.csv`, `csv/risque_par_type.csv`

Compilee contenant une construction à risque (en / fr) : classe 1 155 (sur 3 313) / 1 306 (4 015) ; scène 913 / 852 ; gabarit 1 924 / 539 ; genre 170 / 162 ; individu 417 / 438 ; récit 209 / 227 ; au total 4 788 / 3 524.

Nombre de compilee contenant le drapeau (en / fr ; liste complète dans `constructions.csv`) :

| construction | en | fr | | construction | en | fr |
|---|---|---|---|---|---|---|
| virgule | 1 969 | 1 778 | | possessif | 997 | 307 |
| coord_et | 894 | 663 | | with/avec | 310 | 217 |
| coord_ou | 121 | 94 | | as/comme | 219 | 42 |
| point-virgule | 316 | 274 | | en (prép. fr) | - | 276 |
| deux points | 1 099 | 903 | | relatif | 86 | 76 |
| of/de | 2 848 | 4 013 | | négation lexicale | 75 | 9 |
| apposition | 1 943 | 1 869 | | nombre | 238 | 213 |
| ref. numérique | 164 | 45 | | adverbe | 162 | 78 |
| quantificateur | 35 | 21 | | notation suffixe après le nom | 1 303 | 798 |

Parenthèses jetées dans les compilee (en / fr) : exclusion 84 / 91 ; alternative 37 / 28 ; résiduel 4 / 3 ; qualificatif 25 / 27 ; type 36 / 30 ; variante 140 / 116 ; renvoi 223 / 251 ; facultatif vide 16 / 28 ; **facultatif plein 93 / 114** (la raison `parenthese_non_lue` n'est calculée qu'aux clauses scène et classe : en compilee, genre 22, individu 25, gabarit 37, récit 9 pour l'anglais). Partie « possible attributes » (jamais lue) présente dans 188 compilee (en et fr).

Cas particuliers (`csv/croisements.csv`) :
- classe lue en union (`ou`) : 682 en / 907 fr ; and/et en classe : 178 `ou` / 2 `et` / 2 atome (en), 218 / 4 / 3 (fr) ; virgule en classe : 498 `ou` sur 571 (en), 678 sur 761 (fr) ; classes `ou` avec apposition 251 / 224, possessif 48 / 50, with/avec 20 / 29.
- scène avec « or/ou » : 6 en / 9 fr, lues en conjonction (`et`).
- gabarit compilee : 2 151 en dont 1 027 avec suffixe après le nom (texte entier ignoré), 764 sans suffixe avec mot plein perdu, 360 sans mot perdu ; fr 675 dont 154 / 311 / 210.
- genre compilee : 199 (192 `ou`, 113 avec au moins 4 alternatives, 6 en / 9 fr avec au moins 8).

## 5. Mots pleins perdus (point 2c) : `csv/perdus_lignes.csv`, `csv/perdus_jetons.csv`

Compilee avec au moins un mot plein perdu (hors catégorie et exemple), en / fr :

| type | en | fr |
|---|---|---|
| classe | 202 / 3 313 | 181 / 4 015 |
| scène | 156 / 2 575 | 152 / 3 095 |
| gabarit | 1 791 / 2 151 | 465 / 675 |
| genre | 89 / 199 | 74 / 199 |
| individu | 346 / 508 | 373 / 518 |
| récit | 183 / 498 | 212 / 505 |
| total | 2 767 / 9 244 | 1 457 / 9 007 |

Classe + scène seules : en 358 / 5 888 ; fr 333 / 7 110. Parmi elles, mots perdus de classe nom/verbe/adjectif : 21 en / 4 fr (la vérification du compilateur est efficace pour ces classes sur les segments retenus, mais voir les segments écartés ci-dessous) ; adverbes 81 / 62 ; nombres 152 / 180 ; INTJ 21 / 8 ; X 146 / 160 (ex. « Christ » étiqueté INTJ dans 16 cas en classe+scène).
Pour la classe : `perdu_cat` (catégorie avant « : ») 58 en / 94 fr, comptés à part.

## 6. Familles (point 2d) : `csv/familles.csv`, `familles2.csv` (famille = 1re position de la notation)

| famille | notations en | compilee en | compilee fr | compilee à risque (en / fr) |
|---|---|---|---|---|
| 1 Religion et magie | 12 386 | 1 179 | 1 442 | 803 / 859 |
| 2 Nature | 2 411 | 834 | 837 | 338 / 379 |
| 3 Être humain | 2 385 | 746 | 786 | 248 / 226 |
| 4 Société, civilisation | 6 565 | 2 376 | 2 856 | 704 / 815 |
| 5 Idées abstraites | 908 | 0 | 0 | 0 |
| 6 Histoire | 62 | 6 | 13 | 2 / 8 |
| 7 Bible | 6 014 | 1 468 | 1 402 | 776 / 462 |
| 8 Littérature | 693 | 613 | 224 | 527 / 150 |
| 9 Mythologie classique | 9 286 | 2 022 | 1 447 | 1 390 / 625 |

La famille 8 est presque entièrement compilee en anglais (613 sur 693) et surtout en gabarit à texte ignoré (504 compilee avec mot perdu) ; en français 224 seulement : c'est le plus gros écart entre langues.
La famille 5 n'a aucune compilee (tout `non_prise_en_charge`).

## 7. Divergences fr/en (point 3) : `csv/divergences_*.csv`, `divergences/`

Sur 40 679 paires. Statuts (en -> fr) : compilee/compilee 6 489 ; compilee/partielle 2 700 ; partielle/compilee 2 422 ; compilee/non_prise_en_charge 21 ; compilee/invalide 30 ; invalide/compilee 86 ; non_prise_en_charge/compilee 10 (matrice complète : `csv/divergences_statuts.csv`).
Parmi les 6 489 paires compilee des deux côtés : type de libellé différent 19 ; connecteur de tête différent 510 ; nombre d'atomes différent 1 496 ; ensemble de prédicats différent 1 371 ; relations ou rôles différents 2 346 ; relation présente dans une langue seulement 535.
Matrice des connecteurs (en -> fr) : ou/ou 610, et/et 3 315, atome/atome 2 054, ou->et 31, et->ou 43, ou->atome 49, atome->ou 75, et->atome 65, atome->et 247.
Raisons des cellules (`divergences/divergences_raisons.csv`) : en compilee / fr partielle (2 700) : nom_sans_traduction 1 492, non_lie 747, non_couvert 190, personne_heritee_non_liee 127, evenement_sans_participant 123, genre_du_gabarit_incompatible 117, parenthese_non_lue 104... ; fr compilee / en partielle (2 422) : non_lie 1 419, non_couvert 812, personne_heritee_non_liee 443, evenement_sans_participant 254, genre_du_gabarit_incompatible 111...
Cause fréquente observée des divergences de forme : composés lexicalisés en anglais (WordNet : type 'musical box') contre décomposition en français (boîte + musique + relation). 98C(SEMIRAMIS)4 : individu en anglais (texte perdu), scène en français. Exemples : `divergences/divergences_exemples.md` (6 par catégorie) ; liste complète : `csv/divergences_liste.tsv`.
**Lecture** : lorsque le français et l'anglais d'une même notation donnent des requêtes de formes différentes, au moins une des deux ne rend pas fidèlement le sens, mais la mesure ne dit pas laquelle.

## 8. Ressources pour lever les ambiguïtés (point 4) : `resultats/ressources/ressources.md`

Aucune décision ; indicateurs seulement. Données : libellés en 13 langues (cz de en es fi fr hu it jp nl pl pt zh ; es, fi, hu, nl, pl, zh couvrent ~39 700-39 800 notations ; le tchèque se replie parfois sur l'anglais), mots-clés en 10 langues (hu, jp, pl, zh absents), hiérarchie (parent de la notation), pas de notes.
Populations étudiées : `and_classe` (classe à « and/et » : 182 en / 225 fr), `perdu_plein_classe_scene` (358 / 333), `statut_different` (2 751 en / 2 518 fr), `connecteur_different` (510), `gabarit_suffixe` (1 027 / 154).
- Les autres langues portent presque toujours un texte différent et une coordination propre : pour `and_classe`, de/it/jp/nl/zh offrent 10 à 16 notations sans coordonnant (en) qui signalent une lecture non coordonnée dans cette langue ; plus de « ; » que l'anglais : de 4, it 3, jp 3 (en).
- Mots-clés : au moins un en pour 157 / 182 (and_classe en), 326 / 358 (perdus), 2 007 / 2 751 (statut différent) ; hiérarchie : le parent contient lui-même un coordonnant pour 63 (en) / 78 (fr) des classes à « and » ; un mot plein perdu figure dans le libellé du parent pour 65 (en) / 47 (fr), dans un ancêtre pour 72 / 50.
- Exemple vérifié dans les données : 73C9 « Christ and prayer » (en) ; mot-clé en « praying » ; de « Christus betet; Christus und das Gebet » ; fr « Jésus-Christ et la prière » ; it « Cristo e la preghiera ». Le mot-clé et l'allemand orientent vers « le Christ priant », non vers une union ; l'anglais seul ne le permet pas. (Un cas ; l'étude n'en tire pas de règle.)
- Notes Iconclass : absentes des données (`notations.txt` : N, C, R, K).

## 9. Échantillon de travail (point 5) : `resultats/echantillon/` (lecture : `resultats/echantillon/echantillon_60_lecture.tsv`)

60 cas (30 en, 30 fr), 30 premiers par ordre de hachage dans chaque langue, parmi les compilee à construction à risque (graine ci-dessus). Chaque cas : définition, requête suffisante et nécessaire, constructions, mots perdus, règles responsables (attribution du chercheur).
`echantillon_strate.tsv` : variante stratifiée (au plus 4 cas par construction et langue).
**Lecture manuelle (chercheur seul, non adjugée)** : fidèle 17 ; perte par conception documentée 9 ; perte non documentée 21 ; altération du sens 11 ; douteux 2. Soit 32 / 60 (53 %) de perte ou altération hors conception.
Ce n'est **pas** une estimation de la précision des compilee : la population est restreinte aux constructions à risque, la taille est de 60, la lecture est celle d'une seule personne. Son ordre de grandeur est voisin du 59 % de précision de Q1 sur 22 codes, sans pouvoir le confirmer ou l'infirmer.
Gabarit : 14 des 21 pertes non documentées (texte du gabarit ignoré).

## 10. Démontré, observé, supposé

- **Démontré (code)** : statut compilee = aucune raison hors notes (RQ:58-63) ; gabarit sans lecture du libellé propre (RQ:78-94) ; classe : segment sans condition écarté sans raison (RQ:125-133) ; `mots_non_couverts` limité à NOUN/VERB/ADJ (RQ:309-319) ; parenthèses jetées sans raison (LIB:43-63) ; `parentheses_non_lues` appelé aux seules clauses scène et classe ; `condition/4` sans clause pour alternative, nombre, portée (RQ:214-224) ; possessif pronominal sans relation ; genre = `ou` de tous les mots (RQ:111-114) ; virgule et and/et = union en classe (DEF:232-237).
- **Observé (mesure)** : toutes les fréquences ci-dessus ; les cas de l'échantillon ; les divergences fr/en.
- **Supposé / non mesuré** : ellipses (`distribuer`), portée et ancrage (INT:667-), mots fermés à tort (D05), la part réelle de requêtes infidèles parmi les 9 244 / 9 007 compilee (seule la qualification indépendante peut la donner).

## 11. Limites

- Mesure de mot perdu approximative : faux positifs (pluriels irréguliers comme « colossi », lemmes, composés) et faux négatifs (jetons PRON/DET/ADP/AUX/CCONJ mal étiquetés comme mots de contenu ou l'inverse).
- Drapeaux lexicaux (négation, nombre, quantificateur) bruités ; apposition et conjonction non distinguées.
- Les « règles responsables » sont des attributions, non des traces d'exécution.
- La lecture de l'échantillon est celle d'un seul lecteur.
- Une seule date d'index et un seul commit de code ; aucune mesure de précision.
- Aucune requête externe n'a été faite.
