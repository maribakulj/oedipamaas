# Feuille d'annotation lexicale, jugement 1 : le mot français et ce sens

## Question

« Le mot français donné a-t-il ce sens, dans cette catégorie grammaticale ? »

## Règles

- Juge d'après ta connaissance du français. Les mots anglais et la glose ne servent qu'à décrire le sens ; ils ne prouvent rien.
- oui : le mot est employé en français avec ce sens (même spécialisé, rare ou vieilli, mais attesté).
- non : le mot n'a pas ce sens. Donne un motif.
- indecidable : tu ne peux pas trancher après réflexion (mot trop rare, sens trop vague). Ne l'emploie pas par prudence.
- Les majuscules et les minuscules comptent : la ou les formes données sont celles à juger.

## Motifs (si non)

- `autre_sens` : le mot existe dans cette catégorie, mais avec d'autres sens (pas celui-ci)
- `sens_voisin` : le mot a un sens proche (plus général, plus précis ou apparenté), mais pas exactement celui-ci
- `autre_categorie` : le mot existe en français, mais pas dans cette catégorie grammaticale
- `autre_casse` : ce sens est celui d'une forme écrite avec une autre casse (nom propre, sigle, majuscule), pas du mot tel qu'il est écrit en minuscules
- `mot_absent` : le mot n'existe pas en français sous cette forme
- `autre` : autre (préciser)

## Format de réponse

Réponse attendue : un fichier JSON, une liste d'objets, un par élément de la feuille : {id, reponse, motif (seulement si reponse vaut non), justification}.

- `id` : l'identifiant opaque de l'élément, recopié
- `reponse` : oui | non | indecidable
- `motif` : un des codes de motifs_si_non ; absent si la réponse n'est pas non
- `justification` : une ligne

```json
[
 {
  "id": "00000000",
  "reponse": "oui",
  "justification": "..."
 },
 {
  "id": "00000001",
  "reponse": "non",
  "motif": "autre_sens",
  "justification": "..."
 }
]
```

## Éléments (15)

### 1. `b9974fca`

- mot français : « sous-entendu » (adjectif)
- sens proposé :
  - lemmes anglais : silent, tacit, understood
  - glose : implied by or inferred from actions or statements; "gave silent consent"; "a tacit agreement"; "the understood provisos of a custody agreement"
  - sens voisin (adjectif proche) : implicit, inexplicit ; glose : implied though not directly expressed; inherent in the nature of something; "an implicit agreement not to raise the subject"; "there was implicit criticism in his voice"; "anger was implicit in the argument"; "the oak is implicit in the acorn"

### 2. `776e8529`

- mot français : « lacet » (nom)
- sens proposé :
  - lemmes anglais : lace
  - glose : a delicate decorative fabric woven in an open web of symmetrical patterns
  - hyperonyme : fabric, cloth, material, textile ; glose : artifact made by weaving or felting or knitting or crocheting natural or synthetic fibers; "the fabric in the curtains was light and semitransparent"; "woven cloth originated in Mesopotamia around 5000 BC"; "she measured off enough material for a dress"

### 3. `e546c2b0`

- mot français : « suspicion » (nom)
- sens proposé :
  - lemmes anglais : suspicion, suspiciousness
  - glose : being of a suspicious nature; "his suspiciousness destroyed his marriage"
  - hyperonyme : distrust, distrustfulness, mistrust ; glose : the trait of not trusting others

### 4. `954ca221`

- mot français : « agence » (nom)
- sens proposé :
  - lemmes anglais : agency, federal agency, government agency, bureau, office, authority
  - glose : an administrative unit of government; "the Central Intelligence Agency"; "the Census Bureau"; "Office of Management and Budget"; "Tennessee Valley Authority"
  - hyperonyme : administrative unit, administrative body ; glose : a unit with administrative responsibilities

### 5. `47ad9b51`

- mot français : « tirage » (nom)
- sens proposé :
  - lemmes anglais : circulation
  - glose : number of copies of a newspaper or magazine that are sold; "by increasing its circulation the newspaper hoped to increase its advertising"
  - hyperonyme : count ; glose : the total number counted; "a blood count"

### 6. `e4986f3f`

- mot français : « bascule » (nom)
- sens proposé :
  - lemmes anglais : balance beam, beam
  - glose : a gymnastic apparatus used by women gymnasts
  - hyperonyme : gymnastic apparatus, exerciser ; glose : sports equipment used in gymnastic exercises

### 7. `111baab0`

- mot français : « xi » (nom)
- sens proposé :
  - lemmes anglais : eleven, 11, XI
  - glose : the cardinal number that is the sum of ten and one
  - hyperonyme : large integer ; glose : an integer equal to or greater than ten

### 8. `31e79d27`

- mot français : « société secrète » (nom)
- sens proposé :
  - lemmes anglais : secret society
  - glose : a society that conceals its activities from nonmembers
  - hyperonyme : association ; glose : a formal organization of people or groups of people; "he joined the Modern Language Association"

### 9. `569b9a39`

- mot français : « régicide » (nom)
- sens proposé :
  - lemmes anglais : regicide
  - glose : someone who commits regicide; the killer of a king
  - hyperonyme : killer, slayer ; glose : someone who causes the death of a person or animal

### 10. `5632ea03`

- mot français : « pioche » (nom)
- sens proposé :
  - lemmes anglais : stock, caudex
  - glose : persistent thickened stem of a herbaceous perennial plant
  - hyperonyme : stalk, stem ; glose : a slender or elongated structure that supports a plant or fungus or a plant part or plant organ

### 11. `685b80e4`

- mot français : « Lancelot » (nom)
- sens proposé :
  - lemmes anglais : Lancelot, Sir Lancelot
  - glose : (Arthurian legend) one of the knights of the Round Table; friend of King Arthur until (according to some versions of the legend) he became the lover of Arthur's wife Guinevere
  - hyperonyme : (aucun)

### 12. `ee75354e`

- mot français : « allier » (verbe)
- sens proposé :
  - lemmes anglais : intercede, mediate, intermediate, liaise, arbitrate
  - glose : act between parties with a view to reconciling differences; "He interceded in the family dispute"; "He mediated a settlement"
  - hyperonyme : negociate, negotiate, talk terms ; glose : discuss the terms of an arrangement; "They negotiated the sale of the house"

### 13. `5cf06489`

- mot français : « pic-vert » (nom)
- sens proposé :
  - lemmes anglais : woodpecker, peckerwood, pecker
  - glose : bird with strong claws and a stiff tail adapted for climbing and a hard chisel-like bill for boring into wood for insects
  - hyperonyme : piciform bird ; glose : any of numerous nonpasserine insectivorous climbing birds usually having strong bills for boring wood

### 14. `e28608b7`

- mot français : « sable » (verbe)
- sens proposé :
  - lemmes anglais : sandpaper, sand
  - glose : rub with sandpaper; "sandpaper the wooden surface"
  - hyperonyme : smooth, smoothen ; glose : make smooth or smoother, as if by rubbing; "smooth the surface of the wood"

### 15. `1d834b01`

- mot français : « RAM » (nom)
- sens proposé :
  - lemmes anglais : Aries, Ram
  - glose : (astrology) a person who is born while the sun is in Aries
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"
