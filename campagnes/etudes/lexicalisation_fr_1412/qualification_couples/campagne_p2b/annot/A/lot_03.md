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

## Lot 3 sur 5

Éléments 247 à 369 de la feuille (123 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_03.json`, écrit dans le même dossier que ce lot (JSON : une liste d’objets, un par élément ; recopie les identifiants).

## Éléments (123)

### 247. `02ca7df0`

- mot français : « EDGE » (nom)
- mot anglais : « EDGE »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : edge
  - glose : a sharp side formed by the intersection of two surfaces of an object; "he rounded the edges of the box"
  - hyperonyme : side ; glose : an extended outer surface of an object; "he turned the box over to examine the bottom side"; "they painted all four sides of the house"

### 248. `f00ed407`

- mot français : « coup de vent » (nom)
- mot anglais : « gale »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gale
  - glose : a strong wind moving 45-90 knots; force 7 to 10 on Beaufort scale
  - hyperonyme : wind, air current, current of air ; glose : air moving (sometimes with considerable force) from an area of high pressure to an area of low pressure; "trees bent under the fierce winds"; "when there is no wind, row"; "the radioactivity was being swept upwards by the air current and out into the atmosphere"

### 249. `f75027cd`

- mot français : « antécédent » (nom)
- mot anglais : « antecedent »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : antecedent, forerunner
  - glose : anything that precedes something similar in time; "phrenology was an antecedent of modern neuroscience"
  - hyperonyme : temporal relation ; glose : a relation involving time

### 250. `8b623dfd`

- mot français : « poil pubien » (nom)
- mot anglais : « pubes »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pubes, pubic region, loins
  - glose : the lower part of the abdomen just above the external genital organs
  - hyperonyme : area, region ; glose : a part of an animal that has a special function or is supplied by a given artery or nerve; "in the abdominal region"

### 251. `2322a2df`

- mot français : « koudou » (nom)
- mot anglais : « kudu »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : kudu, koodoo, koudou
  - glose : either of two spiral-horned antelopes of the African bush
  - hyperonyme : antelope ; glose : graceful Old World ruminant with long legs and horns directed upward and backward; includes gazelles; springboks; impalas; addax; gerenuks; blackbucks; dik-diks

### 252. `d6faeee0`

- mot français : « socket » (nom)
- mot anglais : « socket »
- indication jointe à la traduction : Extrémité logicielle d’un canal de communication | Prise de courant femelle | Réceptacle
- sens visé :
  - lemmes anglais : socket
  - glose : a bony hollow into which a structure fits
  - hyperonyme : cavity, bodily cavity, cavum ; glose : (anatomy) a natural hollow or sinus within the body

### 253. `9222776e`

- mot français : « henry » (nom)
- mot anglais : « henry »
- indication jointe à la traduction : Unité de mesure d’inductance
- sens visé :
  - lemmes anglais : Henry, Patrick Henry
  - glose : a leader of the American Revolution and a famous orator who spoke out against British rule of the American colonies (1736-1799)
  - hyperonyme : (aucun)

### 254. `b2ef63af`

- mot français : « bâton » (nom)
- mot anglais : « stick »
- indication jointe à la traduction : Morceau de bois assez long
- sens visé :
  - lemmes anglais : stick
  - glose : a small thin branch of a tree
  - hyperonyme : limb, tree branch ; glose : any of the main branches arising from the trunk or a bough of a tree

### 255. `c32ed97a`

- mot français : « tour de contrôle » (nom)
- mot anglais : « control tower »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : control tower
  - glose : a tower with an elevated workspace enclosed in glass for the visual observation of aircraft around an airport
  - hyperonyme : tower ; glose : a structure taller than its diameter; can stand alone or be attached to a larger building

### 256. `cc20bbe8`

- mot français : « casse-pied » (nom)
- mot anglais : « gadfly »
- indication jointe à la traduction : Personne qui ennuie autrui
- sens visé :
  - lemmes anglais : gadfly
  - glose : any of various large flies that annoy livestock
  - hyperonyme : fly ; glose : two-winged insects characterized by active flight

### 257. `32f0b33f`

- mot français : « fuite » (nom)
- mot anglais : « run »
- indication jointe à la traduction : Action de fuir
- sens visé :
  - lemmes anglais : run, tally
  - glose : a score in baseball made by a runner touching all four bases safely; "the Yankees scored 3 runs in the bottom of the 9th"; "their first tally came in the 3rd inning"
  - hyperonyme : score ; glose : the act of scoring in a game or sport; "the winning score came with less than a minute left to play"

### 258. `faf8fb7d`

- mot français : « greffier » (nom)
- mot anglais : « registrar »
- indication jointe à la traduction : Officier public
- sens visé :
  - lemmes anglais : registrar, record-keeper, recorder
  - glose : someone responsible for keeping records
  - hyperonyme : official, functionary ; glose : a worker who holds or is invested with an office

### 259. `3622b32f`

- mot français : « twin » (nom)
- mot anglais : « twin »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Gemini, Twin
  - glose : (astrology) a person who is born while the sun is in Gemini
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 260. `1558c199`

- mot français : « commerçant » (nom)
- mot anglais : « shopkeeper »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : shopkeeper, tradesman, storekeeper, market keeper
  - glose : a merchant who owns or manages a shop
  - hyperonyme : merchant, merchandiser ; glose : a businessperson engaged in retail trade

### 261. `bef660a9`

- mot français : « commissariat » (nom)
- mot anglais : « police station »
- indication jointe à la traduction : Commissariat de police
- sens visé :
  - lemmes anglais : police station, police headquarters, station house
  - glose : a station that serves as headquarters for police in a particular district; serves as a place from which policemen are dispatched and to which arrested persons are brought
  - hyperonyme : station ; glose : a facility equipped with special equipment and personnel for a particular purpose; "he started looking for a gas station"; "the train pulled into the station"

### 262. `ddeec03f`

- mot français : « ordre » (nom)
- mot anglais : « order »
- indication jointe à la traduction : (Biologie) Taxon | Demande impérative | Nombre de sommets d'un graphe | Relation entre des éléments d’un ensemble | Tranquillité, discipline, subordination aux règles établies
- sens visé :
  - lemmes anglais : Holy Order, Order
  - glose : (usually plural) the status or rank or office of a Christian clergyman in an ecclesiastical hierarchy; "theologians still disagree over whether `bishop' should or should not be a separate Order"
  - hyperonyme : status, position ; glose : the relative position or standing of things or especially persons in a society; "he had the status of a minor"; "the novel attained the status of a classic"; "atheists do not enjoy a favorable position in American life"

### 263. `4f0f89ec`

- mot français : « mise en page » (nom)
- mot anglais : « layout »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : layout
  - glose : a plan or design of something that is laid out
  - hyperonyme : design, plan ; glose : an arrangement scheme; "the awkward design of the keyboard made operation difficult"; "it was an excellent design for living"; "a plan for seating guests"

### 264. `648810b1`

- mot français : « fissure » (nom)
- mot anglais : « fissure »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : fissure
  - glose : (anatomy) a long narrow slit or groove that divides an organ into lobes
  - hyperonyme : groove, vallecula ; glose : (anatomy) any furrow or channel on a bodily structure or part

### 265. `c32643b9`

- mot français : « artiste » (nom)
- mot anglais : « entertainer »
- indication jointe à la traduction : Personne qui crée de l’art
- sens visé :
  - lemmes anglais : entertainer
  - glose : a person who tries to please or amuse
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 266. `f247c6af`

- mot français : « sol » (nom)
- mot anglais : « sol »
- indication jointe à la traduction : Note de musique
- sens visé :
  - lemmes anglais : sol, colloidal solution, colloidal suspension
  - glose : a colloid that has a continuous liquid phase in which a solid is suspended in a liquid
  - hyperonyme : colloid ; glose : a mixture with properties between those of a solution and fine suspension

### 267. `9515fca9`

- mot français : « impression » (nom)
- mot anglais : « impression »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : impression
  - glose : the act of pressing one thing on or into the surface of another; "he watched the impression of the seal on the hot wax"
  - hyperonyme : press, pressure, pressing ; glose : the act of pressing; the exertion of pressure; "he gave the button a press"; "he used pressure to stop the bleeding"; "at the pressing of a button"

### 268. `c5531484`

- mot français : « trépied » (nom)
- mot anglais : « tripod »
- indication jointe à la traduction : Dans l’Antiquité | Tout support à trois pieds
- sens visé :
  - lemmes anglais : tripod
  - glose : a three-legged rack used for support
  - hyperonyme : rack, stand ; glose : a support for displaying various articles; "the newspapers were arranged on a rack"

### 269. `7bb7333e`

- mot français : « jaguar » (nom)
- mot anglais : « jaguar »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : jaguar, panther, Panthera onca, Felis onca
  - glose : a large spotted feline of tropical America similar to the leopard; in some classifications considered a member of the genus Felis
  - hyperonyme : big cat, cat ; glose : any of several large cats typically able to roar and living in the wild

### 270. `75203f93`

- mot français : « grincheux » (nom)
- mot anglais : « grouch »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : grouch, grump, crank, churl, crosspatch
  - glose : a bad-tempered person
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 271. `dded7069`

- mot français : « gare » (nom)
- mot anglais : « station »
- indication jointe à la traduction : Gare de chemin de fer
- sens visé :
  - lemmes anglais : station
  - glose : a facility equipped with special equipment and personnel for a particular purpose; "he started looking for a gas station"; "the train pulled into the station"
  - hyperonyme : facility, installation ; glose : a building or place that provides a particular service or is used for a particular industry; "the assembly plant is an enormous facility"

### 272. `0f869ce9`

- mot français : « décharge » (nom)
- mot anglais : « unloading »
- indication jointe à la traduction : Action de décharger | Moment, endroit où se fait un déchargement
- sens visé :
  - lemmes anglais : unloading
  - glose : the labor of taking a load of something off of or out of a vehicle or ship or container etc.
  - hyperonyme : handling ; glose : manual (or mechanical) carrying or moving or delivering or working with something

### 273. `376111b4`

- mot français : « spire » (nom)
- mot anglais : « turn »
- indication jointe à la traduction : Un seul tour d'un circuit
- sens visé :
  - lemmes anglais : turn
  - glose : taking a short walk out and back; "we took a turn in the park"
  - hyperonyme : walk ; glose : the act of walking somewhere; "he took a walk after lunch"

### 274. `7ea64ee5`

- mot français : « face » (nom)
- mot anglais : « face »
- indication jointe à la traduction : Visage, voir visage
- sens visé :
  - lemmes anglais : face
  - glose : a vertical surface of a building or cliff
  - hyperonyme : vertical surface ; glose : a surface that is vertical

### 275. `a8851d24`

- mot français : « piège » (nom)
- mot anglais : « trap »
- indication jointe à la traduction : (Figuré) Embûche : artifice pour tromper quelqu’un ou via lequel l’on peut se tromper | Dispositif dissimulé ou d’aspect inoffensif destiné à prendre par surprise | Instrument, machine dissimulée dont on se sert pour prendre des animaux | Technique, sciences : dispositif pour retenir une substance ou des particules
- sens visé :
  - lemmes anglais : bunker, sand trap, trap
  - glose : a hazard on a golf course
  - hyperonyme : hazard ; glose : an obstacle on a golf course

### 276. `a5779848`

- mot français : « mante religieuse » (nom)
- mot anglais : « praying mantis »
- indication jointe à la traduction : Insecte
- sens visé :
  - lemmes anglais : praying mantis, praying mantid, Mantis religioso
  - glose : the common mantis
  - hyperonyme : mantis, mantid ; glose : predacious long-bodied large-eyed insect of warm regions; rests with forelimbs raised as in prayer

### 277. `7fb5f4c1`

- mot français : « quotient » (nom)
- mot anglais : « quotient »
- indication jointe à la traduction : Arithmétique | Sens général : ratio, coefficient
- sens visé :
  - lemmes anglais : quotient
  - glose : the ratio of two quantities to be divided
  - hyperonyme : ratio ; glose : the relative magnitudes of two quantities (usually expressed as a quotient)

### 278. `d61a656f`

- mot français : « Tchécoslovaque / tchécoslovaque » (nom)
- mot anglais : « Czechoslovak »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Czechoslovakian, Czechoslovak, Czech
  - glose : a native or inhabitant of the former republic of Czechoslovakia
  - hyperonyme : European ; glose : a native or inhabitant of Europe

### 279. `7470305b`

- mot français : « Romain / romain » (nom)
- mot anglais : « Roman »
- indication jointe à la traduction : Citoyen de l’Empire romain | Habitant de Rome | typographie
- sens visé :
  - lemmes anglais : roman, roman type, roman letters, roman print
  - glose : a typeface used in ancient Roman inscriptions
  - hyperonyme : proportional font ; glose : any font whose different characters have different widths

### 280. `0ab9c30b`

- mot français : « roche » (nom)
- mot anglais : « rock »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Rock, John Rock
  - glose : United States gynecologist and devout Catholic who conducted the first clinical trials of the oral contraceptive pill (1890-1984)
  - hyperonyme : (aucun)

### 281. `2f76c89c`

- mot français : « crasse » (nom)
- mot anglais : « grime »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dirt, filth, grime, soil, stain, grease, grunge
  - glose : the state of being covered with unclean things
  - hyperonyme : dirtiness, uncleanness ; glose : the state of being unsanitary

### 282. `5586a9a0`

- mot français : « apothicaire » (nom)
- mot anglais : « chemist »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : chemist
  - glose : a scientist who specializes in chemistry
  - hyperonyme : scientist ; glose : a person with advanced knowledge of one or more sciences

### 283. `67e32724`

- mot français : « intromission » (nom)
- mot anglais : « intromission »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : insertion, introduction, intromission
  - glose : the act of putting one thing into another
  - hyperonyme : movement ; glose : the act of changing the location of something; "the movement of cargo onto the vessel"

### 284. `71d527bc`

- mot français : « nourriture » (nom)
- mot anglais : « nosh »
- indication jointe à la traduction : (à trier)
- sens visé :
  - lemmes anglais : nosh
  - glose : (Yiddish) a snack or light meal
  - hyperonyme : bite, collation, snack ; glose : a light informal meal

### 285. `7c576722`

- mot français : « maisonnette » (nom)
- mot anglais : « maisonette »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : maisonette, maisonnette
  - glose : a small house
  - hyperonyme : house ; glose : a dwelling that serves as living quarters for one or more families; "he has a house on Cape Cod"; "she felt she had to get out of the house"

### 286. `995ca1e8`

- mot français : « robert » (nom)
- mot anglais : « tit »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : titmouse, tit
  - glose : small insectivorous birds
  - hyperonyme : oscine, oscine bird ; glose : passerine bird having specialized vocal apparatus

### 287. `a6b0e413`

- mot français : « pyramide » (nom)
- mot anglais : « pyramid »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pyramid
  - glose : (stock market) a series of transactions in which the speculator increases his holdings by using the rising market value of those holdings as margin for further purchases
  - hyperonyme : speculation, venture ; glose : an investment that is very risky but could yield great profits; "he knew the stock was a speculation when he bought it"

### 288. `c21e13d4`

- mot français : « abat-jour » (nom)
- mot anglais : « shade »
- indication jointe à la traduction : Cadre ou réflecteur atténuant la lumière d’un éclairage artificiel
- sens visé :
  - lemmes anglais : nuance, nicety, shade, subtlety, refinement
  - glose : a subtle difference in meaning or opinion or attitude; "without understanding the finer nuances you can't enjoy the humor"; "don't argue about shades of meaning"
  - hyperonyme : meaning, significance, signification, import ; glose : the message that is intended or expressed or signified; "what is the meaning of this sentence"; "the significance of a red traffic light"; "the signification of Chinese characters"; "the import of his announcement was ambiguous"

### 289. `ed0a0e41`

- mot français : « combustible fossile » (nom)
- mot anglais : « fossil fuel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : fossil fuel
  - glose : fuel consisting of the remains of organisms preserved in rocks in the earth's crust with high carbon and hydrogen content
  - hyperonyme : fuel ; glose : a substance that can be consumed to produce energy; "more fuel is needed during the winter months"; "they developed alternative fuels for aircraft"

### 290. `ddb6e587`

- mot français : « dominion » (nom)
- mot anglais : « dominion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Dominion
  - glose : one of the self-governing nations in the British Commonwealth
  - hyperonyme : state, nation, country, land, commonwealth, res publica, body politic ; glose : a politically organized body of people under a single government; "the state has elected a new president"; "African nations"; "students who had come to the nation's capitol"; "the country's largest manufacturer"; "an industrialized land"

### 291. `a5b73c7e`

- mot français : « dessus-de-lit » (nom)
- mot anglais : « bedspread »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bedspread, bedcover, bed cover, bed covering, counterpane, spread
  - glose : decorative cover for a bed
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 292. `18e594ea`

- mot français : « menora » (nom)
- mot anglais : « menorah »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : menorah
  - glose : (Judaism) a candelabrum with nine branches; used during the Hanukkah festival
  - hyperonyme : candelabrum, candelabra ; glose : branched candlestick; ornamental; has several lights

### 293. `5bb16bb8`

- mot français : « romani » (nom)
- mot anglais : « Romani »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Gypsy, Gipsy, Romany, Rommany, Romani, Roma, Bohemian
  - glose : a member of a people with dark skin and hair who speak Romany and who traditionally live by seasonal work and fortunetelling; they are believed to have originated in northern India but now are living on all continents (but mostly in Europe, North Africa, and North America)
  - hyperonyme : Indian ; glose : a native or inhabitant of India

### 294. `ee69642b`

- mot français : « balançoire à bascule » (nom)
- mot anglais : « teeterboard »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : seesaw, teeter, teeter-totter, teetertotter, teeterboard, tilting board, dandle board
  - glose : a plaything consisting of a board balanced on a fulcrum; the board is ridden up and down by children at either end
  - hyperonyme : plaything, toy ; glose : an artifact designed to be played with

### 295. `f6da4aad`

- mot français : « tout » (nom)
- mot anglais : « whole »
- indication jointe à la traduction : Le tout
- sens visé :
  - lemmes anglais : whole, unit
  - glose : an assemblage of parts that is regarded as a single entity; "how big is that part compared to the whole?"; "the team is a unit"
  - hyperonyme : object, physical object ; glose : a tangible and visible entity; an entity that can cast a shadow; "it was full of rackets, balls and other objects"

### 296. `a09693c9`

- mot français : « territoire » (nom)
- mot anglais : « territory »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : territory, soil
  - glose : the geographical area under the jurisdiction of a sovereign state; "American troops were stationed on Japanese soil"
  - hyperonyme : geographical area, geographic area, geographical region, geographic region ; glose : a demarcated area of the Earth

### 297. `ebc78013`

- mot français : « collège » (nom)
- mot anglais : « secondary school »
- indication jointe à la traduction : Établissement d’enseignement secondaire du premier cycle
- sens visé :
  - lemmes anglais : secondary school, lyceum, lycee, Gymnasium, middle school
  - glose : a school for students intermediate between elementary school and college; usually grades 9 to 12
  - hyperonyme : school ; glose : an educational institution; "the school was founded in 1900"

### 298. `0d5ad922`

- mot français : « automate » (nom)
- mot anglais : « automaton »
- indication jointe à la traduction : Dispositif électronique destiné à la commande de processus industriel | Machine qui a les ressorts de son mouvement | Personne qui agit comme un robot, comme une machine. | Robot, machine de forme humaine.
- sens visé :
  - lemmes anglais : automaton, zombi, zombie
  - glose : someone who acts or responds in a mechanical or apathetic way; "only an automaton wouldn't have noticed"
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 299. `0a1fc656`

- mot français : « magnificence » (nom)
- mot anglais : « magnificence »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : magnificence, brilliance, splendor, splendour, grandeur, grandness
  - glose : the quality of being magnificent or splendid or grand; "for magnificence and personal service there is the Queen's hotel"; "his `Hamlet' lacks the brilliance that one expects"; "it is the university that gives the scene its stately splendor"; "an imaginative mix of old-fashioned grandeur and colorful art"; "advertisers capitalize on the grandness and elegance it brings to their products"
  - hyperonyme : elegance ; glose : a refined quality of gracefulness and good taste; "she conveys an aura of elegance and gentility"

### 300. `8893daf7`

- mot français : « bel » (nom)
- mot anglais : « bel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Bel
  - glose : Babylonian god of the earth; one of the supreme triad including Anu and Ea; earlier identified with En-lil
  - hyperonyme : (aucun)

### 301. `84c3a94d`

- mot français : « sacristie » (nom)
- mot anglais : « sacristy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : vestry, sacristy
  - glose : a room in a church where sacred vessels and vestments are kept or meetings are held
  - hyperonyme : room ; glose : an area within a building enclosed by walls and floor and ceiling; "the rooms were very small but they had a nice view"

### 302. `b0450248`

- mot français : « attitude » (nom)
- mot anglais : « position »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : position, stance, posture
  - glose : a rationalized mental attitude
  - hyperonyme : attitude, mental attitude ; glose : a complex mental state involving beliefs and feelings and values and dispositions to act in certain ways; "he had the attitude that work was fun"

### 303. `cdae3acb`

- mot français : « exil » (nom)
- mot anglais : « exile »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : exile, expatriate, expat
  - glose : a person who is voluntarily absent from home or country; "American expatriates"
  - hyperonyme : absentee ; glose : one that is absent or not in residence

### 304. `e0f9bc8a`

- mot français : « gouffre » (nom)
- mot anglais : « pit »
- indication jointe à la traduction : (Sens figuré) Chose qui cause des grandes pertes
- sens visé :
  - lemmes anglais : pit, cavity
  - glose : a sizeable hole (usually in the ground); "they dug a pit to bury the body"
  - hyperonyme : hole, hollow ; glose : a depression hollowed out of solid matter

### 305. `5036259f`

- mot français : « abrogation » (nom)
- mot anglais : « cancellation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cancellation
  - glose : the speech act of revoking or annulling or making void
  - hyperonyme : negation ; glose : the speech act of negating

### 306. `819339bb`

- mot français : « arrestation » (nom)
- mot anglais : « arrest »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : arrest, check, halt, hitch, stay, stop, stoppage
  - glose : the state of inactivity following an interruption; "the negotiations were in arrest"; "held them in check"; "during the halt he got some lunch"; "the momentary stay enabled him to escape the blow"; "he spent the entire stop in his seat"
  - hyperonyme : inaction, inactivity, inactiveness ; glose : the state of being inactive

### 307. `d00ba344`

- mot français : « accouchement » (nom)
- mot anglais : « labour »
- indication jointe à la traduction : (Reproduction) Action d’accoucher
- sens visé :
  - lemmes anglais : British Labour Party, Labour Party, Labour, Labor
  - glose : a political party formed in Great Britain in 1900; characterized by the promotion of labor's interests and formerly the socialization of key industries
  - hyperonyme : labor party, labour party ; glose : a left-of-center political party formed to represent the interest of ordinary working people

### 308. `a3993d2f`

- mot français : « contusion » (nom)
- mot anglais : « bruise »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bruise, contusion
  - glose : an injury that doesn't break the skin but results in some discoloration
  - hyperonyme : injury, hurt, harm, trauma ; glose : any physical damage to the body caused by violence or accident or fracture etc.

### 309. `5633bae1`

- mot français : « surréaliste » (nom)
- mot anglais : « surrealist »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : surrealist
  - glose : an artist who is a member of the movement called surrealism
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 310. `9c12ddb9`

- mot français : « député » (nom)
- mot anglais : « representative »
- indication jointe à la traduction : (France) (Canada)Selon les régimes, personne élue comme représentant d’une nation pour faire partie de la chambre basse ou unique du parlement. | Envoyé, délégué par une nation… pour faire partie d’une assemblée.
- sens visé :
  - lemmes anglais : congressman, congresswoman, representative
  - glose : a member of the United States House of Representatives
  - hyperonyme : legislator ; glose : someone who makes or enacts laws

### 311. `20feaaa6`

- mot français : « déficience » (nom)
- mot anglais : « disability »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : disability, disablement, handicap, impairment
  - glose : the condition of being unable to perform as a consequence of physical or mental unfitness; "reading disability"; "hearing impairment"
  - hyperonyme : unfitness, softness ; glose : poor physical condition; being out of shape or out of condition (as from a life of ease and luxury)

### 312. `c39b9596`

- mot français : « ardeur » (nom)
- mot anglais : « passion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : love, passion
  - glose : any object of warm affection or devotion; "the theater was her first love"; "he has a passion for cock fighting";
  - hyperonyme : object ; glose : the focus of cognitions or feelings; "objects of thought"; "the object of my affection"

### 313. `01e4bf50`

- mot français : « illustrateur » (nom)
- mot anglais : « illustrator »
- indication jointe à la traduction : dessinateur d’illustrations
- sens visé :
  - lemmes anglais : illustrator
  - glose : an artist who makes illustrations (for books or magazines or advertisements etc.)
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 314. `1371aac1`

- mot français : « rouge » (nom)
- mot anglais : « red »
- indication jointe à la traduction : couleur | feu tricolore
- sens visé :
  - lemmes anglais : Red, Red River
  - glose : a tributary of the Mississippi River that flows eastward from Texas along the southern boundary of Oklahoma and through Louisiana
  - hyperonyme : (aucun)

### 315. `4ef10a3d`

- mot français : « concordance » (nom)
- mot anglais : « concord »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Concord
  - glose : town in eastern Massachusetts near Boston where the first battle of the American Revolution was fought
  - hyperonyme : (aucun)

### 316. `581617dc`

- mot français : « pétrin » (nom)
- mot anglais : « trouble »
- indication jointe à la traduction : Embarras
- sens visé :
  - lemmes anglais : trouble
  - glose : an event causing distress or pain; "what is the trouble?"; "heart trouble"
  - hyperonyme : happening, occurrence, occurrent, natural event ; glose : an event that happens

### 317. `852796f7`

- mot français : « bureaucrate » (nom)
- mot anglais : « bureaucrat »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bureaucrat, administrative official
  - glose : an official of a bureaucracy
  - hyperonyme : official, functionary ; glose : a worker who holds or is invested with an office

### 318. `0b5ca3d3`

- mot français : « vitellus » (nom)
- mot anglais : « yolk »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : egg yolk, yolk
  - glose : the yellow spherical part of an egg that is surrounded by the albumen
  - hyperonyme : ingredient, fixings ; glose : food that is a component of a mixture in cooking; "the recipe lists all the fixings for a salad"

### 319. `d575abb5`

- mot français : « paire » (nom)
- mot anglais : « couple »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : couple, mates, match
  - glose : a pair of people who live together; "a married couple from Chicago"
  - hyperonyme : family, family unit ; glose : primary social group; parents and children; "he wanted to have a good job before starting a family"

### 320. `498088eb`

- mot français : « renaissance » (nom)
- mot anglais : « renaissance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Renaissance, Renascence
  - glose : the period of European history at the close of the Middle Ages and the rise of the modern world; a cultural rebirth from the 14th through the middle of the 17th centuries
  - hyperonyme : (aucun)

### 321. `98dc909b`

- mot français : « batterie de cuisine » (nom)
- mot anglais : « cookware »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cooking utensil, cookware
  - glose : a kitchen utensil made of material that does not melt easily; used for cooking
  - hyperonyme : kitchen utensil ; glose : a utensil used in preparing food

### 322. `f6ec5d13`

- mot français : « carré » (nom)
- mot anglais : « square »
- indication jointe à la traduction : (Algèbre) Nombre résultant de la multiplication d’un nombre par lui-même | (Géométrie) Figure géométrique plane | (Mathématiques) (Par extension) Objet mathématique résultant de la multiplication d’un objet mathématique par lui-même.
- sens visé :
  - lemmes anglais : square
  - glose : any artifact having a shape similar to a plane geometric figure with four equal sides and four right angles; "a checkerboard has 64 squares"
  - hyperonyme : artifact, artefact ; glose : a man-made object taken as a whole

### 323. `79ab21fd`

- mot français : « feuillage » (nom)
- mot anglais : « foliage »
- indication jointe à la traduction : L’ensemble des feuilles d’un ou de plusieurs arbres. | Représentation plus ou moins fidèles de feuillage, soit en sculpture, soit en ouvrage de tapisserie, etc.
- sens visé :
  - lemmes anglais : leaf, leafage, foliage
  - glose : the main organ of photosynthesis and transpiration in higher plants
  - hyperonyme : plant organ ; glose : a functional and structural unit of a plant or fungus

### 324. `251cfe02`

- mot français : « chambranle » (nom)
- mot anglais : « frame »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : skeleton, skeletal frame, frame, underframe
  - glose : the internal supporting structure that gives an artifact its shape; "the building has a steel skeleton"
  - hyperonyme : supporting structure ; glose : a structure that serves to support something

### 325. `afa2c263`

- mot français : « ré » (nom)
- mot anglais : « re »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : re, ray
  - glose : the syllable naming the second (supertonic) note of any major scale in solmization
  - hyperonyme : solfa syllable ; glose : one of the names for notes of a musical scale in solmization

### 326. `8fbe890d`

- mot français : « terme » (nom)
- mot anglais : « expression »
- indication jointe à la traduction : mathématiques : ensemble de symboles
- sens visé :
  - lemmes anglais : formula, expression
  - glose : a group of symbols that make a mathematical statement
  - hyperonyme : mathematical statement ; glose : a statement of a mathematical relation

### 327. `6d2ebf88`

- mot français : « fonction » (nom)
- mot anglais : « capacity »
- indication jointe à la traduction : Activité qui tend à un but précis
- sens visé :
  - lemmes anglais : capability, capacity
  - glose : the susceptibility of something to a particular treatment; "the capability of a metal to be fused"
  - hyperonyme : susceptibility, susceptibleness ; glose : the state of being susceptible; easily affected

### 328. `7e3bd169`

- mot français : « attitude » (nom)
- mot anglais : « stance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : position, stance, posture
  - glose : a rationalized mental attitude
  - hyperonyme : attitude, mental attitude ; glose : a complex mental state involving beliefs and feelings and values and dispositions to act in certain ways; "he had the attitude that work was fun"

### 329. `598eb7ad`

- mot français : « colle » (nom)
- mot anglais : « paste »
- indication jointe à la traduction : Matière adhérente qui permet de faire tenir l’un contre l’autre deux objets.
- sens visé :
  - lemmes anglais : paste, library paste
  - glose : an adhesive made from water and flour or starch; used on paper and paperboard
  - hyperonyme : adhesive material, adhesive agent, adhesive ; glose : a substance that unites or bonds surfaces together

### 330. `777d4dcc`

- mot français : « irritation » (nom)
- mot anglais : « irritation »
- indication jointe à la traduction : Colère | Inflammation douloureuse | État d’une personne irritée
- sens visé :
  - lemmes anglais : aggravation, irritation, provocation
  - glose : unfriendly behavior that causes anger or resentment
  - hyperonyme : aggression ; glose : deliberately unfriendly behavior

### 331. `f3f53eb3`

- mot français : « ratiocination » (nom)
- mot anglais : « ratiocination »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : conclusion, ratiocination
  - glose : the proposition arrived at by logical reasoning (such as the proposition that must follow from the major and minor premises of a syllogism)
  - hyperonyme : proposition ; glose : (logic) a statement that affirms or denies something and is either true or false

### 332. `41217601`

- mot français : « Chien / chien » (nom)
- mot anglais : « dog »
- indication jointe à la traduction : Mammifère carnivore
- sens visé :
  - lemmes anglais : dog
  - glose : informal term for a man; "you lucky dog"
  - hyperonyme : chap, fellow, feller, fella, lad, gent, blighter, cuss, bloke ; glose : a boy or man; "that chap is your host"; "there's a fellow at the door"; "he's a likable cuss"; "he's a good bloke"

### 333. `496b77e3`

- mot français : « enculé » (nom)
- mot anglais : « bugger »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : sodomite, sodomist, sod, bugger
  - glose : someone who engages in anal copulation (especially a male who engages in anal copulation with another male)
  - hyperonyme : pervert, deviant, deviate, degenerate ; glose : a person whose behavior deviates from what is acceptable especially in sexual behavior

### 334. `fe9b3aa8`

- mot français : « plinthe » (nom)
- mot anglais : « plinth »
- indication jointe à la traduction : (Antiquité) Pierre plate et carrée qui se trouve sous la colonne ou au-dessus du chapiteau. | (Architecture) Tablette carrée formant un socle.
- sens visé :
  - lemmes anglais : pedestal, plinth, footstall
  - glose : an architectural support or base (as for a column or statue)
  - hyperonyme : support ; glose : supporting structure that holds up or provides a foundation; "the statue stood on a marble support"

### 335. `812ce9fb`

- mot français : « navet » (nom)
- mot anglais : « turkey »
- indication jointe à la traduction : Mauvais film.
- sens visé :
  - lemmes anglais : joker, turkey
  - glose : a person who does something thoughtless or annoying; "some joker is blocking the driveway"
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 336. `a3f35673`

- mot français : « fouet » (nom)
- mot anglais : « whisk »
- indication jointe à la traduction : Ustensile de cuisine
- sens visé :
  - lemmes anglais : whisk, whisk broom
  - glose : a small short-handled broom used to brush clothes
  - hyperonyme : broom ; glose : a cleaning implement for sweeping; bundle of straws or twigs attached to a long handle

### 337. `0fdccc9e`

- mot français : « module » (nom)
- mot anglais : « modulus »
- indication jointe à la traduction : Longueur d'un vecteur | Valeur absolue d'un nombre complexe
- sens visé :
  - lemmes anglais : modulus
  - glose : the absolute value of a complex number
  - hyperonyme : absolute value, numerical value ; glose : a real number regardless of its sign

### 338. `fd64ecad`

- mot français : « reproduction » (nom)
- mot anglais : « reproduction »
- indication jointe à la traduction : action perpétuant l’espèce
- sens visé :
  - lemmes anglais : reproduction
  - glose : the process of generating offspring
  - hyperonyme : organic process, biological process ; glose : a process occurring in living organisms

### 339. `8ab7c9fe`

- mot français : « histoire » (nom)
- mot anglais : « account »
- indication jointe à la traduction : Récit, aventure, conte
- sens visé :
  - lemmes anglais : report, news report, story, account, write up
  - glose : a short account of the news; "the report of his speech"; "the story was on the 11 o'clock news"; "the account of his speech that was given on the evening news made the governor furious"
  - hyperonyme : news ; glose : information reported in a newspaper or news magazine; "the news of my death was greatly exaggerated"

### 340. `d81c08bf`

- mot français : « cane » (nom)
- mot anglais : « duck »
- indication jointe à la traduction : Femelle du canard
- sens visé :
  - lemmes anglais : duck
  - glose : a heavy cotton fabric of plain weave; used for clothing and tents
  - hyperonyme : fabric, cloth, material, textile ; glose : artifact made by weaving or felting or knitting or crocheting natural or synthetic fibers; "the fabric in the curtains was light and semitransparent"; "woven cloth originated in Mesopotamia around 5000 BC"; "she measured off enough material for a dress"

### 341. `6777e6be`

- mot français : « patriarcat » (nom)
- mot anglais : « patriarchy »
- indication jointe à la traduction : (Sociologie) Type d’organisation sociale fondé sur la détention de l’autorité par les hommes chefs de famille.
- sens visé :
  - lemmes anglais : patriarchy, patriarchate
  - glose : a form of social organization in which a male is the family head and title is traced through the male line
  - hyperonyme : social organization, social organisation, social structure, social system, structure ; glose : the people in a society considered as a system organized by a characteristic pattern of relationships; "the social organization of England and America is very different"; "sociologists have studied the changing structure of the family"

### 342. `20bf16e5`

- mot français : « pétard » (nom)
- mot anglais : « torpedo »
- indication jointe à la traduction : (Chemin de fer) Petite boîte détonante que l’on place sur un rail comme signal
- sens visé :
  - lemmes anglais : gunman, gunslinger, hired gun, gun, gun for hire, triggerman, hit man, hitman, torpedo, shooter
  - glose : a professional killer who uses a gun
  - hyperonyme : murderer, liquidator, manslayer ; glose : a criminal who commits homicide (who performs the unlawful premeditated killing of another human being)

### 343. `580e6c92`

- mot français : « maintenance » (nom)
- mot anglais : « maintenance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : sustenance, sustentation, sustainment, maintenance, upkeep
  - glose : the act of sustaining life by food or providing a means of subsistence; "they were in want of sustenance"; "fishing was their main sustainment"
  - hyperonyme : support ; glose : the activity of providing for or maintaining by supplying with money or necessities; "his support kept the family together"; "they gave him emotional support during difficult times"

### 344. `eac9792d`

- mot français : « œuvre » (nom)
- mot anglais : « creation »
- indication jointe à la traduction : Production littéraire, artistique ou intellectuelle
- sens visé :
  - lemmes anglais : Creation
  - glose : (theology) God's act of bringing the universe into existence
  - hyperonyme : (aucun)

### 345. `e36d08d8`

- mot français : « opprobre » (nom)
- mot anglais : « shame »
- indication jointe à la traduction : Très grande honte publique, déshonneur.
- sens visé :
  - lemmes anglais : shame
  - glose : a painful emotion resulting from an awareness of inadequacy or guilt
  - hyperonyme : feeling ; glose : the experiencing of affective and emotional states; "she had a feeling of euphoria"; "he had terrible feelings of guilt"; "I disliked him and the feeling was mutual"

### 346. `ec447100`

- mot français : « militaire » (nom)
- mot anglais : « military »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : military, armed forces, armed services, military machine, war machine
  - glose : the military forces of a nation; "their military is the largest in the region"; "the military machine is the same one we faced in 1991 but now it is weaker"
  - hyperonyme : force, personnel ; glose : group of people willing to obey orders; "a public force is necessary to give security to the rights of citizens"

### 347. `4158a3bc`

- mot français : « alambic » (nom)
- mot anglais : « still »
- indication jointe à la traduction : Appareil qui sert à distiller.
- sens visé :
  - lemmes anglais : hush, stillness, still
  - glose : (poetic) tranquil silence; "the still of the night"
  - hyperonyme : silence, quiet ; glose : the absence of sound; "he needed silence in order to sleep"; "the street was quiet"

### 348. `d0811e6a`

- mot français : « fléau » (nom)
- mot anglais : « scourge »
- indication jointe à la traduction : (Figuré) Toute grande calamité | (Par extension) Être ou chose nuisible, redoutable ; calamité
- sens visé :
  - lemmes anglais : scourge, flagellum
  - glose : a whip used to inflict punishment (often used for pedantic humor)
  - hyperonyme : whip ; glose : an instrument with a handle and a flexible lash that is used for whipping

### 349. `3baff1b3`

- mot français : « aérostat » (nom)
- mot anglais : « lighter-than-air craft »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : lighter-than-air craft
  - glose : aircraft supported by its own buoyancy
  - hyperonyme : aircraft ; glose : a vehicle that can fly

### 350. `bb6bb9ad`

- mot français : « fils de pute » (nom)
- mot anglais : « son of a bitch »
- indication jointe à la traduction : Enfant de prostituée | Personne méprisable
- sens visé :
  - lemmes anglais : asshole, bastard, cocksucker, dickhead, shit, mother fucker, motherfucker, prick, whoreson, son of a bitch, SOB
  - glose : insulting terms of address for people who are stupid or irritating or ridiculous
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 351. `d04b78c0`

- mot français : « importance » (nom)
- mot anglais : « importance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : importance
  - glose : the quality of being important and worthy of note; "the importance of a well-balanced diet"
  - hyperonyme : value ; glose : the quality (positive or negative) that renders something desirable or valuable; "the Shakespearean Shylock is of dubious value in the modern world"

### 352. `4c039d05`

- mot français : « racine » (nom)
- mot anglais : « root »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : root
  - glose : a number that, when multiplied by itself some number of times, equals a given number
  - hyperonyme : number ; glose : a concept of quantity involving zero and units; "every number has a unique position in the sequence"

### 353. `f5579b37`

- mot français : « déification » (nom)
- mot anglais : « deification »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : deification, exaltation, apotheosis
  - glose : the elevation of a person (as to the status of a god)
  - hyperonyme : worship ; glose : the activity of worshipping

### 354. `6b545011`

- mot français : « museau » (nom)
- mot anglais : « snout »
- indication jointe à la traduction : Partie de la tête de certains animaux, qui comprend la gueule et le nez
- sens visé :
  - lemmes anglais : beak, honker, hooter, nozzle, snoot, snout, schnozzle, schnoz
  - glose : informal terms for the nose
  - hyperonyme : nose, olfactory organ ; glose : the organ of smell and entrance to the respiratory tract; the prominent part of the face of man or other mammals; "he has a cold in the nose"

### 355. `d7607c5b`

- mot français : « football américain » (nom)
- mot anglais : « American football »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : American football, American football game
  - glose : a game played by two teams of 11 players on a rectangular field 100 yards long; teams try to get possession of the ball and advance it across the opponents goal line in a series of (running or passing) plays
  - hyperonyme : football, football game ; glose : any of various games played with a ball (round or oval) in which two teams try to kick or carry or propel the ball into each other's goal

### 356. `ec68d29a`

- mot français : « accord » (nom)
- mot anglais : « agreement »
- indication jointe à la traduction : Convention que l’on fait pour terminer un différend | Rapport des mots entre eux | union, entente, unisson, harmonie
- sens visé :
  - lemmes anglais : agreement
  - glose : the verbal act of agreeing
  - hyperonyme : speech act ; glose : the use of language to perform some act

### 357. `a178f11e`

- mot français : « constipation » (nom)
- mot anglais : « constipation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : constipation, irregularity
  - glose : irregular and infrequent or difficult evacuation of the bowels; can be a symptom of intestinal obstruction or diverticulitis
  - hyperonyme : symptom ; glose : (medicine) any sensation or change in bodily function that is experienced by a patient and is associated with a particular disease

### 358. `49aec1bd`

- mot français : « lurcher » (nom)
- mot anglais : « lurcher »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : lurker, skulker, lurcher
  - glose : someone waiting in concealment
  - hyperonyme : waiter ; glose : a person who waits or awaits

### 359. `5112fbb4`

- mot français : « pique » (nom)
- mot anglais : « pike »
- indication jointe à la traduction : (Militaire) Sorte d’arme formée d’un long bois dont le bout est garni d’un fer plat et pointu.
- sens visé :
  - lemmes anglais : pike
  - glose : medieval weapon consisting of a spearhead attached to a long pole or pikestaff; superseded by the bayonet
  - hyperonyme : weapon, arm, weapon system ; glose : any instrument or instrumentality used in fighting or hunting; "he was licensed to carry a weapon"

### 360. `da6545f2`

- mot français : « indulgence » (nom)
- mot anglais : « mercy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : clemency, mercifulness, mercy
  - glose : leniency and compassion shown toward offenders by a person or agency charged with administering justice; "he threw himself on the mercy of the court"
  - hyperonyme : lenience, leniency ; glose : lightening a penalty or excusing from a chore by judges or parents or teachers

### 361. `1d4e065e`

- mot français : « éventail » (nom)
- mot anglais : « fan »
- indication jointe à la traduction : Instrument pour s’éventer
- sens visé :
  - lemmes anglais : fan
  - glose : a device for creating a current of air by movement of a surface or surfaces
  - hyperonyme : device ; glose : an instrumentality invented for a particular purpose; "the device is small enough to wear on your wrist"; "a device intended to conserve water"

### 362. `d920c919`

- mot français : « drapeau » (nom)
- mot anglais : « flag »
- indication jointe à la traduction : Pièce d’étoffe qu’on attache à une espèce de lance
- sens visé :
  - lemmes anglais : iris, flag, fleur-de-lis, sword lily
  - glose : plants with sword-shaped leaves and erect stalks bearing bright-colored flowers composed of three petals and three drooping sepals
  - hyperonyme : iridaceous plant ; glose : any bulbous plant of the family Iridaceae

### 363. `fb75db62`

- mot français : « local » (nom)
- mot anglais : « premises »
- indication jointe à la traduction : Ensemble regroupant une propriété ou une surface cadastrale. | Lieu, bâtiment à destination de commerce ou d’industrie.
- sens visé :
  - lemmes anglais : premises
  - glose : land and the buildings on it; "bread is baked on the premises"; "the were evicted from the premises"
  - hyperonyme : site, land site ; glose : the piece of land on which something is located (or is to be located); "a good site for the school"

### 364. `59285ebd`

- mot français : « flotteur » (nom)
- mot anglais : « raftsman »
- indication jointe à la traduction : Ouvrier qui fait des trains de bois
- sens visé :
  - lemmes anglais : raftsman, raftman, rafter
  - glose : someone who travels by raft
  - hyperonyme : traveler, traveller ; glose : a person who changes location

### 365. `fa29298d`

- mot français : « bleuet » (nom)
- mot anglais : « blueberry »
- indication jointe à la traduction : Fruit
- sens visé :
  - lemmes anglais : blueberry, blueberry bush
  - glose : any of numerous shrubs of the genus Vaccinium bearing blueberries
  - hyperonyme : shrub, bush ; glose : a low woody perennial plant usually having several major stems

### 366. `f3406fed`

- mot français : « hyperpigmentation » (nom)
- mot anglais : « hyperpigmentation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : hyperpigmentation
  - glose : unusual darkening of the skin
  - hyperonyme : physical condition, physiological state, physiological condition ; glose : the condition or state of the body or bodily functions

### 367. `b4bab4ae`

- mot français : « Mr. » (nom)
- mot anglais : « Mr. »
- indication jointe à la traduction : Titre d’un anglophone
- sens visé :
  - lemmes anglais : Mister, Mr, Mr.
  - glose : a form of address for a man
  - hyperonyme : title, title of respect, form of address ; glose : an identifying appellation signifying status or function: e.g. `Mr.' or `General'; "the professor didn't like his friends to use his formal title"

### 368. `0a72039f`

- mot français : « assaut » (nom)
- mot anglais : « assault »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Assault
  - glose : thoroughbred that won the triple crown in 1946
  - hyperonyme : (aucun)

### 369. `a0da61d5`

- mot français : « homicide » (nom)
- mot anglais : « murderer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : murderer, liquidator, manslayer
  - glose : a criminal who commits homicide (who performs the unlawful premeditated killing of another human being)
  - hyperonyme : criminal, felon, crook, outlaw, malefactor ; glose : someone who has committed a crime or has been legally convicted of a crime
  - hyperonyme : killer, slayer ; glose : someone who causes the death of a person or animal

