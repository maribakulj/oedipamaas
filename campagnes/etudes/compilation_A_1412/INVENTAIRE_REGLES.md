# Inventaire des règles de compilation Iconclass -> requête (chantier A, point 1)

Rôle : chercheur. Dépôt lu : `/home/user/oedipamaas-mesure-wt` (HEAD 545b12c), en lecture seule. Les numéros de ligne
sont ceux de ce HEAD. Fichiers : `RQ` = `oedipamaas/socle/requetes_iconclass.pl`, `DEF` = `definitions.pl`, `LIB` =
`libelles_iconclass.pl`, `INT` = `interpretation.pl`, `SUJ` = `sujets.pl` (tous sous `oedipamaas/socle/`).

Niveaux de preuve :
- **D** (démontré) : lu dans le code, avec au moins un exemple de l'index qui montre l'effet ;
- **O** (observé) : constaté par mesure sur l'index (voir `resultats/csv/*.csv`), sans trace d'exécution de la règle ;
- **S** (supposé) : raisonnement, non vérifié.

La colonne « règle responsable » de l'échantillon (`resultats/echantillon/echantillon_60.tsv`) est une **attribution du
chercheur** (table `regle_de/3` de `scripts/03_echantillon.pl`), pas une trace d'exécution du compilateur.

## 0. Fait structurant (D)

`RQ:compiler/3` l.48-67 : le statut est `compilee` si et seulement si toutes les raisons sont des notes
(`analyse_corrigee:note/1` : `lemme_corrige/3`, `gerondif_non_reecrit/1`) ; sinon `partielle`. **Toute perte qui ne
produit aucune raison laisse donc le statut `compilee`.** Les règles ci-dessous se distinguent par : produit-elle une
raison quand elle jette ?

## 1. Règles du noyau (RQ)

| ID | Prédicat (fichier:ligne) | Garde | Jette | Statut après perte | Preuve | Exemples / fréquence |
|---|---|---|---|---|---|---|
| C01 | `compiler/3`, RQ:48-67 | tout ; calcule `Statut` | n'a pas de contrôle de perte propre : repose sur les raisons | `compilee` si raisons vides ou notes | D | 9 244 (en) / 9 007 (fr) compilee sur 40 711 / 40 679 |
| C02 | `pas_pris_en_charge`, RQ:69-74 | écarte clé `(+`, `(...)`, types rubrique/attribut/concept/inconnu, lettres doublées, construction négative/modale | tout le libellé | `non_prise_en_charge` (explicite) | D | 7 997 en / 8 089 fr |
| C03 | clause `gabarit` de `compiler_`, RQ:78-94 + `nom_de_gabarit` 399-402, `tetes_du_nom` 415-431, `genre_du_gabarit` 404-406, `genre_compatible` 513-521 | le nom entre parenthèses du gabarit (lu comme type) + le genre de la rubrique (type) | **le libellé propre après la parenthèse n'est pas lu** ; `nom_de_gabarit` ne vérifie pas que « ) » termine le nom | `compilee` quand l'aspect ne s'ajoute pas ; les parties de gabarit ajoutent `aspect_non_lie_a_la_personne` (partielle) | D | 95A(GORDIUS)51 ; 83(OVID, Metamorphoses XIII:429-480) -> type 'ovid, metamorphoses xiii:429-480' + type work ; 95A(PENTHEUS)68 fr -> type = phrase entière. Compilee gabarit : 2 151 en dont 1 027 avec suffixe après le nom (texte entier ignoré), 764 sans suffixe avec mot plein perdu, 360 sans mot perdu ; fr 675 dont 154 / 311 / 210 |
| C04 | subdivision de personne, RQ:98-106 + glose 525-528 | nom et subdivision | glose | selon les raisons | O | non mesuré séparément |
| C05 | clauses `individu`/`recit`, RQ:107-110 (+ `aspects` 350-362, `heritage` 379-386) | le nom propre (compatibilité) | biographie, apposition, attributs ; par conception (FONDEMENTS) | `compilee` | D (conception) | individu compilee 508 en / 518 fr, dont 346 / 373 avec mot plein perdu ; 32B3213(THE NETHERLANDS) fr « Immigrants africains des Pays-Bas » -> nom THE NETHERLANDS seul |
| C06 | clause `genre`, RQ:111-114 | `ou` de tous les mots du libellé | la structure du libellé | `compilee` | D | 11U1, 23M3, 31B0 ; genre compilee 199 (192 `ou`, 113 avec >= 4 alternatives, 6 en / 9 fr avec >= 8) |
| C07 | clause `scene`, RQ:115-121 | lecture complète par `interpretation` | ce que `condition/4` ne convertit pas (C09) | `compilee` si `mots_non_couverts` vide | D | scène compilee 2 575 en / 3 095 fr ; 156 / 152 avec mot plein perdu |
| C08 | clause `classe`, RQ:122-134 | `ou` des segments (virgule, and/et, « ; », or/ou) ; `Cs0 \== []` ligne 125-126 | un segment dont la lecture ne donne aucune condition est **écarté sans raison** ; `mots_non_couverts` n'est calculé que sur les alternatives retenues (l.133) | `compilee` | D | 49L31 « stenography, shorthand » -> type(stenography) ; 23A3 « past, present and future » -> type(future) ; 44B1 ; fr 45C18, 49E27 ; classes lues en union : 682 en / 907 fr |
| C09 | `condition/4`, RQ:214-224 | entité->type, nom, propriété, événement, rôle, relation, coréférence->meme | **pas de clause pour alternative** (« or » en scène devient conjonction), polarité, modalité, portée, nombre (l'option `OEDIPAMAAS_SURETE=nombres` est désactivée) | `compilee` | D | scène avec coord_ou : 6 en / 9 fr, lue en conjonction ; nombres perdus en classe+scène 152 en / 180 fr |
| C10 | `raison/5`, RQ:279-287 | produit les raisons (non_lie, non_couvert, evenement_sans_participant...) | - | `partielle` | D | motifs des partielles : voir divergences/divergences_raisons.csv |
| C11 | `mots_non_couverts` RQ:309-319, `couvert` 330-332, `couvert_soude` 321-325 | contrôle NOUN, VERB, ADJ hors mots fermés/métalangage | **ADV, NUM, PROPN, INTJ/X, PRON/DET mal étiquetés non vérifiés** | `compilee` si seuls ceux-là sont perdus | D | 11D3281 en « Christ » (INTJ) perdu -> type(woman) ; 71F2 « Judges 6-12 » NUM perdu ; 25B fr « allégoriquement » ADV perdu ; adverbes perdus classe+scène 81 en / 62 fr ; INTJ 21 / 8, X 146 / 160 |
| C12 | `parentheses_non_lues`, RQ:338-340, appelé seulement aux clauses scène (l.121) et classe (l.130) | donne la raison pour une parenthèse `facultatif` à mots pleins | autres parenthèses | `partielle` pour facultatif plein (classe/scène) | D + O | facultatif plein silencieux hors classe/scène : genre 22, individu 25, gabarit 37, récit 9 (compilee, en) |
| C13 | `composes`, RQ:241-257 | composés lexicalisés | - | note/raison selon le cas | O | cause fréquente des divergences fr/en (type 'musical box' vs boîte + musique + relation) |
| C14 | `necessaire`, RQ:303-306 | types + noms | relations, rôles, événements | - (requête nécessaire plus faible que suffisante) | D | - |
| C15 | `distinctions`, RQ:274-275 | `distincts` entre noms | - | - | D | - |
| C16 | `heritage` + liens, RQ:373-386 | héritage de personne | - | raison `personne_heritee_non_liee` (partielle) | D | 127 en compilee/fr partielle |
| C17 | `corriger`, `singulier`, `complements_non_lus`, RQ:455-505 | correction lexicale | peut remplacer un mot par son lemme | note `lemme_corrige` (compilee) | D | 69 en compilee à `lemme_corrige` ; 46B354 fr « enseigne » -> type(enseigner) |
| C18 | `analyse_corrigee`, RQ:143-156 | note/1 | - | notes n'empêchent pas compilee | D | - |

## 2. Règles de segmentation (DEF)

| ID | Prédicat (fichier:ligne) | Garde | Jette | Statut | Preuve | Exemples / fréquence |
|---|---|---|---|---|---|---|
| D01 | `segments`, DEF:232-237 | coupe sur `, ; and or et ou &` | la distinction coordination / apposition / liste de synonymes | `compilee` | D | virgule en classe : 498 en `ou` (sur 571) / 678 fr (sur 761) ; and/et en classe : 178 `ou`, 2 `et`, 2 atome (en) ; 218 / 4 / 3 (fr). Apposition : 71B11 « story of Enoch, son of Cain » -> ou ; 92G12 « Lachesis, usually with spindle » -> ou(Lachesis, spindle) ; 71F35 fr « Samson et la mâchoire d'âne » -> ou ; 44B127 fr « le souverain et ses sujets » -> ou ; 41C422 « thé, goûter » -> et(thé, propriété(goûter)) |
| D02 | `segments_complets`, `segment_exemple`, `joindre_sans_nom`, DEF:244-264 | rattache les segments sans nom | le segment « e.g. » (exemples) | `compilee` | D | `perdu_ex_*` compté à part |
| D03 | `defini`, DEF:297 | garde la partie après le dernier « : » | la catégorie avant « : » | `compilee` | D | `perdu_cat_*` : 58 en / 94 fr classes |
| D04 | `distribuer` (ellipse), DEF:272-288 | distribue la tête commune | - | `compilee` | S | non mesuré |
| D05 | `mot_ferme` DEF:356 / `sujets:ferme/2` | mots fermés | mots de classe ouverte à tort fermés | `compilee` | S | non mesuré |

## 3. Règles de prétraitement et de classement (LIB, SUJ)

| ID | Prédicat (fichier:ligne) | Garde | Jette | Statut | Preuve | Exemples / fréquence |
|---|---|---|---|---|---|---|
| L01 | `pretraiter/parentheses`, LIB:43-63 | texte hors parenthèses | exclusion, alternative, résiduel, qualificatif, exemple, variante, type, numéro, renvoi : retirées sans trace | `compilee` | D | compilee en / fr : exclusion 84 / 91, alternative 37 / 28, résiduel 4 / 3, qualificatif 25 / 27, type 36 / 30, variante 140 / 116, renvoi 223 / 251, facultatif vide 16 / 28. 11F2 « Mary (without the Christ-child) » -> nom MARY ; 11I62(JOSHUA) « (not in biblical context) » |
| L02 | `classer`, LIB:76-97 | oriente vers gabarit, récit, numéro, renvoi, nom, exclusion, résiduel, définition, exemple, alternative, qualificatif, variante, type, facultatif | - | - | D | - |
| L03 | `type_de_libelle`, LIB:112-131 | rubrique, concept, attribut, récit, individu, genre, scène, classe | - | - | D | répartition : resultats/csv/statuts.csv |
| L04 | `sujets:parties`, SUJ:84-99 | coupe sur « - » / « ~ » ; la partie `attribut` (« possible attributes: ») n'est jamais lue | attributs possibles | `compilee` | D | partie_attribut présente dans 188 compilee (en et fr) ; parties de gabarit (mg_*) 1 269 en / 1 361 fr tous statuts |

## 4. Règles du lecteur (INT, UD -> assertions)

| ID | Prédicat (fichier:ligne) | Garde | Jette | Statut | Preuve | Exemples / fréquence |
|---|---|---|---|---|---|---|
| I01 | entités, INT:227-248 | type, nom | - | - | D | - |
| I02 | propriétés, INT:288-305 | adjectifs en propriété | - | - | D | - |
| I03 | événements et rôles, INT:307-313, 386-418 | rôles seulement lieu/instrument/agent par cas | autres cas | `compilee` | D | - |
| I04 | relation, INT:315-321 | `nmod`+`case` ; `after/après` exclus | **possessifs pronominaux (his, ses) : aucune relation** | `compilee` | D | « Mercury and his children » (cas Q1, code non relevé ici) ; possessif : 997 en / 307 fr compilee ; 44B127 |
| I05 | alternative, INT:323-340 | lit l'alternative | `condition/4` ne la convertit pas | `compilee` | D | « represented symbolically or allegorically » 24D0 |
| I06 | négation, modalité, INT:446-447, 488-664 | produit polarité/modalité | seulement une raison si lue ; sinon silencieux | `non_prise_en_charge` si lu, sinon `compilee` | D | négations lexicales non détectées dans compilee : ~8-10 (73C72142 « disciples of Christ do not fast often », 45B6 fr « qui n'est pas de service », « non-Christian ») ; drapeau lexical négation 75 en / 9 fr (bruité) |
| I07 | nombre, INT:355-359 | actif seulement avec l'option env | cardinaux, ordinaux | `compilee` | D | nombre présent dans 238 en / 213 fr compilee (drapeau), perdu 152 / 180 en classe+scène |
| I08 | coréférence et apposition, INT:342-351 | -> meme | - | - | D | apposition : 1 943 en / 1 869 fr compilee |
| I09 | portée, ancrage, INT:667- | non converti | portée | `compilee` | S | non mesuré |

## 5. Règles les plus à risque (fréquence sur les compilee)

Classées par produit « fréquence x perte avérée » (population : compilee, en / fr) :
1. **C03 gabarit** : texte ignoré, 2 151 / 675 compilee ; 1 791 / 465 avec mot plein perdu ; 1 027 / 154 où le texte entier est ignoré. (D)
2. **C08 + D01 union en classe** : 682 / 907 classes lues en `ou` ; l'union est exacte pour les listes de synonymes, fausse pour apposition, conjonction ou attribut (251 / 224 classes `ou` avec apposition, 48 / 50 avec possessif, 20 / 29 avec with/avec). (D pour le mécanisme, O pour la fréquence.)
3. **C11 mots non vérifiés** : 2 767 / 1 457 compilee avec au moins un mot plein perdu (hors catégorie/exemple) ; classe+scène : 358 / 333. (D pour la règle, O pour les chiffres, mesure approximative.)
4. **L01 parenthèses jetées sans trace** : 8 catégories, 600 compilee en environ. (D)
5. **I04 possessif, I05 alternative, I07 nombre, I06 négation** : silencieux. (D)
6. **C06 genre** : `ou` de tous les mots (199 / 199). (D)
7. **C05 individu/récit** : par conception, mais perte non signalée dans le statut (D).

## 6. Limites

- La mesure « mot plein perdu » est approximative (faux positifs : pluriels irréguliers, lemmes, composés ; faux négatifs : jetons mal étiquetés).
- Les ellipses (`distribuer`) et la portée ne sont pas mesurées.
- Les drapeaux lexicaux (négation, nombre, quantificateur) sont bruités.
- Aucun décideur n'a été consulté : ce document n'émet aucune recommandation.
