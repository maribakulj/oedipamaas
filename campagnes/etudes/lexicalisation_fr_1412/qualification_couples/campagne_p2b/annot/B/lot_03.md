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

### 247. `c9734156`

- mot français : « camarade » (nom)
- mot anglais : « fellow »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : mate, fellow
  - glose : one of a pair; "he lost the mate to his shoe"; "one eye was blue but its fellow was brown"
  - hyperonyme : singleton ; glose : a single object (as distinguished from a pair)

### 248. `b454234d`

- mot français : « aménité » (nom)
- mot anglais : « amenity »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : agreeableness, amenity
  - glose : pleasantness resulting from agreeable conditions; "a well trained staff saw to the agreeableness of our accommodations"; "he discovered the amenities of reading at an early age"
  - hyperonyme : pleasantness, sweetness ; glose : the quality of giving pleasure; "he was charmed by the sweetness of her manner"; "the pleasantness of a cool breeze on a hot summer day"

### 249. `f9395213`

- mot français : « angle » (nom)
- mot anglais : « angle »
- indication jointe à la traduction : (Géométrie) Espace entre deux lignes ou deux plans qui se croisent
- sens visé :
  - lemmes anglais : slant, angle
  - glose : a biased way of looking at or presenting something
  - hyperonyme : point of view, viewpoint, stand, standpoint ; glose : a mental position from which things are viewed; "we should consider this problem from the viewpoint of the Russians"; "teaching history gave him a special point of view toward current events"

### 250. `34ad3717`

- mot français : « vague » (nom)
- mot anglais : « wave »
- indication jointe à la traduction : Masse d’eau agitée
- sens visé :
  - lemmes anglais : Wave
  - glose : a member of the women's reserve of the United States Navy; originally organized during World War II but now no longer a separate branch
  - hyperonyme : reservist ; glose : a member of a military reserve
  - hyperonyme : woman, adult female ; glose : an adult female person (as opposed to a man); "the woman kept house while the man hunted"

### 251. `f96cb3cf`

- mot français : « ecclésiastique » (nom)
- mot anglais : « ecclesiastic »
- indication jointe à la traduction : Membre du clergé
- sens visé :
  - lemmes anglais : cleric, churchman, divine, ecclesiastic
  - glose : a clergyman or other person in religious orders
  - hyperonyme : clergyman, reverend, man of the cloth ; glose : a member of the clergy and a spiritual leader of the Christian Church

### 252. `ef3b1d4a`

- mot français : « plantation » (nom)
- mot anglais : « plantation »
- indication jointe à la traduction : Établissement agricole
- sens visé :
  - lemmes anglais : Plantation
  - glose : a newly established colony (especially in the colonization of North America); "the practice of sending convicted criminals to serve on the Plantations was common in the 17th century"
  - hyperonyme : colony, settlement ; glose : a body of people who settle far from home but maintain ties with their homeland; inhabitants remain nationals of their home state but are not literally under the home state's system of government; "the American colony in Paris"

### 253. `fd10288a`

- mot français : « turcie » (nom)
- mot anglais : « levee »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : levee
  - glose : a formal reception of visitors or guests (as at a royal court)
  - hyperonyme : reception ; glose : a formal party of people; as after a wedding

### 254. `b2ef63af`

- mot français : « bâton » (nom)
- mot anglais : « stick »
- indication jointe à la traduction : Morceau de bois assez long
- sens visé :
  - lemmes anglais : stick
  - glose : a small thin branch of a tree
  - hyperonyme : limb, tree branch ; glose : any of the main branches arising from the trunk or a bough of a tree

### 255. `6a2cdb41`

- mot français : « sexe » (nom)
- mot anglais : « sex »
- indication jointe à la traduction : Genre biologique | Rapport sexuel
- sens visé :
  - lemmes anglais : sex
  - glose : either of the two categories (male or female) into which most organisms are divided; "the war between the sexes"
  - hyperonyme : class, category, family ; glose : a collection of things sharing a common attribute; "there are two classes of detergents"

### 256. `c4e2ac08`

- mot français : « anneau » (nom)
- mot anglais : « ring »
- indication jointe à la traduction : (Algèbre) Structure algébrique | (Astronomie) Anneau planétaire | (Géométrie) Figure plane délimitée par deux cercles concentriques | Bague | Cercle fait d’une matière dure et qui sert à attacher quelque chose | Quelque chose qui rappelle cette forme
- sens visé :
  - lemmes anglais : ring, halo, annulus, doughnut, anchor ring
  - glose : a toroidal shape; "a ring of ships in the harbor"; "a halo of smoke"
  - hyperonyme : toroid ; glose : the doughnut-shaped object enclosed by a torus

### 257. `d0855b12`

- mot français : « simulation » (nom)
- mot anglais : « simulation »
- indication jointe à la traduction : Action de simuler
- sens visé :
  - lemmes anglais : model, simulation
  - glose : representation of something (sometimes on a smaller scale)
  - hyperonyme : representation ; glose : a creation that is a visual or tangible rendering of someone or something

### 258. `ec68d29a`

- mot français : « accord » (nom)
- mot anglais : « agreement »
- indication jointe à la traduction : Convention que l’on fait pour terminer un différend | Rapport des mots entre eux | union, entente, unisson, harmonie
- sens visé :
  - lemmes anglais : agreement
  - glose : the verbal act of agreeing
  - hyperonyme : speech act ; glose : the use of language to perform some act

### 259. `54e873c5`

- mot français : « défaut » (nom)
- mot anglais : « flaw »
- indication jointe à la traduction : (Arts) Parties faibles ou défectueuses | Imperfection morale | Imperfection physique
- sens visé :
  - lemmes anglais : flaw
  - glose : defect or weakness in a person's character; "he had his flaws, but he was great nonetheless"
  - hyperonyme : failing, weakness ; glose : a flaw or weak point; "he was quick to point out his wife's failings"

### 260. `4e564a84`

- mot français : « plume » (nom)
- mot anglais : « plume »
- indication jointe à la traduction : Plume d’oiseau
- sens visé :
  - lemmes anglais : plume
  - glose : a feather or cluster of feathers worn as an ornament
  - hyperonyme : adornment ; glose : a decoration of color or interest that is added to relieve plainness

### 261. `fd64ecad`

- mot français : « reproduction » (nom)
- mot anglais : « reproduction »
- indication jointe à la traduction : action perpétuant l’espèce
- sens visé :
  - lemmes anglais : reproduction
  - glose : the process of generating offspring
  - hyperonyme : organic process, biological process ; glose : a process occurring in living organisms

### 262. `31da1329`

- mot français : « semi-voyelle » (nom)
- mot anglais : « semivowel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : semivowel, glide
  - glose : a vowellike sound that serves as a consonant
  - hyperonyme : phone, speech sound, sound ; glose : (phonetics) an individual sound unit of speech without concern as to whether or not it is a phoneme of some language

### 263. `aa6484b8`

- mot français : « flotteur » (nom)
- mot anglais : « rafter »
- indication jointe à la traduction : Ouvrier qui fait des trains de bois
- sens visé :
  - lemmes anglais : raftsman, raftman, rafter
  - glose : someone who travels by raft
  - hyperonyme : traveler, traveller ; glose : a person who changes location

### 264. `5e841543`

- mot français : « recherche » (nom)
- mot anglais : « quest »
- indication jointe à la traduction : Action de rechercher.
- sens visé :
  - lemmes anglais : pursuit, pursuance, quest
  - glose : a search for an alternative that meets cognitive criteria; "the pursuit of love"; "life is more than the pursuance of fame"; "a quest for wealth"
  - hyperonyme : search ; glose : the examination of alternative hypotheses; "his search for a move that would avoid checkmate was unsuccessful"

### 265. `777d4dcc`

- mot français : « irritation » (nom)
- mot anglais : « irritation »
- indication jointe à la traduction : Colère | Inflammation douloureuse | État d’une personne irritée
- sens visé :
  - lemmes anglais : aggravation, irritation, provocation
  - glose : unfriendly behavior that causes anger or resentment
  - hyperonyme : aggression ; glose : deliberately unfriendly behavior

### 266. `f8ebae90`

- mot français : « couverture » (nom)
- mot anglais : « cover »
- indication jointe à la traduction : Fausse identité | Moyens militaires servant à se protéger | Partie extérieure d’un livre | Première page d’un ouvrage imprimé
- sens visé :
  - lemmes anglais : blanket, cover
  - glose : bedding that keeps a person warm in bed; "he pulled the covers over his head and went to sleep"
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 267. `772ad3ff`

- mot français : « valet » (nom)
- mot anglais : « jack »
- indication jointe à la traduction : Carte
- sens visé :
  - lemmes anglais : jack, knave
  - glose : one of four face cards in a deck bearing a picture of a young prince
  - hyperonyme : face card, picture card, court card ; glose : one of the twelve cards in a deck bearing a picture of a face

### 268. `a6b0e413`

- mot français : « pyramide » (nom)
- mot anglais : « pyramid »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pyramid
  - glose : (stock market) a series of transactions in which the speculator increases his holdings by using the rising market value of those holdings as margin for further purchases
  - hyperonyme : speculation, venture ; glose : an investment that is very risky but could yield great profits; "he knew the stock was a speculation when he bought it"

### 269. `c32ed97a`

- mot français : « tour de contrôle » (nom)
- mot anglais : « control tower »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : control tower
  - glose : a tower with an elevated workspace enclosed in glass for the visual observation of aircraft around an airport
  - hyperonyme : tower ; glose : a structure taller than its diameter; can stand alone or be attached to a larger building

### 270. `c50517ae`

- mot français : « cri » (nom)
- mot anglais : « scream »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : belly laugh, sidesplitter, howler, thigh-slapper, scream, wow, riot
  - glose : a joke that seems extremely funny
  - hyperonyme : joke, gag, laugh, jest, jape ; glose : a humorous anecdote or remark intended to provoke laughter; "he told a very funny joke"; "he knows a million gags"; "thanks for the laugh"; "he laughed unpleasantly at his own jest"; "even a schoolboy's jape is supposed to have some ascertainable point"

### 271. `ec447100`

- mot français : « militaire » (nom)
- mot anglais : « military »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : military, armed forces, armed services, military machine, war machine
  - glose : the military forces of a nation; "their military is the largest in the region"; "the military machine is the same one we faced in 1991 but now it is weaker"
  - hyperonyme : force, personnel ; glose : group of people willing to obey orders; "a public force is necessary to give security to the rights of citizens"

### 272. `9ad6f665`

- mot français : « pierre » (nom)
- mot anglais : « stone »
- indication jointe à la traduction : roche
- sens visé :
  - lemmes anglais : Stone, Oliver Stone
  - glose : United States filmmaker (born in 1946)
  - hyperonyme : (aucun)

### 273. `fb37c957`

- mot français : « mariage mixte » (nom)
- mot anglais : « mixed marriage »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : mixed marriage
  - glose : marriage of two people from different races or different religions or different cultures; "the families of both partners in a mixed marriage often disapprove"
  - hyperonyme : marriage, married couple, man and wife ; glose : two people who are married to each other; "his second marriage was happier than the first"; "a married couple without love"

### 274. `6c12b262`

- mot français : « bagarre » (nom)
- mot anglais : « melee »
- indication jointe à la traduction : Tumulte, mêlée bruyante et désordonnée.
- sens visé :
  - lemmes anglais : melee, scrimmage, battle royal
  - glose : a noisy riotous fight
  - hyperonyme : disturbance ; glose : the act of disturbing something or someone; setting something in motion

### 275. `ebc78013`

- mot français : « collège » (nom)
- mot anglais : « secondary school »
- indication jointe à la traduction : Établissement d’enseignement secondaire du premier cycle
- sens visé :
  - lemmes anglais : secondary school, lyceum, lycee, Gymnasium, middle school
  - glose : a school for students intermediate between elementary school and college; usually grades 9 to 12
  - hyperonyme : school ; glose : an educational institution; "the school was founded in 1900"

### 276. `9ca985ac`

- mot français : « bitume » (nom)
- mot anglais : « asphalt »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : asphalt
  - glose : mixed asphalt and crushed gravel or sand; used especially for paving but also for roofing
  - hyperonyme : paving, pavement, paving material ; glose : material used to pave an area

### 277. `ea525fce`

- mot français : « coureur » (nom)
- mot anglais : « runner »
- indication jointe à la traduction : personne qui court
- sens visé :
  - lemmes anglais : runner
  - glose : a long narrow carpet
  - hyperonyme : rug, carpet, carpeting ; glose : floor covering consisting of a piece of thick heavy fabric (usually with nap or pile)

### 278. `5e43761e`

- mot français : « mouchard » (nom)
- mot anglais : « bug »
- indication jointe à la traduction : Espion, indicateur pour la police
- sens visé :
  - lemmes anglais : microbe, bug, germ
  - glose : a minute life form (especially a disease-causing bacterium); the term is not in technical use
  - hyperonyme : microorganism, micro-organism ; glose : any organism of microscopic size

### 279. `6777e6be`

- mot français : « patriarcat » (nom)
- mot anglais : « patriarchy »
- indication jointe à la traduction : (Sociologie) Type d’organisation sociale fondé sur la détention de l’autorité par les hommes chefs de famille.
- sens visé :
  - lemmes anglais : patriarchy, patriarchate
  - glose : a form of social organization in which a male is the family head and title is traced through the male line
  - hyperonyme : social organization, social organisation, social structure, social system, structure ; glose : the people in a society considered as a system organized by a characteristic pattern of relationships; "the social organization of England and America is very different"; "sociologists have studied the changing structure of the family"

### 280. `08e15867`

- mot français : « navet » (nom)
- mot anglais : « turkey »
- indication jointe à la traduction : Mauvais film.
- sens visé :
  - lemmes anglais : turkey, Meleagris gallopavo
  - glose : large gallinaceous bird with fan-shaped tail; widely domesticated for food
  - hyperonyme : domestic fowl, fowl, poultry ; glose : a domesticated gallinaceous bird thought to be descended from the red jungle fowl

### 281. `e68394d2`

- mot français : « pile » (nom)
- mot anglais : « tails »
- indication jointe à la traduction : Côté d’une pièce de monnaie opposée au côté face
- sens visé :
  - lemmes anglais : dress suit, full dress, tailcoat, tail coat, tails, white tie, white tie and tails
  - glose : formalwear consisting of full evening dress for men
  - hyperonyme : formalwear, eveningwear, evening dress, evening clothes ; glose : attire to wear on formal occasions in the evening

### 282. `a6b0e477`

- mot français : « effort » (nom)
- mot anglais : « load »
- indication jointe à la traduction : Pression exercée par un corps
- sens visé :
  - lemmes anglais : load
  - glose : the power output of a generator or power plant
  - hyperonyme : electrical power, electric power, wattage ; glose : the product of voltage and current

### 283. `08736d94`

- mot français : « dysharmonie » (nom)
- mot anglais : « disharmony »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : disharmony, inharmoniousness
  - glose : a lack of harmony
  - hyperonyme : dissonance ; glose : disagreeable sounds

### 284. `0e742668`

- mot français : « axe » (nom)
- mot anglais : « axle »
- indication jointe à la traduction : Pièce de fer ou de bois qui passe par le centre d’un corps et qui sert à faire tourner ce corps sur lui-même
- sens visé :
  - lemmes anglais : axle
  - glose : a shaft on which a wheel rotates
  - hyperonyme : shaft ; glose : a long rod or pole (especially the handle of an implement or the body of a weapon like a spear or arrow)

### 285. `bef660a9`

- mot français : « commissariat » (nom)
- mot anglais : « police station »
- indication jointe à la traduction : Commissariat de police
- sens visé :
  - lemmes anglais : police station, police headquarters, station house
  - glose : a station that serves as headquarters for police in a particular district; serves as a place from which policemen are dispatched and to which arrested persons are brought
  - hyperonyme : station ; glose : a facility equipped with special equipment and personnel for a particular purpose; "he started looking for a gas station"; "the train pulled into the station"

### 286. `2c8a80f4`

- mot français : « pêche » (nom)
- mot anglais : « Fish »
- indication jointe à la traduction : Jeu de cartes
- sens visé :
  - lemmes anglais : fish
  - glose : any of various mostly cold-blooded aquatic vertebrates usually having scales and breathing through gills; "the shark is a large fish"; "in the living room there was a tank of colorful fish"
  - hyperonyme : aquatic vertebrate ; glose : animal living wholly or chiefly in or on water

### 287. `09e4ee58`

- mot français : « pognon » (nom)
- mot anglais : « dough »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dough
  - glose : a flour mixture stiff enough to knead or roll
  - hyperonyme : concoction, mixture, intermixture ; glose : any foodstuff made by combining different ingredients; "he volunteered to taste her latest concoction"; "he drank a mixture of beer and lemonade"

### 288. `819339bb`

- mot français : « arrestation » (nom)
- mot anglais : « arrest »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : arrest, check, halt, hitch, stay, stop, stoppage
  - glose : the state of inactivity following an interruption; "the negotiations were in arrest"; "held them in check"; "during the halt he got some lunch"; "the momentary stay enabled him to escape the blow"; "he spent the entire stop in his seat"
  - hyperonyme : inaction, inactivity, inactiveness ; glose : the state of being inactive

### 289. `7513a85b`

- mot français : « allumeuse » (nom)
- mot anglais : « flirt »
- indication jointe à la traduction : Femme qui cherche à exciter le désir
- sens visé :
  - lemmes anglais : flirt, flirting, flirtation, coquetry, dalliance, toying
  - glose : playful behavior intended to arouse sexual interest
  - hyperonyme : play, frolic, romp, gambol, caper ; glose : gay or light-hearted recreational activity for diversion or amusement; "it was all done in play"; "their frolic in the surf threatened to become ugly"

### 290. `7418735f`

- mot français : « bosse » (nom)
- mot anglais : « dent »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dent
  - glose : an appreciable consequence (especially a lessening); "it made a dent in my bank account"
  - hyperonyme : consequence, effect, outcome, result, event, issue, upshot ; glose : a phenomenon that follows and is caused by some previous phenomenon; "the magnetic effect was greater when the rod was lengthwise"; "his decision had depressing consequences for business"; "he acted very wise after the event"

### 291. `6d2ebf88`

- mot français : « fonction » (nom)
- mot anglais : « capacity »
- indication jointe à la traduction : Activité qui tend à un but précis
- sens visé :
  - lemmes anglais : capability, capacity
  - glose : the susceptibility of something to a particular treatment; "the capability of a metal to be fused"
  - hyperonyme : susceptibility, susceptibleness ; glose : the state of being susceptible; easily affected

### 292. `fb8f5f22`

- mot français : « céréale » (nom)
- mot anglais : « cereal »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : grain, food grain, cereal
  - glose : foodstuff prepared from the starchy grains of cereal grasses
  - hyperonyme : foodstuff, food product ; glose : a substance that can be used or prepared for use as food

### 293. `9515fca9`

- mot français : « impression » (nom)
- mot anglais : « impression »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : impression
  - glose : the act of pressing one thing on or into the surface of another; "he watched the impression of the seal on the hot wax"
  - hyperonyme : press, pressure, pressing ; glose : the act of pressing; the exertion of pressure; "he gave the button a press"; "he used pressure to stop the bleeding"; "at the pressing of a button"

### 294. `a09693c9`

- mot français : « territoire » (nom)
- mot anglais : « territory »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : territory, soil
  - glose : the geographical area under the jurisdiction of a sovereign state; "American troops were stationed on Japanese soil"
  - hyperonyme : geographical area, geographic area, geographical region, geographic region ; glose : a demarcated area of the Earth

### 295. `ab366711`

- mot français : « glissade » (nom)
- mot anglais : « slip »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : slip, slip of paper
  - glose : a small sheet of paper; "a receipt slip"
  - hyperonyme : sheet, piece of paper, sheet of paper ; glose : paper used for writing or printing

### 296. `8ce55d1c`

- mot français : « vengeance » (nom)
- mot anglais : « vengeance »
- indication jointe à la traduction : Peine causée à l’offenseur pour la satisfaction personnelle de l’offensé
- sens visé :
  - lemmes anglais : vengeance, retribution, payback
  - glose : the act of taking revenge (harming someone in retaliation for something harmful that they have done) especially in the next life; "Vengeance is mine; I will repay, saith the Lord"--Romans 12:19; "For vengeance I would do nothing. This nation is too great to look for mere revenge"--James Garfield; "he swore vengeance on the man who betrayed him"; "the swiftness of divine retribution"
  - hyperonyme : retaliation, revenge ; glose : action taken in return for an injury or offense

### 297. `48c1b64e`

- mot français : « défaut » (nom)
- mot anglais : « flaw »
- indication jointe à la traduction : (Arts) Parties faibles ou défectueuses | Imperfection morale | Imperfection physique
- sens visé :
  - lemmes anglais : defect, fault, flaw
  - glose : an imperfection in an object or machine; "a flaw caused the crystal to shatter"; "if there are any defects you should send it back to the manufacturer"
  - hyperonyme : imperfection, imperfectness ; glose : the state or an instance of being imperfect

### 298. `06760e2f`

- mot français : « conclave » (nom)
- mot anglais : « conclave »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : conclave
  - glose : a confidential or secret meeting
  - hyperonyme : meeting, group meeting ; glose : a formally arranged gathering; "next year the meeting will be in Chicago"; "the meeting elected a chairperson"

### 299. `8299894d`

- mot français : « nouvelle lune » (nom)
- mot anglais : « new moon »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : new moon, new phase of the moon
  - glose : the time at which the Moon appears as a narrow waxing crescent
  - hyperonyme : phase of the moon ; glose : a time when the Moon presents a particular recurring appearance

### 300. `4c039d05`

- mot français : « racine » (nom)
- mot anglais : « root »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : root
  - glose : a number that, when multiplied by itself some number of times, equals a given number
  - hyperonyme : number ; glose : a concept of quantity involving zero and units; "every number has a unique position in the sequence"

### 301. `c038606e`

- mot français : « silo » (nom)
- mot anglais : « silo »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : silo
  - glose : military installation consisting of an underground structure where ballistic missiles can be stored and fired
  - hyperonyme : military installation ; glose : any facility servicing military forces

### 302. `cdf1fe28`

- mot français : « transplant » (nom)
- mot anglais : « transplant »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : transplant, transplantation, organ transplant
  - glose : an operation moving an organ from one organism (the donor) to another (the recipient); "he had a kidney transplant"; "the long-term results of cardiac transplantation are now excellent"; "a child had a multiple organ transplant two months ago"
  - hyperonyme : operation, surgery, surgical operation, surgical procedure, surgical process ; glose : a medical procedure involving an incision with instruments; performed to repair damage or arrest disease in a living body; "they will schedule the operation as soon as an operating room is available"; "he died while undergoing surgery"

### 303. `62247687`

- mot français : « limier » (nom)
- mot anglais : « bloodhound »
- indication jointe à la traduction : Chien de chasse
- sens visé :
  - lemmes anglais : bloodhound, sleuthhound
  - glose : a breed of large powerful hound of European origin having very acute smell and used in tracking
  - hyperonyme : hound, hound dog ; glose : any of several breeds of dog used for hunting typically having large drooping ears

### 304. `63df0fb6`

- mot français : « affliction » (nom)
- mot anglais : « sadness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gloominess, lugubriousness, sadness
  - glose : the quality of excessive mournfulness and uncheerfulness
  - hyperonyme : uncheerfulness ; glose : not conducive to cheer or good spirits

### 305. `da8351f2`

- mot français : « car » (nom)
- mot anglais : « coach »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : coach, manager, handler
  - glose : (sports) someone in charge of training an athlete or a team
  - hyperonyme : trainer ; glose : one who trains other persons or animals

### 306. `a18c0a9f`

- mot français : « judo » (nom)
- mot anglais : « judo »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : judo
  - glose : a sport adapted from jujitsu (using principles of not resisting) and similar to wrestling; developed in Japan
  - hyperonyme : sport, athletics ; glose : an active diversion requiring physical exertion and competition
  - hyperonyme : martial art ; glose : any of several Oriental arts of weaponless self-defense; usually practiced as a sport; "he had a black belt in the martial arts"

### 307. `b159411d`

- mot français : « python » (nom)
- mot anglais : « python »
- indication jointe à la traduction : Serpent
- sens visé :
  - lemmes anglais : python
  - glose : large Old World boas
  - hyperonyme : boa ; glose : any of several chiefly tropical constrictors with vestigial hind limbs

### 308. `9441c09f`

- mot français : « clope » (nom)
- mot anglais : « smoke »
- indication jointe à la traduction : (Familier) Cigarette
- sens visé :
  - lemmes anglais : roll of tobacco, smoke
  - glose : tobacco leaves that have been made into a cylinder
  - hyperonyme : tobacco, baccy ; glose : leaves of the tobacco plant dried and prepared for smoking or ingestion

### 309. `ecfeaeb1`

- mot français : « crochet » (nom)
- mot anglais : « hook »
- indication jointe à la traduction : Coup en boxe | Morceau de métal recourbé
- sens visé :
  - lemmes anglais : hook
  - glose : a curved or bent implement for suspending or pulling something
  - hyperonyme : implement ; glose : instrumentation (a piece of equipment or tool) used to effect an end

### 310. `d81c08bf`

- mot français : « cane » (nom)
- mot anglais : « duck »
- indication jointe à la traduction : Femelle du canard
- sens visé :
  - lemmes anglais : duck
  - glose : a heavy cotton fabric of plain weave; used for clothing and tents
  - hyperonyme : fabric, cloth, material, textile ; glose : artifact made by weaving or felting or knitting or crocheting natural or synthetic fibers; "the fabric in the curtains was light and semitransparent"; "woven cloth originated in Mesopotamia around 5000 BC"; "she measured off enough material for a dress"

### 311. `dcbd075c`

- mot français : « matériel » (nom)
- mot anglais : « material »
- indication jointe à la traduction : Ensemble des objets de toute nature qui sont employés à quelque service public
- sens visé :
  - lemmes anglais : material
  - glose : things needed for doing or making something; "writing materials"; "useful teaching materials"
  - hyperonyme : equipment ; glose : an instrumentality needed for an undertaking or to perform a service

### 312. `064fa826`

- mot français : « collège » (nom)
- mot anglais : « middle school »
- indication jointe à la traduction : Établissement d’enseignement secondaire du premier cycle
- sens visé :
  - lemmes anglais : secondary school, lyceum, lycee, Gymnasium, middle school
  - glose : a school for students intermediate between elementary school and college; usually grades 9 to 12
  - hyperonyme : school ; glose : an educational institution; "the school was founded in 1900"

### 313. `0f7a47c7`

- mot français : « évidence » (nom)
- mot anglais : « obviousness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : obviousness, noticeability, noticeableness, patency
  - glose : the property of being easy to see and understand
  - hyperonyme : conspicuousness ; glose : high visibility

### 314. `fb39c2c7`

- mot français : « importance » (nom)
- mot anglais : « importance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : importance, grandness
  - glose : a prominent status; "a person of importance"
  - hyperonyme : standing ; glose : social or financial or professional status or reputation; "of equal standing"; "a member in good standing"

### 315. `de64b3c3`

- mot français : « shoshone » (nom)
- mot anglais : « Shoshoni »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Shoshone, Shoshoni
  - glose : a member of the North American Indian people (related to the Aztecs) of the southwestern United States
  - hyperonyme : Indian, American Indian, Red Indian ; glose : a member of the race of people living in America when Europeans arrived

### 316. `4158a3bc`

- mot français : « alambic » (nom)
- mot anglais : « still »
- indication jointe à la traduction : Appareil qui sert à distiller.
- sens visé :
  - lemmes anglais : hush, stillness, still
  - glose : (poetic) tranquil silence; "the still of the night"
  - hyperonyme : silence, quiet ; glose : the absence of sound; "he needed silence in order to sleep"; "the street was quiet"

### 317. `91b658f3`

- mot français : « matériel » (nom)
- mot anglais : « hardware »
- indication jointe à la traduction : Ensemble des éléments physiques employés pour le traitement des données, par opposition au logiciel
- sens visé :
  - lemmes anglais : hardware, computer hardware
  - glose : (computer science) the mechanical, magnetic, electronic, and electrical components making up a computer system
  - hyperonyme : component, constituent, element ; glose : an artifact that is one of the individual parts of which a composite entity is made up; especially a part that can be separated from or attached to a system; "spare components for cars"; "a component or constituent element of a system"

### 318. `2f76c89c`

- mot français : « crasse » (nom)
- mot anglais : « grime »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dirt, filth, grime, soil, stain, grease, grunge
  - glose : the state of being covered with unclean things
  - hyperonyme : dirtiness, uncleanness ; glose : the state of being unsanitary

### 319. `30e538ad`

- mot français : « motif » (nom)
- mot anglais : « reason »
- indication jointe à la traduction : Justification d’un acte
- sens visé :
  - lemmes anglais : cause, reason, grounds
  - glose : a justification for something existing or happening; "he had no cause to complain"; "they had good reason to rejoice"
  - hyperonyme : justification ; glose : a statement in explanation of some action or belief

### 320. `032e6a59`

- mot français : « houblon » (nom)
- mot anglais : « hop »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : hop, hops
  - glose : twining perennials having cordate leaves and flowers arranged in conelike spikes; the dried flowers of this plant are used in brewing to add the characteristic bitter taste to beer
  - hyperonyme : vine ; glose : a plant with a weak stem that derives support from climbing, twining, or creeping along a surface

### 321. `c574a6a2`

- mot français : « furcula » (nom)
- mot anglais : « wishbone »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : wishbone, wishing bone
  - glose : the furcula of a domestic fowl
  - hyperonyme : furcula ; glose : a forked bone formed by the fusion of the clavicles of most birds

### 322. `2c1a34ce`

- mot français : « teneur » (nom)
- mot anglais : « tenor »
- indication jointe à la traduction : (Musique) Note sur laquelle on chante un psaume. Voix en valeurs longues considérée comme partie principale au Moyen-Age. | Ce qui est contenu mot à mot dans un écrit, son texte littéral.
- sens visé :
  - lemmes anglais : tenor
  - glose : an adult male with a tenor voice
  - hyperonyme : singer, vocalist, vocalizer, vocaliser ; glose : a person who sings

### 323. `648810b1`

- mot français : « fissure » (nom)
- mot anglais : « fissure »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : fissure
  - glose : (anatomy) a long narrow slit or groove that divides an organ into lobes
  - hyperonyme : groove, vallecula ; glose : (anatomy) any furrow or channel on a bodily structure or part

### 324. `bf9855bf`

- mot français : « pride » (nom)
- mot anglais : « Pride »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pride
  - glose : satisfaction with your (or another's) achievements; "he takes pride in his son's success"
  - hyperonyme : satisfaction ; glose : the contentment one feels when one has fulfilled a desire, need, or expectation; "the chef tasted the sauce with great satisfaction"

### 325. `0813488a`

- mot français : « chambre noire » (nom)
- mot anglais : « darkroom »
- indication jointe à la traduction : Pièce sombre
- sens visé :
  - lemmes anglais : darkroom
  - glose : a room in which photographs are developed
  - hyperonyme : room ; glose : an area within a building enclosed by walls and floor and ceiling; "the rooms were very small but they had a nice view"

### 326. `ff1138db`

- mot français : « rachat » (nom)
- mot anglais : « repurchase »
- indication jointe à la traduction : Action de racheter
- sens visé :
  - lemmes anglais : redemption, repurchase, buyback
  - glose : the act of purchasing back something previously sold
  - hyperonyme : purchase ; glose : the acquisition of something for payment; "they closed the purchase with a handshake"

### 327. `832f2ddf`

- mot français : « câble » (nom)
- mot anglais : « cable »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cable, cable length, cable's length
  - glose : a nautical unit of depth
  - hyperonyme : linear unit, linear measure ; glose : a unit of measurement of length

### 328. `fe9b3aa8`

- mot français : « plinthe » (nom)
- mot anglais : « plinth »
- indication jointe à la traduction : (Antiquité) Pierre plate et carrée qui se trouve sous la colonne ou au-dessus du chapiteau. | (Architecture) Tablette carrée formant un socle.
- sens visé :
  - lemmes anglais : pedestal, plinth, footstall
  - glose : an architectural support or base (as for a column or statue)
  - hyperonyme : support ; glose : supporting structure that holds up or provides a foundation; "the statue stood on a marble support"

### 329. `18b7f835`

- mot français : « merde » (nom)
- mot anglais : « garbage »
- indication jointe à la traduction : Chose sans valeur, objet de mauvaise qualité
- sens visé :
  - lemmes anglais : drivel, garbage
  - glose : a worthless message
  - hyperonyme : message, content, subject matter, substance ; glose : what a communication that is about something is about

### 330. `868968c3`

- mot français : « boisseau » (nom)
- mot anglais : « bushel »
- indication jointe à la traduction : Ancienne mesure de capacité pour matières sèches | Récipient pour faire cette mesure
- sens visé :
  - lemmes anglais : bushel
  - glose : a British imperial capacity measure (liquid or dry) equal to 4 pecks
  - hyperonyme : British capacity unit, Imperial capacity unit ; glose : a unit of measure for capacity officially adopted in the British Imperial System; British units are both dry and wet

### 331. `08e7a5f1`

- mot français : « courge » (nom)
- mot anglais : « squash »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : squash, squash vine
  - glose : any of numerous annual trailing plants of the genus Cucurbita grown for their fleshy edible fruits
  - hyperonyme : vine ; glose : a plant with a weak stem that derives support from climbing, twining, or creeping along a surface

### 332. `d61a656f`

- mot français : « Tchécoslovaque / tchécoslovaque » (nom)
- mot anglais : « Czechoslovak »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Czechoslovakian, Czechoslovak, Czech
  - glose : a native or inhabitant of the former republic of Czechoslovakia
  - hyperonyme : European ; glose : a native or inhabitant of Europe

### 333. `67fc3610`

- mot français : « expat » (nom)
- mot anglais : « expat »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : exile, expatriate, expat
  - glose : a person who is voluntarily absent from home or country; "American expatriates"
  - hyperonyme : absentee ; glose : one that is absent or not in residence

### 334. `d04b78c0`

- mot français : « importance » (nom)
- mot anglais : « importance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : importance
  - glose : the quality of being important and worthy of note; "the importance of a well-balanced diet"
  - hyperonyme : value ; glose : the quality (positive or negative) that renders something desirable or valuable; "the Shakespearean Shylock is of dubious value in the modern world"

### 335. `67d5ad3c`

- mot français : « dixième » (nom)
- mot anglais : « tenth »
- indication jointe à la traduction : Fraction | Ordinal
- sens visé :
  - lemmes anglais : one-tenth, tenth, tenth part, ten percent
  - glose : a tenth part; one part in ten equal parts
  - hyperonyme : common fraction, simple fraction ; glose : the quotient of two integers

### 336. `eae4ced5`

- mot français : « vulcain » (nom)
- mot anglais : « red admiral »
- indication jointe à la traduction : Papillon
- sens visé :
  - lemmes anglais : red admiral, Vanessa atalanta
  - glose : of temperate Europe and Asia; having black wings with red and white markings
  - hyperonyme : nymphalid, nymphalid butterfly, brush-footed butterfly, four-footed butterfly ; glose : medium to large butterflies found worldwide typically having brightly colored wings and much-reduced nonfunctional forelegs carried folded on the breast

### 337. `5f354649`

- mot français : « suçon » (nom)
- mot anglais : « hickey »
- indication jointe à la traduction : marque sur la peau
- sens visé :
  - lemmes anglais : hickey, love bite
  - glose : a temporary red mark on a person's skin resulting from kissing or sucking by their lover
  - hyperonyme : erythema ; glose : abnormal redness of the skin resulting from dilation of blood vessels (as in sunburn or inflammation)

### 338. `7d2b9ca9`

- mot français : « saucisse » (nom)
- mot anglais : « banger »
- indication jointe à la traduction : Charcuterie
- sens visé :
  - lemmes anglais : banger
  - glose : (British informal) pork sausage
  - hyperonyme : pork sausage ; glose : sausage containing pork

### 339. `6a80b297`

- mot français : « délit » (nom)
- mot anglais : « misdemeanor »
- indication jointe à la traduction : Infraction pénale moyenne.
- sens visé :
  - lemmes anglais : misdemeanor, misdemeanour, infraction, violation, infringement
  - glose : a crime less serious than a felony
  - hyperonyme : crime, offense, criminal offense, criminal offence, offence, law-breaking ; glose : (criminal law) an act punishable by law; usually considered an evil act; "a long record of crimes"

### 340. `0b620175`

- mot français : « octogone » (nom)
- mot anglais : « octagon »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : octagon
  - glose : an eight-sided polygon
  - hyperonyme : polygon, polygonal shape ; glose : a closed plane figure bounded by straight sides

### 341. `8d5568a7`

- mot français : « Polonais » (nom)
- mot anglais : « Pole »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pole
  - glose : one of two divergent or mutually exclusive opinions; "they are at opposite poles"; "they are poles apart"
  - hyperonyme : opinion, sentiment, persuasion, view, thought ; glose : a personal belief or judgment that is not founded on proof or certainty; "my opinion differs from yours"; "I am not of your persuasion"; "what are your thoughts on Haiti?"

### 342. `7c576722`

- mot français : « maisonnette » (nom)
- mot anglais : « maisonette »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : maisonette, maisonnette
  - glose : a small house
  - hyperonyme : house ; glose : a dwelling that serves as living quarters for one or more families; "he has a house on Cape Cod"; "she felt she had to get out of the house"

### 343. `e3e4995e`

- mot français : « météo » (nom)
- mot anglais : « meteorology »
- indication jointe à la traduction : Conditions météorologiques
- sens visé :
  - lemmes anglais : meteorology
  - glose : the earth science dealing with phenomena of the atmosphere (especially weather)
  - hyperonyme : earth science ; glose : any of the sciences that deal with the earth or its parts

### 344. `8e33af7e`

- mot français : « histoire » (nom)
- mot anglais : « story »
- indication jointe à la traduction : Récit, aventure, conte
- sens visé :
  - lemmes anglais : report, news report, story, account, write up
  - glose : a short account of the news; "the report of his speech"; "the story was on the 11 o'clock news"; "the account of his speech that was given on the evening news made the governor furious"
  - hyperonyme : news ; glose : information reported in a newspaper or news magazine; "the news of my death was greatly exaggerated"

### 345. `3a2bb594`

- mot français : « lance » (nom)
- mot anglais : « lance »
- indication jointe à la traduction : Arme à long bois, terminée par un fer pointu et qui était fort grosse vers la poignée | Lance de dragons
- sens visé :
  - lemmes anglais : spear, lance, shaft
  - glose : a long pointed rod used as a tool or weapon
  - hyperonyme : weapon, arm, weapon system ; glose : any instrument or instrumentality used in fighting or hunting; "he was licensed to carry a weapon"

### 346. `92b5f5c9`

- mot français : « colle » (nom)
- mot anglais : « detention »
- indication jointe à la traduction : (Argot scolaire) (Éducation) (Familier) Retenue, punition au collège ou en lycée qui consiste à retenir l'élève après la fin des horaires de cours normaux
- sens visé :
  - lemmes anglais : detention
  - glose : a punishment in which a student must stay at school after others have gone home; "the detention of tardy pupils"
  - hyperonyme : punishment, penalty, penalization, penalisation ; glose : the act of punishing

### 347. `f247c6af`

- mot français : « sol » (nom)
- mot anglais : « sol »
- indication jointe à la traduction : Note de musique
- sens visé :
  - lemmes anglais : sol, colloidal solution, colloidal suspension
  - glose : a colloid that has a continuous liquid phase in which a solid is suspended in a liquid
  - hyperonyme : colloid ; glose : a mixture with properties between those of a solution and fine suspension

### 348. `160fe571`

- mot français : « puits » (nom)
- mot anglais : « well »
- indication jointe à la traduction : Trou dans le sol pour tirer un fluide
- sens visé :
  - lemmes anglais : well
  - glose : a cavity or vessel used to contain liquid
  - hyperonyme : vessel ; glose : an object used as a container (especially for liquids)

### 349. `50093ee6`

- mot français : « géant » (nom)
- mot anglais : « giant »
- indication jointe à la traduction : Créature mythologique | Personne qui excède de beaucoup la stature ordinaire.
- sens visé :
  - lemmes anglais : giant, goliath, behemoth, monster, colossus
  - glose : someone or something that is abnormally large and powerful
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 350. `9aadd51c`

- mot français : « monsieur » (nom)
- mot anglais : « master »
- indication jointe à la traduction : Maître de maison
- sens visé :
  - lemmes anglais : maestro, master
  - glose : an artist of consummate skill; "a master of the violin"; "one of the old masters"
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 351. `267141d5`

- mot français : « rutabaga » (nom)
- mot anglais : « rutabaga »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : rutabaga, turnip cabbage, swede, Swedish turnip, rutabaga plant, Brassica napus napobrassica
  - glose : a cruciferous plant with a thick bulbous edible yellow root
  - hyperonyme : turnip plant ; glose : any of several widely cultivated plants having edible roots

### 352. `ca5a390c`

- mot français : « déchéance » (nom)
- mot anglais : « deprivation »
- indication jointe à la traduction : (Droit) Perte d’un droit
- sens visé :
  - lemmes anglais : privation, deprivation
  - glose : act of depriving someone of food or money or rights; "nutritional privation"; "deprivation of civil rights"
  - hyperonyme : social control ; glose : control exerted (actively or passively) by group action

### 353. `35e46f04`

- mot français : « boudoir » (nom)
- mot anglais : « ladyfinger »
- indication jointe à la traduction : Biscuit sec
- sens visé :
  - lemmes anglais : ladyfinger
  - glose : small finger-shaped sponge cake
  - hyperonyme : cookie, cooky, biscuit ; glose : any of various small flat sweet cakes (`biscuit' is the British term)

### 354. `424babb0`

- mot français : « fretin » (nom)
- mot anglais : « small fry »
- indication jointe à la traduction : chose peu importante
- sens visé :
  - lemmes anglais : pip-squeak, squirt, small fry
  - glose : someone who is small and insignificant
  - hyperonyme : cipher, cypher, nobody, nonentity ; glose : a person of no influence

### 355. `dcb363af`

- mot français : « bal » (nom)
- mot anglais : « ball »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Ball, Lucille Ball
  - glose : United States comedienne best known as the star of a popular television program (1911-1989)
  - hyperonyme : (aucun)

### 356. `9c008bae`

- mot français : « dauphin » (nom)
- mot anglais : « crown prince »
- indication jointe à la traduction : prince héritier
- sens visé :
  - lemmes anglais : crown prince
  - glose : a male heir apparent to a throne
  - hyperonyme : prince ; glose : a male member of a royal family other than the sovereign (especially the son of a sovereign)

### 357. `bbc054d5`

- mot français : « voyage » (nom)
- mot anglais : « trip »
- indication jointe à la traduction : Action de se déplacer par un chemin plus ou moins long
- sens visé :
  - lemmes anglais : trip
  - glose : a hallucinatory experience induced by drugs; "an acid trip"
  - hyperonyme : hallucination ; glose : illusory perception; a common symptom of severe mental disorder

### 358. `20bf16e5`

- mot français : « pétard » (nom)
- mot anglais : « torpedo »
- indication jointe à la traduction : (Chemin de fer) Petite boîte détonante que l’on place sur un rail comme signal
- sens visé :
  - lemmes anglais : gunman, gunslinger, hired gun, gun, gun for hire, triggerman, hit man, hitman, torpedo, shooter
  - glose : a professional killer who uses a gun
  - hyperonyme : murderer, liquidator, manslayer ; glose : a criminal who commits homicide (who performs the unlawful premeditated killing of another human being)

### 359. `68f99192`

- mot français : « tubercule » (nom)
- mot anglais : « tubercle »
- indication jointe à la traduction : excroissance
- sens visé :
  - lemmes anglais : tubercle
  - glose : a swelling that is the characteristic lesion of tuberculosis
  - hyperonyme : lesion ; glose : any localized abnormal structural change in a bodily part

### 360. `0a1fc656`

- mot français : « magnificence » (nom)
- mot anglais : « magnificence »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : magnificence, brilliance, splendor, splendour, grandeur, grandness
  - glose : the quality of being magnificent or splendid or grand; "for magnificence and personal service there is the Queen's hotel"; "his `Hamlet' lacks the brilliance that one expects"; "it is the university that gives the scene its stately splendor"; "an imaginative mix of old-fashioned grandeur and colorful art"; "advertisers capitalize on the grandness and elegance it brings to their products"
  - hyperonyme : elegance ; glose : a refined quality of gracefulness and good taste; "she conveys an aura of elegance and gentility"

### 361. `e76eb24a`

- mot français : « organigramme » (nom)
- mot anglais : « organization chart »
- indication jointe à la traduction : Schéma d’organisation
- sens visé :
  - lemmes anglais : organization chart
  - glose : a chart showing the lines of responsibility between departments of a large organization
  - hyperonyme : chart ; glose : a visual display of information

### 362. `f5579b37`

- mot français : « déification » (nom)
- mot anglais : « deification »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : deification, exaltation, apotheosis
  - glose : the elevation of a person (as to the status of a god)
  - hyperonyme : worship ; glose : the activity of worshipping

### 363. `a8851d24`

- mot français : « piège » (nom)
- mot anglais : « trap »
- indication jointe à la traduction : (Figuré) Embûche : artifice pour tromper quelqu’un ou via lequel l’on peut se tromper | Dispositif dissimulé ou d’aspect inoffensif destiné à prendre par surprise | Instrument, machine dissimulée dont on se sert pour prendre des animaux | Technique, sciences : dispositif pour retenir une substance ou des particules
- sens visé :
  - lemmes anglais : bunker, sand trap, trap
  - glose : a hazard on a golf course
  - hyperonyme : hazard ; glose : an obstacle on a golf course

### 364. `2a190399`

- mot français : « mise » (nom)
- mot anglais : « ante »
- indication jointe à la traduction : Ce qu’on met au jeu ou dans une affaire
- sens visé :
  - lemmes anglais : ante
  - glose : (poker) the initial contribution that each player makes to the pot
  - hyperonyme : stake, stakes, bet, wager ; glose : the money risked on a gamble

### 365. `b5fdb38a`

- mot français : « Épiphanie » (nom)
- mot anglais : « Epiphany »
- indication jointe à la traduction : Fête religieuse
- sens visé :
  - lemmes anglais : epiphany
  - glose : a divine manifestation
  - hyperonyme : manifestation ; glose : a clear appearance; "a manifestation of great emotion"

### 366. `da5b494d`

- mot français : « impératoire » (nom)
- mot anglais : « masterwort »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : astrantia, masterwort
  - glose : any plant of the genus Astrantia
  - hyperonyme : herb, herbaceous plant ; glose : a plant lacking a permanent woody stem; many are flowering garden plants or potherbs; some having medicinal properties; some are pests

### 367. `1371aac1`

- mot français : « rouge » (nom)
- mot anglais : « red »
- indication jointe à la traduction : couleur | feu tricolore
- sens visé :
  - lemmes anglais : Red, Red River
  - glose : a tributary of the Mississippi River that flows eastward from Texas along the southern boundary of Oklahoma and through Louisiana
  - hyperonyme : (aucun)

### 368. `580e6c92`

- mot français : « maintenance » (nom)
- mot anglais : « maintenance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : sustenance, sustentation, sustainment, maintenance, upkeep
  - glose : the act of sustaining life by food or providing a means of subsistence; "they were in want of sustenance"; "fishing was their main sustainment"
  - hyperonyme : support ; glose : the activity of providing for or maintaining by supplying with money or necessities; "his support kept the family together"; "they gave him emotional support during difficult times"

### 369. `ce7ea105`

- mot français : « astérie » (nom)
- mot anglais : « asteroid »
- indication jointe à la traduction : Terme zoologique désignant une étoile de mer, échinoderme de la classe des Asteroidea
- sens visé :
  - lemmes anglais : asteroid
  - glose : any of numerous small celestial bodies composed of rock and metal that move around the sun (mainly between the orbits of Mars and Jupiter)
  - hyperonyme : minor planet, planetoid ; glose : any of numerous small celestial bodies that move around the sun

