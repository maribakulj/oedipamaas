# Corpus X-norm (canal des sujets) : protocole

Mesure hors banc du critère X-norm de `docs/CANAL_SUJETS.md` (§ 8). Corpus produit par
`outils/sujets/acquisition_wikidata.py xnorm`, figé, rejouable hors ligne depuis `cache/` (rejeu vérifié : les quatre
fichiers de sortie sont identiques à l'octet). Aucun banc du projet, aucune référence scellée, aucun moteur n'a été
ouvert ou lancé.

## 1. Source, date, licence

Wikidata, service SPARQL (`https://query.wikidata.org/sparql`), données CC0. Requêtes du 2026-12-20 (17:26 UTC). Agent
utilisateur générique, pause de 2 s entre requêtes. Les réponses brutes sont dans `cache/` (une entrée par requête, avec
sa date).

## 2. Classes d'œuvres (écrites avant la mesure ; instance de, P31 direct, sans sous-classes)

Q3305213 painting, Q93184 drawing, Q11060274 print, Q860861 sculpture, Q18218093 etching print, Q22669139 fresco,
Q132137 icon, Q133067 mosaic, Q184296 tapestry, Q44740228 wall hanging, Q104438958 lost painting, Q5299612
double-sided painting, Q15727816 painting series. (La liste a été fixée après un décompte des classes présentes parmi les
œuvres à P921 pointant vers P1257 ; elle n'a pas été modifiée pour obtenir un effectif.)

## 3. Requêtes exactes

Éligibilité (une requête) :

```
SELECT DISTINCT ?w ?s ?c ?k WHERE { VALUES ?k { wd:Q104438958 wd:Q11060274 wd:Q132137 wd:Q133067 wd:Q15727816 wd:Q18218093 wd:Q184296 wd:Q22669139 wd:Q3305213 wd:Q44740228 wd:Q5299612 wd:Q860861 wd:Q93184 } ?w wdt:P31 ?k . ?w wdt:P921 ?s . ?s wdt:P1257 ?c . FILTER(REGEX(?c, "^(7|8|9|11H)")) }
```

Titres (lots de 100 œuvres, `VALUES ?w { wd:Q… }`) :

```
SELECT ?w ?langue ?type ?txt WHERE { VALUES ?w { … } { ?w wdt:P1476 ?txt . BIND("P1476" AS ?type) } UNION { ?w rdfs:label ?txt . BIND("label" AS ?type) } BIND(LANG(?txt) AS ?langue) FILTER(?langue IN ("fr", "en")) }
```

Nombre de P921 par œuvre (même découpage ; sert à repérer les œuvres dont le P921 sort des divisions) :

```
SELECT ?w (COUNT(DISTINCT ?t) AS ?n) WHERE { VALUES ?w { … } ?w wdt:P921 ?t } GROUP BY ?w
```

Le texte intégral des 5 requêtes est dans `comptes.json` (clé `requetes`). Divisions retenues : notation P1257 commençant
par 7, 8, 9 (dont 94 à 98), 11H (dont 11HH).

## 4. Tirage

- Titre d'une œuvre dans une langue : P1476 de cette langue s'il existe, sinon libellé (`rdfs:label`) de cette langue ;
  plusieurs P1476 : le premier dans l'ordre des codes. Seules les étiquettes de langue exactement `fr` et `en`.
- Graine : `xnorm_2012_v1` (`random.Random("xnorm_2012_v1")`), écrite avant le tirage. Candidats triés par qid, mélangés
  une fois par langue (fr d'abord, puis en, avec le même générateur).
- Cibles : n = 300, dont 150 fr si possible, le reste en.
- Exclusions : une œuvre n'apparaît qu'une fois (une seule langue) ; deux titres identiques entre eux (forme normalisée
  NFC, apostrophes U+2019/U+02BC → U+0027, espaces réduits, minuscules) : seul le premier tiré est gardé.
- Les qid sont ordonnés par langue puis par qid ; `id` = `xnorm-<langue>-<rang>`.

## 5. Comptes

| | valeur |
|---|---|
| œuvres éligibles distinctes (classes § 2, P921 → P1257 dans les divisions) | 105 |
| dont avec un titre fr / avec un titre en (au moins un des deux : 95) | 36 / 92 |
| **tirées au total** | **67** (cible 300 : non atteinte, le corpus est le maximum disponible) |
| tirées fr / en | 17 / 50 (cible fr 150 : non atteinte) |
| source du titre : P1476 / libellé | 23 / 44 |
| sujets Wikidata distincts | 23 |
| œuvres à plusieurs sujets dans les divisions | 4 |
| œuvres dont P921 contient aussi des sujets hors divisions (ou sans P1257) | 6 |
| classe : peinture / autres | 57 / 10 |
| division du sujet (œuvre, sujet) : 7 / 9 hors 94-98 / 11H / 11HH / 8 | 50 / 15 / 6 / 1 / 1 |

Titres répétés dans l'ensemble des œuvres éligibles : 16 formes normalisées reviennent plusieurs fois ; c'est la
déduplication et l'unicité par œuvre qui font passer de 95 œuvres titrées à 67.

**Écart avec la spécification (§ 8 : n ≥ 200).** Le critère n ≥ 200 est inatteignable avec cette définition : le
réservoir Wikidata ne contient que 105 œuvres de ces classes (179 à 181 œuvres de toute classe, 328 œuvres de
peinture/dessin/estampe/sculpture dont P921 pointe un P1257 de n'importe quelle division). Aucun élargissement n'a été
choisi ici ; la décision revient à l'orchestrateur.

## 6. Limites (à déclarer avec toute mesure)

- **P921 est bruité** : « sujet principal » est renseigné par des contributeurs, parfois large (le personnage au lieu de
  l'épisode), parfois à plusieurs valeurs. La référence est une référence de **compatibilité**, non une vérité.
  Une œuvre à plusieurs sujets dans les divisions a toutes ces notations dans la clé : à traiter comme un ensemble.
- **Source commune avec L2** : la table (L2) et la référence viennent de Wikidata. Sur ce corpus, 8 titres sur 67
  (forme normalisée) égalent un libellé ou alias fr/en de l'élément sujet dans l'extrait L2 ; cette circularité gonfle
  la précision par rapport à une source indépendante. Les titres eux-mêmes viennent aussi de Wikidata (libellés
  souvent repris de la collection d'origine).
- **Un libellé `fr` peut être une simple copie du titre original** (non vérifiable ici).
- Les œuvres à P1257 propres (24 283 peintures dans les divisions) ne sont pas ce corpus ; mais **la table L2 les
  contient** : voir MANIFESTE de L2 (les libellés de L2 sont majoritairement des titres de tableaux, non des noms de
  sujets). C'est une source supplémentaire de circularité.
- Pas de témoins métaphoriques ici (§ 8 : ≥ 20 à écrire avant, séparément).
- n = 67 : les intervalles (Wilson) seront larges ; le corpus est trop petit pour comparer des variantes finement.
- Rang non déprécié seulement (`wdt:`) ; titres en `fr-ca`, `en-gb` etc. écartés.
- La clé `cle_SCELLEE_xnorm.jsonl` ne doit pas être ouverte avant la mesure ; `entree_sujets.jsonl` est l'entrée de la
  commande (`{id, langue, titre}`) ; `corpus.jsonl` contient aussi la référence (ne pas le donner au moteur).

## 7. Empreintes des fichiers (sha256)

```
1cd107b00bfac5173fc4ca8dfe34e02e0142077ddcaf271daf91e14f37bff731  corpus.jsonl
b8731a1215b9fe5c6573a5f1b92cbeb197983fb911dcba29c3df0b844f34e5ed  entree_sujets.jsonl
4a453f62354500652b8ab16d5e78b1cb49130352e995cff1519f879807bd051a  cle_SCELLEE_xnorm.jsonl
d76bbdb5f9f6992b8209d3c4a303cfbc30bf32b47cf269d24217b57ce224578b  EMPREINTES.tsv
```

`EMPREINTES.tsv` : `id` et sha256 du titre normalisé (même convention que `etudes/chantier_r_2012/notices`).
Rejeu : `python3 -I outils/sujets/acquisition_wikidata.py xnorm --hors-ligne`.
