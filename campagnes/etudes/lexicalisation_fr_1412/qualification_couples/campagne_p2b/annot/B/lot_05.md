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

## Lot 5 sur 5

Éléments 492 à 613 de la feuille (122 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_05.json`, écrit dans le même dossier que ce lot (JSON : une liste d’objets, un par élément ; recopie les identifiants).

## Éléments (122)

### 492. `498088eb`

- mot français : « renaissance » (nom)
- mot anglais : « renaissance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Renaissance, Renascence
  - glose : the period of European history at the close of the Middle Ages and the rise of the modern world; a cultural rebirth from the 14th through the middle of the 17th centuries
  - hyperonyme : (aucun)

### 493. `e998bbc3`

- mot français : « rutabaga » (nom)
- mot anglais : « Swedish turnip »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : rutabaga, turnip cabbage, swede, Swedish turnip, rutabaga plant, Brassica napus napobrassica
  - glose : a cruciferous plant with a thick bulbous edible yellow root
  - hyperonyme : turnip plant ; glose : any of several widely cultivated plants having edible roots

### 494. `f1677953`

- mot français : « bienveillance » (nom)
- mot anglais : « kindheartedness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : kindheartedness, kind-heartedness
  - glose : sympathy arising from a kind heart
  - hyperonyme : sympathy, fellow feeling ; glose : sharing the feelings of others (especially feelings of sorrow or anguish)

### 495. `bdb2e70c`

- mot français : « culte » (nom)
- mot anglais : « cult »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cult
  - glose : followers of an exclusive system of religious beliefs and practices
  - hyperonyme : religion, faith, organized religion ; glose : an institution to express belief in a divine power; "he was raised in the Baptist religion"; "a member of his own faith contradicted him"

### 496. `e57f6fad`

- mot français : « solidité » (nom)
- mot anglais : « solidness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : solidity, solidness
  - glose : the quality of being solid and reliable financially or factually or morally; "the solidity of the evidence worked in his favor"; "the solidness of her faith gave her enduring hope"
  - hyperonyme : dependability, dependableness, reliability, reliableness ; glose : the quality of being dependable or reliable

### 497. `71d527bc`

- mot français : « nourriture » (nom)
- mot anglais : « nosh »
- indication jointe à la traduction : (à trier)
- sens visé :
  - lemmes anglais : nosh
  - glose : (Yiddish) a snack or light meal
  - hyperonyme : bite, collation, snack ; glose : a light informal meal

### 498. `4ef10a3d`

- mot français : « concordance » (nom)
- mot anglais : « concord »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Concord
  - glose : town in eastern Massachusetts near Boston where the first battle of the American Revolution was fought
  - hyperonyme : (aucun)

### 499. `462fcbb1`

- mot français : « épistolier » (nom)
- mot anglais : « correspondent »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : correspondent, letter writer
  - glose : someone who communicates by means of letters
  - hyperonyme : communicator ; glose : a person who communicates with others

### 500. `fb603528`

- mot français : « salle » (nom)
- mot anglais : « hall »
- indication jointe à la traduction : Pièce, ou partie d’une pièce, d’une habitation ou d’un bâtiment public réservée à un usage particulier
- sens visé :
  - lemmes anglais : Hall, Charles Martin Hall
  - glose : United States chemist who developed an economical method of producing aluminum from bauxite (1863-1914)
  - hyperonyme : (aucun)

### 501. `0ab9c30b`

- mot français : « roche » (nom)
- mot anglais : « rock »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Rock, John Rock
  - glose : United States gynecologist and devout Catholic who conducted the first clinical trials of the oral contraceptive pill (1890-1984)
  - hyperonyme : (aucun)

### 502. `7e3bd169`

- mot français : « attitude » (nom)
- mot anglais : « stance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : position, stance, posture
  - glose : a rationalized mental attitude
  - hyperonyme : attitude, mental attitude ; glose : a complex mental state involving beliefs and feelings and values and dispositions to act in certain ways; "he had the attitude that work was fun"

### 503. `1d8f6a60`

- mot français : « suçon » (nom)
- mot anglais : « love bite »
- indication jointe à la traduction : marque sur la peau
- sens visé :
  - lemmes anglais : hickey, love bite
  - glose : a temporary red mark on a person's skin resulting from kissing or sucking by their lover
  - hyperonyme : erythema ; glose : abnormal redness of the skin resulting from dilation of blood vessels (as in sunburn or inflammation)

### 504. `e025b77f`

- mot français : « balançoire à bascule » (nom)
- mot anglais : « teeter-totter »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : seesaw, teeter, teeter-totter, teetertotter, teeterboard, tilting board, dandle board
  - glose : a plaything consisting of a board balanced on a fulcrum; the board is ridden up and down by children at either end
  - hyperonyme : plaything, toy ; glose : an artifact designed to be played with

### 505. `0db693c7`

- mot français : « gemme » (nom)
- mot anglais : « gem »
- indication jointe à la traduction : pierre fine et précieuse
- sens visé :
  - lemmes anglais : jewel, gem, precious stone
  - glose : a precious or semiprecious stone incorporated into a piece of jewelry
  - hyperonyme : jewelry, jewellery ; glose : an adornment (as a bracelet or ring or necklace) made of precious metals and set with gems (or imitation gems)

### 506. `3617ed67`

- mot français : « indulgence » (nom)
- mot anglais : « clemency »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : clemency, mercifulness, mercy
  - glose : leniency and compassion shown toward offenders by a person or agency charged with administering justice; "he threw himself on the mercy of the court"
  - hyperonyme : lenience, leniency ; glose : lightening a penalty or excusing from a chore by judges or parents or teachers

### 507. `0d2cd715`

- mot français : « dinde » (nom)
- mot anglais : « turkey »
- indication jointe à la traduction : Femelle du dindon | Viande
- sens visé :
  - lemmes anglais : joker, turkey
  - glose : a person who does something thoughtless or annoying; "some joker is blocking the driveway"
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 508. `aa2cdca1`

- mot français : « quarantaine » (nom)
- mot anglais : « quarantine »
- indication jointe à la traduction : Isolement durant une certaine période
- sens visé :
  - lemmes anglais : quarantine
  - glose : enforced isolation of patients suffering from a contagious disease in order to prevent the spread of disease
  - hyperonyme : isolation ; glose : a state of separation between persons or groups

### 509. `7b974a96`

- mot français : « cuneus » (nom)
- mot anglais : « cuneus »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : wedge, wedge shape, cuneus
  - glose : any shape that is triangular in cross section
  - hyperonyme : triangle, trigon, trilateral ; glose : a three-sided polygon

### 510. `1a0c37db`

- mot français : « marin » (nom)
- mot anglais : « sailor »
- indication jointe à la traduction : Celui qui est habile dans l’art de la navigation sur mer
- sens visé :
  - lemmes anglais : sailor, crewman
  - glose : any member of a ship's crew
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills

### 511. `e57e3ca3`

- mot français : « épisode » (nom)
- mot anglais : « episode »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : episode, installment, instalment
  - glose : a part of a broadcast serial
  - hyperonyme : broadcast, program, programme ; glose : a radio or television show; "did you see his program last night?"

### 512. `156179ef`

- mot français : « mantelet » (nom)
- mot anglais : « mantlet »
- indication jointe à la traduction : machine pour se protéger | vêtement ecclésiastique
- sens visé :
  - lemmes anglais : mantelet, mantlet
  - glose : portable bulletproof shelter
  - hyperonyme : shelter ; glose : a structure that provides privacy and protection from danger

### 513. `d920c919`

- mot français : « drapeau » (nom)
- mot anglais : « flag »
- indication jointe à la traduction : Pièce d’étoffe qu’on attache à une espèce de lance
- sens visé :
  - lemmes anglais : iris, flag, fleur-de-lis, sword lily
  - glose : plants with sword-shaped leaves and erect stalks bearing bright-colored flowers composed of three petals and three drooping sepals
  - hyperonyme : iridaceous plant ; glose : any bulbous plant of the family Iridaceae

### 514. `6e426a00`

- mot français : « chapeau melon » (nom)
- mot anglais : « derby »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bowler hat, bowler, derby hat, derby, plug hat
  - glose : a felt hat that is round and hard with a narrow brim
  - hyperonyme : hat, chapeau, lid ; glose : headdress that protects the head from bad weather; has shaped crown and usually a brim

### 515. `a3bae19c`

- mot français : « leurre » (nom)
- mot anglais : « decoy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : decoy, steerer
  - glose : a beguiler who leads someone into danger (usually as part of a plot)
  - hyperonyme : accomplice, confederate ; glose : a person who joins with another in carrying out some plan (especially an unethical or illegal plan)
  - hyperonyme : deceiver, cheat, cheater, trickster, beguiler, slicker ; glose : someone who leads you to believe something that is not true

### 516. `af9129ed`

- mot français : « gorge » (nom)
- mot anglais : « gorge »
- indication jointe à la traduction : Passage étroit entre deux montagnes
- sens visé :
  - lemmes anglais : esophagus, oesophagus, gorge, gullet
  - glose : the passage between the pharynx and the stomach
  - hyperonyme : passage, passageway ; glose : a path or channel or duct through or along which something may pass; "the nasal passages"
  - hyperonyme : muscular structure, musculature, muscle system ; glose : the muscular system of an organism

### 517. `80fa2ebb`

- mot français : « générosité » (nom)
- mot anglais : « generosity »
- indication jointe à la traduction : Disposition à donner plus qu’on n’est tenu de donner et à recevoir moins qu’on pourrait réclamer
- sens visé :
  - lemmes anglais : generosity, generousness
  - glose : the trait of being willing to give your money or time
  - hyperonyme : kindness ; glose : the quality of being warmhearted and considerate and humane and sympathetic

### 518. `c59501f5`

- mot français : « député » (nom)
- mot anglais : « congressman »
- indication jointe à la traduction : (France) (Canada)Selon les régimes, personne élue comme représentant d’une nation pour faire partie de la chambre basse ou unique du parlement.
- sens visé :
  - lemmes anglais : congressman, congresswoman, representative
  - glose : a member of the United States House of Representatives
  - hyperonyme : legislator ; glose : someone who makes or enacts laws

### 519. `2bc889f4`

- mot français : « labeur » (nom)
- mot anglais : « labour »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : British Labour Party, Labour Party, Labour, Labor
  - glose : a political party formed in Great Britain in 1900; characterized by the promotion of labor's interests and formerly the socialization of key industries
  - hyperonyme : labor party, labour party ; glose : a left-of-center political party formed to represent the interest of ordinary working people

### 520. `543f9d6c`

- mot français : « Hongrois / hongrois » (nom)
- mot anglais : « Hungarian »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Hungarian, Magyar
  - glose : the official language of Hungary (also spoken in Rumania); belongs to the Ugric family of languages
  - hyperonyme : Ugric, Ugrian ; glose : one of the two branches of the Finno-Ugric family of languages; spoken in Hungary and northwestern Siberia

### 521. `b485edc6`

- mot français : « romani » (nom)
- mot anglais : « Romany »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Gypsy, Gipsy, Romany, Rommany, Romani, Roma, Bohemian
  - glose : a member of a people with dark skin and hair who speak Romany and who traditionally live by seasonal work and fortunetelling; they are believed to have originated in northern India but now are living on all continents (but mostly in Europe, North Africa, and North America)
  - hyperonyme : Indian ; glose : a native or inhabitant of India

### 522. `99403c09`

- mot français : « PAT » (nom)
- mot anglais : « PAT »
- indication jointe à la traduction : protocole
- sens visé :
  - lemmes anglais : pat, rap, tap
  - glose : the sound made by a gentle blow
  - hyperonyme : sound ; glose : the sudden occurrence of an audible event; "the sound awakened them"

### 523. `fca8fc92`

- mot français : « pride » (nom)
- mot anglais : « Pride »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pride, pridefulness
  - glose : a feeling of self-respect and personal worth
  - hyperonyme : feeling ; glose : the experiencing of affective and emotional states; "she had a feeling of euphoria"; "he had terrible feelings of guilt"; "I disliked him and the feeling was mutual"

### 524. `e40e018d`

- mot français : « cime » (nom)
- mot anglais : « peak »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : acme, height, elevation, peak, pinnacle, summit, superlative, meridian, tiptop, top
  - glose : the highest level or degree attainable; the highest stage of development; "his landscapes were deemed the acme of beauty"; "the artist's gifts are at their acme"; "at the height of her career"; "the peak of perfection"; "summer was at its peak"; "...catapulted Einstein to the pinnacle of fame"; "the summit of his ambition"; "so many highest superlatives achieved by man"; "at the top of his profession"
  - hyperonyme : degree, level, stage, point ; glose : a specific identifiable position in a continuum or series or especially in a process; "a remarkable degree of frankness"; "at what stage are the social sciences?"

### 525. `9dc21006`

- mot français : « terre » (nom)
- mot anglais : « ground »
- indication jointe à la traduction : Matériau meuble où poussent les végétaux
- sens visé :
  - lemmes anglais : reason, ground
  - glose : a rational motive for a belief or action; "the reason that war was declared"; "the grounds for their declaration"
  - hyperonyme : rational motive ; glose : a motive that can be defended by reasoning or logical argument

### 526. `8893daf7`

- mot français : « bel » (nom)
- mot anglais : « bel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Bel
  - glose : Babylonian god of the earth; one of the supreme triad including Anu and Ea; earlier identified with En-lil
  - hyperonyme : (aucun)

### 527. `89557774`

- mot français : « vaccin » (nom)
- mot anglais : « jab »
- indication jointe à la traduction : (Par métonymie) L’inoculation elle-même, la vaccination.
- sens visé :
  - lemmes anglais : jab, jabbing, poke, poking, thrust, thrusting
  - glose : a sharp hand gesture (resembling a blow); "he warned me with a jab with his finger"; "he made a thrusting motion with his fist"
  - hyperonyme : gesture ; glose : motion of hands or body to emphasize or help to express a thought or feeling

### 528. `5f43d9fb`

- mot français : « tentative » (nom)
- mot anglais : « try »
- indication jointe à la traduction : action par laquelle on tente
- sens visé :
  - lemmes anglais : attempt, effort, endeavor, endeavour, try
  - glose : earnest and conscientious activity intended to do or accomplish something; "made an effort to cover all the reading material"; "wished him luck in his endeavor"; "she gave it a good try"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 529. `f7eedd78`

- mot français : « déficience » (nom)
- mot anglais : « impairment »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : disability, disablement, handicap, impairment
  - glose : the condition of being unable to perform as a consequence of physical or mental unfitness; "reading disability"; "hearing impairment"
  - hyperonyme : unfitness, softness ; glose : poor physical condition; being out of shape or out of condition (as from a life of ease and luxury)

### 530. `a162815e`

- mot français : « mouchard » (nom)
- mot anglais : « peephole »
- indication jointe à la traduction : Espion, indicateur pour la police
- sens visé :
  - lemmes anglais : peephole, spyhole, eyehole
  - glose : a hole (in a door or an oven etc) through which you can peep
  - hyperonyme : hole ; glose : an opening deliberately made in or through something

### 531. `4e02fa88`

- mot français : « dialecte » (nom)
- mot anglais : « dialect »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dialect, idiom, accent
  - glose : the usage or vocabulary that is characteristic of a specific group of people; "the immigrants spoke an odd dialect of English"; "he has a strong German accent"; "it has been said that a language is a dialect with an army and navy"
  - hyperonyme : non-standard speech ; glose : speech that differs from the usual accepted, easily recognizable speech of native adult members of a speech community

### 532. `56c85c57`

- mot français : « poule » (nom)
- mot anglais : « hen »
- indication jointe à la traduction : (Argot) Femme | Gallinacée
- sens visé :
  - lemmes anglais : hen
  - glose : adult female bird
  - hyperonyme : bird ; glose : warm-blooded egg-laying vertebrates characterized by feathers and forelimbs modified as wings

### 533. `852796f7`

- mot français : « bureaucrate » (nom)
- mot anglais : « bureaucrat »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bureaucrat, administrative official
  - glose : an official of a bureaucracy
  - hyperonyme : official, functionary ; glose : a worker who holds or is invested with an office

### 534. `84b76d19`

- mot français : « exploration » (nom)
- mot anglais : « exploration »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : exploration, geographic expedition
  - glose : to travel for the purpose of discovery
  - hyperonyme : expedition ; glose : a journey organized for a particular purpose

### 535. `6b545011`

- mot français : « museau » (nom)
- mot anglais : « snout »
- indication jointe à la traduction : Partie de la tête de certains animaux, qui comprend la gueule et le nez
- sens visé :
  - lemmes anglais : beak, honker, hooter, nozzle, snoot, snout, schnozzle, schnoz
  - glose : informal terms for the nose
  - hyperonyme : nose, olfactory organ ; glose : the organ of smell and entrance to the respiratory tract; the prominent part of the face of man or other mammals; "he has a cold in the nose"

### 536. `7ea64ee5`

- mot français : « face » (nom)
- mot anglais : « face »
- indication jointe à la traduction : Visage, voir visage
- sens visé :
  - lemmes anglais : face
  - glose : a vertical surface of a building or cliff
  - hyperonyme : vertical surface ; glose : a surface that is vertical

### 537. `7c47bb72`

- mot français : « sinus » (nom)
- mot anglais : « sine »
- indication jointe à la traduction : Fonction mathématique
- sens visé :
  - lemmes anglais : sine, sin
  - glose : ratio of the length of the side opposite the given angle to the length of the hypotenuse of a right-angled triangle
  - hyperonyme : trigonometric function, circular function ; glose : function of an angle expressed as a ratio of the length of the sides of right-angled triangle containing the angle

### 538. `05246df6`

- mot français : « crosse » (nom)
- mot anglais : « trail »
- indication jointe à la traduction : Partie d’une arme de poing
- sens visé :
  - lemmes anglais : lead, track, trail
  - glose : evidence pointing to a possible solution; "the police are following a promising lead"; "the trail led straight to the perpetrator"
  - hyperonyme : evidence, grounds ; glose : your basis for belief or disbelief; knowledge on which to base belief; "the evidence that smoking causes lung cancer is very compelling"

### 539. `ba2a767e`

- mot français : « carré » (nom)
- mot anglais : « rack »
- indication jointe à la traduction : (Boucherie) Morceau de viande d’agneau ou de porc rassemblant l’ensemble des côtes découvertes, secondes et premières.
- sens visé :
  - lemmes anglais : rack
  - glose : rib section of a forequarter of veal or pork or especially lamb or mutton
  - hyperonyme : cut, cut of meat ; glose : a piece of meat that has been cut from an animal carcass

### 540. `e4912c2b`

- mot français : « augure » (nom)
- mot anglais : « augur »
- indication jointe à la traduction : (Antiquité) Prêtre dont la charge était d’observer le vol des oiseaux, afin d’en tirer des présages pour la conduite des affaires publiques.
- sens visé :
  - lemmes anglais : augur, auspex
  - glose : (ancient Rome) a religious official who interpreted omens to guide public policy
  - hyperonyme : prophet, prophesier, oracle, seer, vaticinator ; glose : an authoritative person who divines the future

### 541. `dce9342d`

- mot français : « structure » (nom)
- mot anglais : « structure »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : structure, anatomical structure, complex body part, bodily structure, body structure
  - glose : a particular complex anatomical part of a living thing; "he has good bone structure"
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 542. `2c1de017`

- mot français : « nuage » (nom)
- mot anglais : « cloud »
- indication jointe à la traduction : En internet | Gouttelettes d’eau maintenues en suspension dans l’atmosphère
- sens visé :
  - lemmes anglais : cloud
  - glose : a visible mass of water or ice particles suspended at a considerable altitude
  - hyperonyme : atmospheric phenomenon ; glose : a physical phenomenon associated with the atmosphere

### 543. `b0450248`

- mot français : « attitude » (nom)
- mot anglais : « position »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : position, stance, posture
  - glose : a rationalized mental attitude
  - hyperonyme : attitude, mental attitude ; glose : a complex mental state involving beliefs and feelings and values and dispositions to act in certain ways; "he had the attitude that work was fun"

### 544. `c424e13e`

- mot français : « trajectoire » (nom)
- mot anglais : « trajectory »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : trajectory, flight
  - glose : the path followed by an object moving through space
  - hyperonyme : mechanical phenomenon ; glose : a physical phenomenon associated with the equilibrium or motion of objects

### 545. `a7b671ec`

- mot français : « noyau » (nom)
- mot anglais : « core »
- indication jointe à la traduction : (Mathématiques) Algèbre linéaire
- sens visé :
  - lemmes anglais : core
  - glose : the chamber of a nuclear reactor containing the fissile material where the reaction takes place
  - hyperonyme : chamber ; glose : a natural or artificial enclosed space

### 546. `9c86bd2f`

- mot français : « tentative » (nom)
- mot anglais : « attempt »
- indication jointe à la traduction : action par laquelle on tente
- sens visé :
  - lemmes anglais : attempt, effort, endeavor, endeavour, try
  - glose : earnest and conscientious activity intended to do or accomplish something; "made an effort to cover all the reading material"; "wished him luck in his endeavor"; "she gave it a good try"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 547. `3e8a2fb7`

- mot français : « zéphyr » (nom)
- mot anglais : « zephyr »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Zephyr
  - glose : (Greek mythology) the Greek god of the west wind
  - hyperonyme : (aucun)

### 548. `4c62b6d5`

- mot français : « héroïne » (nom)
- mot anglais : « hero »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Hero
  - glose : (Greek mythology) priestess of Aphrodite who killed herself when her lover Leander drowned while trying to swim the Hellespont to see her
  - hyperonyme : (aucun)

### 549. `5e902e7b`

- mot français : « pavillon » (nom)
- mot anglais : « bell »
- indication jointe à la traduction : Extrémité évasée d’une trompette, d’un cor, d’un porte-voix, d'un phonographe, etc
- sens visé :
  - lemmes anglais : Bell, Vanessa Bell, Vanessa Stephen
  - glose : English painter; sister of Virginia Woolf; prominent member of the Bloomsbury Group (1879-1961)
  - hyperonyme : (aucun)

### 550. `dc18bf9d`

- mot français : « enseignement » (nom)
- mot anglais : « education »
- indication jointe à la traduction : Action de transmettre des connaissances à un élève
- sens visé :
  - lemmes anglais : education, instruction, teaching, pedagogy, didactics, educational activity
  - glose : the activities of educating or instructing; activities that impart knowledge or skill; "he received no formal education"; "our instruction was carefully programmed"; "good classroom teaching is seldom rewarded"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 551. `23291845`

- mot français : « épistolier » (nom)
- mot anglais : « letter writer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : correspondent, letter writer
  - glose : someone who communicates by means of letters
  - hyperonyme : communicator ; glose : a person who communicates with others

### 552. `90943c8c`

- mot français : « glacière » (nom)
- mot anglais : « cooler »
- indication jointe à la traduction : Récipient portatif
- sens visé :
  - lemmes anglais : cooler, ice chest
  - glose : a refrigerator for cooling liquids
  - hyperonyme : refrigerator, icebox ; glose : white goods in which food can be stored at low temperatures

### 553. `328cea19`

- mot français : « croisé » (nom)
- mot anglais : « crusader »
- indication jointe à la traduction : Un de ceux qui s’engageaient par un vœu solennel dans une croisade
- sens visé :
  - lemmes anglais : Crusader
  - glose : a warrior who engages in a holy war; "the Crusaders tried to recapture the Holy Land from the Muslims"
  - hyperonyme : warrior ; glose : someone engaged in or experienced in warfare

### 554. `0c7db9e3`

- mot français : « support » (nom)
- mot anglais : « prop »
- indication jointe à la traduction : (Sens figuré) (Vieilli) Aide, appui, soutien moral, protection.
- sens visé :
  - lemmes anglais : prop
  - glose : a support placed beneath or against something to keep it from shaking or falling
  - hyperonyme : support ; glose : supporting structure that holds up or provides a foundation; "the statue stood on a marble support"

### 555. `80b316f7`

- mot français : « consolation » (nom)
- mot anglais : « consolation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : consolation, comfort, solace
  - glose : the act of consoling; giving relief in affliction; "his presence was a consolation to her"
  - hyperonyme : relief, succor, succour, ministration ; glose : assistance in time of difficulty; "the contributions provided some relief for the victims"

### 556. `9c12ddb9`

- mot français : « député » (nom)
- mot anglais : « representative »
- indication jointe à la traduction : (France) (Canada)Selon les régimes, personne élue comme représentant d’une nation pour faire partie de la chambre basse ou unique du parlement. | Envoyé, délégué par une nation… pour faire partie d’une assemblée.
- sens visé :
  - lemmes anglais : congressman, congresswoman, representative
  - glose : a member of the United States House of Representatives
  - hyperonyme : legislator ; glose : someone who makes or enacts laws

### 557. `d8b1791c`

- mot français : « objectif » (nom)
- mot anglais : « goal »
- indication jointe à la traduction : But que l’on cherche à atteindre
- sens visé :
  - lemmes anglais : goal, end
  - glose : the state of affairs that a plan is intended to achieve and that (when achieved) terminates behavior intended to achieve it; "the ends justify the means"
  - hyperonyme : content, cognitive content, mental object ; glose : the sum or range of what has been perceived, discovered, or learned

### 558. `1558c199`

- mot français : « commerçant » (nom)
- mot anglais : « shopkeeper »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : shopkeeper, tradesman, storekeeper, market keeper
  - glose : a merchant who owns or manages a shop
  - hyperonyme : merchant, merchandiser ; glose : a businessperson engaged in retail trade

### 559. `ee69642b`

- mot français : « balançoire à bascule » (nom)
- mot anglais : « teeterboard »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : seesaw, teeter, teeter-totter, teetertotter, teeterboard, tilting board, dandle board
  - glose : a plaything consisting of a board balanced on a fulcrum; the board is ridden up and down by children at either end
  - hyperonyme : plaything, toy ; glose : an artifact designed to be played with

### 560. `cdae3acb`

- mot français : « exil » (nom)
- mot anglais : « exile »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : exile, expatriate, expat
  - glose : a person who is voluntarily absent from home or country; "American expatriates"
  - hyperonyme : absentee ; glose : one that is absent or not in residence

### 561. `27271b98`

- mot français : « curry » (nom)
- mot anglais : « curry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : curry
  - glose : (East Indian cookery) a pungent dish of vegetables or meats flavored with curry powder and usually eaten with rice
  - hyperonyme : dish ; glose : a particular item of prepared food; "she prepared a special dish for dinner"

### 562. `20feaaa6`

- mot français : « déficience » (nom)
- mot anglais : « disability »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : disability, disablement, handicap, impairment
  - glose : the condition of being unable to perform as a consequence of physical or mental unfitness; "reading disability"; "hearing impairment"
  - hyperonyme : unfitness, softness ; glose : poor physical condition; being out of shape or out of condition (as from a life of ease and luxury)

### 563. `c766ad77`

- mot français : « rade » (nom)
- mot anglais : « dive »
- indication jointe à la traduction : voir bar
- sens visé :
  - lemmes anglais : honkytonk, dive
  - glose : a cheap disreputable nightclub or dance hall
  - hyperonyme : cabaret, nightclub, night club, club, nightspot ; glose : a spot that is open late at night and that provides entertainment (as singers or dancers) as well as dancing and food and drink; "don't expect a good meal at a cabaret"; "the gossip columnist got his information by visiting nightclubs every night"; "he played the drums at a jazz club"

### 564. `340a587b`

- mot français : « épicéa » (nom)
- mot anglais : « spruce »
- indication jointe à la traduction : Genre de conifères
- sens visé :
  - lemmes anglais : spruce
  - glose : any coniferous tree of the genus Picea
  - hyperonyme : conifer, coniferous tree ; glose : any gymnospermous tree or shrub bearing cones

### 565. `2322a2df`

- mot français : « koudou » (nom)
- mot anglais : « kudu »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : kudu, koodoo, koudou
  - glose : either of two spiral-horned antelopes of the African bush
  - hyperonyme : antelope ; glose : graceful Old World ruminant with long legs and horns directed upward and backward; includes gazelles; springboks; impalas; addax; gerenuks; blackbucks; dik-diks

### 566. `01e4bf50`

- mot français : « illustrateur » (nom)
- mot anglais : « illustrator »
- indication jointe à la traduction : dessinateur d’illustrations
- sens visé :
  - lemmes anglais : illustrator
  - glose : an artist who makes illustrations (for books or magazines or advertisements etc.)
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 567. `c76c60a3`

- mot français : « floraison » (nom)
- mot anglais : « flowering »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : blossoming, flowering, florescence, inflorescence, anthesis, efflorescence
  - glose : the time and process of budding and unfolding of blossoms
  - hyperonyme : growth, growing, maturation, development, ontogeny, ontogenesis ; glose : (biology) the process of an individual organism growing organically; a purely biological unfolding of events involved in an organism changing gradually from a simple to a more complex level; "he proposed an indicator of osseous development in children"

### 568. `6cac5b48`

- mot français : « won » (nom)
- mot anglais : « won »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : North Korean won, won
  - glose : the basic unit of money in North Korea
  - hyperonyme : North Korean monetary unit ; glose : monetary unit in North Korea

### 569. `8f4fcba3`

- mot français : « actualité » (nom)
- mot anglais : « news »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : news program, news show, news
  - glose : a program devoted to current events, often using interviews and commentary; "we watch the 7 o'clock news every night"
  - hyperonyme : broadcast, program, programme ; glose : a radio or television show; "did you see his program last night?"

### 570. `7f298492`

- mot français : « chinois » (nom)
- mot anglais : « strainer »
- indication jointe à la traduction : Passoire
- sens visé :
  - lemmes anglais : strainer
  - glose : a filter to retain larger pieces while smaller pieces and liquids pass through
  - hyperonyme : filter ; glose : device that removes something from whatever passes through it

### 571. `c39b9596`

- mot français : « ardeur » (nom)
- mot anglais : « passion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : love, passion
  - glose : any object of warm affection or devotion; "the theater was her first love"; "he has a passion for cock fighting";
  - hyperonyme : object ; glose : the focus of cognitions or feelings; "objects of thought"; "the object of my affection"

### 572. `ccd8bd2c`

- mot français : « slick » (nom)
- mot anglais : « slick »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : slickness, slick, slipperiness, slip
  - glose : a slippery smoothness; "he could feel the slickness of the tiller"
  - hyperonyme : smoothness ; glose : a texture without roughness; smooth to the touch; "admiring the slim smoothness of her thighs"; "some artists prefer the smoothness of a board"

### 573. `0a72039f`

- mot français : « assaut » (nom)
- mot anglais : « assault »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Assault
  - glose : thoroughbred that won the triple crown in 1946
  - hyperonyme : (aucun)

### 574. `23b5f112`

- mot français : « enseignement » (nom)
- mot anglais : « instruction »
- indication jointe à la traduction : Action de transmettre des connaissances à un élève
- sens visé :
  - lemmes anglais : education, instruction, teaching, pedagogy, didactics, educational activity
  - glose : the activities of educating or instructing; activities that impart knowledge or skill; "he received no formal education"; "our instruction was carefully programmed"; "good classroom teaching is seldom rewarded"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 575. `4debf94e`

- mot français : « timon » (nom)
- mot anglais : « pole »
- indication jointe à la traduction : Pièce d’attelage
- sens visé :
  - lemmes anglais : Pole
  - glose : a native or inhabitant of Poland
  - hyperonyme : European ; glose : a native or inhabitant of Europe

### 576. `79ab21fd`

- mot français : « feuillage » (nom)
- mot anglais : « foliage »
- indication jointe à la traduction : L’ensemble des feuilles d’un ou de plusieurs arbres. | Représentation plus ou moins fidèles de feuillage, soit en sculpture, soit en ouvrage de tapisserie, etc.
- sens visé :
  - lemmes anglais : leaf, leafage, foliage
  - glose : the main organ of photosynthesis and transpiration in higher plants
  - hyperonyme : plant organ ; glose : a functional and structural unit of a plant or fungus

### 577. `4ded770c`

- mot français : « patron » (nom)
- mot anglais : « owner »
- indication jointe à la traduction : Celui qui dirige une petite entreprise artisanale ou commerciale
- sens visé :
  - lemmes anglais : owner, proprietor
  - glose : (law) someone who owns (is legal possessor of) a business; "he is the owner of a chain of restaurants"
  - hyperonyme : businessman, man of affairs ; glose : a person engaged in commercial or industrial business (especially an owner or executive)

### 578. `fdb80fe0`

- mot français : « chercheuse » (nom)
- mot anglais : « searcher »
- indication jointe à la traduction : Femme qui cherche
- sens visé :
  - lemmes anglais : seeker, searcher, quester
  - glose : someone making a search or inquiry; "they are seekers after truth"
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 579. `f9bedbaa`

- mot français : « congrès » (nom)
- mot anglais : « convention »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : convention, normal, pattern, rule, formula
  - glose : something regarded as a normative example; "the convention of not naming the main character"; "violence is the rule not the exception"; "his formula for impressing visitors"
  - hyperonyme : practice ; glose : knowledge of how something is usually done; "it is not the local practice to wear shorts to dinner"

### 580. `68b38cb4`

- mot français : « castor » (nom)
- mot anglais : « beaver »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : beaver, beaver fur
  - glose : the soft brown fur of the beaver
  - hyperonyme : fur, pelt ; glose : the dressed hairy coat of a mammal

### 581. `5d737de3`

- mot français : « doric » (nom)
- mot anglais : « Doric »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Doric, Doric dialect
  - glose : the dialect of Ancient Greek spoken in Doris
  - hyperonyme : Ancient Greek ; glose : the Greek language prior to the Roman Empire

### 582. `eac9792d`

- mot français : « œuvre » (nom)
- mot anglais : « creation »
- indication jointe à la traduction : Production littéraire, artistique ou intellectuelle
- sens visé :
  - lemmes anglais : Creation
  - glose : (theology) God's act of bringing the universe into existence
  - hyperonyme : (aucun)

### 583. `0cac4868`

- mot français : « coulisse » (nom)
- mot anglais : « groove »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : groove, vallecula
  - glose : (anatomy) any furrow or channel on a bodily structure or part
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 584. `f0c4165b`

- mot français : « sonorisation » (nom)
- mot anglais : « PA »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : protactinium, protoactinium, Pa, atomic number 91
  - glose : a short-lived radioactive metallic element formed from uranium and disintegrating into actinium and then into lead
  - hyperonyme : metallic element, metal ; glose : any of several chemical elements that are usually shiny solids that conduct heat or electricity and can be formed into sheets etc.

### 585. `f01b952e`

- mot français : « crasse » (nom)
- mot anglais : « filth »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dirt, filth, grime, soil, stain, grease, grunge
  - glose : the state of being covered with unclean things
  - hyperonyme : dirtiness, uncleanness ; glose : the state of being unsanitary

### 586. `ef209086`

- mot français : « amorçage » (nom)
- mot anglais : « boot »
- indication jointe à la traduction : En informatique
- sens visé :
  - lemmes anglais : boot
  - glose : British term for the luggage compartment in a car
  - hyperonyme : luggage compartment, automobile trunk, trunk ; glose : compartment in an automobile that carries luggage or shopping or tools; "he put his golf bag in the trunk"

### 587. `181fff04`

- mot français : « crique » (nom)
- mot anglais : « inlet »
- indication jointe à la traduction : Petite baie, partie du rivage qui forme dans les terres un enfoncement où de petits bateaux peuvent se mettre à l’abri.
- sens visé :
  - lemmes anglais : intake, inlet
  - glose : an opening through which fluid is admitted to a tube or container
  - hyperonyme : opening ; glose : a vacant or unobstructed space that is man-made; "they left a small opening for the cat at the bottom of the door"

### 588. `ebd0aa03`

- mot français : « ensorceleur » (nom)
- mot anglais : « enchanter »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : enchanter
  - glose : a sorcerer or magician
  - hyperonyme : sorcerer, magician, wizard, necromancer, thaumaturge, thaumaturgist ; glose : one who practices magic or sorcery

### 589. `1cc418c2`

- mot français : « canon » (nom)
- mot anglais : « round »
- indication jointe à la traduction : polyphonie d’un thème se superposant à lui-même tout en étant décalé dans le temps
- sens visé :
  - lemmes anglais : round
  - glose : (often plural) a series of professional calls (usually in a set order); "the doctor goes on his rounds first thing every morning"; "the postman's rounds"; "we enjoyed our round of the local bars"
  - hyperonyme : call ; glose : a visit in an official or professional capacity; "the pastor's calls on his parishioners"; "the salesman's call on a customer"

### 590. `230c707e`

- mot français : « dentition » (nom)
- mot anglais : « dentition »
- indication jointe à la traduction : formation des dents
- sens visé :
  - lemmes anglais : teething, dentition, odontiasis
  - glose : the eruption through the gums of baby teeth
  - hyperonyme : growth, growing, maturation, development, ontogeny, ontogenesis ; glose : (biology) the process of an individual organism growing organically; a purely biological unfolding of events involved in an organism changing gradually from a simple to a more complex level; "he proposed an indicator of osseous development in children"

### 591. `581617dc`

- mot français : « pétrin » (nom)
- mot anglais : « trouble »
- indication jointe à la traduction : Embarras
- sens visé :
  - lemmes anglais : trouble
  - glose : an event causing distress or pain; "what is the trouble?"; "heart trouble"
  - hyperonyme : happening, occurrence, occurrent, natural event ; glose : an event that happens

### 592. `43f06160`

- mot français : « coquille » (nom)
- mot anglais : « shell »
- indication jointe à la traduction : Enveloppe dure et calcaire
- sens visé :
  - lemmes anglais : shell
  - glose : the material that forms the hard outer covering of many animals
  - hyperonyme : animal material ; glose : material derived from animals

### 593. `bbf41acf`

- mot français : « assertion » (nom)
- mot anglais : « assertion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : assertion, averment, asseveration
  - glose : a declaration that is made emphatically (as if no supporting evidence were necessary)
  - hyperonyme : declaration ; glose : a statement that is emphatic and explicit (spoken or written)

### 594. `966766a2`

- mot français : « épiphanie » (nom)
- mot anglais : « epiphany »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : epiphany
  - glose : a divine manifestation
  - hyperonyme : manifestation ; glose : a clear appearance; "a manifestation of great emotion"

### 595. `27fb811b`

- mot français : « mimétisme » (nom)
- mot anglais : « mimicry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : apery, mimicry
  - glose : the act of mimicking; imitative behavior
  - hyperonyme : impersonation, personation ; glose : imitating the mannerisms of another person

### 596. `3686f2e3`

- mot français : « embarras » (nom)
- mot anglais : « embarrassment »
- indication jointe à la traduction : (Absolument) Manque d’argent, pénurie. | Ce qui embarrasse ou résultat de l’action d’embarrasser. | Gêne, malaise que cause la nécessité d’agir ou de parler, lorsqu’on ne sait que faire ni que dire.
- sens visé :
  - lemmes anglais : overplus, plethora, superfluity, embarrassment
  - glose : extreme excess; "an embarrassment of riches"
  - hyperonyme : excess, excessiveness, inordinateness ; glose : immoderation as a consequence of going beyond sufficient or permitted limits

### 597. `251cfe02`

- mot français : « chambranle » (nom)
- mot anglais : « frame »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : skeleton, skeletal frame, frame, underframe
  - glose : the internal supporting structure that gives an artifact its shape; "the building has a steel skeleton"
  - hyperonyme : supporting structure ; glose : a structure that serves to support something

### 598. `d194e8bd`

- mot français : « objectif » (nom)
- mot anglais : « aim »
- indication jointe à la traduction : But que l’on cherche à atteindre
- sens visé :
  - lemmes anglais : purpose, intent, intention, aim, design
  - glose : an anticipated outcome that is intended or that guides your planned actions; "his intent was to provide a new translation"; "good intentions are not enough"; "it was created with the conscious aim of answering immediate needs"; "he made no secret of his designs"
  - hyperonyme : goal, end ; glose : the state of affairs that a plan is intended to achieve and that (when achieved) terminates behavior intended to achieve it; "the ends justify the means"

### 599. `eb8c83a1`

- mot français : « faucon » (nom)
- mot anglais : « falcon »
- indication jointe à la traduction : Oiseau du genre Falco
- sens visé :
  - lemmes anglais : falcon
  - glose : diurnal birds of prey having long pointed powerful wings adapted for swift flight
  - hyperonyme : hawk ; glose : diurnal bird of prey typically having short rounded wings and a long tail

### 600. `fbe851d1`

- mot français : « interdiction » (nom)
- mot anglais : « ban »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : prohibition, ban, proscription
  - glose : a decree that prohibits something
  - hyperonyme : decree, edict, fiat, order, rescript ; glose : a legally binding command or decision entered on the court record (as if issued by a court or judge); "a friend in New Mexico said that the order caused no trouble out there"

### 601. `3a8760c5`

- mot français : « composition » (nom)
- mot anglais : « composition »
- indication jointe à la traduction : (Linguistique) Juxtaposition de deux mots pour en former un nouveau | (Mathématiques) Opération sur les fonctions | Action de composer quelque chose | Action de composer un ouvrage de l’esprit | Action de mélanger certaines substances, et du résultat de cette action | Devoir que fait un écolier | Ensemble des modifications que s’impose un comédien pour interpréter un personnage | Ouvrage d’un écrivain ou d’un artiste | Préparation faite pour imiter certaines choses | Résultat de cette action de composer
- sens visé :
  - lemmes anglais : composition, composing
  - glose : the spatial property resulting from the arrangement of parts in relation to each other and to the whole; "harmonious composition is essential in a serious work of art"
  - hyperonyme : placement, arrangement ; glose : the spatial property of the way in which something is placed; "the arrangement of the furniture"; "the placement of the chairs"

### 602. `12ee9d83`

- mot français : « malchance » (nom)
- mot anglais : « adversity »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : adversity, hardship, hard knocks
  - glose : a state of misfortune or affliction; "debt-ridden farmers struggling with adversity"; "a life of hardship"
  - hyperonyme : misfortune, bad luck, tough luck, ill luck ; glose : an unfortunate state resulting from unfavorable outcomes

### 603. `98dc909b`

- mot français : « batterie de cuisine » (nom)
- mot anglais : « cookware »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cooking utensil, cookware
  - glose : a kitchen utensil made of material that does not melt easily; used for cooking
  - hyperonyme : kitchen utensil ; glose : a utensil used in preparing food

### 604. `5e30f305`

- mot français : « arche » (nom)
- mot anglais : « ark »
- indication jointe à la traduction : (Navigation) Nef, bateau biblique | Coffre-armoire où se range la Torah. | mollusque bivalve
- sens visé :
  - lemmes anglais : Ark, Ark of the Covenant
  - glose : (Judaism) sacred chest where the ancient Hebrews kept the two tablets containing the Ten Commandments
  - hyperonyme : (aucun)

### 605. `30d97041`

- mot français : « blessure » (nom)
- mot anglais : « injury »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : injury, hurt, harm, trauma
  - glose : any physical damage to the body caused by violence or accident or fracture etc.
  - hyperonyme : ill health, unhealthiness, health problem ; glose : a state in which you are unable to function normally and without pain

### 606. `d575abb5`

- mot français : « paire » (nom)
- mot anglais : « couple »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : couple, mates, match
  - glose : a pair of people who live together; "a married couple from Chicago"
  - hyperonyme : family, family unit ; glose : primary social group; parents and children; "he wanted to have a good job before starting a family"

### 607. `02ca7df0`

- mot français : « EDGE » (nom)
- mot anglais : « EDGE »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : edge
  - glose : a sharp side formed by the intersection of two surfaces of an object; "he rounded the edges of the box"
  - hyperonyme : side ; glose : an extended outer surface of an object; "he turned the box over to examine the bottom side"; "they painted all four sides of the house"

### 608. `a99c107c`

- mot français : « ascenseur » (nom)
- mot anglais : « lift »
- indication jointe à la traduction : Appareil mécanique (1) et
- sens visé :
  - lemmes anglais : aerodynamic lift, lift
  - glose : the component of the aerodynamic forces acting on an airfoil that opposes gravity
  - hyperonyme : aerodynamic force ; glose : forces acting on airfoils in motion relative to the air (or other gaseous fluids)

### 609. `2e1b6685`

- mot français : « stratification » (nom)
- mot anglais : « stratification »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : stratification
  - glose : a layered configuration
  - hyperonyme : shape, form, configuration, contour, conformation ; glose : any spatial attributes (especially as defined by outline); "he could barely make out their shapes"

### 610. `27dbaa1f`

- mot français : « collaborateur » (nom)
- mot anglais : « collaborator »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : collaborator, cooperator, partner, pardner
  - glose : an associate in an activity or endeavor or sphere of common interest; "the musician and the librettist were collaborators"; "sexual partners"
  - hyperonyme : associate ; glose : a person who joins with others in some activity or endeavor; "he had to consult his associate before continuing"

### 611. `f721dc6e`

- mot français : « défaillance » (nom)
- mot anglais : « faint »
- indication jointe à la traduction : Perte momentanée des forces physiques accompagnée souvent d’une perte de connaissance.
- sens visé :
  - lemmes anglais : faint, swoon, syncope, deliquium
  - glose : a spontaneous loss of consciousness caused by insufficient blood to the brain
  - hyperonyme : loss of consciousness ; glose : the occurrence of a loss of the ability to perceive and respond

### 612. `0fdccc9e`

- mot français : « module » (nom)
- mot anglais : « modulus »
- indication jointe à la traduction : Longueur d'un vecteur | Valeur absolue d'un nombre complexe
- sens visé :
  - lemmes anglais : modulus
  - glose : the absolute value of a complex number
  - hyperonyme : absolute value, numerical value ; glose : a real number regardless of its sign

### 613. `eee29b44`

- mot français : « hémisphère est » (nom)
- mot anglais : « Eastern Hemisphere »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : eastern hemisphere, orient
  - glose : the hemisphere that includes Eurasia and Africa and Australia
  - hyperonyme : hemisphere ; glose : half of the terrestrial globe
