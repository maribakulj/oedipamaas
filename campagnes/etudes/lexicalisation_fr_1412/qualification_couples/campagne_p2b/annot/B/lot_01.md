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

Réponse attendue : un fichier JSON, une liste d'objets, un par élément du lot : {id, reponse, motif (seulement si reponse vaut non), justification}.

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

## Lot 1 sur 5

Éléments 1 à 123 de la feuille (123 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_01.json`, écrit dans le même dossier que ce lot (JSON : une liste d’objets, un par élément ; recopie les identifiants).

## Éléments (123)

### 1. `7f3566d7`

- mot français : « disharmonie » (nom)
- mot anglais : « disharmony »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : disharmony, inharmoniousness
  - glose : a lack of harmony
  - hyperonyme : dissonance ; glose : disagreeable sounds

### 2. `946e2f8f`

- mot français : « amphisbène » (nom)
- mot anglais : « amphisbaena »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Amphisbaena, genus Amphisbaena, Amphisbaenia, genus Amphisbaenia
  - glose : type genus of the Amphisbaenidae
  - hyperonyme : reptile genus ; glose : a genus of reptiles

### 3. `0b5ca3d3`

- mot français : « vitellus » (nom)
- mot anglais : « yolk »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : egg yolk, yolk
  - glose : the yellow spherical part of an egg that is surrounded by the albumen
  - hyperonyme : ingredient, fixings ; glose : food that is a component of a mixture in cooking; "the recipe lists all the fixings for a salad"

### 4. `afb512db`

- mot français : « œuf » (nom)
- mot anglais : « ovum »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : ovum, egg cell
  - glose : the female reproductive cell; the female gamete
  - hyperonyme : gamete ; glose : a mature sexual reproductive cell having a single set of unpaired chromosomes

### 5. `d0811e6a`

- mot français : « fléau » (nom)
- mot anglais : « scourge »
- indication jointe à la traduction : (Figuré) Toute grande calamité | (Par extension) Être ou chose nuisible, redoutable ; calamité
- sens visé :
  - lemmes anglais : scourge, flagellum
  - glose : a whip used to inflict punishment (often used for pedantic humor)
  - hyperonyme : whip ; glose : an instrument with a handle and a flexible lash that is used for whipping

### 6. `a2627bea`

- mot français : « sauvetage » (nom)
- mot anglais : « save »
- indication jointe à la traduction : Baseball
- sens visé :
  - lemmes anglais : save
  - glose : (sports) the act of preventing the opposition from scoring; "the goalie made a brilliant save"; "the relief pitcher got credit for a save"
  - hyperonyme : prevention, bar ; glose : the act of preventing; "there was no bar against leaving"; "money was allocated to study the cause and prevention of influenza"

### 7. `be43e8b8`

- mot français : « blanc » (nom)
- mot anglais : « space »
- indication jointe à la traduction : Espace vide, sur une feuille de papier
- sens visé :
  - lemmes anglais : space, blank space, place
  - glose : a blank area; "write your name in the space provided"
  - hyperonyme : area, expanse, surface area ; glose : the extent of a 2-dimensional surface enclosed within a boundary; "the area of a rectangle"; "it was about 500 square feet in area"

### 8. `af03b232`

- mot français : « chaos » (nom)
- mot anglais : « disarray »
- indication jointe à la traduction : Confusion totale
- sens visé :
  - lemmes anglais : disarray, disorderliness
  - glose : untidiness (especially of clothing and appearance)
  - hyperonyme : untidiness, messiness ; glose : the trait of being untidy and messy

### 9. `3b9c18fe`

- mot français : « creux » (nom)
- mot anglais : « pit »
- indication jointe à la traduction : Concavité, trou
- sens visé :
  - lemmes anglais : pit, cavity
  - glose : a sizeable hole (usually in the ground); "they dug a pit to bury the body"
  - hyperonyme : hole, hollow ; glose : a depression hollowed out of solid matter

### 10. `995ca1e8`

- mot français : « robert » (nom)
- mot anglais : « tit »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : titmouse, tit
  - glose : small insectivorous birds
  - hyperonyme : oscine, oscine bird ; glose : passerine bird having specialized vocal apparatus

### 11. `d6be0a52`

- mot français : « stand » (nom)
- mot anglais : « stand »
- indication jointe à la traduction : Présentoir, étalage | Tablette ou support
- sens visé :
  - lemmes anglais : bandstand, outdoor stage, stand
  - glose : a platform where a (brass) band can play in the open air
  - hyperonyme : platform ; glose : a raised horizontal surface; "the speaker mounted the platform"

### 12. `bc8c34b3`

- mot français : « potager » (nom)
- mot anglais : « garden »
- indication jointe à la traduction : Jardin destiné à la culture des légumes
- sens visé :
  - lemmes anglais : garden
  - glose : a yard or lawn adjoining a house
  - hyperonyme : yard, grounds, curtilage ; glose : the enclosed land around a house or other building; "it was a small house with almost no yard"

### 13. `e5e4ebdd`

- mot français : « nom » (nom)
- mot anglais : « name »
- indication jointe à la traduction : Mot ou groupe de mots permettant de nommer un être ou une chose.
- sens visé :
  - lemmes anglais : name
  - glose : a person's reputation; "he wanted to protect his good name"
  - hyperonyme : repute, reputation ; glose : the state of being held in high esteem and honor

### 14. `09fa614d`

- mot français : « tricherie » (nom)
- mot anglais : « deceit »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : deception, deceit, dissembling, dissimulation
  - glose : the act of deceiving
  - hyperonyme : falsification, misrepresentation ; glose : a willful perversion of facts

### 15. `c65e2670`

- mot français : « Polonais » (nom)
- mot anglais : « Pole »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : perch, rod, pole
  - glose : a linear measure of 16.5 feet
  - hyperonyme : linear unit, linear measure ; glose : a unit of measurement of length

### 16. `cb94b41a`

- mot français : « interdiction » (nom)
- mot anglais : « prohibition »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : prohibition, ban, proscription
  - glose : a decree that prohibits something
  - hyperonyme : decree, edict, fiat, order, rescript ; glose : a legally binding command or decision entered on the court record (as if issued by a court or judge); "a friend in New Mexico said that the order caused no trouble out there"

### 17. `d81c7524`

- mot français : « parcelle » (nom)
- mot anglais : « lot »
- indication jointe à la traduction : portion de terre
- sens visé :
  - lemmes anglais : lot
  - glose : a parcel of land having fixed boundaries; "he bought a lot on the lake"
  - hyperonyme : tract, piece of land, piece of ground, parcel of land, parcel ; glose : an extended area of land

### 18. `495b46bf`

- mot français : « dinghy » (nom)
- mot anglais : « dinghy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dinghy, dory, rowboat
  - glose : a small boat of shallow draft with cross thwarts for seats and rowlocks for oars with which it is propelled
  - hyperonyme : small boat ; glose : a boat that is small

### 19. `5586a9a0`

- mot français : « apothicaire » (nom)
- mot anglais : « chemist »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : chemist
  - glose : a scientist who specializes in chemistry
  - hyperonyme : scientist ; glose : a person with advanced knowledge of one or more sciences

### 20. `eda6efe9`

- mot français : « combinaison » (nom)
- mot anglais : « petticoat »
- indication jointe à la traduction : Sous-vêtement féminin, des épaules aux genoux
- sens visé :
  - lemmes anglais : petticoat, half-slip, underskirt
  - glose : undergarment worn under a skirt
  - hyperonyme : undergarment, unmentionable ; glose : a garment worn under other garments

### 21. `bcdfaca7`

- mot français : « nature » (nom)
- mot anglais : « character »
- indication jointe à la traduction : Essence d’un être ou d’une chose avec les attributs physiques ou moraux qui lui sont propres.
- sens visé :
  - lemmes anglais : character, reference, character reference
  - glose : a formal recommendation by a former employer to a potential future employer describing the person's qualifications and dependability; "requests for character references are all too often answered evasively"
  - hyperonyme : recommendation, testimonial, good word ; glose : something that recommends (or expresses commendation of) a person or thing as worthy or desirable

### 22. `6966ef77`

- mot français : « cime » (nom)
- mot anglais : « top »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : acme, height, elevation, peak, pinnacle, summit, superlative, meridian, tiptop, top
  - glose : the highest level or degree attainable; the highest stage of development; "his landscapes were deemed the acme of beauty"; "the artist's gifts are at their acme"; "at the height of her career"; "the peak of perfection"; "summer was at its peak"; "...catapulted Einstein to the pinnacle of fame"; "the summit of his ambition"; "so many highest superlatives achieved by man"; "at the top of his profession"
  - hyperonyme : degree, level, stage, point ; glose : a specific identifiable position in a continuum or series or especially in a process; "a remarkable degree of frankness"; "at what stage are the social sciences?"

### 23. `e2c87f3d`

- mot français : « agneau » (nom)
- mot anglais : « lamb »
- indication jointe à la traduction : Petit du bélier et de la brebis | Viande de l’agneau
- sens visé :
  - lemmes anglais : lamb
  - glose : the flesh of a young domestic sheep eaten as food
  - hyperonyme : meat ; glose : the flesh of animals (including fishes and birds and snails) used as food

### 24. `16b42516`

- mot français : « main » (nom)
- mot anglais : « hand »
- indication jointe à la traduction : Partie du corps humain située au bout du bras
- sens visé :
  - lemmes anglais : hand
  - glose : a position given by its location to the side of an object; "objections were voiced on every hand"
  - hyperonyme : side ; glose : a place within a region identified relative to a center or reference location; "they always sat on the right side of the church"; "he never left my side"

### 25. `8fbe890d`

- mot français : « terme » (nom)
- mot anglais : « expression »
- indication jointe à la traduction : mathématiques : ensemble de symboles
- sens visé :
  - lemmes anglais : formula, expression
  - glose : a group of symbols that make a mathematical statement
  - hyperonyme : mathematical statement ; glose : a statement of a mathematical relation

### 26. `afa2c263`

- mot français : « ré » (nom)
- mot anglais : « re »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : re, ray
  - glose : the syllable naming the second (supertonic) note of any major scale in solmization
  - hyperonyme : solfa syllable ; glose : one of the names for notes of a musical scale in solmization

### 27. `6f67626b`

- mot français : « affrontement » (nom)
- mot anglais : « clash »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : clang, clangor, clangour, clangoring, clank, clash, crash
  - glose : a loud resonant repeating noise; "he could hear the clang of distant bells"
  - hyperonyme : noise ; glose : sound of any kind (especially unintelligible or dissonant sound); "he enjoyed the street noises"; "they heard indistinct noises of people talking"; "during the firework display that ended the gala the noise reached 98 decibels"

### 28. `85549087`

- mot français : « échantillonnage » (nom)
- mot anglais : « sampling »
- indication jointe à la traduction : Action d’échantillonner
- sens visé :
  - lemmes anglais : sample distribution, sample, sampling
  - glose : items selected at random from a population and used to test hypotheses about the population
  - hyperonyme : distribution, statistical distribution ; glose : (statistics) an arrangement of values of a variable showing their observed or theoretical frequency of occurrence

### 29. `797bea8a`

- mot français : « firme » (nom)
- mot anglais : « firm »
- indication jointe à la traduction : Grosse entreprise commerciale, qui possède des filiales ou des succursales.
- sens visé :
  - lemmes anglais : firm, house, business firm
  - glose : the members of a business organization that owns or operates one or more establishments; "he worked for a brokerage house"
  - hyperonyme : business, concern, business concern, business organization, business organisation ; glose : a commercial or industrial enterprise and the people who constitute it; "he bought his brother's business"; "a small mom-and-pop business"; "a racially integrated business concern"

### 30. `a62e9d05`

- mot français : « miche » (nom)
- mot anglais : « buns »
- indication jointe à la traduction : Fesse
- sens visé :
  - lemmes anglais : buttocks, nates, arse, butt, backside, bum, buns, can, fundament, hindquarters, hind end, keister, posterior, prat, rear, rear end, rump, stern, seat, tail, tail end, tooshie, tush, bottom, behind, derriere, fanny, ass
  - glose : the fleshy part of the human body that you sit on; "he deserves a good kick in the butt"; "are you going to sit on your fanny and do nothing?"
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 31. `2d21aaf3`

- mot français : « territoire » (nom)
- mot anglais : « turf »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : turf
  - glose : range of jurisdiction or influence; "a bureaucracy...chiefly concerned with turf...and protecting the retirement system"
  - hyperonyme : jurisdiction ; glose : in law; the territory within which power can be exercised

### 32. `43c2faf9`

- mot français : « capitaine de vaisseau » (nom)
- mot anglais : « captain »
- indication jointe à la traduction : Grade OF-5 de la marine
- sens visé :
  - lemmes anglais : captain, skipper
  - glose : the naval officer in command of a military ship
  - hyperonyme : commissioned naval officer ; glose : a commissioned officer in the navy

### 33. `61df883c`

- mot français : « artifice » (nom)
- mot anglais : « trickery »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : trickery, chicanery, chicane, guile, wile, shenanigan
  - glose : the use of tricks to deceive someone (usually to extract money from them)
  - hyperonyme : deception, deceit, dissembling, dissimulation ; glose : the act of deceiving

### 34. `c782198b`

- mot français : « bogue » (nom)
- mot anglais : « bug »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bug
  - glose : a small hidden microphone; for listening secretly
  - hyperonyme : microphone, mike ; glose : device for converting sound waves into electrical energy

### 35. `3e613099`

- mot français : « basse » (nom)
- mot anglais : « bass »
- indication jointe à la traduction : Guitare basse | Voix propre à chanter la partie de basse
- sens visé :
  - lemmes anglais : bass
  - glose : the member with the lowest range of a family of musical instruments
  - hyperonyme : musical instrument, instrument ; glose : any of various devices or contrivances that can be used to produce musical tones or sounds

### 36. `04936885`

- mot français : « entrailles » (nom)
- mot anglais : « womb »
- indication jointe à la traduction : Partie du corps dans laquelle la femme porte l’enfant qu’elle a conçu
- sens visé :
  - lemmes anglais : uterus, womb
  - glose : a hollow muscular organ in the pelvic cavity of females; contains the developing fetus
  - hyperonyme : female internal reproductive organ ; glose : the reproductive organs of a woman

### 37. `60f8cff1`

- mot français : « charge » (nom)
- mot anglais : « accusation »
- indication jointe à la traduction : ce qui est retenu contre un accusé
- sens visé :
  - lemmes anglais : accusation, charge
  - glose : an assertion that someone is guilty of a fault or offence; "the newspaper published charges that Jones was guilty of drunken driving"
  - hyperonyme : assertion, averment, asseveration ; glose : a declaration that is made emphatically (as if no supporting evidence were necessary)

### 38. `1d4e065e`

- mot français : « éventail » (nom)
- mot anglais : « fan »
- indication jointe à la traduction : Instrument pour s’éventer
- sens visé :
  - lemmes anglais : fan
  - glose : a device for creating a current of air by movement of a surface or surfaces
  - hyperonyme : device ; glose : an instrumentality invented for a particular purpose; "the device is small enough to wear on your wrist"; "a device intended to conserve water"

### 39. `dbce2736`

- mot français : « coupe » (nom)
- mot anglais : « cut »
- indication jointe à la traduction : Action de couper
- sens visé :
  - lemmes anglais : baseball swing, swing, cut
  - glose : in baseball; a batter's attempt to hit a pitched ball; "he took a vicious cut at the ball"
  - hyperonyme : stroke, shot ; glose : (sports) the act of swinging or striking at a ball with a club or racket or bat or cue or hand; "it took two strokes to get out of the bunker"; "a good shot requires good balance and tempo"; "he left me an almost impossible shot"

### 40. `69ee9e3b`

- mot français : « cas » (nom)
- mot anglais : « case »
- indication jointe à la traduction : Grammaire | Jurisprudence | Occasion
- sens visé :
  - lemmes anglais : case, pillowcase, slip, pillow slip
  - glose : bed linen consisting of a cover for a pillow; "the burglar carried his loot in a pillowcase"
  - hyperonyme : bed linen ; glose : linen or cotton articles for a bed (as sheets and pillowcases)

### 41. `5632256c`

- mot français : « origine » (nom)
- mot anglais : « origin »
- indication jointe à la traduction : (Mathématiques) En géométrie, singularité d’un espace repéré correspondant à l’intersection des axes. | Commencement. | Milieu de naissance ; lieu ou condition de création. | Point de départ ; première cause.
- sens visé :
  - lemmes anglais : origin, origination, inception
  - glose : an event that is a beginning; a first part or stage of subsequent events
  - hyperonyme : beginning ; glose : the event consisting of the start of something; "the beginning of the war"

### 42. `d08f766e`

- mot français : « heel » (nom)
- mot anglais : « heel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : heel
  - glose : the bottom of a shoe or boot; the back part of a shoe or boot that touches the ground and provides elevation
  - hyperonyme : bottom, underside, undersurface ; glose : the lower side of anything

### 43. `49aec1bd`

- mot français : « lurcher » (nom)
- mot anglais : « lurcher »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : lurker, skulker, lurcher
  - glose : someone waiting in concealment
  - hyperonyme : waiter ; glose : a person who waits or awaits

### 44. `e0f9bc8a`

- mot français : « gouffre » (nom)
- mot anglais : « pit »
- indication jointe à la traduction : (Sens figuré) Chose qui cause des grandes pertes
- sens visé :
  - lemmes anglais : pit, cavity
  - glose : a sizeable hole (usually in the ground); "they dug a pit to bury the body"
  - hyperonyme : hole, hollow ; glose : a depression hollowed out of solid matter

### 45. `9774531e`

- mot français : « malaise » (nom)
- mot anglais : « malaise »
- indication jointe à la traduction : (Figuré) Sorte d’inquiétude ou de gêne résultant de causes obscures. | Trouble plus ou moins léger de la santé, qui ne peut guère se localiser avec précision.
- sens visé :
  - lemmes anglais : malaise, unease, uneasiness
  - glose : physical discomfort (as mild sickness or depression)
  - hyperonyme : discomfort, uncomfortableness ; glose : the state of being tense and feeling pain

### 46. `49e4f3db`

- mot français : « T » (nom)
- mot anglais : « T »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : metric ton, MT, tonne, t
  - glose : a unit of weight equivalent to 1000 kilograms
  - hyperonyme : metric weight unit, weight unit ; glose : a decimal unit of weight based on the gram

### 47. `ed4a5b51`

- mot français : « osselet » (nom)
- mot anglais : « ossicle »
- indication jointe à la traduction : anatomie
- sens visé :
  - lemmes anglais : ossicle, bonelet, ossiculum
  - glose : a small bone; especially one in the middle ear
  - hyperonyme : bone, os ; glose : rigid connective tissue that makes up the skeleton of vertebrates

### 48. `a0da61d5`

- mot français : « homicide » (nom)
- mot anglais : « murderer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : murderer, liquidator, manslayer
  - glose : a criminal who commits homicide (who performs the unlawful premeditated killing of another human being)
  - hyperonyme : criminal, felon, crook, outlaw, malefactor ; glose : someone who has committed a crime or has been legally convicted of a crime
  - hyperonyme : killer, slayer ; glose : someone who causes the death of a person or animal

### 49. `fde2fb65`

- mot français : « éclat » (nom)
- mot anglais : « sliver »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : splinter, sliver
  - glose : a small thin sharp bit or wood or glass or metal; "he got a splinter in his finger"; "it broke into slivers"
  - hyperonyme : bit, chip, flake, fleck, scrap ; glose : a small fragment of something broken off from the whole; "a bit of rock caught him in the eye"

### 50. `fb476b49`

- mot français : « valet » (nom)
- mot anglais : « knave »
- indication jointe à la traduction : Carte
- sens visé :
  - lemmes anglais : jack, knave
  - glose : one of four face cards in a deck bearing a picture of a young prince
  - hyperonyme : face card, picture card, court card ; glose : one of the twelve cards in a deck bearing a picture of a face

### 51. `4b502b38`

- mot français : « ordonnance » (nom)
- mot anglais : « order »
- indication jointe à la traduction : Disposition des choses selon l’ordre, la convenance. | Prescription d’un médecin. | Prescription, règlement fait par une ou plusieurs personnes qui ont droit et pouvoir de le faire.
- sens visé :
  - lemmes anglais : Holy Order, Order
  - glose : (usually plural) the status or rank or office of a Christian clergyman in an ecclesiastical hierarchy; "theologians still disagree over whether `bishop' should or should not be a separate Order"
  - hyperonyme : status, position ; glose : the relative position or standing of things or especially persons in a society; "he had the status of a minor"; "the novel attained the status of a classic"; "atheists do not enjoy a favorable position in American life"

### 52. `5036259f`

- mot français : « abrogation » (nom)
- mot anglais : « cancellation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cancellation
  - glose : the speech act of revoking or annulling or making void
  - hyperonyme : negation ; glose : the speech act of negating

### 53. `d1aeb0df`

- mot français : « logiciel » (nom)
- mot anglais : « software »
- indication jointe à la traduction : (Au singulier) Secteur d’activité concernant la réalisation de programmes informatiques, de logiciels | (Informatique) Ensemble de programmes, procédés et règles d’un système de traitement informatique des données. | (Informatique) Programme informatique.
- sens visé :
  - lemmes anglais : software, software program, computer software, software system, software package, package
  - glose : (computer science) written programs or procedures or rules and associated documentation pertaining to the operation of a computer system and that are stored in read/write memory; "the market for software is expected to expand"
  - hyperonyme : code, computer code ; glose : (computer science) the symbolic arrangement of data or instructions in a computer program or the set of such instructions

### 54. `fa29298d`

- mot français : « bleuet » (nom)
- mot anglais : « blueberry »
- indication jointe à la traduction : Fruit
- sens visé :
  - lemmes anglais : blueberry, blueberry bush
  - glose : any of numerous shrubs of the genus Vaccinium bearing blueberries
  - hyperonyme : shrub, bush ; glose : a low woody perennial plant usually having several major stems

### 55. `735e5bda`

- mot français : « contusion » (nom)
- mot anglais : « contusion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bruise, contusion
  - glose : an injury that doesn't break the skin but results in some discoloration
  - hyperonyme : injury, hurt, harm, trauma ; glose : any physical damage to the body caused by violence or accident or fracture etc.

### 56. `a5779848`

- mot français : « mante religieuse » (nom)
- mot anglais : « praying mantis »
- indication jointe à la traduction : Insecte
- sens visé :
  - lemmes anglais : praying mantis, praying mantid, Mantis religioso
  - glose : the common mantis
  - hyperonyme : mantis, mantid ; glose : predacious long-bodied large-eyed insect of warm regions; rests with forelimbs raised as in prayer

### 57. `413c8df6`

- mot français : « gazole » (nom)
- mot anglais : « diesel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Diesel, Rudolf Diesel, Rudolf Christian Karl Diesel
  - glose : German engineer (born in France) who invented the diesel engine (1858-1913)
  - hyperonyme : (aucun)

### 58. `5633bae1`

- mot français : « surréaliste » (nom)
- mot anglais : « surrealist »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : surrealist
  - glose : an artist who is a member of the movement called surrealism
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 59. `1b3aca59`

- mot français : « faisceau » (nom)
- mot anglais : « bundle »
- indication jointe à la traduction : Anatomie : groupe de muscles, de nerfs… | Assemblage | Magnétisme, assemblage d’aimants | Mathématiques | Télécommunications, câble ou fibre multiple
- sens visé :
  - lemmes anglais : package, bundle, packet, parcel
  - glose : a collection of things wrapped or boxed together
  - hyperonyme : collection, aggregation, accumulation, assemblage ; glose : several things grouped together or considered as a whole

### 60. `e3f310de`

- mot français : « sexe » (nom)
- mot anglais : « sex »
- indication jointe à la traduction : Genre biologique | Rapport sexuel
- sens visé :
  - lemmes anglais : sexual activity, sexual practice, sex, sex activity
  - glose : activities associated with sexual intercourse; "they had sex in the back seat"
  - hyperonyme : bodily process, body process, bodily function, activity ; glose : an organic process that takes place in the body; "respiratory activity"

### 61. `bc02b868`

- mot français : « enquête » (nom)
- mot anglais : « enquiry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : question, inquiry, enquiry, query, interrogation
  - glose : an instance of questioning; "there was a question about my training"; "we made inquiries of all those who were present"
  - hyperonyme : questioning, inquiring ; glose : a request for information

### 62. `07d8c8de`

- mot français : « utilisation » (nom)
- mot anglais : « use »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : manipulation, use
  - glose : exerting shrewd or devious influence especially for one's own advantage; "his manipulation of his friends was scandalous"
  - hyperonyme : influence ; glose : causing something without any direct or apparent effort

### 63. `33ed0db1`

- mot français : « céramique » (nom)
- mot anglais : « ceramic »
- indication jointe à la traduction : Matériau
- sens visé :
  - lemmes anglais : ceramic
  - glose : an artifact made of hard brittle material produced from nonmetallic minerals by firing at high temperatures
  - hyperonyme : instrumentality, instrumentation ; glose : an artifact (or system of artifacts) that is instrumental in accomplishing some end

### 64. `07cd8587`

- mot français : « méfait » (nom)
- mot anglais : « malfeasance »
- indication jointe à la traduction : mauvaise action
- sens visé :
  - lemmes anglais : malfeasance
  - glose : wrongful conduct by a public official
  - hyperonyme : wrongdoing, wrongful conduct, misconduct, actus reus ; glose : activity that transgresses moral or civil law; "he denied any wrongdoing"

### 65. `bdf707a9`

- mot français : « dessus-de-lit » (nom)
- mot anglais : « bedcover »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bedspread, bedcover, bed cover, bed covering, counterpane, spread
  - glose : decorative cover for a bed
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 66. `4759b201`

- mot français : « rédacteur en chef » (nom)
- mot anglais : « editor in chief »
- indication jointe à la traduction : Responsable de la rédaction
- sens visé :
  - lemmes anglais : editor, editor in chief
  - glose : a person responsible for the editorial aspects of publication; the person who determines the final content of a text (especially of a newspaper or magazine)
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills

### 67. `0d2e8f01`

- mot français : « vice » (nom)
- mot anglais : « vice »
- indication jointe à la traduction : (Absolument) Disposition habituelle au mal, chez l’humain. En ce sens, il est opposé à la vertu. | (En particulier) Goût du plaisir, libertinage, débauche, recherche du plaisir sexuel. | Disposition à faire un certain mal particulier. | Goût dépravé, pratique contre nature. Goût considéré (cela dépend des lieux et des époques) comme de la perversité.
- sens visé :
  - lemmes anglais : frailty, vice
  - glose : moral weakness
  - hyperonyme : evil, evilness ; glose : the quality of being morally wrong in principle or practice; "attempts to explain the origin of evil in the world"

### 68. `f795e4c6`

- mot français : « sabbat » (nom)
- mot anglais : « sabbath »
- indication jointe à la traduction : assemblée démoniaque
- sens visé :
  - lemmes anglais : Sabbath
  - glose : a day of rest and worship: Sunday for most Christians; Saturday for the Jews and a few Christians; Friday for Muslims
  - hyperonyme : rest day, day of rest ; glose : a day set aside for rest

### 69. `4aec809a`

- mot français : « attribut » (nom)
- mot anglais : « complement »
- indication jointe à la traduction : Fonction grammaticale qui attribue une qualité ou une propriété au moyen d’un verbe
- sens visé :
  - lemmes anglais : complement
  - glose : one of a series of enzymes in the blood serum that are part of the immune response
  - hyperonyme : enzyme ; glose : any of several complex proteins that are produced by cells and act as catalysts in specific biochemical reactions

### 70. `e8c9f679`

- mot français : « abime » (nom)
- mot anglais : « gulf »
- indication jointe à la traduction : Gouffre très profond
- sens visé :
  - lemmes anglais : gulf, disconnect, disconnection
  - glose : an unbridgeable disparity (as from a failure of understanding); "he felt a gulf between himself and his former friends"; "there is a vast disconnect between public opinion and federal policy"
  - hyperonyme : disparity ; glose : inequality or difference in some respect

### 71. `44cc5bfa`

- mot français : « sorcellerie » (nom)
- mot anglais : « sorcery »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : sorcery, black magic, black art, necromancy
  - glose : the belief in magical spells that harness occult forces or evil spirits to produce unnatural effects in the world
  - hyperonyme : magic, thaumaturgy ; glose : any art that invokes supernatural powers

### 72. `fc74fdcb`

- mot français : « nord-est » (nom)
- mot anglais : « northeast »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : northeast, nor'-east, northeastward, NE
  - glose : the compass point midway between north and east; at 45 degrees
  - hyperonyme : compass point, point ; glose : any of 32 horizontal directions indicated on the card of a compass; "he checked the point on his compass"

### 73. `f6937277`

- mot français : « tourtereau » (nom)
- mot anglais : « turtledove »
- indication jointe à la traduction : Jeune tourterelle.
- sens visé :
  - lemmes anglais : Australian turtledove, turtledove, Stictopelia cuneata
  - glose : small Australian dove
  - hyperonyme : dove ; glose : any of numerous small pigeons

### 74. `77faae50`

- mot français : « fervent » (nom)
- mot anglais : « admirer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : admirer, adorer
  - glose : someone who admires a young woman; "she had many admirers"
  - hyperonyme : lover ; glose : a person who loves someone or is loved by someone

### 75. `3622b32f`

- mot français : « twin » (nom)
- mot anglais : « twin »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Gemini, Twin
  - glose : (astrology) a person who is born while the sun is in Gemini
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 76. `9b5cf4a0`

- mot français : « accouchement » (nom)
- mot anglais : « labor »
- indication jointe à la traduction : (Reproduction) Action d’accoucher
- sens visé :
  - lemmes anglais : British Labour Party, Labour Party, Labour, Labor
  - glose : a political party formed in Great Britain in 1900; characterized by the promotion of labor's interests and formerly the socialization of key industries
  - hyperonyme : labor party, labour party ; glose : a left-of-center political party formed to represent the interest of ordinary working people

### 77. `a3715da2`

- mot français : « aurige » (nom)
- mot anglais : « charioteer »
- indication jointe à la traduction : (Antiquité) Conducteur de char
- sens visé :
  - lemmes anglais : Auriga, Charioteer
  - glose : a conspicuous constellation in the northern hemisphere; between Great Bear and Orion at edge of Milky Way
  - hyperonyme : (aucun)

### 78. `3991970c`

- mot français : « jaune citron » (nom)
- mot anglais : « lemon yellow »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gamboge, lemon, lemon yellow, maize
  - glose : a strong yellow color
  - hyperonyme : yellow, yellowness ; glose : yellow color or pigment; the chromatic color resembling the hue of sunflowers or ripe lemons

### 79. `9ef4bbdf`

- mot français : « jeu » (nom)
- mot anglais : « looseness »
- indication jointe à la traduction : (Mécanique) Espace entre deux pièces provoquant un mouvement non désiré
- sens visé :
  - lemmes anglais : looseness
  - glose : a lack of strict accuracy; laxity of practice; "misunderstandings can often be traced to a looseness of expression"
  - hyperonyme : inaccuracy ; glose : the quality of being inaccurate and having errors

### 80. `d6faeee0`

- mot français : « socket » (nom)
- mot anglais : « socket »
- indication jointe à la traduction : Extrémité logicielle d’un canal de communication | Prise de courant femelle | Réceptacle
- sens visé :
  - lemmes anglais : socket
  - glose : a bony hollow into which a structure fits
  - hyperonyme : cavity, bodily cavity, cavum ; glose : (anatomy) a natural hollow or sinus within the body

### 81. `2606192e`

- mot français : « gala » (nom)
- mot anglais : « gala »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gala, gala affair, jamboree, blowout
  - glose : a gay festivity
  - hyperonyme : celebration, festivity ; glose : any joyous diversion

### 82. `787d246c`

- mot français : « suite » (nom)
- mot anglais : « sequence »
- indication jointe à la traduction : (Mathématiques) Succession d’éléments indexés par des entiers | Certain nombre de personnes qui ont succédé les unes aux autres.
- sens visé :
  - lemmes anglais : sequence
  - glose : several repetitions of a melodic phrase in different keys
  - hyperonyme : repeat, repetition ; glose : an event that repeats; "the events today were a repeat of yesterday's"

### 83. `04a81c98`

- mot français : « verre » (nom)
- mot anglais : « glass »
- indication jointe à la traduction : Matière | Récipient pour boisson
- sens visé :
  - lemmes anglais : field glass, glass, spyglass
  - glose : a small refracting telescope
  - hyperonyme : refracting telescope ; glose : optical telescope that has a large convex lens that produces an image that is viewed through the eyepiece

### 84. `beb1a7eb`

- mot français : « plat » (nom)
- mot anglais : « platter »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : phonograph record, phonograph recording, record, disk, disc, platter
  - glose : sound recording consisting of a disk with a continuous groove; used to reproduce music by rotating while a phonograph needle tracks in the groove
  - hyperonyme : sound recording, audio recording, audio ; glose : a recording of acoustic signals

### 85. `3212025d`

- mot français : « vitre » (nom)
- mot anglais : « glass »
- indication jointe à la traduction : (Canada) (Indénombrable) Verre, en tant que matière.
- sens visé :
  - lemmes anglais : glass
  - glose : a brittle transparent solid with irregular atomic structure
  - hyperonyme : solid ; glose : matter that is solid at room temperature and pressure

### 86. `89c6a2c2`

- mot français : « voilement » (nom)
- mot anglais : « warp »
- indication jointe à la traduction : déformation des plaques
- sens visé :
  - lemmes anglais : warp, buckle
  - glose : a shape distorted by twisting or folding
  - hyperonyme : distorted shape, distortion ; glose : a shape resulting from distortion

### 87. `faca2237`

- mot français : « squall » (nom)
- mot anglais : « squall »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : squall
  - glose : sudden violent winds; often accompanied by precipitation
  - hyperonyme : wind, air current, current of air ; glose : air moving (sometimes with considerable force) from an area of high pressure to an area of low pressure; "trees bent under the fierce winds"; "when there is no wind, row"; "the radioactivity was being swept upwards by the air current and out into the atmosphere"

### 88. `29db51e6`

- mot français : « pie » (nom)
- mot anglais : « loudmouth »
- indication jointe à la traduction : Personne bavarde
- sens visé :
  - lemmes anglais : loudmouth, blusterer
  - glose : a person who causes trouble by speaking indiscreetly
  - hyperonyme : troublemaker, trouble maker, troubler, mischief-maker, bad hat ; glose : someone who deliberately stirs up trouble

### 89. `ed0a0e41`

- mot français : « combustible fossile » (nom)
- mot anglais : « fossil fuel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : fossil fuel
  - glose : fuel consisting of the remains of organisms preserved in rocks in the earth's crust with high carbon and hydrogen content
  - hyperonyme : fuel ; glose : a substance that can be consumed to produce energy; "more fuel is needed during the winter months"; "they developed alternative fuels for aircraft"

### 90. `c64f6e93`

- mot français : « support » (nom)
- mot anglais : « base »
- indication jointe à la traduction : (Sens figuré) (Vieilli) Aide, appui, soutien moral, protection.
- sens visé :
  - lemmes anglais : basis, base, foundation, fundament, groundwork, cornerstone
  - glose : the fundamental assumptions from which something is begun or developed or calculated or explained; "the whole argument rested on a basis of conjecture"
  - hyperonyme : assumption, supposition, supposal ; glose : a hypothesis that is taken for granted; "any society is built upon certain assumptions"

### 91. `daf8a33a`

- mot français : « cybernétique » (nom)
- mot anglais : « cybernetics »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cybernetics
  - glose : (biology) the field of science concerned with processes of communication and control (especially the comparison of these processes in biological and artificial systems)
  - hyperonyme : information science, informatics, information processing, IP ; glose : the sciences concerned with gathering, manipulating, storing, retrieving, and classifying recorded information

### 92. `a2445118`

- mot français : « unité » (nom)
- mot anglais : « unit »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : unit, social unit
  - glose : an organization regarded as part of a larger social group; "the coach said the offensive unit did a good job"; "after the battle the soldier had trouble rejoining his unit"
  - hyperonyme : organization, organisation ; glose : a group of people who work together

### 93. `037e08be`

- mot français : « camarilla » (nom)
- mot anglais : « camarilla »
- indication jointe à la traduction : coterie, clique
- sens visé :
  - lemmes anglais : cabal, faction, junto, camarilla
  - glose : a clique (often secret) that seeks power usually through intrigue
  - hyperonyme : clique, coterie, ingroup, inner circle, pack, camp ; glose : an exclusive circle of people with a common purpose

### 94. `7bb7333e`

- mot français : « jaguar » (nom)
- mot anglais : « jaguar »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : jaguar, panther, Panthera onca, Felis onca
  - glose : a large spotted feline of tropical America similar to the leopard; in some classifications considered a member of the genus Felis
  - hyperonyme : big cat, cat ; glose : any of several large cats typically able to roar and living in the wild

### 95. `69b3aecb`

- mot français : « biche » (nom)
- mot anglais : « doe »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Department of Energy, Energy Department, Energy, DOE
  - glose : the federal department responsible for maintaining a national energy policy of the United States; created in 1977
  - hyperonyme : executive department ; glose : a federal department in the executive branch of the government of the United States

### 96. `cf83bad4`

- mot français : « pilier » (nom)
- mot anglais : « column »
- indication jointe à la traduction : (Architecture) (Maçonnerie) Ouvrage de maçonnerie en forme de grosse colonne ronde, carrée, etc.
- sens visé :
  - lemmes anglais : column, pillar
  - glose : (architecture) a tall vertical cylindrical structure standing upright and used to support a structure
  - hyperonyme : upright, vertical ; glose : a vertical structural member as a post or stake; "the ball sailed between the uprights"

### 97. `486a52e1`

- mot français : « règlement » (nom)
- mot anglais : « payment »
- indication jointe à la traduction : Action de payer, de régler une facture
- sens visé :
  - lemmes anglais : payment, defrayal, defrayment
  - glose : the act of paying money
  - hyperonyme : commerce, commercialism, mercantilism ; glose : transactions (sales and purchases) having the objective of supplying commodities (goods and services)

### 98. `7470305b`

- mot français : « Romain / romain » (nom)
- mot anglais : « Roman »
- indication jointe à la traduction : Citoyen de l’Empire romain | Habitant de Rome | typographie
- sens visé :
  - lemmes anglais : roman, roman type, roman letters, roman print
  - glose : a typeface used in ancient Roman inscriptions
  - hyperonyme : proportional font ; glose : any font whose different characters have different widths

### 99. `c6ac2685`

- mot français : « avancement » (nom)
- mot anglais : « advance »
- indication jointe à la traduction : Progrès
- sens visé :
  - lemmes anglais : advance, rise
  - glose : increase in price or value; "the news caused a general advance on the stock market"
  - hyperonyme : increase, step-up ; glose : the act of increasing something; "he gave me an increase in salary"

### 100. `a5b73c7e`

- mot français : « dessus-de-lit » (nom)
- mot anglais : « bedspread »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bedspread, bedcover, bed cover, bed covering, counterpane, spread
  - glose : decorative cover for a bed
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 101. `632cdf30`

- mot français : « patriarcat » (nom)
- mot anglais : « patriarchate »
- indication jointe à la traduction : Dignité de patriarche
- sens visé :
  - lemmes anglais : patriarchy, patriarchate
  - glose : a form of social organization in which a male is the family head and title is traced through the male line
  - hyperonyme : social organization, social organisation, social structure, social system, structure ; glose : the people in a society considered as a system organized by a characteristic pattern of relationships; "the social organization of England and America is very different"; "sociologists have studied the changing structure of the family"

### 102. `206eb737`

- mot français : « bois » (nom)
- mot anglais : « wood »
- indication jointe à la traduction : Club de golf | Substance dure et fibreuse des arbres
- sens visé :
  - lemmes anglais : Wood, Natalie Wood
  - glose : United States film actress (1938-1981)
  - hyperonyme : (aucun)

### 103. `7f35731b`

- mot français : « Allemande » (nom)
- mot anglais : « German »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : German
  - glose : a person of German nationality
  - hyperonyme : European ; glose : a native or inhabitant of Europe

### 104. `d69d65b4`

- mot français : « enquête » (nom)
- mot anglais : « inquiry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : question, inquiry, enquiry, query, interrogation
  - glose : an instance of questioning; "there was a question about my training"; "we made inquiries of all those who were present"
  - hyperonyme : questioning, inquiring ; glose : a request for information

### 105. `6b26170c`

- mot français : « radiation » (nom)
- mot anglais : « radiation »
- indication jointe à la traduction : Propagation d’énergie.
- sens visé :
  - lemmes anglais : radiation
  - glose : the spread of a group of organisms into new habitats
  - hyperonyme : spread, spreading ; glose : process or result of distributing or extending over a wide expanse of space
  - hyperonyme : natural process, natural action, action, activity ; glose : a process existing in or produced by nature (rather than by the intent of human beings); "the action of natural forces"; "volcanic activity"

### 106. `5b616c41`

- mot français : « retenue » (nom)
- mot anglais : « carry »
- indication jointe à la traduction : (Arithmétique) Chiffre, nombre que l’on retient.
- sens visé :
  - lemmes anglais : carry
  - glose : the act of carrying something
  - hyperonyme : transportation, transport, transfer, transferral, conveyance ; glose : the act of moving something from one location to another

### 107. `becd6939`

- mot français : « mégère » (nom)
- mot anglais : « shrew »
- indication jointe à la traduction : Femme méchante
- sens visé :
  - lemmes anglais : shrew, termagant
  - glose : a scolding nagging bad-tempered woman
  - hyperonyme : unpleasant woman, disagreeable woman ; glose : a woman who is an unpleasant person

### 108. `fcfc4418`

- mot français : « galilée » (nom)
- mot anglais : « galilee »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Galilee
  - glose : an area of northern Israel; formerly the northern part of Palestine and the ancient kingdom of Israel; the scene of Jesus's ministry
  - hyperonyme : (aucun)

### 109. `d92fc4a7`

- mot français : « échec » (nom)
- mot anglais : « reversal »
- indication jointe à la traduction : Revers dans une entreprise.
- sens visé :
  - lemmes anglais : about-face, volte-face, reversal, policy change
  - glose : a major change in attitude or principle or point of view; "an about-face on foreign policy"
  - hyperonyme : change ; glose : the action of changing something; "the change of government had no impact on the economy"; "his change on abortion cost him the election"

### 110. `5bb16bb8`

- mot français : « romani » (nom)
- mot anglais : « Romani »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Gypsy, Gipsy, Romany, Rommany, Romani, Roma, Bohemian
  - glose : a member of a people with dark skin and hair who speak Romany and who traditionally live by seasonal work and fortunetelling; they are believed to have originated in northern India but now are living on all continents (but mostly in Europe, North Africa, and North America)
  - hyperonyme : Indian ; glose : a native or inhabitant of India

### 111. `a3993d2f`

- mot français : « contusion » (nom)
- mot anglais : « bruise »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bruise, contusion
  - glose : an injury that doesn't break the skin but results in some discoloration
  - hyperonyme : injury, hurt, harm, trauma ; glose : any physical damage to the body caused by violence or accident or fracture etc.

### 112. `78500de7`

- mot français : « donnée » (nom)
- mot anglais : « premise »
- indication jointe à la traduction : Point sur lequel on fonde un raisonnement
- sens visé :
  - lemmes anglais : premise, premiss, assumption
  - glose : a statement that is assumed to be true and from which a conclusion can be drawn; "on the assumption that he has been injured we can infer that he will not to play"
  - hyperonyme : postulate, posit ; glose : (logic) a proposition that is accepted as true in order to provide a basis for logical reasoning

### 113. `ce6863b8`

- mot français : « moonshine » (nom)
- mot anglais : « moonshine »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : moonlight, moonshine, Moon
  - glose : the light of the Moon; "moonlight is the smuggler's enemy"; "the Moon was bright enough to read by"
  - hyperonyme : light, visible light, visible radiation ; glose : (physics) electromagnetic radiation that can produce a visual sensation; "the light was filtered through a soft glass window"

### 114. `466c6ac6`

- mot français : « belle-fille » (nom)
- mot anglais : « stepdaughter »
- indication jointe à la traduction : Fille du conjoint
- sens visé :
  - lemmes anglais : stepdaughter
  - glose : a daughter of your spouse by a former marriage
  - hyperonyme : stepchild ; glose : a child of your spouse by a former marriage

### 115. `9222776e`

- mot français : « henry » (nom)
- mot anglais : « henry »
- indication jointe à la traduction : Unité de mesure d’inductance
- sens visé :
  - lemmes anglais : Henry, Patrick Henry
  - glose : a leader of the American Revolution and a famous orator who spoke out against British rule of the American colonies (1736-1799)
  - hyperonyme : (aucun)

### 116. `a178f11e`

- mot français : « constipation » (nom)
- mot anglais : « constipation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : constipation, irregularity
  - glose : irregular and infrequent or difficult evacuation of the bowels; can be a symptom of intestinal obstruction or diverticulitis
  - hyperonyme : symptom ; glose : (medicine) any sensation or change in bodily function that is experienced by a patient and is associated with a particular disease

### 117. `d7607c5b`

- mot français : « football américain » (nom)
- mot anglais : « American football »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : American football, American football game
  - glose : a game played by two teams of 11 players on a rectangular field 100 yards long; teams try to get possession of the ball and advance it across the opponents goal line in a series of (running or passing) plays
  - hyperonyme : football, football game ; glose : any of various games played with a ball (round or oval) in which two teams try to kick or carry or propel the ball into each other's goal

### 118. `7fb5f4c1`

- mot français : « quotient » (nom)
- mot anglais : « quotient »
- indication jointe à la traduction : Arithmétique | Sens général : ratio, coefficient
- sens visé :
  - lemmes anglais : quotient
  - glose : the ratio of two quantities to be divided
  - hyperonyme : ratio ; glose : the relative magnitudes of two quantities (usually expressed as a quotient)

### 119. `5307fe73`

- mot français : « défaut » (nom)
- mot anglais : « defect »
- indication jointe à la traduction : (Arts) Parties faibles ou défectueuses | Imperfection morale | Imperfection physique
- sens visé :
  - lemmes anglais : defect, fault, flaw
  - glose : an imperfection in an object or machine; "a flaw caused the crystal to shatter"; "if there are any defects you should send it back to the manufacturer"
  - hyperonyme : imperfection, imperfectness ; glose : the state or an instance of being imperfect

### 120. `45a82c42`

- mot français : « milieu » (nom)
- mot anglais : « centre »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : center, centre, midpoint
  - glose : a point equidistant from the ends of a line or the extremities of a figure
  - hyperonyme : point ; glose : the precise location of something; a spatially limited location; "she walked to a point where she could survey the whole street"

### 121. `f823aaa8`

- mot français : « sénat » (nom)
- mot anglais : « senate »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : senate
  - glose : assembly possessing high legislative powers
  - hyperonyme : legislature, legislative assembly, legislative body, general assembly, law-makers ; glose : persons who make or amend or repeal laws

### 122. `8c73531a`

- mot français : « bombe » (nom)
- mot anglais : « babe »
- indication jointe à la traduction : Très belle personne
- sens visé :
  - lemmes anglais : baby, babe, sister
  - glose : (slang) sometimes used as a term of address for attractive young women
  - hyperonyme : girl, miss, missy, young lady, young woman, fille ; glose : a young woman; "a young lady of 18"

### 123. `238002eb`

- mot français : « tycoon » (nom)
- mot anglais : « tycoon »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : baron, big businessman, business leader, king, magnate, mogul, power, top executive, tycoon
  - glose : a very wealthy or powerful businessman; "an oil baron"
  - hyperonyme : businessman, man of affairs ; glose : a person engaged in commercial or industrial business (especially an owner or executive)

