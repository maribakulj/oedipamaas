# Feuille d'annotation lexicale, jugement 2a : le mot anglais et le mot français

## Question

« Le mot anglais proposé est-il une traduction correcte d'un sens du mot français ? »

## Règles

- oui : un bon dictionnaire bilingue donnerait ce mot anglais comme équivalent du mot français, pour au moins un sens du mot français.
- non : le mot anglais n'est pas un équivalent (trop général, trop précis, apparenté seulement, sans rapport, ou mal formé). Donne un motif.
- indecidable : tu ne peux pas trancher après réflexion.
- L'indication jointe, quand il y en a, n'est qu'une aide : elle peut être fausse ou incomplète.

## Motifs (si non)

- `sans_rapport` : le mot anglais n'a aucun rapport de sens avec le mot français
- `sens_voisin` : le mot anglais est trop général, trop précis ou seulement apparenté
- `autre_categorie` : le mot anglais traduit un mot français d'une autre catégorie grammaticale
- `forme_fautive` : le mot anglais n'est pas un mot anglais ou est mal formé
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
  "motif": "sans_rapport",
  "justification": "..."
 }
]
```

## Éléments (15)

### 1. `7684cad9`

- mot français : « jour » (nom)
- mot anglais : « day »
- indication jointe à la traduction : Date particulière du calendrier | Jour de la semaine | Période de vingt-quatre heures | Période durant laquelle le soleil apporte sa lumière | Unité de mesure du temps

### 2. `180ff9a7`

- mot français : « rapidité » (nom)
- mot anglais : « quickness »
- indication jointe à la traduction : (aucune)

### 3. `f0f9046d`

- mot français : « requête » (nom)
- mot anglais : « effort »
- indication jointe à la traduction : Demande écrite ou verbale (sens général)

### 4. `3f18f399`

- mot français : « requête » (nom)
- mot anglais : « exertion »
- indication jointe à la traduction : Demande écrite ou verbale (sens général)

### 5. `0442091a`

- mot français : « pignouf » (nom)
- mot anglais : « oaf »
- indication jointe à la traduction : (aucune)

### 6. `adfbc46c`

- mot français : « antipathie » (nom)
- mot anglais : « repugnance »
- indication jointe à la traduction : Aversion, répugnance naturelle et non raisonnée pour quelqu’un, pour quelque chose

### 7. `ce595e25`

- mot français : « calotte glaciaire » (nom)
- mot anglais : « ice cap »
- indication jointe à la traduction : (aucune)

### 8. `22416764`

- mot français : « fermeture Éclair » (nom)
- mot anglais : « zip »
- indication jointe à la traduction : (aucune)

### 9. `69fdd1ac`

- mot français : « porte » (nom)
- mot anglais : « door »
- indication jointe à la traduction : (Menuiserie) ouverture qui permet le passage dans un mur de maison | Élément qui ferme certains meubles ou certaines constructions servant à divers usages

### 10. `c8095f90`

- mot français : « cravache » (nom)
- mot anglais : « whip »
- indication jointe à la traduction : (aucune)

### 11. `f6763061`

- mot français : « vaticinateur » (nom)
- mot anglais : « vaticinator »
- indication jointe à la traduction : (aucune)

### 12. `baf46aaf`

- mot français : « jet » (nom)
- mot anglais : « throw »
- indication jointe à la traduction : Action de jeter.

### 13. `8536c032`

- mot français : « chardonneret » (nom)
- mot anglais : « goldfinch »
- indication jointe à la traduction : oiseau passereau

### 14. `36d35e44`

- mot français : « patrimoine » (nom)
- mot anglais : « patrimony »
- indication jointe à la traduction : (aucune)

### 15. `0c189d49`

- mot français : « génie » (nom)
- mot anglais : « angel »
- indication jointe à la traduction : Entité magique bonne ou mauvaise ayant une influence sur la destinée | Personne qui par ses conseils influe sur la vie d’une autre
