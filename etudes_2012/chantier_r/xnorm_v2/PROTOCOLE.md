# Corpus X-norm, version 2 (canal des sujets) : protocole

Mesure hors banc du critère X-norm de `docs/CANAL_SUJETS.md` (§ 8, élargi par § 7 bis). Corpus produit par
`outils/sujets/acquisition_wikidata.py xnorm2`, figé, rejouable hors ligne depuis `cache/` (rejeu vérifié :
fichiers identiques à l'octet). Aucun banc du projet, aucune référence scellée, aucun moteur n'a été ouvert ou
lancé. La version 1 (`../xnorm/`, 67 titres, P921 seul, 13 classes P31 directes) est gardée intacte.

## 1. Source, date, licence

Wikidata, service SPARQL (`https://query.wikidata.org/sparql`), données CC0. Requêtes du 2026-12-20T17:51:22Z au
2026-12-20T17:56:22Z. Agent utilisateur générique, pause de 2 s entre requêtes. Les réponses brutes sont
dans `cache/` (une entrée par requête, avec sa date).

## 2. Définition (écrite avant toute mesure)

- **Œuvres** : tout élément dont une classe P31 est égale ou sous-classe (P279*) de « œuvre d'art visuel »
  (`wd:Q4502142`). La fermeture n'est pas calculée en une requête (elle dépasse le délai du service) :
  les candidats sont recueillis sans condition de classe, leurs P31 directs sont lus, puis chaque classe distincte est
  testée (`?k wdt:P279* wd:Q4502142`) par lots de 5.
- **Sujet** : P921 (sujet principal) OU P180 (dépeint) pointe vers un élément muni de P1257 dont la notation commence
  par 7, 8, 9 (dont 94 à 98) ou 11H (dont 11HH). La clé garde P921 et P180 **séparés** (`p921_dans_les_divisions`,
  `p180_dans_les_divisions`, plus les totaux `p921_total`, `p180_total` hors divisions compris).
- **Titre** : P1476 de la langue s'il existe, sinon libellé (`rdfs:label`) de la langue ; étiquettes exactement `fr` et
  `en`. Plusieurs P1476 : le premier dans l'ordre des codes.
- **Tirage** : graine `xnorm_2012_v2` (`random.Random("xnorm_2012_v2")`), n cible 200. Le français autant
  que possible : candidats fr triés par qid, mélangés, pris dans cet ordre jusqu'à la cible ; l'anglais complète
  (même générateur, mélange suivant). Une œuvre n'apparaît qu'une fois ; deux titres identiques (forme normalisée :
  NFC, apostrophes U+2019/U+02BC → U+0027, espaces réduits, minuscules) : seul le premier tiré est gardé.
  `id` = `xnorm2-<langue>-<rang>` (rang après tri par langue puis qid).
- **Circularité** (source commune avec L2) : un titre est marqué `circulaire_L2` quand sa forme normalisée égale celle
  d'un libellé ou alias fr/en, dans l'extrait L2 v2, d'un sujet de l'œuvre (P921 ou P180). `circulaire_table` : idem,
  mais seulement pour un sujet **non exclu** par la liste fermée de classes d'œuvre de § 7 bis (c'est-à-dire un
  libellé qui sera effectivement dans la table). La clé donne la ou les propriétés par lesquelles l'égalité a lieu.
  L'égalité est celle de la forme normalisée ci-dessus, plus simple que la normalisation déclarée du canal (§ 4).

## 3. Requêtes (modèles ; texte intégral dans `comptes.json`, clé `requetes`)

Candidats (une requête, toute classe) :

```
SELECT DISTINCT ?w ?p ?s ?c WHERE { VALUES ?p { wdt:P921 wdt:P180 } ?w ?p ?s . ?s wdt:P1257 ?c . FILTER(REGEX(?c, "^(7|8|9|11H)")) }
```

classes P31 des candidats (lots de 100) :

```
SELECT ?w ?k WHERE { VALUES ?w { wd:Q249449 wd:Q323032 wd:Q377810 wd:Q400104 wd:Q591762 wd:Q667202 wd:Q984058 wd:Q1408753 wd:Q1445107 wd:Q1634112 wd:Q1863885 wd:Q2294441 wd:Q3013303 wd:Q3701418 wd:Q3701421 wd:Q3701422 wd:Q3709305 wd:Q4892475 wd:Q5237905 wd:Q5968050 wd:Q6809943 wd:Q6943602 wd:Q7840471 wd:Q11685128 wd:Q14425553 wd:Q14425558 wd:Q15627841 wd:Q17176983 wd:Q17337965 wd:Q17339393 wd:Q17484654 wd:Q17524354 wd:Q17901354 wd:Q18191633 wd:Q18339470 wd:Q18542551 wd:Q18573291 wd:Q18573910 wd:Q18574271 wd:Q18575300 wd:Q18601033 wd:Q18686596 wd:Q18809806 wd:Q18818955 wd:Q19177855 wd:Q19218642 …
```

sous-classes de Q4502142 (lots de 5 classes) :

```
SELECT ?k WHERE { VALUES ?k { wd:Q11424 wd:Q24862 wd:Q33506 wd:Q46686 wd:Q48634 } ?k wdt:P279* ?t . FILTER(?t = wd:Q4502142) }
```

titres (lots de 100) :

```
SELECT ?w ?langue ?type ?txt WHERE { VALUES ?w { wd:Q323032 wd:Q377810 wd:Q591762 wd:Q667202 wd:Q984058 wd:Q1408753 wd:Q1445107 wd:Q1863885 wd:Q2294441 wd:Q3013303 wd:Q3701418 wd:Q3701421 wd:Q3701422 wd:Q3709305 wd:Q4892475 wd:Q5237905 wd:Q5968050 wd:Q6809943 wd:Q7840471 wd:Q11685128 wd:Q14425553 wd:Q14425558 wd:Q15627841 wd:Q17176983 wd:Q17337965 wd:Q17339393 wd:Q17484654 wd:Q17524354 wd:Q18191633 wd:Q18339470 wd:Q18542551 wd:Q18573291 wd:Q18573910 wd:Q18574271 wd:Q18575300 wd:Q18601033 wd:Q18686596 wd:Q18809806 wd:Q18818955 wd:Q19388120 wd:Q19911869 wd:Q19912549 wd:Q19912748 wd:Q19939091 wd: …
```

totaux P921/P180 par œuvre (lots de 100) :

```
SELECT ?w ?p (COUNT(DISTINCT ?t) AS ?n) WHERE { VALUES ?w { wd:Q323032 wd:Q377810 wd:Q591762 wd:Q667202 wd:Q984058 wd:Q1408753 wd:Q1445107 wd:Q1863885 wd:Q2294441 wd:Q3013303 wd:Q3701418 wd:Q3701421 wd:Q3701422 wd:Q3709305 wd:Q4892475 wd:Q5237905 wd:Q5968050 wd:Q6809943 wd:Q7840471 wd:Q11685128 wd:Q14425553 wd:Q14425558 wd:Q15627841 wd:Q17176983 wd:Q17337965 wd:Q17339393 wd:Q17484654 wd:Q17524354 wd:Q18191633 wd:Q18339470 wd:Q18542551 wd:Q18573291 wd:Q18573910 wd:Q18574271 wd:Q18575300 wd:Q18601033 wd:Q18686596 wd:Q18809806 wd:Q18818955 wd:Q19388120 wd:Q19911869 wd:Q19912549 wd:Q19912748 wd:Q1 …
```

## 4. Comptes

```json
{
 "candidats_toute_classe_distincts": 356,
 "oeuvres_d_art_visuel_eligibles_distinctes": 251,
 "classes_p31_distinctes_des_candidats": 83,
 "classes_p31_sous_classes_de_Q4502142": 32,
 "oeuvres_avec_titre_fr": 111,
 "oeuvres_avec_titre_en": 218,
 "oeuvres_avec_titre_fr_ou_en": 232,
 "tires_fr": 70,
 "tires_en": 110,
 "tires_total": 180,
 "cible": 200,
 "cible_atteinte": false,
 "par_langue_et_propriete": {
  "fr": {
   "avec_p921": 19,
   "avec_p180": 60,
   "p921_seul": 10,
   "p180_seul": 51,
   "p921_et_p180": 9
  },
  "en": {
   "avec_p921": 50,
   "avec_p180": 82,
   "p921_seul": 28,
   "p180_seul": 60,
   "p921_et_p180": 22
  }
 },
 "par_propriete_total": {
  "avec_p921": 69,
  "avec_p180": 142,
  "p921_seul": 38,
  "p180_seul": 111,
  "p921_et_p180": 31
 },
 "circulaires_titre_egal_libelle_ou_alias_L2_du_sujet": {
  "total": 16,
  "par_langue": {
   "fr": 4,
   "en": 12
  },
  "par_propriete_de_l_egalite": {
   "p921": 9,
   "p180": 10
  },
  "dont_avec_un_sujet_non_exclu_par_la_liste_fermee_des_classes_d_oeuvre": {
   "total": 3,
   "par_langue": {
    "fr": 1,
    "en": 2
   }
  }
 },
 "sujets_distincts_dans_corpus": 169,
 "oeuvres_avec_sujet_hors_divisions_ou_sans_p1257": 134,
 "par_source_titre": {
  "P1476": 70,
  "label": 110
 },
 "par_division_du_sujet_oeuvre_sujet": {
  "11H": 31,
  "11HH": 25,
  "7": 270,
  "8": 6,
  "9(hors 94-98)": 75,
  "94-98": 20
 }
}
```

Classes P31 des œuvres tirées (QID, libellés fr/en, effectif) : voir `comptes.json`, `par_classe_p31_art_visuel`.

## 5. Écarts et limites (à déclarer avec toute mesure)

- **Effectif** : 180 titres tirés pour une cible de 200 ; cible NON atteinte : le corpus est le maximum disponible avec cette définition. Éligibles : 251 œuvres ; avec un titre fr ou en : 232 ; tirés fr/en : 70/110.
- **P921 et P180 sont bruités** : le premier est un « sujet principal » renseigné par des contributeurs, parfois large ou
  multiple ; le second (« dépeint ») est plus large encore : un élément dépeint n'est pas forcément ce que le titre
  désigne (un portrait de donateur au pied d'une Crucifixion). La référence est de **compatibilité**, non une vérité ;
  une œuvre à plusieurs sujets est un ensemble. Les deux propriétés sont séparées dans la clé : on peut mesurer
  chacune, ou seulement P921 (référence la plus proche de l'intention de § 8).
- **Circularité** : 16 titres sur 180 égalent un libellé ou alias L2 d'un sujet (fr 4, en 12) ; dont 3 via un libellé qui restera dans la table après exclusion des classes d'œuvre. Ils gonflent la précision
  (source commune Wikidata) ; à publier à part.
- **Un libellé `fr` peut être une copie du titre original** (non vérifiable ici).
- Rang non déprécié seulement (`wdt:`). Étiquettes `fr-ca`, `en-gb` etc. écartées.
- Les œuvres qui sont elles-mêmes munies de P1257 (la table v1 de L2) restent éligibles ici : sujet et œuvre peuvent
  coïncider dans l'extrait ; le constructeur de table exclut les œuvres de L2 (§ 7 bis), pas ce corpus.
- Pas de témoins métaphoriques ici (§ 8 : ≥ 20 à écrire avant, séparément).
- La clé `cle_SCELLEE_xnorm.jsonl` ne doit pas être ouverte avant la mesure ; `entree_sujets.jsonl` est l'entrée de la
  commande (`{id, langue, titre}`) ; `corpus.jsonl` contient aussi la référence (ne pas le donner au moteur).

## 6. Empreintes des fichiers (sha256)

```
a3e41d10633a7000380108ab91806727f7824dc2ab16d4cbd6a52b3d1672691f  corpus.jsonl
9f0f045a04749b7080313fcceda4e039bcc4729f68d07db2a12c0b7e6fede4bc  entree_sujets.jsonl
2cf39ad3f9b0004174e537da78c2e32f745dca2b0c157c9537bbbed63e213ad9  cle_SCELLEE_xnorm.jsonl
b24b3cb1fe39609de60651c0052146dd55d1adeee1d2adaef435cbfbd7f8abb6  EMPREINTES.tsv
```

`EMPREINTES.tsv` : `id` et sha256 du titre normalisé (même convention que `etudes/chantier_r_2012/notices`).
Rejeu : `python3 -I outils/sujets/acquisition_wikidata.py xnorm2 --hors-ligne`.
