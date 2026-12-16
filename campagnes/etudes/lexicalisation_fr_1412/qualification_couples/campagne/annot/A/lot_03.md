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
  "motif": "autre_sens",
  "justification": "..."
 }
]
```

## Lot 3 sur 8

Éléments 231 à 345 de la feuille (115 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_03.json`.

## Éléments (115)

### 231. `2b70ec93`

- mot français : « jusquiame » (nom)
- sens proposé :
  - lemmes anglais : henbane, black henbane, stinking nightshade, Hyoscyamus niger
  - glose : poisonous fetid Old World herb having sticky hairy leaves and yellow-brown flowers; yields hyoscyamine and scopolamine
  - hyperonyme : herb, herbaceous plant ; glose : a plant lacking a permanent woody stem; many are flowering garden plants or potherbs; some having medicinal properties; some are pests

### 232. `f334c1b2`

- mot français : « sophiste » (nom)
- sens proposé :
  - lemmes anglais : sophism, sophistry, sophistication
  - glose : a deliberately invalid argument displaying ingenuity in reasoning in the hope of deceiving someone
  - hyperonyme : fallacy, false belief ; glose : a misconception resulting from incorrect reasoning

### 233. `cacf5771`

- mot français : « étrille » (nom)
- sens proposé :
  - lemmes anglais : currycomb
  - glose : a square comb with rows of small teeth; used to curry horses
  - hyperonyme : comb ; glose : a flat device with narrow pointed teeth on one edge; disentangles or arranges hair

### 234. `8a77f185`

- mot français : « légumes verts » (nom)
- sens proposé :
  - lemmes anglais : greens, green, leafy vegetable
  - glose : any of various leafy plants or their leaves and stems eaten as vegetables
  - hyperonyme : vegetable, veggie, veg ; glose : edible seeds or roots or stems or leaves or bulbs or tubers or nonsweet fruits of any of numerous herbaceous plant

### 235. `3617d358`

- mot français : « économiser » (nom)
- sens proposé :
  - lemmes anglais : save
  - glose : (sports) the act of preventing the opposition from scoring; "the goalie made a brilliant save"; "the relief pitcher got credit for a save"
  - hyperonyme : prevention, bar ; glose : the act of preventing; "there was no bar against leaving"; "money was allocated to study the cause and prevention of influenza"

### 236. `f6c74c17`

- mot français : « racine » (nom)
- sens proposé :
  - lemmes anglais : root
  - glose : a number that, when multiplied by itself some number of times, equals a given number
  - hyperonyme : number ; glose : a concept of quantity involving zero and units; "every number has a unique position in the sequence"

### 237. `c260744e`

- mot français : « débris » (nom)
- sens proposé :
  - lemmes anglais : leftover, remnant
  - glose : a small part or portion that remains after the main part no longer exists
  - hyperonyme : remainder, balance, residual, residue, residuum, rest ; glose : something left after other parts have been taken away; "there was no remainder"; "he threw away the rest"; "he took what he wanted and I got the balance"

### 238. `2d7912ea`

- mot français : « loin » (adjectif)
- sens proposé :
  - lemmes anglais : far
  - glose : being of a considerable distance or length; "a far trek"
  - sens voisin (adjectif proche) : long ; glose : primarily spatial sense; of relatively great or greater than average spatial extension or extension as specified; "a long road"; "a long distance"; "contained many long words"; "ten miles long"

### 239. `1c41f501`

- mot français : « crasse » (nom)
- sens proposé :
  - lemmes anglais : dirt, filth, grime, soil, stain, grease, grunge
  - glose : the state of being covered with unclean things
  - hyperonyme : dirtiness, uncleanness ; glose : the state of being unsanitary

### 240. `7335e00b`

- mot français : « pognon » (nom)
- sens proposé :
  - lemmes anglais : dough
  - glose : a flour mixture stiff enough to knead or roll
  - hyperonyme : concoction, mixture, intermixture ; glose : any foodstuff made by combining different ingredients; "he volunteered to taste her latest concoction"; "he drank a mixture of beer and lemonade"

### 241. `4d121adf`

- mot français : « basse » (nom)
- sens proposé :
  - lemmes anglais : bass
  - glose : the member with the lowest range of a family of musical instruments
  - hyperonyme : musical instrument, instrument ; glose : any of various devices or contrivances that can be used to produce musical tones or sounds

### 242. `c39db403`

- mot français : « confrère » (nom)
- sens proposé :
  - lemmes anglais : Brother
  - glose : (Roman Catholic Church) a title given to a monk and used as form of address; "a Benedictine Brother"
  - hyperonyme : monk, monastic ; glose : a male religious living in a cloister and devoting himself to contemplation and prayer and work

### 243. `2fee6828`

- mot français : « bitume » (nom)
- sens proposé :
  - lemmes anglais : asphalt
  - glose : mixed asphalt and crushed gravel or sand; used especially for paving but also for roofing
  - hyperonyme : paving, pavement, paving material ; glose : material used to pave an area

### 244. `42e9fe65`

- mot français : « gorge » (nom)
- sens proposé :
  - lemmes anglais : esophagus, oesophagus, gorge, gullet
  - glose : the passage between the pharynx and the stomach
  - hyperonyme : passage, passageway ; glose : a path or channel or duct through or along which something may pass; "the nasal passages"
  - hyperonyme : muscular structure, musculature, muscle system ; glose : the muscular system of an organism

### 245. `8ca58f98`

- mot français : « stellaires » (nom)
- sens proposé :
  - lemmes anglais : Stellaria, genus Stellaria
  - glose : common chickweed; stitchwort
  - hyperonyme : caryophylloid dicot family ; glose : family of relatively early dicotyledonous plants including mostly flowers

### 246. `eba76eb4`

- mot français : « rachat » (nom)
- sens proposé :
  - lemmes anglais : redemption, repurchase, buyback
  - glose : the act of purchasing back something previously sold
  - hyperonyme : purchase ; glose : the acquisition of something for payment; "they closed the purchase with a handshake"

### 247. `62540787`

- mot français : « faire attention » (verbe)
- sens proposé :
  - lemmes anglais : heed, mind, listen
  - glose : pay close attention to; give heed to; "Heed the advice of the old men"
  - hyperonyme : obey ; glose : be obedient to

### 248. `5090a75a`

- mot français : « tourtereau » (nom)
- sens proposé :
  - lemmes anglais : Australian turtledove, turtledove, Stictopelia cuneata
  - glose : small Australian dove
  - hyperonyme : dove ; glose : any of numerous small pigeons

### 249. `153db0b8`

- mot français : « étendu » (adjectif)
- sens proposé :
  - lemmes anglais : elongated, extended, lengthened, prolonged
  - glose : drawn out or made longer spatially; "Picasso's elongated Don Quixote"; "lengthened skirts are fashionable this year"; "the extended airport runways can accommodate larger planes"; "a prolonged black line across the page"
  - sens voisin (adjectif proche) : long ; glose : primarily spatial sense; of relatively great or greater than average spatial extension or extension as specified; "a long road"; "a long distance"; "contained many long words"; "ten miles long"

### 250. `0d526501`

- mot français : « sol » (nom)
- sens proposé :
  - lemmes anglais : gram, gramme, gm, g
  - glose : a metric unit of weight equal to one thousandth of a kilogram
  - hyperonyme : metric weight unit, weight unit ; glose : a decimal unit of weight based on the gram

### 251. `0ad125e1`

- mot français : « homicide » (nom)
- sens proposé :
  - lemmes anglais : murderer, liquidator, manslayer
  - glose : a criminal who commits homicide (who performs the unlawful premeditated killing of another human being)
  - hyperonyme : criminal, felon, crook, outlaw, malefactor ; glose : someone who has committed a crime or has been legally convicted of a crime
  - hyperonyme : killer, slayer ; glose : someone who causes the death of a person or animal

### 252. `ae096770`

- mot français : « trépied » (nom)
- sens proposé :
  - lemmes anglais : tripod
  - glose : a three-legged rack used for support
  - hyperonyme : rack, stand ; glose : a support for displaying various articles; "the newspapers were arranged on a rack"

### 253. `8fb0c1fc`

- mot français : « ratiocination » (nom)
- sens proposé :
  - lemmes anglais : conclusion, ratiocination
  - glose : the proposition arrived at by logical reasoning (such as the proposition that must follow from the major and minor premises of a syllogism)
  - hyperonyme : proposition ; glose : (logic) a statement that affirms or denies something and is either true or false

### 254. `c485280e`

- mot français : « charge » (nom)
- sens proposé :
  - lemmes anglais : accusation, charge
  - glose : an assertion that someone is guilty of a fault or offence; "the newspaper published charges that Jones was guilty of drunken driving"
  - hyperonyme : assertion, averment, asseveration ; glose : a declaration that is made emphatically (as if no supporting evidence were necessary)

### 255. `65d3ba73`

- mot français : « estime » (nom)
- sens proposé :
  - lemmes anglais : standing
  - glose : the act of assuming or maintaining an erect upright position
  - hyperonyme : motion, movement, move, motility ; glose : a change of position that does not entail a change of location; "the reflex motion of his eyebrows revealed his surprise"; "movement is a sign of life"; "an impatient move of his hand"; "gastrointestinal motility"

### 256. `fbca5be9`

- mot français : « vice » (nom)
- sens proposé :
  - lemmes anglais : frailty, vice
  - glose : moral weakness
  - hyperonyme : evil, evilness ; glose : the quality of being morally wrong in principle or practice; "attempts to explain the origin of evil in the world"

### 257. `55d1a0c1`

- mot français : « chimie » (nom)
- sens proposé :
  - lemmes anglais : chemistry, chemical science
  - glose : the science of matter; the branch of the natural sciences dealing with the composition of substances and their properties and reactions
  - hyperonyme : natural science ; glose : the sciences involved in the study of the physical world and its phenomena

### 258. `ecfca6bd`

- mot français : « lutin » (nom)
- sens proposé :
  - lemmes anglais : fagot, faggot, fag, fairy, nance, pansy, queen, queer, poof, poove, pouf
  - glose : offensive term for an openly homosexual man
  - hyperonyme : gay man, shirtlifter ; glose : a homosexual man

### 259. `46917fec`

- mot français : « réseau » (nom)
- sens proposé :
  - lemmes anglais : system
  - glose : a procedure or process for obtaining an objective; "they had to devise a system that did not depend on cooperation"
  - hyperonyme : plan of action ; glose : a plan for actively doing something

### 260. `512151ab`

- mot français : « affolement » (nom)
- sens proposé :
  - lemmes anglais : folly, foolishness, craziness, madness
  - glose : the quality of being rash and foolish; "trying to drive through a blizzard is the height of folly"; "adjusting to an insane society is total foolishness"
  - hyperonyme : stupidity ; glose : a poor ability to understand or to profit from experience

### 261. `33df91ae`

- mot français : « cabillaud » (adjectif)
- sens proposé :
  - lemmes anglais : collect, cod
  - glose : payable by the recipient on delivery; "a collect call"; "the letter came collect"; "a COD parcel"
  - sens voisin (adjectif proche) : due ; glose : owed and payable immediately or on demand; "payment is due"

### 262. `180d00ca`

- mot français : « asphyxier » (verbe)
- sens proposé :
  - lemmes anglais : suffocate, stifle, asphyxiate
  - glose : be asphyxiated; die from lack of oxygen; "The child suffocated under the pillow"
  - hyperonyme : die, decease, perish, go, exit, pass away, expire, pass, kick the bucket, cash in one's chips, buy the farm, conk, give-up the ghost, drop dead, pop off, choke, croak, snuff it ; glose : pass from physical life and lose all bodily attributes and functions necessary to sustain life; "She died from cancer"; "The children perished in the fire"; "The patient went peacefully"; "The old guy kicked the bucket at the age of 102"

### 263. `6a0a2129`

- mot français : « cadenas » (verbe)
- sens proposé :
  - lemmes anglais : lock, interlock, interlace
  - glose : hold in a locking position; "He locked his hands around her neck"
  - hyperonyme : hold, take hold ; glose : have or hold in one's hands or grip; "Hold this bowl for a moment, please"; "A crazy idea took hold of him"

### 264. `0c34fc7b`

- mot français : « tapage » (nom)
- sens proposé :
  - lemmes anglais : tumult, tumultuousness, uproar, garboil
  - glose : a state of commotion and noise and confusion
  - hyperonyme : disturbance, disruption, commotion, flutter, hurly burly, to-do, hoo-ha, hoo-hah, kerfuffle ; glose : a disorderly outburst or tumult; "they were amazed by the furious disturbance they had caused"

### 265. `4da0a525`

- mot français : « exil » (nom)
- sens proposé :
  - lemmes anglais : exile, expatriate, expat
  - glose : a person who is voluntarily absent from home or country; "American expatriates"
  - hyperonyme : absentee ; glose : one that is absent or not in residence

### 266. `513e3aac`

- mot français : « désir » (nom)
- sens proposé :
  - lemmes anglais : need, want
  - glose : anything that is necessary but lacking; "he had sufficient means to meet his simple needs"; "I tried to supply his wants"
  - hyperonyme : necessity, essential, requirement, requisite, necessary ; glose : anything indispensable; "food and shelter are necessities of life"; "the essentials of the good life"; "allow farmers to buy their requirements under favorable conditions"; "a place where the requisites of water fuel and fodder can be obtained"

### 267. `c1f87209`

- mot français : « tasse » (nom)
- sens proposé :
  - lemmes anglais : cup
  - glose : a punch served in a pitcher instead of a punch bowl
  - hyperonyme : punch ; glose : an iced mixed drink usually containing alcohol and prepared for multiple servings; normally served in a punch bowl

### 268. `668294d8`

- mot français : « ensorceleur » (nom)
- sens proposé :
  - lemmes anglais : enchanter
  - glose : a sorcerer or magician
  - hyperonyme : sorcerer, magician, wizard, necromancer, thaumaturge, thaumaturgist ; glose : one who practices magic or sorcery

### 269. `37a29e1b`

- mot français : « jaune citron » (nom)
- sens proposé :
  - lemmes anglais : gamboge, lemon, lemon yellow, maize
  - glose : a strong yellow color
  - hyperonyme : yellow, yellowness ; glose : yellow color or pigment; the chromatic color resembling the hue of sunflowers or ripe lemons

### 270. `c8fd151d`

- mot français : « bombe » (nom)
- sens proposé :
  - lemmes anglais : baby, babe, sister
  - glose : (slang) sometimes used as a term of address for attractive young women
  - hyperonyme : girl, miss, missy, young lady, young woman, fille ; glose : a young woman; "a young lady of 18"

### 271. `3843e641`

- mot français : « furcula » (nom)
- sens proposé :
  - lemmes anglais : wishbone, wishing bone
  - glose : the furcula of a domestic fowl
  - hyperonyme : furcula ; glose : a forked bone formed by the fusion of the clavicles of most birds

### 272. `d72eb3e9`

- mot français : « shoshone » (nom)
- sens proposé :
  - lemmes anglais : Shoshone, Shoshoni
  - glose : a member of the North American Indian people (related to the Aztecs) of the southwestern United States
  - hyperonyme : Indian, American Indian, Red Indian ; glose : a member of the race of people living in America when Europeans arrived

### 273. `792b72db`

- mot français : « bois » (nom)
- sens proposé :
  - lemmes anglais : Wood, Natalie Wood
  - glose : United States film actress (1938-1981)
  - hyperonyme : (aucun)

### 274. `e863f4b5`

- mot français : « nid » (nom)
- sens proposé :
  - lemmes anglais : nest
  - glose : furniture pieces made to fit close together
  - hyperonyme : furniture, piece of furniture, article of furniture ; glose : furnishings that make a room or other area ready for occupancy; "they had too much furniture for the small apartment"; "there was only one piece of furniture in the room"

### 275. `c14648d3`

- mot français : « équivalent » (nom)
- sens proposé :
  - lemmes anglais : equivalent
  - glose : a person or thing equal to another in value or measure or force or effect or significance etc; "send two dollars or the equivalent in stamps"
  - hyperonyme : cognition, knowledge, noesis ; glose : the psychological result of perception and learning and reasoning

### 276. `6b86fb38`

- mot français : « abrogation » (nom)
- sens proposé :
  - lemmes anglais : cancellation
  - glose : the speech act of revoking or annulling or making void
  - hyperonyme : negation ; glose : the speech act of negating

### 277. `5bd5534d`

- mot français : « réfléchir » (verbe)
- sens proposé :
  - lemmes anglais : rethink
  - glose : change one's mind; "He rethought his decision to take a vacation"
  - hyperonyme : think, believe, consider, conceive ; glose : judge or regard; look upon; judge; "I think he is very smart"; "I believe her to be very smart"; "I think that he is her boyfriend"; "The racist conceives such people to be inferior"

### 278. `1eb0bcf1`

- mot français : « ennui » (nom)
- sens proposé :
  - lemmes anglais : lethargy, lassitude, sluggishness
  - glose : a state of comatose torpor (as found in sleeping sickness)
  - hyperonyme : torpor, torpidity ; glose : a state of motor and mental inactivity with a partial suspension of sensibility; "he fell into a deep torpor"

### 279. `e1a87fec`

- mot français : « octogone » (nom)
- sens proposé :
  - lemmes anglais : octagon
  - glose : an eight-sided polygon
  - hyperonyme : polygon, polygonal shape ; glose : a closed plane figure bounded by straight sides

### 280. `ba46a378`

- mot français : « enculé » (nom)
- sens proposé :
  - lemmes anglais : sodomite, sodomist, sod, bugger
  - glose : someone who engages in anal copulation (especially a male who engages in anal copulation with another male)
  - hyperonyme : pervert, deviant, deviate, degenerate ; glose : a person whose behavior deviates from what is acceptable especially in sexual behavior

### 281. `e978ac73`

- mot français : « générosité » (nom)
- sens proposé :
  - lemmes anglais : generosity, generousness
  - glose : the trait of being willing to give your money or time
  - hyperonyme : kindness ; glose : the quality of being warmhearted and considerate and humane and sympathetic

### 282. `d7cdac5c`

- mot français : « défaut » (nom)
- sens proposé :
  - lemmes anglais : defect, fault, flaw
  - glose : an imperfection in an object or machine; "a flaw caused the crystal to shatter"; "if there are any defects you should send it back to the manufacturer"
  - hyperonyme : imperfection, imperfectness ; glose : the state or an instance of being imperfect

### 283. `6ecb8a7c`

- mot français : « moral » (adjectif)
- sens proposé :
  - lemmes anglais : moral
  - glose : concerned with principles of right and wrong or conforming to standards of behavior and character based on those principles; "moral sense"; "a moral scrutiny"; "a moral lesson"; "a moral quandary"; "moral convictions"; "a moral life"
  - sens voisin (adjectif proche) : chaste ; glose : abstaining from unlawful sexual intercourse

### 284. `b75911ae`

- mot français : « solide » (adjectif)
- sens proposé :
  - lemmes anglais : solid
  - glose : of definite shape and volume; firm; neither liquid nor gaseous; "ice is water in the solid state"
  - sens voisin (adjectif proche) : coagulated, solidified ; glose : changed into a solid mass

### 285. `28661c85`

- mot français : « baleines à fanons » (nom)
- sens proposé :
  - lemmes anglais : baleen whale, whalebone whale
  - glose : whale with plates of whalebone along the upper jaw for filtering plankton from the water
  - hyperonyme : whale ; glose : any of the larger cetacean mammals having a streamlined body and breathing through a blowhole on the head

### 286. `b5a09b64`

- mot français : « chlorophytes » (nom)
- sens proposé :
  - lemmes anglais : green algae, chlorophyte
  - glose : algae that are clear green in color; often growing on wet ricks or damp wood or the surface of stagnant water
  - hyperonyme : alga, algae ; glose : primitive chlorophyll-containing mainly aquatic eukaryotic organisms lacking true stems and roots and leaves

### 287. `418d29b4`

- mot français : « ladino » (nom)
- sens proposé :
  - lemmes anglais : mestizo, ladino
  - glose : a person of mixed racial ancestry (especially mixed European and Native American ancestry)
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 288. `9dc29f00`

- mot français : « raser » (nom)
- sens proposé :
  - lemmes anglais : shave, shaving
  - glose : the act of removing hair with a razor
  - hyperonyme : depilation, epilation ; glose : the act of removing hair (as from an animal skin)

### 289. `da9a0a75`

- mot français : « dépenser » (verbe)
- sens proposé :
  - lemmes anglais : spend
  - glose : spend completely; "I spend my pocket money in two days"
  - hyperonyme : consume, eat up, use up, eat, deplete, exhaust, run through, wipe out ; glose : use up (resources or materials); "this car consumes a lot of gas"; "We exhausted our savings"; "They run through 20 bottles of wine a week"

### 290. `864a0448`

- mot français : « abime » (nom)
- sens proposé :
  - lemmes anglais : gulf, disconnect, disconnection
  - glose : an unbridgeable disparity (as from a failure of understanding); "he felt a gulf between himself and his former friends"; "there is a vast disconnect between public opinion and federal policy"
  - hyperonyme : disparity ; glose : inequality or difference in some respect

### 291. `937a60b7`

- mot français : « calicot » (nom)
- sens proposé :
  - lemmes anglais : caulk, caulking
  - glose : a waterproof filler and sealant that is used in building and repair to make watertight
  - hyperonyme : sealant, sealer ; glose : a kind of sealing material that is used to form a hard coating on a porous surface (as a coat of paint or varnish used to size a surface)

### 292. `61be33a4`

- mot français : « contretemps » (nom)
- sens proposé :
  - lemmes anglais : contretemps
  - glose : an awkward clash; "he tried to smooth over his contretemps with the policeman"
  - hyperonyme : brush, clash, encounter, skirmish ; glose : a minor short-term fight

### 293. `51cf1a01`

- mot français : « coquille » (nom)
- sens proposé :
  - lemmes anglais : shell
  - glose : the material that forms the hard outer covering of many animals
  - hyperonyme : animal material ; glose : material derived from animals

### 294. `74b16fc9`

- mot français : « menora » (nom)
- sens proposé :
  - lemmes anglais : menorah
  - glose : (Judaism) a candelabrum with nine branches; used during the Hanukkah festival
  - hyperonyme : candelabrum, candelabra ; glose : branched candlestick; ornamental; has several lights

### 295. `4a91a223`

- mot français : « créatif » (adjectif)
- sens proposé :
  - lemmes anglais : creative
  - glose : promoting construction or creation; "creative work"
  - sens voisin (adjectif proche) : constructive ; glose : constructing or tending to construct or improve or promote development; "constructive criticism"; "a constructive attitude"; "a constructive philosophy"; "constructive permission"

### 296. `77af290d`

- mot français : « adorateur » (nom)
- sens proposé :
  - lemmes anglais : worshiper, worshipper
  - glose : someone who admires too much to recognize faults
  - hyperonyme : admirer, adorer ; glose : someone who admires a young woman; "she had many admirers"

### 297. `71f460e7`

- mot français : « salle » (nom)
- sens proposé :
  - lemmes anglais : Hall, Charles Martin Hall
  - glose : United States chemist who developed an economical method of producing aluminum from bauxite (1863-1914)
  - hyperonyme : (aucun)

### 298. `d20bc511`

- mot français : « évidence » (nom)
- sens proposé :
  - lemmes anglais : obviousness, noticeability, noticeableness, patency
  - glose : the property of being easy to see and understand
  - hyperonyme : conspicuousness ; glose : high visibility

### 299. `4ec74afe`

- mot français : « insouciance » (nom)
- sens proposé :
  - lemmes anglais : airiness, buoyancy
  - glose : the property of something weightless and insubstantial
  - hyperonyme : lightness, weightlessness ; glose : the property of being comparatively small in weight; "the lightness of balsa wood"

### 300. `38eb193a`

- mot français : « jeune » (adjectif)
- sens proposé :
  - lemmes anglais : junior
  - glose : including or intended for youthful persons; "a junior sports league"; "junior fashions"
  - sens voisin (adjectif proche) : young, immature ; glose : (used of living things especially persons) in an early period of life or development or growth; "young people"

### 301. `f809632f`

- mot français : « allusion » (nom)
- sens proposé :
  - lemmes anglais : hint, clue
  - glose : a slight indication
  - hyperonyme : indication, indicant ; glose : something that serves to indicate or suggest; "an indication of foul play"; "indications of strain"; "symptoms are the prime indicants of disease"

### 302. `86be918a`

- mot français : « prestation » (nom)
- sens proposé :
  - lemmes anglais : Service, Robert William Service
  - glose : Canadian writer (born in England) who wrote about life in the Yukon Territory (1874-1958)
  - hyperonyme : (aucun)

### 303. `14d5f5cc`

- mot français : « caraïbe » (nom)
- sens proposé :
  - lemmes anglais : Caribbean, Caribbean Sea
  - glose : an arm of the Atlantic Ocean between North and South America; the origin of the Gulf stream
  - hyperonyme : (aucun)

### 304. `75ac075e`

- mot français : « bois » (nom)
- sens proposé :
  - lemmes anglais : timber
  - glose : a beam made of wood
  - hyperonyme : beam ; glose : long thick piece of wood or metal or concrete, etc., used in construction

### 305. `868a1baf`

- mot français : « cap » (nom)
- sens proposé :
  - lemmes anglais : detonator, detonating device, cap
  - glose : a mechanical or electrical explosive device or a small amount of explosive; can be used to initiate the reaction of a disrupting explosive
  - hyperonyme : explosive device ; glose : device that bursts with sudden violence from internal energy

### 306. `013419dd`

- mot français : « révision » (nom)
- sens proposé :
  - lemmes anglais : rewriting, revising
  - glose : editing that involves writing something again
  - hyperonyme : editing, redaction ; glose : putting something (as a literary work or a legislative bill) into acceptable form

### 307. `08e7c2ec`

- mot français : « proportion » (nom)
- sens proposé :
  - lemmes anglais : symmetry, proportion
  - glose : balance among the parts of something
  - hyperonyme : balance, equilibrium, equipoise, counterbalance ; glose : equality of distribution

### 308. `1c800f39`

- mot français : « boudoir » (nom)
- sens proposé :
  - lemmes anglais : ladyfinger
  - glose : small finger-shaped sponge cake
  - hyperonyme : cookie, cooky, biscuit ; glose : any of various small flat sweet cakes (`biscuit' is the British term)

### 309. `7e19d7da`

- mot français : « éventail » (nom)
- sens proposé :
  - lemmes anglais : fan
  - glose : a device for creating a current of air by movement of a surface or surfaces
  - hyperonyme : device ; glose : an instrumentality invented for a particular purpose; "the device is small enough to wear on your wrist"; "a device intended to conserve water"

### 310. `e297bd1f`

- mot français : « paire » (nom)
- sens proposé :
  - lemmes anglais : couple, mates, match
  - glose : a pair of people who live together; "a married couple from Chicago"
  - hyperonyme : family, family unit ; glose : primary social group; parents and children; "he wanted to have a good job before starting a family"

### 311. `7f8c2bf8`

- mot français : « friche » (nom)
- sens proposé :
  - lemmes anglais : vacant lot, building site
  - glose : a lot on which there are no permanent buildings
  - hyperonyme : lot ; glose : a parcel of land having fixed boundaries; "he bought a lot on the lake"

### 312. `6e08555e`

- mot français : « barre » (nom)
- sens proposé :
  - lemmes anglais : stave, lag
  - glose : one of several thin slats of wood forming the sides of a barrel or bucket
  - hyperonyme : slat, spline ; glose : a thin strip (wood or metal)

### 313. `f18cc87e`

- mot français : « même » (adjectif)
- sens proposé :
  - lemmes anglais : like, same
  - glose : equal in amount or value; "like amounts"; "equivalent amounts"; "the same amount"; "gave one six blows and the other a like number"; "the same number"
  - hyperonyme : (aucun)

### 314. `249e21a4`

- mot français : « assertion » (nom)
- sens proposé :
  - lemmes anglais : assertion, averment, asseveration
  - glose : a declaration that is made emphatically (as if no supporting evidence were necessary)
  - hyperonyme : declaration ; glose : a statement that is emphatic and explicit (spoken or written)

### 315. `06064fa0`

- mot français : « terne » (verbe)
- sens proposé :
  - lemmes anglais : dull, blunt
  - glose : make dull or blunt; "Too much cutting dulls the knife's edge"
  - hyperonyme : change, alter, modify ; glose : cause to change; make different; cause a transformation; "The advent of the automobile may have altered the growth pattern of the city"; "The discussion has changed my thinking about the issue"

### 316. `37d39687`

- mot français : « mnémotechnique » (adjectif)
- sens proposé :
  - lemmes anglais : mnemonic, mnemotechnic, mnemotechnical
  - glose : of or relating to or involved the practice of aiding the memory; "mnemonic device"
  - hyperonyme : (aucun)

### 317. `223e7d66`

- mot français : « atmosphère » (nom)
- sens proposé :
  - lemmes anglais : air, airwave
  - glose : medium for radio and television broadcasting; "the program was on the air from 9 til midnight"; "the president used the airwaves to take his message to the people"
  - hyperonyme : medium ; glose : an intervening substance through which signals can travel as a means for communication

### 318. `08cd4dc0`

- mot français : « vaccin » (nom)
- sens proposé :
  - lemmes anglais : jab, jabbing, poke, poking, thrust, thrusting
  - glose : a sharp hand gesture (resembling a blow); "he warned me with a jab with his finger"; "he made a thrusting motion with his fist"
  - hyperonyme : gesture ; glose : motion of hands or body to emphasize or help to express a thought or feeling

### 319. `459a9ceb`

- mot français : « nuitée » (nom)
- sens proposé :
  - lemmes anglais : Nox, Night
  - glose : Roman goddess of night; daughter of Erebus; counterpart of Greek Nyx
  - hyperonyme : (aucun)

### 320. `ef987176`

- mot français : « donner » (verbe)
- sens proposé :
  - lemmes anglais : leave, leave alone, leave behind
  - glose : leave unchanged or undisturbed or refrain from taking; "leave it as is"; "leave the young fawn alone"; "leave the flowers that you see in the park behind"
  - hyperonyme : refrain, forbear ; glose : resist doing something; "He refrained from hitting him back"; "she could not forbear weeping"

### 321. `40cfc7a5`

- mot français : « engager » (verbe)
- sens proposé :
  - lemmes anglais : pledge
  - glose : give as a guarantee; "I pledge my honor"
  - hyperonyme : consign, charge ; glose : give over to another for care or safekeeping; "consign your baggage"

### 322. `99be252d`

- mot français : « tout » (nom)
- sens proposé :
  - lemmes anglais : none
  - glose : a canonical hour that is the ninth hour of the day counting from sunrise
  - hyperonyme : hour, time of day ; glose : clock time; "the hour is getting late"

### 323. `744833d8`

- mot français : « convoi » (nom)
- sens proposé :
  - lemmes anglais : convoy
  - glose : a procession of land vehicles traveling together
  - hyperonyme : procession ; glose : the group action of a collection of people or animals or vehicles moving ahead in more or less regular formation; "processions were forbidden"

### 324. `bbce686d`

- mot français : « mariage mixte » (nom)
- sens proposé :
  - lemmes anglais : mixed marriage
  - glose : marriage of two people from different races or different religions or different cultures; "the families of both partners in a mixed marriage often disapprove"
  - hyperonyme : marriage, married couple, man and wife ; glose : two people who are married to each other; "his second marriage was happier than the first"; "a married couple without love"

### 325. `f35157e8`

- mot français : « vulcain » (nom)
- sens proposé :
  - lemmes anglais : red admiral, Vanessa atalanta
  - glose : of temperate Europe and Asia; having black wings with red and white markings
  - hyperonyme : nymphalid, nymphalid butterfly, brush-footed butterfly, four-footed butterfly ; glose : medium to large butterflies found worldwide typically having brightly colored wings and much-reduced nonfunctional forelegs carried folded on the breast

### 326. `3d454980`

- mot français : « disparaître » (verbe)
- sens proposé :
  - lemmes anglais : melt, disappear, evaporate
  - glose : become less intense and fade away gradually; "her resistance melted under his charm"; "her hopes evaporated after years of waiting for her fiance"
  - hyperonyme : weaken ; glose : become weaker; "The prisoner's resistance weakened after seven days"

### 327. `678b748b`

- mot français : « artifice » (nom)
- sens proposé :
  - lemmes anglais : trickery, chicanery, chicane, guile, wile, shenanigan
  - glose : the use of tricks to deceive someone (usually to extract money from them)
  - hyperonyme : deception, deceit, dissembling, dissimulation ; glose : the act of deceiving

### 328. `42c90b1f`

- mot français : « positif » (adjectif)
- sens proposé :
  - lemmes anglais : positive
  - glose : reckoned, situated or tending in the direction which naturally or arbitrarily is taken to indicate increase or progress or onward motion; "positive increase in graduating students"
  - hyperonyme : (aucun)

### 329. `cfc9c57a`

- mot français : « calotte » (nom)
- sens proposé :
  - lemmes anglais : cap, pileus
  - glose : a fruiting structure resembling an umbrella or a cone that forms the top of a stalked fleshy fungus such as a mushroom
  - hyperonyme : plant part, plant structure ; glose : any part of a plant or fungus

### 330. `f5f6e3f2`

- mot français : « correspondre » (verbe)
- sens proposé :
  - lemmes anglais : represent, stand for, correspond
  - glose : take the place of or be parallel or equivalent to; "Because of the sound changes in the course of history, an 'h' in Greek stands for an 's' in Latin"
  - hyperonyme : equal, be ; glose : be identical or equivalent to; "One dollar equals 1,000 rubles these days!"

### 331. `274c2473`

- mot français : « silo » (nom)
- sens proposé :
  - lemmes anglais : silo
  - glose : military installation consisting of an underground structure where ballistic missiles can be stored and fired
  - hyperonyme : military installation ; glose : any facility servicing military forces

### 332. `650217a2`

- mot français : « arête » (nom)
- sens proposé :
  - lemmes anglais : bridge
  - glose : the hard ridge that forms the upper part of the nose; "her glasses left marks on the bridge of her nose"
  - hyperonyme : structure, anatomical structure, complex body part, bodily structure, body structure ; glose : a particular complex anatomical part of a living thing; "he has good bone structure"

### 333. `bfc34b11`

- mot français : « actuel » (adjectif)
- sens proposé :
  - lemmes anglais : current
  - glose : occurring in or belonging to the present time; "current events"; "the current topic"; "current negotiations"; "current psychoanalytic theories"; "the ship's current position"
  - sens voisin (adjectif proche) : actual ; glose : being or existing at the present moment; "the ship's actual position is 22 miles due south of Key West"

### 334. `291a0cbf`

- mot français : « de notre ère » (nom)
- sens proposé :
  - lemmes anglais : Christian era, Common era
  - glose : the time period beginning with the supposed year of Christ's birth
  - hyperonyme : (aucun)

### 335. `34378cd2`

- mot français : « darse » (verbe)
- sens proposé :
  - lemmes anglais : dock
  - glose : maneuver into a dock; "dock the ships"
  - hyperonyme : steer, maneuver, manoeuver, manoeuvre, direct, point, head, guide, channelize, channelise ; glose : direct the course; determine the direction of travelling

### 336. `21fd74e4`

- mot français : « chaos » (nom)
- sens proposé :
  - lemmes anglais : disarray, disorderliness
  - glose : untidiness (especially of clothing and appearance)
  - hyperonyme : untidiness, messiness ; glose : the trait of being untidy and messy

### 337. `38210793`

- mot français : « flotteur » (nom)
- sens proposé :
  - lemmes anglais : raftsman, raftman, rafter
  - glose : someone who travels by raft
  - hyperonyme : traveler, traveller ; glose : a person who changes location

### 338. `a91d6a1e`

- mot français : « langue » (nom)
- sens proposé :
  - lemmes anglais : tongue
  - glose : a manner of speaking; "he spoke with a thick tongue"; "she has a glib tongue"
  - hyperonyme : manner of speaking, speech, delivery ; glose : your characteristic style or manner of expressing yourself orally; "his manner of speaking was quite abrupt"; "her speech was barren of southernisms"; "I detected a slight accent in his speech"

### 339. `db6bede9`

- mot français : « pièce » (nom)
- sens proposé :
  - lemmes anglais : eagle
  - glose : a former gold coin in the United States worth 10 dollars
  - hyperonyme : coin ; glose : a flat metal piece (usually a disc) used as money

### 340. `ea3bbda0`

- mot français : « pilier » (nom)
- sens proposé :
  - lemmes anglais : column, pillar
  - glose : (architecture) a tall vertical cylindrical structure standing upright and used to support a structure
  - hyperonyme : upright, vertical ; glose : a vertical structural member as a post or stake; "the ball sailed between the uprights"

### 341. `7020eb27`

- mot français : « comparable » (adjectif)
- sens proposé :
  - lemmes anglais : comparable, corresponding, like
  - glose : conforming in every respect; "boxes with corresponding dimensions"; "the like period of the preceding year"
  - sens voisin (adjectif proche) : same ; glose : closely similar or comparable in kind or quality or quantity or degree; "curtains the same color as the walls"; "two girls of the same age"; "mother and son have the same blue eyes"; "animals of the same species"; "the same rules as before"; "two boxes having the same dimensions"; "the same day next year"

### 342. `79b29fb4`

- mot français : « blessure » (nom)
- sens proposé :
  - lemmes anglais : injury, hurt, harm, trauma
  - glose : any physical damage to the body caused by violence or accident or fracture etc.
  - hyperonyme : ill health, unhealthiness, health problem ; glose : a state in which you are unable to function normally and without pain

### 343. `1d9dbefd`

- mot français : « faible » (adjectif)
- sens proposé :
  - lemmes anglais : humble, low, lowly, modest, small
  - glose : low or inferior in station or quality; "a humble cottage"; "a lowly parish priest"; "a modest man of the people"; "small beginnings"
  - sens voisin (adjectif proche) : inferior ; glose : of or characteristic of low rank or importance

### 344. `2376eacc`

- mot français : « tubercule » (nom)
- sens proposé :
  - lemmes anglais : tubercle
  - glose : a swelling that is the characteristic lesion of tuberculosis
  - hyperonyme : lesion ; glose : any localized abnormal structural change in a bodily part

### 345. `ed4e6960`

- mot français : « grimace » (verbe)
- sens proposé :
  - lemmes anglais : grimace, make a face, pull a face
  - glose : contort the face to indicate a certain mental or emotional state; "He grimaced when he saw the amount of homework he had to do"
  - hyperonyme : communicate, intercommunicate ; glose : transmit thoughts or feelings; "He communicated his anxieties to the psychiatrist"

