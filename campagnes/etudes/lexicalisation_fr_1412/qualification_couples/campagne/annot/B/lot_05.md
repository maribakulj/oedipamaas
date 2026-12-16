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

## Lot 5 sur 8

Éléments 460 à 573 de la feuille (114 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_05.json`.

## Éléments (114)

### 460. `f391d7c7`

- mot français : « trajectoire » (nom)
- sens proposé :
  - lemmes anglais : trajectory, flight
  - glose : the path followed by an object moving through space
  - hyperonyme : mechanical phenomenon ; glose : a physical phenomenon associated with the equilibrium or motion of objects

### 461. `8e5d6f2b`

- mot français : « Chinoise » (adjectif)
- sens proposé :
  - lemmes anglais : Chinese
  - glose : of or pertaining to China or its peoples or cultures; "Chinese food"
  - hyperonyme : (aucun)

### 462. `b22af17a`

- mot français : « bâton » (nom)
- sens proposé :
  - lemmes anglais : stick
  - glose : a small thin branch of a tree
  - hyperonyme : limb, tree branch ; glose : any of the main branches arising from the trunk or a bough of a tree

### 463. `5b049beb`

- mot français : « inimitié » (nom)
- sens proposé :
  - lemmes anglais : feud
  - glose : a bitter quarrel between two parties
  - hyperonyme : conflict, struggle, battle ; glose : an open clash between two opposing groups (or individuals); "the harder the conflict the more glorious the triumph"--Thomas Paine; "police tried to control the battle between the pro- and anti-abortion mobs"

### 464. `b6e32536`

- mot français : « Palau » (nom)
- sens proposé :
  - lemmes anglais : Palau, Republic of Palau, TT
  - glose : a republic in the western central Pacific Ocean in association with the United States
  - hyperonyme : (aucun)

### 465. `6b8397b0`

- mot français : « mise en page » (nom)
- sens proposé :
  - lemmes anglais : layout
  - glose : a plan or design of something that is laid out
  - hyperonyme : design, plan ; glose : an arrangement scheme; "the awkward design of the keyboard made operation difficult"; "it was an excellent design for living"; "a plan for seating guests"

### 466. `54b39b14`

- mot français : « Nomenclature / nomenclature » (nom)
- sens proposé :
  - lemmes anglais : terminology, nomenclature, language
  - glose : a system of words used to name things in a particular discipline; "legal terminology"; "biological nomenclature"; "the language of sociology"
  - hyperonyme : word ; glose : a unit of language that native speakers can identify; "words are the blocks from which sentences are made"; "he hardly said ten words all morning"

### 467. `7090d963`

- mot français : « faucon » (nom)
- sens proposé :
  - lemmes anglais : falcon
  - glose : diurnal birds of prey having long pointed powerful wings adapted for swift flight
  - hyperonyme : hawk ; glose : diurnal bird of prey typically having short rounded wings and a long tail

### 468. `4174f505`

- mot français : « restaurer » (verbe)
- sens proposé :
  - lemmes anglais : dine
  - glose : give dinner to; host for dinner; "I'm wining and dining my friends"
  - hyperonyme : feed, give ; glose : give food to; "Feed the starving children in India"; "don't give the child this tough meat"

### 469. `5695f36c`

- mot français : « anneau » (nom)
- sens proposé :
  - lemmes anglais : ring, halo, annulus, doughnut, anchor ring
  - glose : a toroidal shape; "a ring of ships in the harbor"; "a halo of smoke"
  - hyperonyme : toroid ; glose : the doughnut-shaped object enclosed by a torus

### 470. `b76e826f`

- mot français : « mortel » (adjectif)
- sens proposé :
  - lemmes anglais : deadly, mortal
  - glose : involving loss of divine grace or spiritual death; "the seven deadly sins"
  - sens voisin (adjectif proche) : unpardonable ; glose : not admitting of pardon; "unpardonable behavior"

### 471. `d4869bd4`

- mot français : « noir » (adjectif)
- sens proposé :
  - lemmes anglais : black, smutty
  - glose : soiled with dirt or soot; "with feet black from playing outdoors"; "his shirt was black within an hour"
  - sens voisin (adjectif proche) : dirty, soiled, unclean ; glose : soiled or likely to soil with dirt or grime; "dirty unswept sidewalks"; "a child in dirty overalls"; "dirty slums"; "piles of dirty dishes"; "put his dirty feet on the clean sheet"; "wore an unclean shirt"; "mining is a dirty job"; "Cinderella did the dirty work while her sisters preened themselves"

### 472. `7fd000aa`

- mot français : « pompe » (nom)
- sens proposé :
  - lemmes anglais : pushup, press-up
  - glose : an arm exercise performed lying face to the floor and pushing the body up and down with the arms
  - hyperonyme : arm exercise ; glose : exercise designed to strengthen the arm muscles

### 473. `afe1d3f2`

- mot français : « ré » (nom)
- sens proposé :
  - lemmes anglais : re, ray
  - glose : the syllable naming the second (supertonic) note of any major scale in solmization
  - hyperonyme : solfa syllable ; glose : one of the names for notes of a musical scale in solmization

### 474. `034f98fa`

- mot français : « castor » (nom)
- sens proposé :
  - lemmes anglais : beaver, beaver fur
  - glose : the soft brown fur of the beaver
  - hyperonyme : fur, pelt ; glose : the dressed hairy coat of a mammal

### 475. `bd37b88b`

- mot français : « aménité » (nom)
- sens proposé :
  - lemmes anglais : agreeableness, amenity
  - glose : pleasantness resulting from agreeable conditions; "a well trained staff saw to the agreeableness of our accommodations"; "he discovered the amenities of reading at an early age"
  - hyperonyme : pleasantness, sweetness ; glose : the quality of giving pleasure; "he was charmed by the sweetness of her manner"; "the pleasantness of a cool breeze on a hot summer day"

### 476. `c11f134e`

- mot français : « solive » (nom)
- sens proposé :
  - lemmes anglais : beam, beam of light, light beam, ray, ray of light, shaft, shaft of light, irradiation
  - glose : a column of light (as from a beacon)
  - hyperonyme : light, visible light, visible radiation ; glose : (physics) electromagnetic radiation that can produce a visual sensation; "the light was filtered through a soft glass window"

### 477. `7ee6deee`

- mot français : « trouver » (verbe)
- sens proposé :
  - lemmes anglais : turn out
  - glose : produce quickly or regularly, usually with machinery; "This factory turns out saws"
  - hyperonyme : produce, make, create ; glose : create or manufacture a man-made product; "We produce more cars than we can sell"; "The company has been making toys for two centuries"

### 478. `ba636531`

- mot français : « cane » (nom)
- sens proposé :
  - lemmes anglais : duck
  - glose : a heavy cotton fabric of plain weave; used for clothing and tents
  - hyperonyme : fabric, cloth, material, textile ; glose : artifact made by weaving or felting or knitting or crocheting natural or synthetic fibers; "the fabric in the curtains was light and semitransparent"; "woven cloth originated in Mesopotamia around 5000 BC"; "she measured off enough material for a dress"

### 479. `06064fa0`

- mot français : « terne » (verbe)
- sens proposé :
  - lemmes anglais : dull, blunt
  - glose : make dull or blunt; "Too much cutting dulls the knife's edge"
  - hyperonyme : change, alter, modify ; glose : cause to change; make different; cause a transformation; "The advent of the automobile may have altered the growth pattern of the city"; "The discussion has changed my thinking about the issue"

### 480. `15c95e64`

- mot français : « concordance » (nom)
- sens proposé :
  - lemmes anglais : Concord
  - glose : town in eastern Massachusetts near Boston where the first battle of the American Revolution was fought
  - hyperonyme : (aucun)

### 481. `48bcf221`

- mot français : « fonction » (nom)
- sens proposé :
  - lemmes anglais : capability, capacity
  - glose : the susceptibility of something to a particular treatment; "the capability of a metal to be fused"
  - hyperonyme : susceptibility, susceptibleness ; glose : the state of being susceptible; easily affected

### 482. `153db0b8`

- mot français : « étendu » (adjectif)
- sens proposé :
  - lemmes anglais : elongated, extended, lengthened, prolonged
  - glose : drawn out or made longer spatially; "Picasso's elongated Don Quixote"; "lengthened skirts are fashionable this year"; "the extended airport runways can accommodate larger planes"; "a prolonged black line across the page"
  - sens voisin (adjectif proche) : long ; glose : primarily spatial sense; of relatively great or greater than average spatial extension or extension as specified; "a long road"; "a long distance"; "contained many long words"; "ten miles long"

### 483. `e7986e63`

- mot français : « femme au foyer » (nom)
- sens proposé :
  - lemmes anglais : housewife, homemaker, lady of the house, woman of the house
  - glose : a wife who manages a household while her husband earns the family income
  - hyperonyme : wife, married woman ; glose : a married woman; a man's partner in marriage

### 484. `2261c46e`

- mot français : « astérie » (nom)
- sens proposé :
  - lemmes anglais : asteroid
  - glose : any of numerous small celestial bodies composed of rock and metal that move around the sun (mainly between the orbits of Mars and Jupiter)
  - hyperonyme : minor planet, planetoid ; glose : any of numerous small celestial bodies that move around the sun

### 485. `8bc378ad`

- mot français : « cabane » (nom)
- sens proposé :
  - lemmes anglais : shed
  - glose : an outbuilding with a single story; used for shelter or storage
  - hyperonyme : outbuilding ; glose : a building that is subordinate to and separate from a main building

### 486. `085bad82`

- mot français : « Bel / bel » (nom)
- sens proposé :
  - lemmes anglais : Bel
  - glose : Babylonian god of the earth; one of the supreme triad including Anu and Ea; earlier identified with En-lil
  - hyperonyme : (aucun)

### 487. `c9f9d8bf`

- mot français : « croix » (verbe)
- sens proposé :
  - lemmes anglais : intersect, cross
  - glose : meet at a point
  - hyperonyme : meet, run into, encounter, run across, come across, see ; glose : come together; "I'll probably see you at the meeting"; "How nice to see you again!"

### 488. `7c9e9a2b`

- mot français : « noyau » (nom)
- sens proposé :
  - lemmes anglais : core
  - glose : the chamber of a nuclear reactor containing the fissile material where the reaction takes place
  - hyperonyme : chamber ; glose : a natural or artificial enclosed space

### 489. `79aec567`

- mot français : « convoi » (nom)
- sens proposé :
  - lemmes anglais : fleet
  - glose : a group of warships organized as a tactical unit
  - hyperonyme : collection, aggregation, accumulation, assemblage ; glose : several things grouped together or considered as a whole

### 490. `50b6b8e6`

- mot français : « déchéance » (nom)
- sens proposé :
  - lemmes anglais : privation, deprivation
  - glose : act of depriving someone of food or money or rights; "nutritional privation"; "deprivation of civil rights"
  - hyperonyme : social control ; glose : control exerted (actively or passively) by group action

### 491. `90ad369e`

- mot français : « détruire » (verbe)
- sens proposé :
  - lemmes anglais : destroy, destruct
  - glose : do away with, cause the destruction or undoing of; "The fire destroyed the house"
  - hyperonyme : unmake, undo ; glose : deprive of certain characteristics

### 492. `3d80ec0c`

- mot français : « céréale » (nom)
- sens proposé :
  - lemmes anglais : grain, food grain, cereal
  - glose : foodstuff prepared from the starchy grains of cereal grasses
  - hyperonyme : foodstuff, food product ; glose : a substance that can be used or prepared for use as food

### 493. `7f8c2bf8`

- mot français : « friche » (nom)
- sens proposé :
  - lemmes anglais : vacant lot, building site
  - glose : a lot on which there are no permanent buildings
  - hyperonyme : lot ; glose : a parcel of land having fixed boundaries; "he bought a lot on the lake"

### 494. `90b6cdf0`

- mot français : « main » (nom)
- sens proposé :
  - lemmes anglais : hand
  - glose : a position given by its location to the side of an object; "objections were voiced on every hand"
  - hyperonyme : side ; glose : a place within a region identified relative to a center or reference location; "they always sat on the right side of the church"; "he never left my side"

### 495. `c68f3273`

- mot français : « hémisphère est » (nom)
- sens proposé :
  - lemmes anglais : eastern hemisphere, orient
  - glose : the hemisphere that includes Eurasia and Africa and Australia
  - hyperonyme : hemisphere ; glose : half of the terrestrial globe

### 496. `eab88cae`

- mot français : « Herbert Ernst Karl Frahm » (nom)
- sens proposé :
  - lemmes anglais : Brandt, Willy Brandt
  - glose : German statesman who as chancellor of West Germany worked to reduce tensions with eastern Europe (1913-1992)
  - hyperonyme : (aucun)

### 497. `0b7aa191`

- mot français : « support » (nom)
- sens proposé :
  - lemmes anglais : prop
  - glose : a support placed beneath or against something to keep it from shaking or falling
  - hyperonyme : support ; glose : supporting structure that holds up or provides a foundation; "the statue stood on a marble support"

### 498. `fc993159`

- mot français : « gris » (nom)
- sens proposé :
  - lemmes anglais : Grey, Charles Grey, Second Earl Grey
  - glose : Englishman who as Prime Minister implemented social reforms including the abolition of slavery throughout the British Empire (1764-1845)
  - hyperonyme : (aucun)

### 499. `b19bf804`

- mot français : « gérance » (nom)
- sens proposé :
  - lemmes anglais : management, direction
  - glose : the act of managing something; "he was given overall management of the program"; "is the direction of the economy a function of government?"
  - hyperonyme : social control ; glose : control exerted (actively or passively) by group action

### 500. `da9a0a75`

- mot français : « dépenser » (verbe)
- sens proposé :
  - lemmes anglais : spend
  - glose : spend completely; "I spend my pocket money in two days"
  - hyperonyme : consume, eat up, use up, eat, deplete, exhaust, run through, wipe out ; glose : use up (resources or materials); "this car consumes a lot of gas"; "We exhausted our savings"; "They run through 20 bottles of wine a week"

### 501. `e4ed082a`

- mot français : « houille » (nom)
- sens proposé :
  - lemmes anglais : anthracite, anthracite coal, hard coal
  - glose : a hard natural coal that burns slowly and gives intense heat
  - hyperonyme : coal ; glose : fossil fuel consisting of carbonized vegetable matter deposited in the Carboniferous period

### 502. `e9e7482c`

- mot français : « distribution » (nom)
- sens proposé :
  - lemmes anglais : cast, cast of characters, dramatis personae
  - glose : the actors in a play
  - hyperonyme : gathering, assemblage ; glose : a group of persons together in one place

### 503. `555dfb27`

- mot français : « faisceau » (nom)
- sens proposé :
  - lemmes anglais : package, bundle, packet, parcel
  - glose : a collection of things wrapped or boxed together
  - hyperonyme : collection, aggregation, accumulation, assemblage ; glose : several things grouped together or considered as a whole

### 504. `9b1aef01`

- mot français : « dérober » (verbe)
- sens proposé :
  - lemmes anglais : pilfer, cabbage, purloin, pinch, abstract, snarf, swipe, hook, sneak, filch, nobble, lift
  - glose : make off with belongings of others
  - hyperonyme : steal ; glose : take without the owner's consent; "Someone stole my wallet on the train"; "This author stole entire paragraphs from my dissertation"

### 505. `22137e28`

- mot français : « Dixieland / dixieland » (nom)
- sens proposé :
  - lemmes anglais : Confederacy, Confederate States, Confederate States of America, South, Dixie, Dixieland
  - glose : the southern states that seceded from the United States in 1861
  - hyperonyme : (aucun)

### 506. `e1a87fec`

- mot français : « octogone » (nom)
- sens proposé :
  - lemmes anglais : octagon
  - glose : an eight-sided polygon
  - hyperonyme : polygon, polygonal shape ; glose : a closed plane figure bounded by straight sides

### 507. `ad63359a`

- mot français : « stupéfaction » (nom)
- sens proposé :
  - lemmes anglais : fear, reverence, awe, veneration
  - glose : a feeling of profound respect for someone or something; "the fear of God"; "the Chinese reverence for the dead"; "the French treat food with gentle reverence"; "his respect for the law bordered on veneration"
  - hyperonyme : emotion ; glose : any strong feeling

### 508. `1deb14c6`

- mot français : « mathématique » (adjectif)
- sens proposé :
  - lemmes anglais : mathematical
  - glose : of or pertaining to or of the nature of mathematics; "a mathematical textbook"; "slide rules and other mathematical instruments"; "a mathematical solution to a problem"; "mathematical proof"
  - hyperonyme : (aucun)

### 509. `e37e9595`

- mot français : « standard » (adjectif)
- sens proposé :
  - lemmes anglais : standard
  - glose : commonly used or supplied; "standard procedure"; "standard car equipment"
  - sens voisin (adjectif proche) : common ; glose : having no special distinction or quality; widely known or commonly encountered; average or ordinary or usual; "the common man"; "a common sailor"; "the common cold"; "a common nuisance"; "followed common procedure"; "it is common knowledge that she lives alone"; "the common housefly"; "a common brand of soap"

### 510. `abcd654b`

- mot français : « Hipparque / hipparque » (nom)
- sens proposé :
  - lemmes anglais : Hipparchus
  - glose : Greek astronomer and mathematician who discovered the precession of the equinoxes and made the first known star chart and is said to have invented trigonometry (second century BC)
  - hyperonyme : (aucun)

### 511. `e11e03fc`

- mot français : « payer » (verbe)
- sens proposé :
  - lemmes anglais : pay
  - glose : bear (a cost or penalty), in recompense for some action; "You'll pay for this!"; "She had to pay the penalty for speaking out rashly"; "You'll pay for this opinion later"
  - hyperonyme : digest, endure, stick out, stomach, bear, stand, tolerate, support, brook, abide, suffer, put up ; glose : put up with something or somebody unpleasant; "I cannot bear his constant criticism"; "The new secretary had to endure a lot of unprofessional remarks"; "he learned to tolerate the heat"; "She stuck out two years in a miserable marriage"

### 512. `9b413247`

- mot français : « questeur » (nom)
- sens proposé :
  - lemmes anglais : treasurer, financial officer
  - glose : an officer charged with receiving and disbursing funds
  - hyperonyme : money handler, money dealer ; glose : a person who receives or invests or pays out money

### 513. `79b29fb4`

- mot français : « blessure » (nom)
- sens proposé :
  - lemmes anglais : injury, hurt, harm, trauma
  - glose : any physical damage to the body caused by violence or accident or fracture etc.
  - hyperonyme : ill health, unhealthiness, health problem ; glose : a state in which you are unable to function normally and without pain

### 514. `f23063e9`

- mot français : « cantique » (nom)
- sens proposé :
  - lemmes anglais : Sung, Sung dynasty, Song, Song dynasty
  - glose : the imperial dynasty of China from 960 to 1279; noted for art and literature and philosophy
  - hyperonyme : dynasty ; glose : a sequence of powerful leaders in the same family

### 515. `886c74c4`

- mot français : « pêche » (nom)
- sens proposé :
  - lemmes anglais : fish
  - glose : any of various mostly cold-blooded aquatic vertebrates usually having scales and breathing through gills; "the shark is a large fish"; "in the living room there was a tank of colorful fish"
  - hyperonyme : aquatic vertebrate ; glose : animal living wholly or chiefly in or on water

### 516. `53d6b6eb`

- mot français : « argument » (nom)
- sens proposé :
  - lemmes anglais : inverse, opposite
  - glose : something inverted in sequence or character or effect; "when the direct approach failed he tried the inverse"
  - hyperonyme : opposition, oppositeness ; glose : the relation between opposed entities

### 517. `efa02569`

- mot français : « ordonnance » (nom)
- sens proposé :
  - lemmes anglais : Holy Order, Order
  - glose : (usually plural) the status or rank or office of a Christian clergyman in an ecclesiastical hierarchy; "theologians still disagree over whether `bishop' should or should not be a separate Order"
  - hyperonyme : status, position ; glose : the relative position or standing of things or especially persons in a society; "he had the status of a minor"; "the novel attained the status of a classic"; "atheists do not enjoy a favorable position in American life"

### 518. `ffa572ba`

- mot français : « retenue » (nom)
- sens proposé :
  - lemmes anglais : carry
  - glose : the act of carrying something
  - hyperonyme : transportation, transport, transfer, transferral, conveyance ; glose : the act of moving something from one location to another

### 519. `1abd87ee`

- mot français : « effet » (nom)
- sens proposé :
  - lemmes anglais : impression, printing
  - glose : all the copies of a work printed at one time; "they ran off an initial printing of 2000 copies"
  - hyperonyme : publication ; glose : a copy of a printed work offered for distribution

### 520. `f6db121e`

- mot français : « acharnement » (nom)
- sens proposé :
  - lemmes anglais : determination
  - glose : deciding or controlling something's outcome or nature; "the determination of grammatical inflections"
  - hyperonyme : decision making, deciding ; glose : the cognitive process of reaching a decision; "a good executive must be good at decision making"

### 521. `251b69af`

- mot français : « glacière » (nom)
- sens proposé :
  - lemmes anglais : cooler, ice chest
  - glose : a refrigerator for cooling liquids
  - hyperonyme : refrigerator, icebox ; glose : white goods in which food can be stored at low temperatures

### 522. `c3b21852`

- mot français : « sens » (nom)
- sens proposé :
  - lemmes anglais : smell, smelling
  - glose : the act of perceiving the odor of something
  - hyperonyme : sensing, perception ; glose : becoming aware of something via the senses

### 523. `f27ed1f6`

- mot français : « intention » (nom)
- sens proposé :
  - lemmes anglais : design, plan
  - glose : an arrangement scheme; "the awkward design of the keyboard made operation difficult"; "it was an excellent design for living"; "a plan for seating guests"
  - hyperonyme : arrangement, organization, organisation, system ; glose : an organized structure for arranging or classifying; "he changed the arrangement of the topics"; "the facts were familiar but it was in the organization of them that he was original"; "he tried to understand their system of classification"

### 524. `ea3bbda0`

- mot français : « pilier » (nom)
- sens proposé :
  - lemmes anglais : column, pillar
  - glose : (architecture) a tall vertical cylindrical structure standing upright and used to support a structure
  - hyperonyme : upright, vertical ; glose : a vertical structural member as a post or stake; "the ball sailed between the uprights"

### 525. `b5f028ca`

- mot français : « dixième » (nom)
- sens proposé :
  - lemmes anglais : one-tenth, tenth, tenth part, ten percent
  - glose : a tenth part; one part in ten equal parts
  - hyperonyme : common fraction, simple fraction ; glose : the quotient of two integers

### 526. `c54a8ec2`

- mot français : « compagnie » (nom)
- sens proposé :
  - lemmes anglais : carrier, immune carrier
  - glose : (medicine) a person (or animal) who has some pathogen to which he is immune but who can pass it on to others
  - hyperonyme : vector, transmitter ; glose : any agent (person or animal or microorganism) that carries and transmits a disease; "mosquitos are vectors of malaria and yellow fever"; "fleas are vectors of the plague"; "aphids are transmitters of plant diseases"; "when medical scientists talk about vectors they are usually talking about insects"
  - hyperonyme : immune ; glose : a person who is immune to a particular infection

### 527. `a0342494`

- mot français : « radiation » (nom)
- sens proposé :
  - lemmes anglais : radiation
  - glose : the spread of a group of organisms into new habitats
  - hyperonyme : spread, spreading ; glose : process or result of distributing or extending over a wide expanse of space
  - hyperonyme : natural process, natural action, action, activity ; glose : a process existing in or produced by nature (rather than by the intent of human beings); "the action of natural forces"; "volcanic activity"

### 528. `999e998b`

- mot français : « lépreux » (adjectif)
- sens proposé :
  - lemmes anglais : leprous
  - glose : relating to or resembling or having leprosy
  - hyperonyme : (aucun)

### 529. `9e8f7918`

- mot français : « rade » (nom)
- sens proposé :
  - lemmes anglais : honkytonk, dive
  - glose : a cheap disreputable nightclub or dance hall
  - hyperonyme : cabaret, nightclub, night club, club, nightspot ; glose : a spot that is open late at night and that provides entertainment (as singers or dancers) as well as dancing and food and drink; "don't expect a good meal at a cabaret"; "the gossip columnist got his information by visiting nightclubs every night"; "he played the drums at a jazz club"

### 530. `48db4950`

- mot français : « entrailles » (nom)
- sens proposé :
  - lemmes anglais : uterus, womb
  - glose : a hollow muscular organ in the pelvic cavity of females; contains the developing fetus
  - hyperonyme : female internal reproductive organ ; glose : the reproductive organs of a woman

### 531. `d1d99237`

- mot français : « gaule » (nom)
- sens proposé :
  - lemmes anglais : spar
  - glose : any of various nonmetallic minerals (calcite or feldspar) that are light in color and transparent or translucent and cleavable
  - hyperonyme : mineral ; glose : solid homogeneous inorganic substances occurring in nature having a definite chemical composition

### 532. `dd395e3e`

- mot français : « locating » (nom)
- sens proposé :
  - lemmes anglais : personal identification number, PIN, PIN number
  - glose : a number you choose and use to gain access to various accounts
  - hyperonyme : number, identification number ; glose : a numeral or string of numerals that is used for identification; "she refused to give them her Social Security number"

### 533. `f4548241`

- mot français : « quarantaine » (nom)
- sens proposé :
  - lemmes anglais : quarantine
  - glose : enforced isolation of patients suffering from a contagious disease in order to prevent the spread of disease
  - hyperonyme : isolation ; glose : a state of separation between persons or groups

### 534. `b95514e9`

- mot français : « arcane » (nom)
- sens proposé :
  - lemmes anglais : secret, arcanum
  - glose : information known only to a special group; "the secret of Cajun cooking"
  - hyperonyme : information, info ; glose : a message received and understood

### 535. `1597dd69`

- mot français : « utilisation » (nom)
- sens proposé :
  - lemmes anglais : manipulation, use
  - glose : exerting shrewd or devious influence especially for one's own advantage; "his manipulation of his friends was scandalous"
  - hyperonyme : influence ; glose : causing something without any direct or apparent effort

### 536. `29f51be8`

- mot français : « parc » (verbe)
- sens proposé :
  - lemmes anglais : park
  - glose : place temporarily; "park the car in the yard"; "park the children with the in-laws"; "park your bag in this locker"
  - hyperonyme : put, set, place, pose, position, lay ; glose : put into a certain place or abstract location; "Put your things here"; "Set the tray down"; "Set the dogs on the scent of the missing children"; "Place emphasis on a certain point"

### 537. `0c8ed8d1`

- mot français : « imaginer » (verbe)
- sens proposé :
  - lemmes anglais : find, feel
  - glose : come to believe on the basis of emotion, intuitions, or indefinite grounds; "I feel that he doesn't like me"; "I find him to be obnoxious"; "I found the movie rather entertaining"
  - hyperonyme : reason, reason out, conclude ; glose : decide by reasoning; draw or come to a conclusion; "We reasoned that it was cheaper to rent than to buy a house"

### 538. `c8fd151d`

- mot français : « bombe » (nom)
- sens proposé :
  - lemmes anglais : baby, babe, sister
  - glose : (slang) sometimes used as a term of address for attractive young women
  - hyperonyme : girl, miss, missy, young lady, young woman, fille ; glose : a young woman; "a young lady of 18"

### 539. `239d7d9c`

- mot français : « drapeau » (nom)
- sens proposé :
  - lemmes anglais : iris, flag, fleur-de-lis, sword lily
  - glose : plants with sword-shaped leaves and erect stalks bearing bright-colored flowers composed of three petals and three drooping sepals
  - hyperonyme : iridaceous plant ; glose : any bulbous plant of the family Iridaceae

### 540. `9dc29f00`

- mot français : « raser » (nom)
- sens proposé :
  - lemmes anglais : shave, shaving
  - glose : the act of removing hair with a razor
  - hyperonyme : depilation, epilation ; glose : the act of removing hair (as from an animal skin)

### 541. `cfc9c57a`

- mot français : « calotte » (nom)
- sens proposé :
  - lemmes anglais : cap, pileus
  - glose : a fruiting structure resembling an umbrella or a cone that forms the top of a stalked fleshy fungus such as a mushroom
  - hyperonyme : plant part, plant structure ; glose : any part of a plant or fungus

### 542. `a543165e`

- mot français : « nourriture » (nom)
- sens proposé :
  - lemmes anglais : nourishment
  - glose : the act of nourishing; "her nourishment of the orphans saved many lives"
  - hyperonyme : care, attention, aid, tending ; glose : the work of providing treatment for or attending to someone or something; "no medical care was required"; "the old car needs constant attention"

### 543. `42e9fe65`

- mot français : « gorge » (nom)
- sens proposé :
  - lemmes anglais : esophagus, oesophagus, gorge, gullet
  - glose : the passage between the pharynx and the stomach
  - hyperonyme : passage, passageway ; glose : a path or channel or duct through or along which something may pass; "the nasal passages"
  - hyperonyme : muscular structure, musculature, muscle system ; glose : the muscular system of an organism

### 544. `f68be291`

- mot français : « métaphysique » (adjectif)
- sens proposé :
  - lemmes anglais : metaphysical
  - glose : highly abstract and overly theoretical; "metaphysical reasoning"
  - sens voisin (adjectif proche) : theoretical, theoretic ; glose : concerned primarily with theories or hypotheses rather than practical considerations; "theoretical science"

### 545. `12a652ca`

- mot français : « objurgation » (nom)
- sens proposé :
  - lemmes anglais : chiding, scolding, objurgation, tongue-lashing
  - glose : rebuking a person harshly
  - hyperonyme : rebuke, reproof, reproval, reprehension, reprimand ; glose : an act or expression of criticism and censure; "he had to take the rebuke with a smile on his face"

### 546. `5d5a16de`

- mot français : « pyramide » (nom)
- sens proposé :
  - lemmes anglais : pyramid
  - glose : (stock market) a series of transactions in which the speculator increases his holdings by using the rising market value of those holdings as margin for further purchases
  - hyperonyme : speculation, venture ; glose : an investment that is very risky but could yield great profits; "he knew the stock was a speculation when he bought it"

### 547. `274bc3ef`

- mot français : « utilité » (nom)
- sens proposé :
  - lemmes anglais : instrumentality, instrumentation
  - glose : an artifact (or system of artifacts) that is instrumental in accomplishing some end
  - hyperonyme : artifact, artefact ; glose : a man-made object taken as a whole

### 548. `67d4127d`

- mot français : « Rock / rock » (nom)
- sens proposé :
  - lemmes anglais : Rock, John Rock
  - glose : United States gynecologist and devout Catholic who conducted the first clinical trials of the oral contraceptive pill (1890-1984)
  - hyperonyme : (aucun)

### 549. `d320083d`

- mot français : « épistolier » (nom)
- sens proposé :
  - lemmes anglais : correspondent, letter writer
  - glose : someone who communicates by means of letters
  - hyperonyme : communicator ; glose : a person who communicates with others

### 550. `f2f7ce51`

- mot français : « bogue » (nom)
- sens proposé :
  - lemmes anglais : bug
  - glose : a small hidden microphone; for listening secretly
  - hyperonyme : microphone, mike ; glose : device for converting sound waves into electrical energy

### 551. `bbdf6ff9`

- mot français : « Alsacien / alsacien » (nom)
- sens proposé :
  - lemmes anglais : German shepherd, German shepherd dog, German police dog, alsatian
  - glose : breed of large shepherd dogs used in police work and as a guide for the blind
  - hyperonyme : shepherd dog, sheepdog, sheep dog ; glose : any of various usually long-haired breeds of dog reared to herd and guard sheep

### 552. `5b47329d`

- mot français : « gazole » (nom)
- sens proposé :
  - lemmes anglais : Diesel, Rudolf Diesel, Rudolf Christian Karl Diesel
  - glose : German engineer (born in France) who invented the diesel engine (1858-1913)
  - hyperonyme : (aucun)

### 553. `c1fbafc3`

- mot français : « tout » (nom)
- sens proposé :
  - lemmes anglais : whole, unit
  - glose : an assemblage of parts that is regarded as a single entity; "how big is that part compared to the whole?"; "the team is a unit"
  - hyperonyme : object, physical object ; glose : a tangible and visible entity; an entity that can cast a shadow; "it was full of rackets, balls and other objects"

### 554. `fc8ca140`

- mot français : « brebis » (nom)
- sens proposé :
  - lemmes anglais : troop, flock
  - glose : an orderly crowd; "a troop of children"
  - hyperonyme : crowd ; glose : a large number of things or people considered together; "a crowd of insects assembled around the flowers"

### 555. `36f16158`

- mot français : « nombreux » (adjectif)
- sens proposé :
  - lemmes anglais : multiple
  - glose : having or involving or consisting of more than one part or entity or individual; "multiple birth"; "multiple ownership"; "made multiple copies of the speech"; "his multiple achievements in public life"; "her multiple personalities"; "a pineapple is a multiple fruit"
  - sens voisin (adjectif proche) : aggregate ; glose : composed of a dense cluster of separate units such as carpels or florets or drupelets; "raspberries are aggregate fruits"

### 556. `76751a8b`

- mot français : « congénital » (adjectif)
- sens proposé :
  - lemmes anglais : autochthonal, autochthonic, autochthonous, endemic, indigenous
  - glose : originating where it is found; "the autochthonal fauna of Australia includes the kangaroo"; "autochthonous rocks and people and folktales"; "endemic folkways"; "the Ainu are indigenous to the northernmost islands of Japan"
  - sens voisin (adjectif proche) : native ; glose : characteristic of or existing by virtue of geographic origin; "the native North American sugar maple"; "many native artists studied abroad"

### 557. `cefa78b7`

- mot français : « phoque » (nom)
- sens proposé :
  - lemmes anglais : seal
  - glose : a stamp affixed to a document (as to attest to its authenticity or to seal it); "the warrant bore the sheriff's seal"
  - hyperonyme : stamp, impression ; glose : a symbol that is the result of printing or engraving; "he put his stamp on the envelope"

### 558. `af58f132`

- mot français : « spacieux » (adjectif)
- sens proposé :
  - lemmes anglais : roomy, spacious
  - glose : (of buildings and rooms) having ample space; "a roomy but sparsely furnished apartment"; "a spacious ballroom"
  - sens voisin (adjectif proche) : commodious, convenient ; glose : large and roomy (`convenient' is archaic in this sense); "a commodious harbor"; "a commodious building suitable for conventions"

### 559. `0ad125e1`

- mot français : « homicide » (nom)
- sens proposé :
  - lemmes anglais : murderer, liquidator, manslayer
  - glose : a criminal who commits homicide (who performs the unlawful premeditated killing of another human being)
  - hyperonyme : criminal, felon, crook, outlaw, malefactor ; glose : someone who has committed a crime or has been legally convicted of a crime
  - hyperonyme : killer, slayer ; glose : someone who causes the death of a person or animal

### 560. `b0379609`

- mot français : « marin » (adjectif)
- sens proposé :
  - lemmes anglais : marine
  - glose : of or relating to the sea; "marine explorations"
  - hyperonyme : (aucun)

### 561. `39824971`

- mot français : « envoi » (nom)
- sens proposé :
  - lemmes anglais : package, bundle, packet, parcel
  - glose : a collection of things wrapped or boxed together
  - hyperonyme : collection, aggregation, accumulation, assemblage ; glose : several things grouped together or considered as a whole

### 562. `8fb0c1fc`

- mot français : « ratiocination » (nom)
- sens proposé :
  - lemmes anglais : conclusion, ratiocination
  - glose : the proposition arrived at by logical reasoning (such as the proposition that must follow from the major and minor premises of a syllogism)
  - hyperonyme : proposition ; glose : (logic) a statement that affirms or denies something and is either true or false

### 563. `fffad770`

- mot français : « crosse » (nom)
- sens proposé :
  - lemmes anglais : lead, track, trail
  - glose : evidence pointing to a possible solution; "the police are following a promising lead"; "the trail led straight to the perpetrator"
  - hyperonyme : evidence, grounds ; glose : your basis for belief or disbelief; knowledge on which to base belief; "the evidence that smoking causes lung cancer is very compelling"

### 564. `0e616f20`

- mot français : « Galilée / galilée » (nom)
- sens proposé :
  - lemmes anglais : Galilee
  - glose : an area of northern Israel; formerly the northern part of Palestine and the ancient kingdom of Israel; the scene of Jesus's ministry
  - hyperonyme : (aucun)

### 565. `bb7e7f83`

- mot français : « enquêteur » (nom)
- sens proposé :
  - lemmes anglais : detective, investigator, tec, police detective
  - glose : a police officer who investigates crimes
  - hyperonyme : policeman, police officer, officer ; glose : a member of a police force; "it was an accident, officer"

### 566. `b2bc46c6`

- mot français : « manche » (nom)
- sens proposé :
  - lemmes anglais : Set, Seth
  - glose : evil Egyptian god with the head of a beast that has high square ears and a long snout; brother and murderer of Osiris
  - hyperonyme : (aucun)

### 567. `640e0317`

- mot français : « familier » (adjectif)
- sens proposé :
  - lemmes anglais : familiar
  - glose : well known or easily recognized; "a familiar figure"; "familiar songs"; "familiar guests"
  - sens voisin (adjectif proche) : acquainted ; glose : having fair knowledge of; "they were acquainted"; "fully acquainted with the facts"

### 568. `b3ae553a`

- mot français : « poètesse » (nom)
- sens proposé :
  - lemmes anglais : poetess
  - glose : a woman poet
  - hyperonyme : poet ; glose : a writer of poems (the term is usually reserved for writers of good poetry)

### 569. `66663d3d`

- mot français : « office » (nom)
- sens proposé :
  - lemmes anglais : job
  - glose : the responsibility to do something; "it is their job to print the truth"
  - hyperonyme : duty, responsibility, obligation ; glose : the social force that binds you to the courses of action demanded by that force; "we must instill a sense of duty in our children"; "every right implies a responsibility; every opportunity, an obligation; every possession, a duty"- John D.Rockefeller Jr

### 570. `87866b0f`

- mot français : « feuillage » (nom)
- sens proposé :
  - lemmes anglais : leaf, leafage, foliage
  - glose : the main organ of photosynthesis and transpiration in higher plants
  - hyperonyme : plant organ ; glose : a functional and structural unit of a plant or fungus

### 571. `22ba967b`

- mot français : « armature » (nom)
- sens proposé :
  - lemmes anglais : model, theoretical account, framework
  - glose : a hypothetical description of a complex entity or process; "the computer program was based on a model of the circulatory and respiratory systems"
  - hyperonyme : hypothesis, possibility, theory ; glose : a tentative insight into the natural world; a concept that is not yet verified but that if true would explain certain facts or phenomena; "a scientific hypothesis that survives experimental testing becomes a scientific theory"; "he proposed a fresh theory of alkalis that later was accepted in chemical practices"

### 572. `7021f4b2`

- mot français : « griller » (adjectif)
- sens proposé :
  - lemmes anglais : roast, roasted
  - glose : (meat) cooked by dry heat in an oven
  - sens voisin (adjectif proche) : cooked ; glose : having been prepared for eating by the application of heat

### 573. `d72eb3e9`

- mot français : « shoshone » (nom)
- sens proposé :
  - lemmes anglais : Shoshone, Shoshoni
  - glose : a member of the North American Indian people (related to the Aztecs) of the southwestern United States
  - hyperonyme : Indian, American Indian, Red Indian ; glose : a member of the race of people living in America when Europeans arrived

