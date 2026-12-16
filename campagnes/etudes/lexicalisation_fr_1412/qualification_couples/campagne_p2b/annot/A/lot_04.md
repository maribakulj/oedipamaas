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

## Lot 4 sur 5

Éléments 370 à 491 de la feuille (122 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_04.json`, écrit dans le même dossier que ce lot (JSON : une liste d’objets, un par élément ; recopie les identifiants).

## Éléments (122)

### 370. `8ce55d1c`

- mot français : « vengeance » (nom)
- mot anglais : « vengeance »
- indication jointe à la traduction : Peine causée à l’offenseur pour la satisfaction personnelle de l’offensé
- sens visé :
  - lemmes anglais : vengeance, retribution, payback
  - glose : the act of taking revenge (harming someone in retaliation for something harmful that they have done) especially in the next life; "Vengeance is mine; I will repay, saith the Lord"--Romans 12:19; "For vengeance I would do nothing. This nation is too great to look for mere revenge"--James Garfield; "he swore vengeance on the man who betrayed him"; "the swiftness of divine retribution"
  - hyperonyme : retaliation, revenge ; glose : action taken in return for an injury or offense

### 371. `6bfbf174`

- mot français : « opposé » (nom)
- mot anglais : « opposite »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : reverse, contrary, opposite
  - glose : a relation of direct opposition; "we thought Sue was older than Bill but just the reverse was true"
  - hyperonyme : opposition, oppositeness ; glose : the relation between opposed entities

### 372. `c766ad77`

- mot français : « rade » (nom)
- mot anglais : « dive »
- indication jointe à la traduction : voir bar
- sens visé :
  - lemmes anglais : honkytonk, dive
  - glose : a cheap disreputable nightclub or dance hall
  - hyperonyme : cabaret, nightclub, night club, club, nightspot ; glose : a spot that is open late at night and that provides entertainment (as singers or dancers) as well as dancing and food and drink; "don't expect a good meal at a cabaret"; "the gossip columnist got his information by visiting nightclubs every night"; "he played the drums at a jazz club"

### 373. `e3f310de`

- mot français : « sexe » (nom)
- mot anglais : « sex »
- indication jointe à la traduction : Genre biologique | Rapport sexuel
- sens visé :
  - lemmes anglais : sexual activity, sexual practice, sex, sex activity
  - glose : activities associated with sexual intercourse; "they had sex in the back seat"
  - hyperonyme : bodily process, body process, bodily function, activity ; glose : an organic process that takes place in the body; "respiratory activity"

### 374. `12ee9d83`

- mot français : « malchance » (nom)
- mot anglais : « adversity »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : adversity, hardship, hard knocks
  - glose : a state of misfortune or affliction; "debt-ridden farmers struggling with adversity"; "a life of hardship"
  - hyperonyme : misfortune, bad luck, tough luck, ill luck ; glose : an unfortunate state resulting from unfavorable outcomes

### 375. `0d2e8f01`

- mot français : « vice » (nom)
- mot anglais : « vice »
- indication jointe à la traduction : (Absolument) Disposition habituelle au mal, chez l’humain. En ce sens, il est opposé à la vertu. | (En particulier) Goût du plaisir, libertinage, débauche, recherche du plaisir sexuel. | Disposition à faire un certain mal particulier. | Goût dépravé, pratique contre nature. Goût considéré (cela dépend des lieux et des époques) comme de la perversité.
- sens visé :
  - lemmes anglais : frailty, vice
  - glose : moral weakness
  - hyperonyme : evil, evilness ; glose : the quality of being morally wrong in principle or practice; "attempts to explain the origin of evil in the world"

### 376. `f2797b07`

- mot français : « Angle » (nom)
- mot anglais : « Angle »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : slant, angle
  - glose : a biased way of looking at or presenting something
  - hyperonyme : point of view, viewpoint, stand, standpoint ; glose : a mental position from which things are viewed; "we should consider this problem from the viewpoint of the Russians"; "teaching history gave him a special point of view toward current events"

### 377. `68f99192`

- mot français : « tubercule » (nom)
- mot anglais : « tubercle »
- indication jointe à la traduction : excroissance
- sens visé :
  - lemmes anglais : tubercle
  - glose : a swelling that is the characteristic lesion of tuberculosis
  - hyperonyme : lesion ; glose : any localized abnormal structural change in a bodily part

### 378. `a831b1b6`

- mot français : « mallette » (nom)
- mot anglais : « briefcase »
- indication jointe à la traduction : Petite malle.
- sens visé :
  - lemmes anglais : briefcase
  - glose : a case with a handle; for carrying papers or files or books
  - hyperonyme : case ; glose : a portable container for carrying several objects; "the musicians left their instrument cases backstage"

### 379. `5e43761e`

- mot français : « mouchard » (nom)
- mot anglais : « bug »
- indication jointe à la traduction : Espion, indicateur pour la police
- sens visé :
  - lemmes anglais : microbe, bug, germ
  - glose : a minute life form (especially a disease-causing bacterium); the term is not in technical use
  - hyperonyme : microorganism, micro-organism ; glose : any organism of microscopic size

### 380. `6b362f05`

- mot français : « quintette » (nom)
- mot anglais : « quintet »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : quintet, quintette, quintuplet, quintuple
  - glose : a set of five similar things considered as a unit
  - hyperonyme : set ; glose : a group of things of the same kind that belong together and are so used; "a set of books"; "a set of golf clubs"; "a set of teeth"

### 381. `5d132a7e`

- mot français : « colophane » (nom)
- mot anglais : « rosin »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : resin, rosin
  - glose : any of a class of solid or semisolid viscous substances obtained either as exudations from certain plants or prepared by polymerization of simple molecules
  - hyperonyme : organic compound ; glose : any compound of carbon and another element or a radical

### 382. `e68394d2`

- mot français : « pile » (nom)
- mot anglais : « tails »
- indication jointe à la traduction : Côté d’une pièce de monnaie opposée au côté face
- sens visé :
  - lemmes anglais : dress suit, full dress, tailcoat, tail coat, tails, white tie, white tie and tails
  - glose : formalwear consisting of full evening dress for men
  - hyperonyme : formalwear, eveningwear, evening dress, evening clothes ; glose : attire to wear on formal occasions in the evening

### 383. `d9c68ad7`

- mot français : « nuitée » (nom)
- mot anglais : « night »
- indication jointe à la traduction : Espace d’une nuit, notamment pour le sommeil.
- sens visé :
  - lemmes anglais : Nox, Night
  - glose : Roman goddess of night; daughter of Erebus; counterpart of Greek Nyx
  - hyperonyme : (aucun)

### 384. `d08f766e`

- mot français : « heel » (nom)
- mot anglais : « heel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : heel
  - glose : the bottom of a shoe or boot; the back part of a shoe or boot that touches the ground and provides elevation
  - hyperonyme : bottom, underside, undersurface ; glose : the lower side of anything

### 385. `00e6669b`

- mot français : « teinte » (nom)
- mot anglais : « shade »
- indication jointe à la traduction : (Peinture) Nuance de couleur.
- sens visé :
  - lemmes anglais : tad, shade
  - glose : a slight amount or degree of difference; "a tad too expensive"; "not a tad of difference"; "the new model is a shade better than the old one"
  - hyperonyme : small indefinite quantity, small indefinite amount ; glose : an indefinite quantity that is below average size or magnitude

### 386. `62247687`

- mot français : « limier » (nom)
- mot anglais : « bloodhound »
- indication jointe à la traduction : Chien de chasse
- sens visé :
  - lemmes anglais : bloodhound, sleuthhound
  - glose : a breed of large powerful hound of European origin having very acute smell and used in tracking
  - hyperonyme : hound, hound dog ; glose : any of several breeds of dog used for hunting typically having large drooping ears

### 387. `d01d5d31`

- mot français : « éclairement » (nom)
- mot anglais : « illuminance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : illuminance, illumination
  - glose : the luminous flux incident on a unit area
  - hyperonyme : luminosity, brightness, brightness level, luminance, luminousness, light ; glose : the quality of being luminous; emitting or reflecting light; "its luminosity is measured relative to that of our sun"

### 388. `08736d94`

- mot français : « dysharmonie » (nom)
- mot anglais : « disharmony »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : disharmony, inharmoniousness
  - glose : a lack of harmony
  - hyperonyme : dissonance ; glose : disagreeable sounds

### 389. `dd2c59a9`

- mot français : « pêche » (nom)
- mot anglais : « Fish »
- indication jointe à la traduction : Jeu de cartes
- sens visé :
  - lemmes anglais : fish
  - glose : the flesh of fish used as food; "in Japan most fish is eaten raw"; "after the scare about foot-and-mouth disease a lot of people started eating fish instead of meat"; "they have a chef who specializes in fish"
  - hyperonyme : food, solid food ; glose : any solid substance (as opposed to liquid) that is used as a source of nourishment; "food and drink"

### 390. `b524cc87`

- mot français : « envoi » (nom)
- mot anglais : « package »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : package, bundle, packet, parcel
  - glose : a collection of things wrapped or boxed together
  - hyperonyme : collection, aggregation, accumulation, assemblage ; glose : several things grouped together or considered as a whole

### 391. `69b3aecb`

- mot français : « biche » (nom)
- mot anglais : « doe »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Department of Energy, Energy Department, Energy, DOE
  - glose : the federal department responsible for maintaining a national energy policy of the United States; created in 1977
  - hyperonyme : executive department ; glose : a federal department in the executive branch of the government of the United States

### 392. `92885e35`

- mot français : « junior » (nom)
- mot anglais : « junior »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Junior, Jr, Jnr
  - glose : a son who has the same first name as his father
  - hyperonyme : son, boy ; glose : a male human offspring; "their son became a famous judge"; "his boy is taller than he is"

### 393. `ed2ac11b`

- mot français : « bécasseau maubèche » (nom)
- mot anglais : « knot »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : knot
  - glose : a hard cross-grained round piece of wood in a board where a branch emerged; "the saw buckled when it hit a knot"
  - hyperonyme : wood ; glose : the hard fibrous lignified substance under the bark of trees

### 394. `b842696f`

- mot français : « cercueil » (nom)
- mot anglais : « casket »
- indication jointe à la traduction : Caisse destinée à un défunt
- sens visé :
  - lemmes anglais : casket, jewel casket
  - glose : small and often ornate box for holding jewels or other valuables
  - hyperonyme : box ; glose : a (usually rectangular) container; may have a lid; "he rummaged through a box of spare parts"

### 395. `f01b952e`

- mot français : « crasse » (nom)
- mot anglais : « filth »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dirt, filth, grime, soil, stain, grease, grunge
  - glose : the state of being covered with unclean things
  - hyperonyme : dirtiness, uncleanness ; glose : the state of being unsanitary

### 396. `61df883c`

- mot français : « artifice » (nom)
- mot anglais : « trickery »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : trickery, chicanery, chicane, guile, wile, shenanigan
  - glose : the use of tricks to deceive someone (usually to extract money from them)
  - hyperonyme : deception, deceit, dissembling, dissimulation ; glose : the act of deceiving

### 397. `2f51acf0`

- mot français : « arrondi » (nom)
- mot anglais : « roundness »
- indication jointe à la traduction : partie arrondie
- sens visé :
  - lemmes anglais : roundness, rotundity
  - glose : the fullness of a tone of voice; "there is a musky roundness to his wordiness"
  - hyperonyme : tone, tone of voice ; glose : the quality of a person's voice; "he began in a conversational tone"; "he spoke in a nervous tone of voice"

### 398. `d92fc4a7`

- mot français : « échec » (nom)
- mot anglais : « reversal »
- indication jointe à la traduction : Revers dans une entreprise.
- sens visé :
  - lemmes anglais : about-face, volte-face, reversal, policy change
  - glose : a major change in attitude or principle or point of view; "an about-face on foreign policy"
  - hyperonyme : change ; glose : the action of changing something; "the change of government had no impact on the economy"; "his change on abortion cost him the election"

### 399. `08e15867`

- mot français : « navet » (nom)
- mot anglais : « turkey »
- indication jointe à la traduction : Mauvais film.
- sens visé :
  - lemmes anglais : turkey, Meleagris gallopavo
  - glose : large gallinaceous bird with fan-shaped tail; widely domesticated for food
  - hyperonyme : domestic fowl, fowl, poultry ; glose : a domesticated gallinaceous bird thought to be descended from the red jungle fowl

### 400. `29db51e6`

- mot français : « pie » (nom)
- mot anglais : « loudmouth »
- indication jointe à la traduction : Personne bavarde
- sens visé :
  - lemmes anglais : loudmouth, blusterer
  - glose : a person who causes trouble by speaking indiscreetly
  - hyperonyme : troublemaker, trouble maker, troubler, mischief-maker, bad hat ; glose : someone who deliberately stirs up trouble

### 401. `63df0fb6`

- mot français : « affliction » (nom)
- mot anglais : « sadness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gloominess, lugubriousness, sadness
  - glose : the quality of excessive mournfulness and uncheerfulness
  - hyperonyme : uncheerfulness ; glose : not conducive to cheer or good spirits

### 402. `a18c0a9f`

- mot français : « judo » (nom)
- mot anglais : « judo »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : judo
  - glose : a sport adapted from jujitsu (using principles of not resisting) and similar to wrestling; developed in Japan
  - hyperonyme : sport, athletics ; glose : an active diversion requiring physical exertion and competition
  - hyperonyme : martial art ; glose : any of several Oriental arts of weaponless self-defense; usually practiced as a sport; "he had a black belt in the martial arts"

### 403. `2606192e`

- mot français : « gala » (nom)
- mot anglais : « gala »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gala, gala affair, jamboree, blowout
  - glose : a gay festivity
  - hyperonyme : celebration, festivity ; glose : any joyous diversion

### 404. `cce86fd7`

- mot français : « grâce » (nom)
- mot anglais : « grace »
- indication jointe à la traduction : Aide que Dieu donne aux hommes pour leur salut | Ce qui plait dans les attitudes | Prière que l’on fait après le repas
- sens visé :
  - lemmes anglais : Grace
  - glose : (Greek mythology) one of three sisters who were the givers of beauty and charm; a favorite subject for sculptors
  - hyperonyme : Greek deity ; glose : a deity worshipped by the ancient Greeks

### 405. `9dc21006`

- mot français : « terre » (nom)
- mot anglais : « ground »
- indication jointe à la traduction : Matériau meuble où poussent les végétaux
- sens visé :
  - lemmes anglais : reason, ground
  - glose : a rational motive for a belief or action; "the reason that war was declared"; "the grounds for their declaration"
  - hyperonyme : rational motive ; glose : a motive that can be defended by reasoning or logical argument

### 406. `10c98985`

- mot français : « frère » (nom)
- mot anglais : « brother »
- indication jointe à la traduction : Fils proche | Terme religieux marquant l’appartenance à un ordre
- sens visé :
  - lemmes anglais : Brother
  - glose : (Roman Catholic Church) a title given to a monk and used as form of address; "a Benedictine Brother"
  - hyperonyme : monk, monastic ; glose : a male religious living in a cloister and devoting himself to contemplation and prayer and work

### 407. `c574a6a2`

- mot français : « furcula » (nom)
- mot anglais : « wishbone »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : wishbone, wishing bone
  - glose : the furcula of a domestic fowl
  - hyperonyme : furcula ; glose : a forked bone formed by the fusion of the clavicles of most birds

### 408. `d8b1791c`

- mot français : « objectif » (nom)
- mot anglais : « goal »
- indication jointe à la traduction : But que l’on cherche à atteindre
- sens visé :
  - lemmes anglais : goal, end
  - glose : the state of affairs that a plan is intended to achieve and that (when achieved) terminates behavior intended to achieve it; "the ends justify the means"
  - hyperonyme : content, cognitive content, mental object ; glose : the sum or range of what has been perceived, discovered, or learned

### 409. `1fb3117e`

- mot français : « sol » (nom)
- mot anglais : « G »
- indication jointe à la traduction : Note de musique
- sens visé :
  - lemmes anglais : gram, gramme, gm, g
  - glose : a metric unit of weight equal to one thousandth of a kilogram
  - hyperonyme : metric weight unit, weight unit ; glose : a decimal unit of weight based on the gram

### 410. `daf8a33a`

- mot français : « cybernétique » (nom)
- mot anglais : « cybernetics »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cybernetics
  - glose : (biology) the field of science concerned with processes of communication and control (especially the comparison of these processes in biological and artificial systems)
  - hyperonyme : information science, informatics, information processing, IP ; glose : the sciences concerned with gathering, manipulating, storing, retrieving, and classifying recorded information

### 411. `177438fe`

- mot français : « cow-boy » (nom)
- mot anglais : « buckaroo »
- indication jointe à la traduction : Gardien de troupeau de vaches, ce mot étant associé au western
- sens visé :
  - lemmes anglais : vaquero, buckaroo, buckeroo
  - glose : local names for a cowboy (`vaquero' is used especially in southwestern and central Texas and `buckaroo' is used especially in California)
  - hyperonyme : cowboy, cowpuncher, puncher, cowman, cattleman, cowpoke, cowhand, cowherd ; glose : a hired hand who tends cattle and performs other duties on horseback

### 412. `afb512db`

- mot français : « œuf » (nom)
- mot anglais : « ovum »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : ovum, egg cell
  - glose : the female reproductive cell; the female gamete
  - hyperonyme : gamete ; glose : a mature sexual reproductive cell having a single set of unpaired chromosomes

### 413. `18b7f835`

- mot français : « merde » (nom)
- mot anglais : « garbage »
- indication jointe à la traduction : Chose sans valeur, objet de mauvaise qualité
- sens visé :
  - lemmes anglais : drivel, garbage
  - glose : a worthless message
  - hyperonyme : message, content, subject matter, substance ; glose : what a communication that is about something is about

### 414. `ce6863b8`

- mot français : « moonshine » (nom)
- mot anglais : « moonshine »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : moonlight, moonshine, Moon
  - glose : the light of the Moon; "moonlight is the smuggler's enemy"; "the Moon was bright enough to read by"
  - hyperonyme : light, visible light, visible radiation ; glose : (physics) electromagnetic radiation that can produce a visual sensation; "the light was filtered through a soft glass window"

### 415. `206eb737`

- mot français : « bois » (nom)
- mot anglais : « wood »
- indication jointe à la traduction : Club de golf | Substance dure et fibreuse des arbres
- sens visé :
  - lemmes anglais : Wood, Natalie Wood
  - glose : United States film actress (1938-1981)
  - hyperonyme : (aucun)

### 416. `787d246c`

- mot français : « suite » (nom)
- mot anglais : « sequence »
- indication jointe à la traduction : (Mathématiques) Succession d’éléments indexés par des entiers | Certain nombre de personnes qui ont succédé les unes aux autres.
- sens visé :
  - lemmes anglais : sequence
  - glose : several repetitions of a melodic phrase in different keys
  - hyperonyme : repeat, repetition ; glose : an event that repeats; "the events today were a repeat of yesterday's"

### 417. `8d5568a7`

- mot français : « Polonais » (nom)
- mot anglais : « Pole »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pole
  - glose : one of two divergent or mutually exclusive opinions; "they are at opposite poles"; "they are poles apart"
  - hyperonyme : opinion, sentiment, persuasion, view, thought ; glose : a personal belief or judgment that is not founded on proof or certainty; "my opinion differs from yours"; "I am not of your persuasion"; "what are your thoughts on Haiti?"

### 418. `56700dc1`

- mot français : « scandale » (nom)
- mot anglais : « stumbling block »
- indication jointe à la traduction : Ce qui est occasion de tomber dans l’erreur, occasion de chute.
- sens visé :
  - lemmes anglais : stumbling block
  - glose : any obstacle or impediment
  - hyperonyme : obstacle ; glose : an obstruction that stands in the way (and must be removed or surmounted or circumvented)

### 419. `1a0c37db`

- mot français : « marin » (nom)
- mot anglais : « sailor »
- indication jointe à la traduction : Celui qui est habile dans l’art de la navigation sur mer
- sens visé :
  - lemmes anglais : sailor, crewman
  - glose : any member of a ship's crew
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills

### 420. `538af398`

- mot français : « camarade » (nom)
- mot anglais : « comrade »
- indication jointe à la traduction : (Politique) Appellation que se donnent entre eux les partisans de certains partis socialistes et communistes.
- sens visé :
  - lemmes anglais : brother, comrade
  - glose : used as a term of address for those male persons engaged in the same movement; "Greetings, comrade!"
  - hyperonyme : friend ; glose : a person you know well and regard with affection and trust; "he was my best friend at the university"

### 421. `c0c4a0d5`

- mot français : « écart » (nom)
- mot anglais : « departure »
- indication jointe à la traduction : Action de s’éloigner.
- sens visé :
  - lemmes anglais : passing, loss, departure, exit, expiration, going, release
  - glose : euphemistic expressions for death; "thousands mourned his passing"
  - hyperonyme : death, decease, expiry ; glose : the event of dying or departure from life; "her death came as a terrible shock"; "upon your decease the capital will pass to your grandchildren"

### 422. `16b42516`

- mot français : « main » (nom)
- mot anglais : « hand »
- indication jointe à la traduction : Partie du corps humain située au bout du bras
- sens visé :
  - lemmes anglais : hand
  - glose : a position given by its location to the side of an object; "objections were voiced on every hand"
  - hyperonyme : side ; glose : a place within a region identified relative to a center or reference location; "they always sat on the right side of the church"; "he never left my side"

### 423. `ca5a390c`

- mot français : « déchéance » (nom)
- mot anglais : « deprivation »
- indication jointe à la traduction : (Droit) Perte d’un droit
- sens visé :
  - lemmes anglais : privation, deprivation
  - glose : act of depriving someone of food or money or rights; "nutritional privation"; "deprivation of civil rights"
  - hyperonyme : social control ; glose : control exerted (actively or passively) by group action

### 424. `632cdf30`

- mot français : « patriarcat » (nom)
- mot anglais : « patriarchate »
- indication jointe à la traduction : Dignité de patriarche
- sens visé :
  - lemmes anglais : patriarchy, patriarchate
  - glose : a form of social organization in which a male is the family head and title is traced through the male line
  - hyperonyme : social organization, social organisation, social structure, social system, structure ; glose : the people in a society considered as a system organized by a characteristic pattern of relationships; "the social organization of England and America is very different"; "sociologists have studied the changing structure of the family"

### 425. `a3715da2`

- mot français : « aurige » (nom)
- mot anglais : « charioteer »
- indication jointe à la traduction : (Antiquité) Conducteur de char
- sens visé :
  - lemmes anglais : Auriga, Charioteer
  - glose : a conspicuous constellation in the northern hemisphere; between Great Bear and Orion at edge of Milky Way
  - hyperonyme : (aucun)

### 426. `9ef4bbdf`

- mot français : « jeu » (nom)
- mot anglais : « looseness »
- indication jointe à la traduction : (Mécanique) Espace entre deux pièces provoquant un mouvement non désiré
- sens visé :
  - lemmes anglais : looseness
  - glose : a lack of strict accuracy; laxity of practice; "misunderstandings can often be traced to a looseness of expression"
  - hyperonyme : inaccuracy ; glose : the quality of being inaccurate and having errors

### 427. `bcdfaca7`

- mot français : « nature » (nom)
- mot anglais : « character »
- indication jointe à la traduction : Essence d’un être ou d’une chose avec les attributs physiques ou moraux qui lui sont propres.
- sens visé :
  - lemmes anglais : character, reference, character reference
  - glose : a formal recommendation by a former employer to a potential future employer describing the person's qualifications and dependability; "requests for character references are all too often answered evasively"
  - hyperonyme : recommendation, testimonial, good word ; glose : something that recommends (or expresses commendation of) a person or thing as worthy or desirable

### 428. `3fc6c527`

- mot français : « interdiction » (nom)
- mot anglais : « ban »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Bachelor of Arts in Nursing, BAN
  - glose : a bachelor's degree in nursing
  - hyperonyme : bachelor's degree, baccalaureate ; glose : an academic degree conferred on someone who has successfully completed undergraduate studies

### 429. `0daf9afe`

- mot français : « dentition » (nom)
- mot anglais : « teething »
- indication jointe à la traduction : formation des dents
- sens visé :
  - lemmes anglais : teething, dentition, odontiasis
  - glose : the eruption through the gums of baby teeth
  - hyperonyme : growth, growing, maturation, development, ontogeny, ontogenesis ; glose : (biology) the process of an individual organism growing organically; a purely biological unfolding of events involved in an organism changing gradually from a simple to a more complex level; "he proposed an indicator of osseous development in children"

### 430. `43f5fda0`

- mot français : « maison » (nom)
- mot anglais : « home »
- indication jointe à la traduction : Foyer
- sens visé :
  - lemmes anglais : home, nursing home, rest home
  - glose : an institution where people are cared for; "a home for the elderly"
  - hyperonyme : institution ; glose : an establishment consisting of a building or complex of buildings where an organization for the promotion of some cause is situated

### 431. `aa2cdca1`

- mot français : « quarantaine » (nom)
- mot anglais : « quarantine »
- indication jointe à la traduction : Isolement durant une certaine période
- sens visé :
  - lemmes anglais : quarantine
  - glose : enforced isolation of patients suffering from a contagious disease in order to prevent the spread of disease
  - hyperonyme : isolation ; glose : a state of separation between persons or groups

### 432. `bdb2e70c`

- mot français : « culte » (nom)
- mot anglais : « cult »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cult
  - glose : followers of an exclusive system of religious beliefs and practices
  - hyperonyme : religion, faith, organized religion ; glose : an institution to express belief in a divine power; "he was raised in the Baptist religion"; "a member of his own faith contradicted him"

### 433. `eb034bd1`

- mot français : « langue » (nom)
- mot anglais : « tongue »
- indication jointe à la traduction : (Anatomie) Organe musculaire charnu et mobile, situé à l’intérieur de la bouche | (Linguistique) Système d’expression orale ou écrite | (Par analogie) Chose qui a une forme longue, étroite et peu épaisse
- sens visé :
  - lemmes anglais : tongue
  - glose : a manner of speaking; "he spoke with a thick tongue"; "she has a glib tongue"
  - hyperonyme : manner of speaking, speech, delivery ; glose : your characteristic style or manner of expressing yourself orally; "his manner of speaking was quite abrupt"; "her speech was barren of southernisms"; "I detected a slight accent in his speech"

### 434. `08c3db54`

- mot français : « rutabaga » (nom)
- mot anglais : « swede »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : rutabaga, turnip cabbage, swede, Swedish turnip, rutabaga plant, Brassica napus napobrassica
  - glose : a cruciferous plant with a thick bulbous edible yellow root
  - hyperonyme : turnip plant ; glose : any of several widely cultivated plants having edible roots

### 435. `3e8a2fb7`

- mot français : « zéphyr » (nom)
- mot anglais : « zephyr »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Zephyr
  - glose : (Greek mythology) the Greek god of the west wind
  - hyperonyme : (aucun)

### 436. `7b974a96`

- mot français : « cuneus » (nom)
- mot anglais : « cuneus »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : wedge, wedge shape, cuneus
  - glose : any shape that is triangular in cross section
  - hyperonyme : triangle, trigon, trilateral ; glose : a three-sided polygon

### 437. `439ee54a`

- mot français : « praxis » (nom)
- mot anglais : « praxis »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : practice, praxis
  - glose : translating an idea into action; "a hard theory to put into practice"; "differences between theory and praxis of communism"
  - hyperonyme : implementation, effectuation ; glose : the act of implementing (providing a practical means for accomplishing something); carrying into effect

### 438. `0abc3784`

- mot français : « prestation » (nom)
- mot anglais : « service »
- indication jointe à la traduction : (En particulier) Service fourni. | Action de prêter, de fournir.
- sens visé :
  - lemmes anglais : Service, Robert William Service
  - glose : Canadian writer (born in England) who wrote about life in the Yukon Territory (1874-1958)
  - hyperonyme : (aucun)

### 439. `e49315bd`

- mot français : « henry » (nom)
- mot anglais : « henry »
- indication jointe à la traduction : Unité de mesure d’inductance
- sens visé :
  - lemmes anglais : henry, H
  - glose : a unit of inductance in which an induced electromotive force of one volt is produced when the current is varied at the rate of one ampere per second
  - hyperonyme : inductance unit ; glose : a measure of the property of an electric circuit by which an electromotive force is induced in it

### 440. `68b38cb4`

- mot français : « castor » (nom)
- mot anglais : « beaver »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : beaver, beaver fur
  - glose : the soft brown fur of the beaver
  - hyperonyme : fur, pelt ; glose : the dressed hairy coat of a mammal

### 441. `bc8c34b3`

- mot français : « potager » (nom)
- mot anglais : « garden »
- indication jointe à la traduction : Jardin destiné à la culture des légumes
- sens visé :
  - lemmes anglais : garden
  - glose : a yard or lawn adjoining a house
  - hyperonyme : yard, grounds, curtilage ; glose : the enclosed land around a house or other building; "it was a small house with almost no yard"

### 442. `be43e8b8`

- mot français : « blanc » (nom)
- mot anglais : « space »
- indication jointe à la traduction : Espace vide, sur une feuille de papier
- sens visé :
  - lemmes anglais : space, blank space, place
  - glose : a blank area; "write your name in the space provided"
  - hyperonyme : area, expanse, surface area ; glose : the extent of a 2-dimensional surface enclosed within a boundary; "the area of a rectangle"; "it was about 500 square feet in area"

### 443. `486a52e1`

- mot français : « règlement » (nom)
- mot anglais : « payment »
- indication jointe à la traduction : Action de payer, de régler une facture
- sens visé :
  - lemmes anglais : payment, defrayal, defrayment
  - glose : the act of paying money
  - hyperonyme : commerce, commercialism, mercantilism ; glose : transactions (sales and purchases) having the objective of supplying commodities (goods and services)

### 444. `eb8c83a1`

- mot français : « faucon » (nom)
- mot anglais : « falcon »
- indication jointe à la traduction : Oiseau du genre Falco
- sens visé :
  - lemmes anglais : falcon
  - glose : diurnal birds of prey having long pointed powerful wings adapted for swift flight
  - hyperonyme : hawk ; glose : diurnal bird of prey typically having short rounded wings and a long tail

### 445. `7e59a3ee`

- mot français : « solive » (nom)
- mot anglais : « beam »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : beam, beam of light, light beam, ray, ray of light, shaft, shaft of light, irradiation
  - glose : a column of light (as from a beacon)
  - hyperonyme : light, visible light, visible radiation ; glose : (physics) electromagnetic radiation that can produce a visual sensation; "the light was filtered through a soft glass window"

### 446. `ef209086`

- mot français : « amorçage » (nom)
- mot anglais : « boot »
- indication jointe à la traduction : En informatique
- sens visé :
  - lemmes anglais : boot
  - glose : British term for the luggage compartment in a car
  - hyperonyme : luggage compartment, automobile trunk, trunk ; glose : compartment in an automobile that carries luggage or shopping or tools; "he put his golf bag in the trunk"

### 447. `3d7b6bde`

- mot français : « radiofréquence » (nom)
- mot anglais : « radio frequency »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : radio frequency
  - glose : an electromagnetic wave frequency between audio and infrared
  - hyperonyme : frequency, frequence, oftenness ; glose : the number of occurrences within a given time period; "the frequency of modulation was 40 cycles per second"; "the frequency of his seizures increased as he grew older"

### 448. `d64098ac`

- mot français : « nid » (nom)
- mot anglais : « nest »
- indication jointe à la traduction : abri d’autre animal | abri d’oiseau | abri, cachette | endroit confortable
- sens visé :
  - lemmes anglais : nest
  - glose : furniture pieces made to fit close together
  - hyperonyme : furniture, piece of furniture, article of furniture ; glose : furnishings that make a room or other area ready for occupancy; "they had too much furniture for the small apartment"; "there was only one piece of furniture in the room"

### 449. `91b658f3`

- mot français : « matériel » (nom)
- mot anglais : « hardware »
- indication jointe à la traduction : Ensemble des éléments physiques employés pour le traitement des données, par opposition au logiciel
- sens visé :
  - lemmes anglais : hardware, computer hardware
  - glose : (computer science) the mechanical, magnetic, electronic, and electrical components making up a computer system
  - hyperonyme : component, constituent, element ; glose : an artifact that is one of the individual parts of which a composite entity is made up; especially a part that can be separated from or attached to a system; "spare components for cars"; "a component or constituent element of a system"

### 450. `78500de7`

- mot français : « donnée » (nom)
- mot anglais : « premise »
- indication jointe à la traduction : Point sur lequel on fonde un raisonnement
- sens visé :
  - lemmes anglais : premise, premiss, assumption
  - glose : a statement that is assumed to be true and from which a conclusion can be drawn; "on the assumption that he has been injured we can infer that he will not to play"
  - hyperonyme : postulate, posit ; glose : (logic) a proposition that is accepted as true in order to provide a basis for logical reasoning

### 451. `5e30f305`

- mot français : « arche » (nom)
- mot anglais : « ark »
- indication jointe à la traduction : (Navigation) Nef, bateau biblique | Coffre-armoire où se range la Torah. | mollusque bivalve
- sens visé :
  - lemmes anglais : Ark, Ark of the Covenant
  - glose : (Judaism) sacred chest where the ancient Hebrews kept the two tablets containing the Ten Commandments
  - hyperonyme : (aucun)

### 452. `27293d37`

- mot français : « vitre » (nom)
- mot anglais : « glass »
- indication jointe à la traduction : (Canada) (Indénombrable) Verre, en tant que matière.
- sens visé :
  - lemmes anglais : glass
  - glose : glassware collectively; "She collected old glass"
  - hyperonyme : glassware, glasswork ; glose : an article of tableware made of glass

### 453. `0db693c7`

- mot français : « gemme » (nom)
- mot anglais : « gem »
- indication jointe à la traduction : pierre fine et précieuse
- sens visé :
  - lemmes anglais : jewel, gem, precious stone
  - glose : a precious or semiprecious stone incorporated into a piece of jewelry
  - hyperonyme : jewelry, jewellery ; glose : an adornment (as a bracelet or ring or necklace) made of precious metals and set with gems (or imitation gems)

### 454. `386bd51a`

- mot français : « étrille » (nom)
- mot anglais : « currycomb »
- indication jointe à la traduction : brosse
- sens visé :
  - lemmes anglais : currycomb
  - glose : a square comb with rows of small teeth; used to curry horses
  - hyperonyme : comb ; glose : a flat device with narrow pointed teeth on one edge; disentangles or arranges hair

### 455. `75aaafbf`

- mot français : « découpe » (nom)
- mot anglais : « cutting »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cut, cutting
  - glose : the division of a deck of cards before dealing; "he insisted that we give him the last cut before every deal"; "the cutting of the cards soon became a ritual"
  - hyperonyme : division ; glose : the act or process of dividing

### 456. `eda6efe9`

- mot français : « combinaison » (nom)
- mot anglais : « petticoat »
- indication jointe à la traduction : Sous-vêtement féminin, des épaules aux genoux
- sens visé :
  - lemmes anglais : petticoat, half-slip, underskirt
  - glose : undergarment worn under a skirt
  - hyperonyme : undergarment, unmentionable ; glose : a garment worn under other garments

### 457. `ba2a767e`

- mot français : « carré » (nom)
- mot anglais : « rack »
- indication jointe à la traduction : (Boucherie) Morceau de viande d’agneau ou de porc rassemblant l’ensemble des côtes découvertes, secondes et premières.
- sens visé :
  - lemmes anglais : rack
  - glose : rib section of a forequarter of veal or pork or especially lamb or mutton
  - hyperonyme : cut, cut of meat ; glose : a piece of meat that has been cut from an animal carcass

### 458. `7c47bb72`

- mot français : « sinus » (nom)
- mot anglais : « sine »
- indication jointe à la traduction : Fonction mathématique
- sens visé :
  - lemmes anglais : sine, sin
  - glose : ratio of the length of the side opposite the given angle to the length of the hypotenuse of a right-angled triangle
  - hyperonyme : trigonometric function, circular function ; glose : function of an angle expressed as a ratio of the length of the sides of right-angled triangle containing the angle

### 459. `99403c09`

- mot français : « PAT » (nom)
- mot anglais : « PAT »
- indication jointe à la traduction : protocole
- sens visé :
  - lemmes anglais : pat, rap, tap
  - glose : the sound made by a gentle blow
  - hyperonyme : sound ; glose : the sudden occurrence of an audible event; "the sound awakened them"

### 460. `7fc1515f`

- mot français : « variance » (nom)
- mot anglais : « variance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : variation, variance
  - glose : an activity that varies from a norm or standard; "any variation in his routine was immediately reported"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 461. `fcfc4418`

- mot français : « galilée » (nom)
- mot anglais : « galilee »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Galilee
  - glose : an area of northern Israel; formerly the northern part of Palestine and the ancient kingdom of Israel; the scene of Jesus's ministry
  - hyperonyme : (aucun)

### 462. `56daff7c`

- mot français : « coutume » (nom)
- mot anglais : « mores »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : mores
  - glose : (sociology) the conventions that embody the fundamental values of a group
  - hyperonyme : convention, normal, pattern, rule, formula ; glose : something regarded as a normative example; "the convention of not naming the main character"; "violence is the rule not the exception"; "his formula for impressing visitors"

### 463. `89b76d17`

- mot français : « dixieland » (nom)
- mot anglais : « dixieland »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Confederacy, Confederate States, Confederate States of America, South, Dixie, Dixieland
  - glose : the southern states that seceded from the United States in 1861
  - hyperonyme : (aucun)

### 464. `4921fa9f`

- mot français : « fond » (nom)
- mot anglais : « head »
- indication jointe à la traduction : (Chaudronnerie) Extrémité d'un réservoir sous pression
- sens visé :
  - lemmes anglais : fountainhead, headspring, head
  - glose : the source of water from which a stream arises; "they tracked him back toward the head of the stream"
  - hyperonyme : beginning, origin, root, rootage, source ; glose : the place where something begins, where it springs into being; "the Italian beginning of the Renaissance"; "Jupiter was the origin of the radiation"; "Pittsburgh is the source of the Ohio River"; "communism's Russian root"

### 465. `67dc2ceb`

- mot français : « balançoire à bascule » (nom)
- mot anglais : « seesaw »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : seesaw, teeter, teeter-totter, teetertotter, teeterboard, tilting board, dandle board
  - glose : a plaything consisting of a board balanced on a fulcrum; the board is ridden up and down by children at either end
  - hyperonyme : plaything, toy ; glose : an artifact designed to be played with

### 466. `50093ee6`

- mot français : « géant » (nom)
- mot anglais : « giant »
- indication jointe à la traduction : Créature mythologique | Personne qui excède de beaucoup la stature ordinaire.
- sens visé :
  - lemmes anglais : giant, goliath, behemoth, monster, colossus
  - glose : someone or something that is abnormally large and powerful
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 467. `09e4ee58`

- mot français : « pognon » (nom)
- mot anglais : « dough »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dough
  - glose : a flour mixture stiff enough to knead or roll
  - hyperonyme : concoction, mixture, intermixture ; glose : any foodstuff made by combining different ingredients; "he volunteered to taste her latest concoction"; "he drank a mixture of beer and lemonade"

### 468. `04936885`

- mot français : « entrailles » (nom)
- mot anglais : « womb »
- indication jointe à la traduction : Partie du corps dans laquelle la femme porte l’enfant qu’elle a conçu
- sens visé :
  - lemmes anglais : uterus, womb
  - glose : a hollow muscular organ in the pelvic cavity of females; contains the developing fetus
  - hyperonyme : female internal reproductive organ ; glose : the reproductive organs of a woman

### 469. `70fc82f5`

- mot français : « shoshone » (nom)
- mot anglais : « Shoshone »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Shoshone, Shoshoni
  - glose : a member of the North American Indian people (related to the Aztecs) of the southwestern United States
  - hyperonyme : Indian, American Indian, Red Indian ; glose : a member of the race of people living in America when Europeans arrived

### 470. `d1aeb0df`

- mot français : « logiciel » (nom)
- mot anglais : « software »
- indication jointe à la traduction : (Au singulier) Secteur d’activité concernant la réalisation de programmes informatiques, de logiciels | (Informatique) Ensemble de programmes, procédés et règles d’un système de traitement informatique des données. | (Informatique) Programme informatique.
- sens visé :
  - lemmes anglais : software, software program, computer software, software system, software package, package
  - glose : (computer science) written programs or procedures or rules and associated documentation pertaining to the operation of a computer system and that are stored in read/write memory; "the market for software is expected to expand"
  - hyperonyme : code, computer code ; glose : (computer science) the symbolic arrangement of data or instructions in a computer program or the set of such instructions

### 471. `3991970c`

- mot français : « jaune citron » (nom)
- mot anglais : « lemon yellow »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gamboge, lemon, lemon yellow, maize
  - glose : a strong yellow color
  - hyperonyme : yellow, yellowness ; glose : yellow color or pigment; the chromatic color resembling the hue of sunflowers or ripe lemons

### 472. `35e46f04`

- mot français : « boudoir » (nom)
- mot anglais : « ladyfinger »
- indication jointe à la traduction : Biscuit sec
- sens visé :
  - lemmes anglais : ladyfinger
  - glose : small finger-shaped sponge cake
  - hyperonyme : cookie, cooky, biscuit ; glose : any of various small flat sweet cakes (`biscuit' is the British term)

### 473. `c50517ae`

- mot français : « cri » (nom)
- mot anglais : « scream »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : belly laugh, sidesplitter, howler, thigh-slapper, scream, wow, riot
  - glose : a joke that seems extremely funny
  - hyperonyme : joke, gag, laugh, jest, jape ; glose : a humorous anecdote or remark intended to provoke laughter; "he told a very funny joke"; "he knows a million gags"; "thanks for the laugh"; "he laughed unpleasantly at his own jest"; "even a schoolboy's jape is supposed to have some ascertainable point"

### 474. `3e613099`

- mot français : « basse » (nom)
- mot anglais : « bass »
- indication jointe à la traduction : Guitare basse | Voix propre à chanter la partie de basse
- sens visé :
  - lemmes anglais : bass
  - glose : the member with the lowest range of a family of musical instruments
  - hyperonyme : musical instrument, instrument ; glose : any of various devices or contrivances that can be used to produce musical tones or sounds

### 475. `bc02b868`

- mot français : « enquête » (nom)
- mot anglais : « enquiry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : question, inquiry, enquiry, query, interrogation
  - glose : an instance of questioning; "there was a question about my training"; "we made inquiries of all those who were present"
  - hyperonyme : questioning, inquiring ; glose : a request for information

### 476. `d81c7524`

- mot français : « parcelle » (nom)
- mot anglais : « lot »
- indication jointe à la traduction : portion de terre
- sens visé :
  - lemmes anglais : lot
  - glose : a parcel of land having fixed boundaries; "he bought a lot on the lake"
  - hyperonyme : tract, piece of land, piece of ground, parcel of land, parcel ; glose : an extended area of land

### 477. `f6fedeeb`

- mot français : « astronome » (nom)
- mot anglais : « astronomer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : astronomer, uranologist, stargazer
  - glose : a physicist who studies astronomy
  - hyperonyme : physicist ; glose : a scientist trained in physics

### 478. `6cac5b48`

- mot français : « won » (nom)
- mot anglais : « won »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : North Korean won, won
  - glose : the basic unit of money in North Korea
  - hyperonyme : North Korean monetary unit ; glose : monetary unit in North Korea

### 479. `403ae6a1`

- mot français : « panorama » (nom)
- mot anglais : « panorama »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : view, aspect, prospect, scene, vista, panorama
  - glose : the visual percept of a region; "the most desirable feature of the park are the beautiful views"
  - hyperonyme : visual percept, visual image ; glose : a percept that arises from the eyes; an image in the visual system

### 480. `43f06160`

- mot français : « coquille » (nom)
- mot anglais : « shell »
- indication jointe à la traduction : Enveloppe dure et calcaire
- sens visé :
  - lemmes anglais : shell
  - glose : the material that forms the hard outer covering of many animals
  - hyperonyme : animal material ; glose : material derived from animals

### 481. `0b620175`

- mot français : « octogone » (nom)
- mot anglais : « octagon »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : octagon
  - glose : an eight-sided polygon
  - hyperonyme : polygon, polygonal shape ; glose : a closed plane figure bounded by straight sides

### 482. `ea525fce`

- mot français : « coureur » (nom)
- mot anglais : « runner »
- indication jointe à la traduction : personne qui court
- sens visé :
  - lemmes anglais : runner
  - glose : a long narrow carpet
  - hyperonyme : rug, carpet, carpeting ; glose : floor covering consisting of a piece of thick heavy fabric (usually with nap or pile)

### 483. `90943c8c`

- mot français : « glacière » (nom)
- mot anglais : « cooler »
- indication jointe à la traduction : Récipient portatif
- sens visé :
  - lemmes anglais : cooler, ice chest
  - glose : a refrigerator for cooling liquids
  - hyperonyme : refrigerator, icebox ; glose : white goods in which food can be stored at low temperatures

### 484. `173e6515`

- mot français : « squash » (nom)
- mot anglais : « squash »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : squash, squash racquets, squash rackets
  - glose : a game played in an enclosed court by two or four players who strike the ball with long-handled rackets
  - hyperonyme : court game ; glose : an athletic game played on a court

### 485. `dce9342d`

- mot français : « structure » (nom)
- mot anglais : « structure »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : structure, anatomical structure, complex body part, bodily structure, body structure
  - glose : a particular complex anatomical part of a living thing; "he has good bone structure"
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 486. `92b5f5c9`

- mot français : « colle » (nom)
- mot anglais : « detention »
- indication jointe à la traduction : (Argot scolaire) (Éducation) (Familier) Retenue, punition au collège ou en lycée qui consiste à retenir l'élève après la fin des horaires de cours normaux
- sens visé :
  - lemmes anglais : detention
  - glose : a punishment in which a student must stay at school after others have gone home; "the detention of tardy pupils"
  - hyperonyme : punishment, penalty, penalization, penalisation ; glose : the act of punishing

### 487. `2c1a34ce`

- mot français : « teneur » (nom)
- mot anglais : « tenor »
- indication jointe à la traduction : (Musique) Note sur laquelle on chante un psaume. Voix en valeurs longues considérée comme partie principale au Moyen-Age. | Ce qui est contenu mot à mot dans un écrit, son texte littéral.
- sens visé :
  - lemmes anglais : tenor
  - glose : an adult male with a tenor voice
  - hyperonyme : singer, vocalist, vocalizer, vocaliser ; glose : a person who sings

### 488. `0c07b7c1`

- mot français : « clé de voûte » (nom)
- mot anglais : « keystone »
- indication jointe à la traduction : Claveau situé au milieu d’une voûte | Point central d’une affaire
- sens visé :
  - lemmes anglais : keystone, key, headstone
  - glose : the central building block at the top of an arch or vault
  - hyperonyme : building block ; glose : a block of material used in construction work

### 489. `75b18b92`

- mot français : « argus » (nom)
- mot anglais : « argus »
- indication jointe à la traduction : genre de phasianidé
- sens visé :
  - lemmes anglais : Argus
  - glose : (Greek mythology) a giant with 100 eyes; was guardian of the heifer Io and was slain by Hermes
  - hyperonyme : giant ; glose : an imaginary figure of superhuman size and strength; appears in folklore and fairy tales

### 490. `ed4a5b51`

- mot français : « osselet » (nom)
- mot anglais : « ossicle »
- indication jointe à la traduction : anatomie
- sens visé :
  - lemmes anglais : ossicle, bonelet, ossiculum
  - glose : a small bone; especially one in the middle ear
  - hyperonyme : bone, os ; glose : rigid connective tissue that makes up the skeleton of vertebrates

### 491. `230c707e`

- mot français : « dentition » (nom)
- mot anglais : « dentition »
- indication jointe à la traduction : formation des dents
- sens visé :
  - lemmes anglais : teething, dentition, odontiasis
  - glose : the eruption through the gums of baby teeth
  - hyperonyme : growth, growing, maturation, development, ontogeny, ontogenesis ; glose : (biology) the process of an individual organism growing organically; a purely biological unfolding of events involved in an organism changing gradually from a simple to a more complex level; "he proposed an indicator of osseous development in children"

