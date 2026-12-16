# Feuille d'annotation lexicale, jugement 2b : le sens visé et le mot traduit

## Question

« Le synset visé correspond-il à un sens du mot français pour lequel le mot anglais est une traduction correcte ? »

## Règles

- oui : le sens décrit (lemmes anglais et glose) est le sens du mot français que traduit le mot anglais.
- non : le synset décrit un autre sens du mot anglais, ou un sens voisin, ou une autre catégorie. Donne un motif.
- indecidable : tu ne peux pas trancher après réflexion.

## Motifs (si non)

- `autre_sens_du_mot_anglais` : le synset décrit un autre sens du mot anglais, pas celui qui traduit le mot français
- `sens_voisin` : le synset est un sens proche (plus général ou plus précis) de celui qui est traduit
- `autre_categorie` : le synset est d'une autre catégorie grammaticale que le mot traduit
- `autre_casse` : le synset est celui d'une forme anglaise à autre casse (nom propre, sigle)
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
  "motif": "autre_sens_du_mot_anglais",
  "justification": "..."
 }
]
```

## Éléments (15)

### 1. `7de19a57`

- mot français : « fermeture Éclair » (nom)
- mot anglais : « zip »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : ZIP code, ZIP, postcode, postal code
  - glose : a code of letters and digits added to a postal address to aid in the sorting of mail
  - hyperonyme : code ; glose : a coding system used for transmitting messages requiring brevity or secrecy

### 2. `dad4dca1`

- mot français : « rapidité » (nom)
- mot anglais : « quickness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : mental quickness, quickness, quick-wittedness
  - glose : intelligence as revealed by an ability to give correct responses without delay
  - hyperonyme : intelligence ; glose : the ability to comprehend; to understand and profit from experience

### 3. `6b279bee`

- mot français : « jour » (nom)
- mot anglais : « day »
- indication jointe à la traduction : Date particulière du calendrier | Jour de la semaine | Période de vingt-quatre heures | Période durant laquelle le soleil apporte sa lumière | Unité de mesure du temps
- sens visé :
  - lemmes anglais : day
  - glose : a period of opportunity; "he deserves his day in court"; "every dog has his day"
  - hyperonyme : opportunity, chance ; glose : a possibility due to a favorable combination of circumstances; "the holiday gave us the opportunity to visit Washington"; "now is your chance"

### 4. `089e0043`

- mot français : « calotte glaciaire » (nom)
- mot anglais : « ice cap »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : icecap, ice cap
  - glose : a mass of ice and snow that permanently covers a large area of land (e.g., the polar regions or a mountain peak)
  - hyperonyme : ice mass ; glose : a large mass of ice

### 5. `36c025d1`

- mot français : « patrimoine » (nom)
- mot anglais : « patrimony »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : birthright, patrimony
  - glose : an inheritance coming by right of birth (especially by primogeniture)
  - hyperonyme : inheritance, heritage ; glose : that which is inherited; a title or property or estate that passes by law to the heir on the death of the owner

### 6. `3b0ee30c`

- mot français : « porte » (nom)
- mot anglais : « door »
- indication jointe à la traduction : (Menuiserie) ouverture qui permet le passage dans un mur de maison | Élément qui ferme certains meubles ou certaines constructions servant à divers usages
- sens visé :
  - lemmes anglais : doorway, door, room access, threshold
  - glose : the entrance (the space in a wall) through which you enter or leave a room or building; the space that a door can close; "he stuck his head in the doorway"
  - hyperonyme : entrance, entranceway, entryway, entry, entree ; glose : something that provides access (to get in or get out); "they waited at the entrance to the garden"; "beggars waited just outside the entryway to the cathedral"

### 7. `b6440c79`

- mot français : « cravache » (nom)
- mot anglais : « whip »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : whip, lash, whiplash
  - glose : a quick blow delivered with a whip or whiplike object; "the whip raised a red welt"
  - hyperonyme : blow ; glose : a powerful stroke with the fist or a weapon; "a blow on the head"

### 8. `3a2d6998`

- mot français : « vaticinateur » (nom)
- mot anglais : « vaticinator »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : prophet, prophesier, oracle, seer, vaticinator
  - glose : an authoritative person who divines the future
  - hyperonyme : diviner ; glose : someone who claims to discover hidden knowledge with the aid of supernatural powers

### 9. `7d46cc1a`

- mot français : « chardonneret » (nom)
- mot anglais : « goldfinch »
- indication jointe à la traduction : oiseau passereau
- sens visé :
  - lemmes anglais : goldfinch, Carduelis carduelis
  - glose : small European finch having a crimson face and yellow-and-black wings
  - hyperonyme : finch ; glose : any of numerous small songbirds with short stout bills adapted for crushing seeds

### 10. `fa9e1533`

- mot français : « jet » (nom)
- mot anglais : « throw »
- indication jointe à la traduction : Action de jeter.
- sens visé :
  - lemmes anglais : throw, stroke, cam stroke
  - glose : the maximum movement available to a pivoted or reciprocating piece by a cam
  - hyperonyme : movement, motion ; glose : a natural event that involves a change in the position or location of something

### 11. `39d559c5`

- mot français : « génie » (nom)
- mot anglais : « angel »
- indication jointe à la traduction : Entité magique bonne ou mauvaise ayant une influence sur la destinée | Personne qui par ses conseils influe sur la vie d’une autre
- sens visé :
  - lemmes anglais : Angel, Angel Falls
  - glose : the highest waterfall; has more than one leap; flow varies seasonally
  - hyperonyme : (aucun)

### 12. `9b90ada9`

- mot français : « pignouf » (nom)
- mot anglais : « oaf »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : lout, clod, stumblebum, goon, oaf, lubber, lummox, lump, gawk
  - glose : an awkward stupid person
  - hyperonyme : clumsy person ; glose : a person with poor motor coordination

### 13. `c296d928`

- mot français : « requête » (nom)
- mot anglais : « effort »
- indication jointe à la traduction : Demande écrite ou verbale (sens général)
- sens visé :
  - lemmes anglais : effort, elbow grease, exertion, travail, sweat
  - glose : use of physical or mental energy; hard work; "he got an A for effort"; "they managed only with great exertion"
  - hyperonyme : labor, labour, toil ; glose : productive work (especially physical work done for wages); "his labor did not require a great deal of skill"

### 14. `6be59166`

- mot français : « antipathie » (nom)
- mot anglais : « repugnance »
- indication jointe à la traduction : Aversion, répugnance naturelle et non raisonnée pour quelqu’un, pour quelque chose
- sens visé :
  - lemmes anglais : repugnance, repulsion, revulsion, horror
  - glose : intense aversion
  - hyperonyme : disgust ; glose : strong feelings of dislike

### 15. `2b194bb3`

- mot français : « requête » (nom)
- mot anglais : « exertion »
- indication jointe à la traduction : Demande écrite ou verbale (sens général)
- sens visé :
  - lemmes anglais : effort, elbow grease, exertion, travail, sweat
  - glose : use of physical or mental energy; hard work; "he got an A for effort"; "they managed only with great exertion"
  - hyperonyme : labor, labour, toil ; glose : productive work (especially physical work done for wages); "his labor did not require a great deal of skill"
