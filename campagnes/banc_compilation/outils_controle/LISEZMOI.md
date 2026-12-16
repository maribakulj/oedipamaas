# Contrôle de conformité structurelle des fiches (règle R-F1)

Une mesure distincte de l'accord entre annotateurs : deux annotateurs peuvent écrire le même Φ, et ce Φ peut être faux
(`CHANGEMENTS_V2_1.md`, § 6 F1 : 31D172 « ugly old woman, hag »).

Langage : Python, analyseur externe des fiches JSON, indépendant du moteur (bibliothèque standard seulement).

## La règle R-F1 et ses sources

Dossier des sources : `/home/user/donnees/etudes/compilation_A_1412/banc/guide_v2_1/`.

- `GUIDE_ANNOTATION.md` § 3.1 (`enumeration`) : « Dans Φ. Un seul référent, dont le type est l'union des termes » ; une
  figure d'un seul terme suffit.
- § 3.2 (`variante_alternative`) : synonymes = union des termes sur un même référent ; alternative entre deux
  structures = une disjonction de groupes d'éléments (`disjonctions`).
- § 5.12 : les deux formes d'écriture, `schema_controle` (éléments et `disjonctions`) et `nr1` (où le connecteur `ou`
  est l'équivalent de `disjonctions`, et un type `{"union": [...]}` celui d'une union).
- § 2.2 (l'étendue d'une construction D1) et § 5.13 (les `mots` d'un élément) : deux sous-chaînes exactes du libellé.
- `CHANGEMENTS_V2_1.md` § 6 F1 : le contrôle recommandé.

**R-F1.** Pour chaque construction dont la fonction choisie est `enumeration` ou `variante_alternative`, le Φ de la
lecture contient :

- (a) une union d'au moins deux termes, portée par un élément dont les `mots` sont **l'étendue** de la construction ; ou
- (b) une disjonction (`disjonctions`, ou `ou` en nr1) dont **au moins deux branches** contiennent chacune un élément
  dont les `mots` sont dans l'étendue.

Sinon la construction est non conforme.

**La fonction choisie.** `lectures[].choix[id].fonction` si la lecture le donne ; sinon l'unique fonction de la
construction. Le contrôle se fait lecture par lecture (11Q73213 : l'énumération dans l'une, la coprésence dans l'autre ;
la coprésence est sans objet pour R-F1). Les lectures écartées ne sont pas contrôlées.

**Le rattachement d'un élément à une construction** se fait par le texte, car le schéma ne donne aucun identifiant
commun : `mots` de l'élément et `etendue` de la construction sont comparés, sur des frontières de mots. Quatre cas :
`egal`, `dans` (une partie de l'étendue), `englobe` (l'élément couvre l'étendue et davantage), `sans_mots` (élément
hérité, § 5.11) ; sinon `hors`.

## Verdicts

| verdict | sens |
|---|---|
| `conforme` | (a) ou (b) est établi sûrement |
| `non_conforme` | ni (a) ni (b), et aucun doute de rattachement : aucune union ni disjonction ne correspond à l'étendue |
| `indetermine` | le rattachement n'est pas décidable (voir ci-dessous), avec sa raison |
| `sans_objet` | aucune construction visée dans le choix des lectures, ou une exception du guide |

Le verdict d'une unité est le plus grave de ses constructions évaluées : non_conforme, puis indetermine, conforme,
sans_objet. Le détail par construction et par lecture est dans le champ `construction`.

**Cas indéterminés** (jamais tranchés) : une union portée par un élément sans `mots` ; une union dont les mots
n'occupent qu'une partie de l'étendue ; une union dont les mots englobent l'étendue ; une disjonction dont une branche
n'est que « possiblement » rattachée ; une construction à plusieurs fonctions sans `choix` dans la lecture ; un Φ ou une
fiche illisible.

## Exceptions prévues par le guide (les seules)

- **§ 3.10 (titre d'une œuvre).** « La catégorie dont le titre est l'espèce (« contes et contes de fées : Le Chat
  botté ») garde ses constructions (le D1, le D9 `categorie`), mais n'est pas un référent […] Elle entre dans la
  `reference` du `source_texte` », reprise « telle quelle ». Si l'étendue est dans la `reference` (ou les `mots`) d'un
  élément `source_texte`, le verdict est `sans_objet`. Tension relevée : § 5.2 prend « contes et contes de fées » comme
  exemple d'union ; les fiches C et D du pilote écrivent cette union, et sont conformes par (a).
- **§ 5.9 (partie facultative ou d'exemples).** Elle va dans `elements_facultatifs`, hors de Φ, et ne donne aucune
  construction. Si l'étendue est dans les `mots` d'un élément facultatif de la lecture, le verdict est `sans_objet`.
  (Une construction relevée là est déjà une erreur de relevé du guide, que R-F1 ne mesure pas.)

Aucune autre exception n'est codée. En particulier, une énumération dans l'aspect d'un `theme` (§ 4.3) reste soumise à
R-F1 : le guide n'en dispense pas.

## Limites

- Un rattachement par le texte n'est pas un lien structurel : si deux éléments ont les mêmes mots ou des mots
  contenus l'un dans l'autre, le contrôle ne les distingue pas. Une répétition de mots dans le libellé peut rattacher
  un élément à la mauvaise construction.
- Une disjonction conforme exige deux branches rattachées à l'étendue ; le contrôle ne vérifie pas que chaque branche
  porte **un terme différent** de la construction (non décidable sans analyse du libellé), ni qu'elles couvrent tous
  les termes.
- Le contrôle ne dit rien de la justesse du reste de Φ, ni du choix entre union et disjonction ; il n'applique pas la
  consigne du § 5.2 (« ne décomposez pas un terme d'union »). Il n'évalue pas non plus le choix de la fonction
  (énumération ou synonymes ou coprésence) : il prend la fonction écrite dans la fiche.
- En nr1, une union ou un `ou` sous un `non` compte comme ailleurs.
- La nécessité de relever une énumération que la fiche n'a pas relevée (déclencheur D1 oublié) n'est pas contrôlée : le
  contrôle part des constructions de la fiche.
- La fiche n'est pas validée contre le schéma : lancer le validateur de schéma séparément. Le contrôle lit seulement
  `unite`, `constructions`, `lectures` (`choix`, `phi`, `elements_facultatifs`).

## Usage

```
export LANG=C.UTF-8 LC_ALL=C.UTF-8
python3 -I controle_conformite.py --fiches A.json [B.json …] --sortie dossier/
```

Chaque fichier d'entrée est une liste de fiches ou une fiche seule. Sortie : `dossier/<id de l'unité>.json` par unité
({id, notation, langue, annotateur, regle: "R-F1", verdict, construction, raison, fichier_source}), et
`dossier/_RESUME.json` (comptes, non conformes, indéterminés). Un identifiant d'unité en double dans un même appel est
une erreur (code 2). L'option `--echec-si-non-conforme` donne le code 1 s'il y a un non conforme. Les entrées ne sont
jamais modifiées.

## Contre-épreuves

`contre_epreuves/` : 20 fiches faites à la main d'après le guide (6 non conformes, 6 conformes dont l'union, la
disjonction, l'ambiguïté à deux lectures et la forme nr1, 4 sans objet dont les deux exceptions, 4 indéterminées),
et `ATTENDU.json` (verdict attendu et motif du guide). Elles ont été écrites avant la première exécution du contrôle ;
`in04` a été ajoutée ensuite, quand j'ai durci la règle (a) (union dont les mots n'occupent qu'une partie de l'étendue :
indéterminée) : cette règle vient de l'exigence « un seul référent, l'union des termes » du § 3.1, pas d'une sortie.
Le champ `representabilite` des contre-épreuves est un bouchon, hors de R-F1.

Lancer : `python3 -m pytest -q test_contre_epreuves.py` (compare chaque verdict à `ATTENDU.json`, qui ne se modifie pas
d'après les sorties du contrôle).
