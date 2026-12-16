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

## Éléments (20)

### 1. `9ee9dc1c`

- mot français : « anoure » (adjectif)
- sens proposé :
  - lemmes anglais : anurous, tailless
  - glose : not having a tail; "anurous toads and frogs"
  - sens voisin (adjectif proche) : acaudate, acaudal ; glose : lacking a tail or taillike appendage

### 2. `16f45389`

- mot français : « calotte glaciaire » (nom)
- sens proposé :
  - lemmes anglais : icecap, ice cap
  - glose : a mass of ice and snow that permanently covers a large area of land (e.g., the polar regions or a mountain peak)
  - hyperonyme : ice mass ; glose : a large mass of ice

### 3. `19e890e7`

- mot français : « requête » (nom)
- sens proposé :
  - lemmes anglais : effort, elbow grease, exertion, travail, sweat
  - glose : use of physical or mental energy; hard work; "he got an A for effort"; "they managed only with great exertion"
  - hyperonyme : labor, labour, toil ; glose : productive work (especially physical work done for wages); "his labor did not require a great deal of skill"

### 4. `7b38e75a`

- mot français : « frisquet » (adjectif)
- sens proposé :
  - lemmes anglais : cool
  - glose : neither warm nor very cold; giving relief from heat; "a cool autumn day"; "a cool room"; "cool summer dresses"; "cool drinks"; "a cool breeze"
  - sens voisin (adjectif proche) : air-conditioned ; glose : cooled by air conditioning

### 5. `ab855a98`

- mot français : « rapidité » (nom)
- sens proposé :
  - lemmes anglais : mental quickness, quickness, quick-wittedness
  - glose : intelligence as revealed by an ability to give correct responses without delay
  - hyperonyme : intelligence ; glose : the ability to comprehend; to understand and profit from experience

### 6. `8f48dc56`

- mot français : « consacrer » (verbe)
- sens proposé :
  - lemmes anglais : enshrine, shrine
  - glose : enclose in a shrine; "the saint's bones were enshrined in the cathedral"
  - hyperonyme : enclose, close in, inclose, shut in ; glose : surround completely; "Darkness enclosed him"; "They closed in the porch with a fence"

### 7. `84c32821`

- mot français : « antipathie » (nom)
- sens proposé :
  - lemmes anglais : repugnance, repulsion, revulsion, horror
  - glose : intense aversion
  - hyperonyme : disgust ; glose : strong feelings of dislike

### 8. `d37edc78`

- mot français : « jour » (nom)
- sens proposé :
  - lemmes anglais : day
  - glose : a period of opportunity; "he deserves his day in court"; "every dog has his day"
  - hyperonyme : opportunity, chance ; glose : a possibility due to a favorable combination of circumstances; "the holiday gave us the opportunity to visit Washington"; "now is your chance"

### 9. `64305f0a`

- mot français : « faîte » (nom)
- sens proposé :
  - lemmes anglais : Crown
  - glose : the Crown (or the reigning monarch) as the symbol of the power and authority of a monarchy; "the colonies revolted against the Crown"
  - hyperonyme : symbol ; glose : an arbitrary sign (written or printed) that has acquired a conventional significance

### 10. `9adfb70e`

- mot français : « cravache » (nom)
- sens proposé :
  - lemmes anglais : whip, lash, whiplash
  - glose : a quick blow delivered with a whip or whiplike object; "the whip raised a red welt"
  - hyperonyme : blow ; glose : a powerful stroke with the fist or a weapon; "a blow on the head"

### 11. `293ef611`

- mot français : « porte » (nom)
- sens proposé :
  - lemmes anglais : doorway, door, room access, threshold
  - glose : the entrance (the space in a wall) through which you enter or leave a room or building; the space that a door can close; "he stuck his head in the doorway"
  - hyperonyme : entrance, entranceway, entryway, entry, entree ; glose : something that provides access (to get in or get out); "they waited at the entrance to the garden"; "beggars waited just outside the entryway to the cathedral"

### 12. `09100b7c`

- mot français : « jet » (nom)
- sens proposé :
  - lemmes anglais : throw, stroke, cam stroke
  - glose : the maximum movement available to a pivoted or reciprocating piece by a cam
  - hyperonyme : movement, motion ; glose : a natural event that involves a change in the position or location of something

### 13. `cd264a63`

- mot français : « dame » (verbe)
- sens proposé :
  - lemmes anglais : queen
  - glose : become a queen; "her pawn queened"
  - hyperonyme : promote ; glose : be changed for a superior chess or checker piece

### 14. `60ee1761`

- mot français : « pignouf » (nom)
- sens proposé :
  - lemmes anglais : lout, clod, stumblebum, goon, oaf, lubber, lummox, lump, gawk
  - glose : an awkward stupid person
  - hyperonyme : clumsy person ; glose : a person with poor motor coordination

### 15. `c166504a`

- mot français : « affectation » (nom)
- sens proposé :
  - lemmes anglais : appropriation
  - glose : a deliberate act of acquisition of something, often without the permission of the owner; "the necessary funds were obtained by the government's appropriation of the company's operating unit"; "a person's appropriation of property belonging to another is dishonest"
  - hyperonyme : acquiring, getting ; glose : the act of acquiring something; "I envied his talent for acquiring"; "he's much more interested in the getting than in the giving"

### 16. `08d4ba17`

- mot français : « chardonneret » (nom)
- sens proposé :
  - lemmes anglais : goldfinch, Carduelis carduelis
  - glose : small European finch having a crimson face and yellow-and-black wings
  - hyperonyme : finch ; glose : any of numerous small songbirds with short stout bills adapted for crushing seeds

### 17. `d9952e0b`

- mot français : « fermeture Éclair » (nom)
- sens proposé :
  - lemmes anglais : ZIP code, ZIP, postcode, postal code
  - glose : a code of letters and digits added to a postal address to aid in the sorting of mail
  - hyperonyme : code ; glose : a coding system used for transmitting messages requiring brevity or secrecy

### 18. `35078cc5`

- mot français : « vaticinateur » (nom)
- sens proposé :
  - lemmes anglais : prophet, prophesier, oracle, seer, vaticinator
  - glose : an authoritative person who divines the future
  - hyperonyme : diviner ; glose : someone who claims to discover hidden knowledge with the aid of supernatural powers

### 19. `1925e6d1`

- mot français : « patrimoine » (nom)
- sens proposé :
  - lemmes anglais : birthright, patrimony
  - glose : an inheritance coming by right of birth (especially by primogeniture)
  - hyperonyme : inheritance, heritage ; glose : that which is inherited; a title or property or estate that passes by law to the heir on the death of the owner

### 20. `c4876400`

- mot français : « génie » (nom)
- sens proposé :
  - lemmes anglais : Angel, Angel Falls
  - glose : the highest waterfall; has more than one leap; flow varies seasonally
  - hyperonyme : (aucun)
