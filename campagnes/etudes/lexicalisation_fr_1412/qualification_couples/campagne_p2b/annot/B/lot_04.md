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

### 370. `09f492e4`

- mot français : « girafe » (nom)
- mot anglais : « giraffe »
- indication jointe à la traduction : Animal
- sens visé :
  - lemmes anglais : giraffe, camelopard, Giraffa camelopardalis
  - glose : tallest living quadruped; having a spotted coat and small horns and very long neck and legs; of savannahs of tropical Africa
  - hyperonyme : ruminant ; glose : any of various cud-chewing hoofed mammals having a stomach divided into four (occasionally three) compartments

### 371. `84816ea5`

- mot français : « dépression » (nom)
- mot anglais : « blue devils »
- indication jointe à la traduction : Affaiblissement de l’énergie physique ou morale
- sens visé :
  - lemmes anglais : blues, blue devils, megrims, vapors, vapours
  - glose : a state of depression; "he had a bad case of the blues"
  - hyperonyme : depression ; glose : a mental state characterized by a pessimistic sense of inadequacy and a despondent lack of activity

### 372. `32c08bb2`

- mot français : « tasse » (nom)
- mot anglais : « cup »
- indication jointe à la traduction : Récipient
- sens visé :
  - lemmes anglais : cup
  - glose : a punch served in a pitcher instead of a punch bowl
  - hyperonyme : punch ; glose : an iced mixed drink usually containing alcohol and prepared for multiple servings; normally served in a punch bowl

### 373. `3baff1b3`

- mot français : « aérostat » (nom)
- mot anglais : « lighter-than-air craft »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : lighter-than-air craft
  - glose : aircraft supported by its own buoyancy
  - hyperonyme : aircraft ; glose : a vehicle that can fly

### 374. `84c879ea`

- mot français : « commerçant » (nom)
- mot anglais : « tradesman »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : shopkeeper, tradesman, storekeeper, market keeper
  - glose : a merchant who owns or manages a shop
  - hyperonyme : merchant, merchandiser ; glose : a businessperson engaged in retail trade

### 375. `f3406fed`

- mot français : « hyperpigmentation » (nom)
- mot anglais : « hyperpigmentation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : hyperpigmentation
  - glose : unusual darkening of the skin
  - hyperonyme : physical condition, physiological state, physiological condition ; glose : the condition or state of the body or bodily functions

### 376. `de3b31d3`

- mot français : « adorateur » (nom)
- mot anglais : « worshipper »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : worshiper, worshipper
  - glose : someone who admires too much to recognize faults
  - hyperonyme : admirer, adorer ; glose : someone who admires a young woman; "she had many admirers"

### 377. `e37df141`

- mot français : « sceau » (nom)
- mot anglais : « seal »
- indication jointe à la traduction : Cachet officiel gravé en creux | Empreinte de cire
- sens visé :
  - lemmes anglais : seal
  - glose : any of numerous marine mammals that come on shore to breed; chiefly of cold regions
  - hyperonyme : pinniped mammal, pinniped, pinnatiped ; glose : aquatic carnivorous mammal having a streamlined body specialized for swimming with limbs modified as flippers

### 378. `62baa4f8`

- mot français : « transfert » (nom)
- mot anglais : « transfer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : transfer, transferee
  - glose : someone who transfers or is transferred from one position to another; "the best student was a transfer from LSU"
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 379. `08c3db54`

- mot français : « rutabaga » (nom)
- mot anglais : « swede »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : rutabaga, turnip cabbage, swede, Swedish turnip, rutabaga plant, Brassica napus napobrassica
  - glose : a cruciferous plant with a thick bulbous edible yellow root
  - hyperonyme : turnip plant ; glose : any of several widely cultivated plants having edible roots

### 380. `6aeca89e`

- mot français : « ennui » (nom)
- mot anglais : « lassitude »
- indication jointe à la traduction : Lassitude, langueur temporaire
- sens visé :
  - lemmes anglais : lethargy, lassitude, sluggishness
  - glose : a state of comatose torpor (as found in sleeping sickness)
  - hyperonyme : torpor, torpidity ; glose : a state of motor and mental inactivity with a partial suspension of sensibility; "he fell into a deep torpor"

### 381. `eaf5da88`

- mot français : « enseignement » (nom)
- mot anglais : « teaching »
- indication jointe à la traduction : Action de transmettre des connaissances à un élève
- sens visé :
  - lemmes anglais : education, instruction, teaching, pedagogy, didactics, educational activity
  - glose : the activities of educating or instructing; activities that impart knowledge or skill; "he received no formal education"; "our instruction was carefully programmed"; "good classroom teaching is seldom rewarded"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 382. `75aaafbf`

- mot français : « découpe » (nom)
- mot anglais : « cutting »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cut, cutting
  - glose : the division of a deck of cards before dealing; "he insisted that we give him the last cut before every deal"; "the cutting of the cards soon became a ritual"
  - hyperonyme : division ; glose : the act or process of dividing

### 383. `f6da4aad`

- mot français : « tout » (nom)
- mot anglais : « whole »
- indication jointe à la traduction : Le tout
- sens visé :
  - lemmes anglais : whole, unit
  - glose : an assemblage of parts that is regarded as a single entity; "how big is that part compared to the whole?"; "the team is a unit"
  - hyperonyme : object, physical object ; glose : a tangible and visible entity; an entity that can cast a shadow; "it was full of rackets, balls and other objects"

### 384. `c645bfdf`

- mot français : « directeur » (nom)
- mot anglais : « administrator »
- indication jointe à la traduction : Personne qui dirige un établissement, un service
- sens visé :
  - lemmes anglais : administrator, decision maker
  - glose : someone who administers a business
  - hyperonyme : head, chief, top dog ; glose : a person who is in charge; "the head of the whole operation"

### 385. `15a41fb2`

- mot français : « crawl » (nom)
- mot anglais : « front crawl »
- indication jointe à la traduction : (Natation)
- sens visé :
  - lemmes anglais : crawl, front crawl, Australian crawl
  - glose : a swimming stroke; arms are moved alternately overhead accompanied by a flutter kick
  - hyperonyme : swimming stroke ; glose : a method of moving the arms and legs to push against the water and propel the swimmer forward

### 386. `fb75db62`

- mot français : « local » (nom)
- mot anglais : « premises »
- indication jointe à la traduction : Ensemble regroupant une propriété ou une surface cadastrale. | Lieu, bâtiment à destination de commerce ou d’industrie.
- sens visé :
  - lemmes anglais : premises
  - glose : land and the buildings on it; "bread is baked on the premises"; "the were evicted from the premises"
  - hyperonyme : site, land site ; glose : the piece of land on which something is located (or is to be located); "a good site for the school"

### 387. `4921fa9f`

- mot français : « fond » (nom)
- mot anglais : « head »
- indication jointe à la traduction : (Chaudronnerie) Extrémité d'un réservoir sous pression
- sens visé :
  - lemmes anglais : fountainhead, headspring, head
  - glose : the source of water from which a stream arises; "they tracked him back toward the head of the stream"
  - hyperonyme : beginning, origin, root, rootage, source ; glose : the place where something begins, where it springs into being; "the Italian beginning of the Renaissance"; "Jupiter was the origin of the radiation"; "Pittsburgh is the source of the Ohio River"; "communism's Russian root"

### 388. `a831b1b6`

- mot français : « mallette » (nom)
- mot anglais : « briefcase »
- indication jointe à la traduction : Petite malle.
- sens visé :
  - lemmes anglais : briefcase
  - glose : a case with a handle; for carrying papers or files or books
  - hyperonyme : case ; glose : a portable container for carrying several objects; "the musicians left their instrument cases backstage"

### 389. `376111b4`

- mot français : « spire » (nom)
- mot anglais : « turn »
- indication jointe à la traduction : Un seul tour d'un circuit
- sens visé :
  - lemmes anglais : turn
  - glose : taking a short walk out and back; "we took a turn in the park"
  - hyperonyme : walk ; glose : the act of walking somewhere; "he took a walk after lunch"

### 390. `7e644a25`

- mot français : « bois » (nom)
- mot anglais : « timber »
- indication jointe à la traduction : Substance dure et fibreuse des arbres
- sens visé :
  - lemmes anglais : timber
  - glose : a beam made of wood
  - hyperonyme : beam ; glose : long thick piece of wood or metal or concrete, etc., used in construction

### 391. `374362a2`

- mot français : « Nord-Est » (nom)
- mot anglais : « Northeast »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : northeast, nor'-east, northeastward, NE
  - glose : the compass point midway between north and east; at 45 degrees
  - hyperonyme : compass point, point ; glose : any of 32 horizontal directions indicated on the card of a compass; "he checked the point on his compass"

### 392. `43f5fda0`

- mot français : « maison » (nom)
- mot anglais : « home »
- indication jointe à la traduction : Foyer
- sens visé :
  - lemmes anglais : home, nursing home, rest home
  - glose : an institution where people are cared for; "a home for the elderly"
  - hyperonyme : institution ; glose : an establishment consisting of a building or complex of buildings where an organization for the promotion of some cause is situated

### 393. `ec848752`

- mot français : « fils de pute » (nom)
- mot anglais : « bastard »
- indication jointe à la traduction : Personne méprisable
- sens visé :
  - lemmes anglais : asshole, bastard, cocksucker, dickhead, shit, mother fucker, motherfucker, prick, whoreson, son of a bitch, SOB
  - glose : insulting terms of address for people who are stupid or irritating or ridiculous
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 394. `da6545f2`

- mot français : « indulgence » (nom)
- mot anglais : « mercy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : clemency, mercifulness, mercy
  - glose : leniency and compassion shown toward offenders by a person or agency charged with administering justice; "he threw himself on the mercy of the court"
  - hyperonyme : lenience, leniency ; glose : lightening a penalty or excusing from a chore by judges or parents or teachers

### 395. `0b9d758c`

- mot français : « chapeau melon » (nom)
- mot anglais : « bowler hat »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bowler hat, bowler, derby hat, derby, plug hat
  - glose : a felt hat that is round and hard with a narrow brim
  - hyperonyme : hat, chapeau, lid ; glose : headdress that protects the head from bad weather; has shaped crown and usually a brim

### 396. `6b362f05`

- mot français : « quintette » (nom)
- mot anglais : « quintet »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : quintet, quintette, quintuplet, quintuple
  - glose : a set of five similar things considered as a unit
  - hyperonyme : set ; glose : a group of things of the same kind that belong together and are so used; "a set of books"; "a set of golf clubs"; "a set of teeth"

### 397. `d64098ac`

- mot français : « nid » (nom)
- mot anglais : « nest »
- indication jointe à la traduction : abri d’autre animal | abri d’oiseau | abri, cachette | endroit confortable
- sens visé :
  - lemmes anglais : nest
  - glose : furniture pieces made to fit close together
  - hyperonyme : furniture, piece of furniture, article of furniture ; glose : furnishings that make a room or other area ready for occupancy; "they had too much furniture for the small apartment"; "there was only one piece of furniture in the room"

### 398. `d01d5d31`

- mot français : « éclairement » (nom)
- mot anglais : « illuminance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : illuminance, illumination
  - glose : the luminous flux incident on a unit area
  - hyperonyme : luminosity, brightness, brightness level, luminance, luminousness, light ; glose : the quality of being luminous; emitting or reflecting light; "its luminosity is measured relative to that of our sun"

### 399. `d24efb8c`

- mot français : « bunker » (nom)
- mot anglais : « bunker »
- indication jointe à la traduction : (Golf) Fosse de sable artificielle | (Militaire) casemate
- sens visé :
  - lemmes anglais : bunker, dugout
  - glose : a fortification of earth; mostly or entirely below ground
  - hyperonyme : fortification, munition ; glose : defensive structure consisting of walls or mounds built around a stronghold to strengthen it

### 400. `1379c403`

- mot français : « pilotage » (nom)
- mot anglais : « piloting »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : navigation, pilotage, piloting
  - glose : the guidance of ships or airplanes from place to place
  - hyperonyme : steering, guidance, direction ; glose : the act of setting and holding a course; "a new council was installed under the direction of the king"

### 401. `0abc3784`

- mot français : « prestation » (nom)
- mot anglais : « service »
- indication jointe à la traduction : (En particulier) Service fourni. | Action de prêter, de fournir.
- sens visé :
  - lemmes anglais : Service, Robert William Service
  - glose : Canadian writer (born in England) who wrote about life in the Yukon Territory (1874-1958)
  - hyperonyme : (aucun)

### 402. `1010bd7a`

- mot français : « flibustier » (nom)
- mot anglais : « freebooter »
- indication jointe à la traduction : Membre d’une association de pirates qui, aux XVIIe et XVIIIe siècles, couraient les mers d’Amérique.
- sens visé :
  - lemmes anglais : plunderer, pillager, looter, spoiler, despoiler, raider, freebooter
  - glose : someone who takes spoils or plunder (as in war)
  - hyperonyme : thief, stealer ; glose : a criminal who takes property belonging to someone else with the intention of keeping it or selling it

### 403. `56700dc1`

- mot français : « scandale » (nom)
- mot anglais : « stumbling block »
- indication jointe à la traduction : Ce qui est occasion de tomber dans l’erreur, occasion de chute.
- sens visé :
  - lemmes anglais : stumbling block
  - glose : any obstacle or impediment
  - hyperonyme : obstacle ; glose : an obstruction that stands in the way (and must be removed or surmounted or circumvented)

### 404. `6a0fadf0`

- mot français : « calcédoine » (nom)
- mot anglais : « chalcedony »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : chalcedony, calcedony
  - glose : a milky or greyish translucent to transparent quartz
  - hyperonyme : quartz ; glose : a hard glossy mineral consisting of silicon dioxide in crystal form; present in most rocks (especially sandstone and granite); yellow sand is quartz with iron oxide impurities
  - hyperonyme : transparent gem ; glose : a gemstone having the property of transmitting light without serious diffusion

### 405. `115c7ec2`

- mot français : « pilier » (nom)
- mot anglais : « pillar »
- indication jointe à la traduction : (Architecture) (Maçonnerie) Ouvrage de maçonnerie en forme de grosse colonne ronde, carrée, etc. | (Sens figuré) Soutien
- sens visé :
  - lemmes anglais : column, pillar
  - glose : (architecture) a tall vertical cylindrical structure standing upright and used to support a structure
  - hyperonyme : upright, vertical ; glose : a vertical structural member as a post or stake; "the ball sailed between the uprights"

### 406. `8bdda583`

- mot français : « enquêteur » (nom)
- mot anglais : « investigator »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : detective, investigator, tec, police detective
  - glose : a police officer who investigates crimes
  - hyperonyme : policeman, police officer, officer ; glose : a member of a police force; "it was an accident, officer"

### 407. `7d5c47a1`

- mot français : « fossé » (nom)
- mot anglais : « chasm »
- indication jointe à la traduction : séparation
- sens visé :
  - lemmes anglais : chasm
  - glose : a deep opening in the earth's surface
  - hyperonyme : opening, gap ; glose : an open or empty space in or between things; "there was a small opening between the trees"; "the explosion made a gap in the wall"

### 408. `2a693f8a`

- mot français : « emprisonnement » (nom)
- mot anglais : « imprisonment »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : imprisonment, internment
  - glose : the act of confining someone in a prison (or as if in a prison)
  - hyperonyme : confinement ; glose : the act of restraining of a person's liberty by confining them

### 409. `27293d37`

- mot français : « vitre » (nom)
- mot anglais : « glass »
- indication jointe à la traduction : (Canada) (Indénombrable) Verre, en tant que matière.
- sens visé :
  - lemmes anglais : glass
  - glose : glassware collectively; "She collected old glass"
  - hyperonyme : glassware, glasswork ; glose : an article of tableware made of glass

### 410. `799ec95f`

- mot français : « ogre » (nom)
- mot anglais : « ogre »
- indication jointe à la traduction : Monstre, géant qui passe pour se nourrir de chair humaine
- sens visé :
  - lemmes anglais : monster, fiend, devil, demon, ogre
  - glose : a cruel wicked and inhuman person
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 411. `012bcc42`

- mot français : « interdiction » (nom)
- mot anglais : « proscription »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : prohibition, ban, proscription
  - glose : a decree that prohibits something
  - hyperonyme : decree, edict, fiat, order, rescript ; glose : a legally binding command or decision entered on the court record (as if issued by a court or judge); "a friend in New Mexico said that the order caused no trouble out there"

### 412. `033c3d28`

- mot français : « fléau » (nom)
- mot anglais : « plague »
- indication jointe à la traduction : (Figuré) Toute grande calamité | (Par extension) Être ou chose nuisible, redoutable ; calamité
- sens visé :
  - lemmes anglais : plague
  - glose : any large scale calamity (especially when thought to be sent by God)
  - hyperonyme : calamity, catastrophe, disaster, tragedy, cataclysm ; glose : an event resulting in great loss and misfortune; "the whole city was affected by the irremediable calamity"; "the earthquake was a disaster"

### 413. `bb4f674e`

- mot français : « puissance » (nom)
- mot anglais : « force »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : force
  - glose : (physics) the influence that produces a change in a physical quantity; "force equals mass times acceleration"
  - hyperonyme : physical phenomenon ; glose : a natural phenomenon involving the physical properties of matter and energy

### 414. `ef6b4451`

- mot français : « forme » (nom)
- mot anglais : « form »
- indication jointe à la traduction : Figure extérieure d’un corps, configuration d’une chose | Manière dont une chose est ou peut être faite, présentée, traitée | linguistique, morphologie | linguistique, sémantique
- sens visé :
  - lemmes anglais : form, variant, strain, var.
  - glose : (biology) a group of organisms within a species that differ in trivial ways from similar groups; "a new strain of microorganisms"
  - hyperonyme : taxonomic group, taxonomic category, taxon ; glose : animal or plant group having natural relations

### 415. `86c8aa19`

- mot français : « houille » (nom)
- mot anglais : « hard coal »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : anthracite, anthracite coal, hard coal
  - glose : a hard natural coal that burns slowly and gives intense heat
  - hyperonyme : coal ; glose : fossil fuel consisting of carbonized vegetable matter deposited in the Carboniferous period

### 416. `55f50ccd`

- mot français : « tapage » (nom)
- mot anglais : « uproar »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : tumult, tumultuousness, uproar, garboil
  - glose : a state of commotion and noise and confusion
  - hyperonyme : disturbance, disruption, commotion, flutter, hurly burly, to-do, hoo-ha, hoo-hah, kerfuffle ; glose : a disorderly outburst or tumult; "they were amazed by the furious disturbance they had caused"

### 417. `0d5ad922`

- mot français : « automate » (nom)
- mot anglais : « automaton »
- indication jointe à la traduction : Dispositif électronique destiné à la commande de processus industriel | Machine qui a les ressorts de son mouvement | Personne qui agit comme un robot, comme une machine. | Robot, machine de forme humaine.
- sens visé :
  - lemmes anglais : automaton, zombi, zombie
  - glose : someone who acts or responds in a mechanical or apathetic way; "only an automaton wouldn't have noticed"
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 418. `41217601`

- mot français : « Chien / chien » (nom)
- mot anglais : « dog »
- indication jointe à la traduction : Mammifère carnivore
- sens visé :
  - lemmes anglais : dog
  - glose : informal term for a man; "you lucky dog"
  - hyperonyme : chap, fellow, feller, fella, lad, gent, blighter, cuss, bloke ; glose : a boy or man; "that chap is your host"; "there's a fellow at the door"; "he's a likable cuss"; "he's a good bloke"

### 419. `7fc1515f`

- mot français : « variance » (nom)
- mot anglais : « variance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : variation, variance
  - glose : an activity that varies from a norm or standard; "any variation in his routine was immediately reported"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 420. `74f70c7c`

- mot français : « boléro » (nom)
- mot anglais : « bolero »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bolero
  - glose : music written in the rhythm of the bolero dance
  - hyperonyme : dance music ; glose : music to dance to

### 421. `403ae6a1`

- mot français : « panorama » (nom)
- mot anglais : « panorama »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : view, aspect, prospect, scene, vista, panorama
  - glose : the visual percept of a region; "the most desirable feature of the park are the beautiful views"
  - hyperonyme : visual percept, visual image ; glose : a percept that arises from the eyes; an image in the visual system

### 422. `adcb0519`

- mot français : « voilement » (nom)
- mot anglais : « buckle »
- indication jointe à la traduction : déformation des plaques
- sens visé :
  - lemmes anglais : warp, buckle
  - glose : a shape distorted by twisting or folding
  - hyperonyme : distorted shape, distortion ; glose : a shape resulting from distortion

### 423. `452f43b5`

- mot français : « rock » (nom)
- mot anglais : « rock »
- indication jointe à la traduction : Style de musique
- sens visé :
  - lemmes anglais : Rock, John Rock
  - glose : United States gynecologist and devout Catholic who conducted the first clinical trials of the oral contraceptive pill (1890-1984)
  - hyperonyme : (aucun)

### 424. `b97db7c3`

- mot français : « réservation » (nom)
- mot anglais : « reservation »
- indication jointe à la traduction : Action de réserver une place
- sens visé :
  - lemmes anglais : reservation
  - glose : something reserved in advance (as a hotel accommodation or a seat on a plane etc.)
  - hyperonyme : prearrangement ; glose : something arranged in advance

### 425. `83343aee`

- mot français : « bassine » (nom)
- mot anglais : « tub »
- indication jointe à la traduction : Ce que contient ce récipient. | Sorte de bassin en métal, large et profond
- sens visé :
  - lemmes anglais : tub, vat
  - glose : a large open vessel for holding or storing liquids
  - hyperonyme : vessel ; glose : an object used as a container (especially for liquids)

### 426. `538af398`

- mot français : « camarade » (nom)
- mot anglais : « comrade »
- indication jointe à la traduction : (Politique) Appellation que se donnent entre eux les partisans de certains partis socialistes et communistes.
- sens visé :
  - lemmes anglais : brother, comrade
  - glose : used as a term of address for those male persons engaged in the same movement; "Greetings, comrade!"
  - hyperonyme : friend ; glose : a person you know well and regard with affection and trust; "he was my best friend at the university"

### 427. `6bfbf174`

- mot français : « opposé » (nom)
- mot anglais : « opposite »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : reverse, contrary, opposite
  - glose : a relation of direct opposition; "we thought Sue was older than Bill but just the reverse was true"
  - hyperonyme : opposition, oppositeness ; glose : the relation between opposed entities

### 428. `021e7c1d`

- mot français : « feinte » (nom)
- mot anglais : « feint »
- indication jointe à la traduction : Action de feindre | Terme de sport
- sens visé :
  - lemmes anglais : feint
  - glose : any distracting or deceptive maneuver (as a mock attack)
  - hyperonyme : maneuver, manoeuvre, tactical maneuver, tactical manoeuvre ; glose : a move made to gain a tactical end

### 429. `9ac70782`

- mot français : « inspection » (nom)
- mot anglais : « inspection »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : inspection, review
  - glose : a formal or official examination; "the platoon stood ready for review"; "we had to wait for the inspection before we could use the elevator"
  - hyperonyme : examination, scrutiny ; glose : the act of examining something closely (as for mistakes)

### 430. `95c2de1d`

- mot français : « contretemps » (nom)
- mot anglais : « contretemps »
- indication jointe à la traduction : Accident inopiné qui nuit au succès d’une affaire
- sens visé :
  - lemmes anglais : contretemps
  - glose : an awkward clash; "he tried to smooth over his contretemps with the policeman"
  - hyperonyme : brush, clash, encounter, skirmish ; glose : a minor short-term fight

### 431. `6f812629`

- mot français : « couverture » (nom)
- mot anglais : « blanket »
- indication jointe à la traduction : Grande pièce d’étoffe épaisse
- sens visé :
  - lemmes anglais : blanket, cover
  - glose : bedding that keeps a person warm in bed; "he pulled the covers over his head and went to sleep"
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 432. `315d1ee4`

- mot français : « tâche » (nom)
- mot anglais : « job »
- indication jointe à la traduction : Mission
- sens visé :
  - lemmes anglais : problem, job
  - glose : a state of difficulty that needs to be resolved; "she and her husband are having problems"; "it is always a job to contact him"; "urban problems such as traffic congestion and smog"
  - hyperonyme : difficulty ; glose : a condition or state of affairs almost beyond one's ability to deal with and requiring great effort to bear or overcome; "grappling with financial difficulties"

### 433. `c21e13d4`

- mot français : « abat-jour » (nom)
- mot anglais : « shade »
- indication jointe à la traduction : Cadre ou réflecteur atténuant la lumière d’un éclairage artificiel
- sens visé :
  - lemmes anglais : nuance, nicety, shade, subtlety, refinement
  - glose : a subtle difference in meaning or opinion or attitude; "without understanding the finer nuances you can't enjoy the humor"; "don't argue about shades of meaning"
  - hyperonyme : meaning, significance, signification, import ; glose : the message that is intended or expressed or signified; "what is the meaning of this sentence"; "the significance of a red traffic light"; "the signification of Chinese characters"; "the import of his announcement was ambiguous"

### 434. `feef8675`

- mot français : « nomenclature » (nom)
- mot anglais : « nomenclature »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : terminology, nomenclature, language
  - glose : a system of words used to name things in a particular discipline; "legal terminology"; "biological nomenclature"; "the language of sociology"
  - hyperonyme : word ; glose : a unit of language that native speakers can identify; "words are the blocks from which sentences are made"; "he hardly said ten words all morning"

### 435. `d3f0f296`

- mot français : « émission » (nom)
- mot anglais : « show »
- indication jointe à la traduction : Présentation par la radio ou par la télévision
- sens visé :
  - lemmes anglais : display, show
  - glose : something intended to communicate a particular impression; "made a display of strength"; "a show of impatience"; "a good show of looking interested"
  - hyperonyme : demonstration, demo ; glose : a visual presentation showing how something works; "the lecture was accompanied by dramatic demonstrations"; "the lecturer shot off a pistol as a demonstration of the startle response"

### 436. `e6ae6e20`

- mot français : « Socinien » (nom)
- mot anglais : « Socinian »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Socinian
  - glose : an adherent of the teachings of Socinus; a Christian who rejects the divinity of Christ and the Trinity and original sin; influenced the development of Unitarian theology
  - hyperonyme : disciple, adherent ; glose : someone who believes and helps to spread the doctrine of another

### 437. `d108a432`

- mot français : « wattage » (nom)
- mot anglais : « wattage »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : electrical power, electric power, wattage
  - glose : the product of voltage and current
  - hyperonyme : power ; glose : (physics) the rate of doing work; measured in watts (= joules/second)

### 438. `30ff166a`

- mot français : « sommation » (nom)
- mot anglais : « warning »
- indication jointe à la traduction : Action de sommer, de mettre en demeure.
- sens visé :
  - lemmes anglais : admonition, monition, warning, word of advice
  - glose : cautionary advice about something imminent (especially imminent danger or other unpleasantness); "a letter of admonition about the dangers of immorality"; "the warning was to beware of surprises"; "his final word of advice was not to play with matches"
  - hyperonyme : advice ; glose : a proposal for an appropriate course of action

### 439. `1e110af4`

- mot français : « récréation » (nom)
- mot anglais : « diversion »
- indication jointe à la traduction : Occupation, exercice qui fait diversion au travail et qui sert de délassement.
- sens visé :
  - lemmes anglais : diversion, recreation
  - glose : an activity that diverts or amuses or stimulates; "scuba diving is provided as a diversion for tourists"; "for recreation he wrote poetry and solved crossword puzzles"; "drug abuse is often regarded as a form of recreation"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 440. `da936ba7`

- mot français : « subversive » (nom)
- mot anglais : « subversive »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : revolutionist, revolutionary, subversive, subverter
  - glose : a radical supporter of political or social revolution
  - hyperonyme : radical ; glose : a person who has radical ideas or opinions

### 441. `c32643b9`

- mot français : « artiste » (nom)
- mot anglais : « entertainer »
- indication jointe à la traduction : Personne qui crée de l’art
- sens visé :
  - lemmes anglais : entertainer
  - glose : a person who tries to please or amuse
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 442. `177438fe`

- mot français : « cow-boy » (nom)
- mot anglais : « buckaroo »
- indication jointe à la traduction : Gardien de troupeau de vaches, ce mot étant associé au western
- sens visé :
  - lemmes anglais : vaquero, buckaroo, buckeroo
  - glose : local names for a cowboy (`vaquero' is used especially in southwestern and central Texas and `buckaroo' is used especially in California)
  - hyperonyme : cowboy, cowpuncher, puncher, cowman, cattleman, cowpoke, cowhand, cowherd ; glose : a hired hand who tends cattle and performs other duties on horseback

### 443. `c0c4a0d5`

- mot français : « écart » (nom)
- mot anglais : « departure »
- indication jointe à la traduction : Action de s’éloigner.
- sens visé :
  - lemmes anglais : passing, loss, departure, exit, expiration, going, release
  - glose : euphemistic expressions for death; "thousands mourned his passing"
  - hyperonyme : death, decease, expiry ; glose : the event of dying or departure from life; "her death came as a terrible shock"; "upon your decease the capital will pass to your grandchildren"

### 444. `bb6bb9ad`

- mot français : « fils de pute » (nom)
- mot anglais : « son of a bitch »
- indication jointe à la traduction : Enfant de prostituée | Personne méprisable
- sens visé :
  - lemmes anglais : asshole, bastard, cocksucker, dickhead, shit, mother fucker, motherfucker, prick, whoreson, son of a bitch, SOB
  - glose : insulting terms of address for people who are stupid or irritating or ridiculous
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 445. `2f51acf0`

- mot français : « arrondi » (nom)
- mot anglais : « roundness »
- indication jointe à la traduction : partie arrondie
- sens visé :
  - lemmes anglais : roundness, rotundity
  - glose : the fullness of a tone of voice; "there is a musky roundness to his wordiness"
  - hyperonyme : tone, tone of voice ; glose : the quality of a person's voice; "he began in a conversational tone"; "he spoke in a nervous tone of voice"

### 446. `0020ca9e`

- mot français : « arcane » (nom)
- mot anglais : « arcanum »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : secret, arcanum
  - glose : information known only to a special group; "the secret of Cajun cooking"
  - hyperonyme : information, info ; glose : a message received and understood

### 447. `58ec85cb`

- mot français : « phoque » (nom)
- mot anglais : « seal »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : seal
  - glose : a stamp affixed to a document (as to attest to its authenticity or to seal it); "the warrant bore the sheriff's seal"
  - hyperonyme : stamp, impression ; glose : a symbol that is the result of printing or engraving; "he put his stamp on the envelope"

### 448. `8ab7c9fe`

- mot français : « histoire » (nom)
- mot anglais : « account »
- indication jointe à la traduction : Récit, aventure, conte
- sens visé :
  - lemmes anglais : report, news report, story, account, write up
  - glose : a short account of the news; "the report of his speech"; "the story was on the 11 o'clock news"; "the account of his speech that was given on the evening news made the governor furious"
  - hyperonyme : news ; glose : information reported in a newspaper or news magazine; "the news of my death was greatly exaggerated"

### 449. `dc2b4261`

- mot français : « tâche » (nom)
- mot anglais : « job »
- indication jointe à la traduction : Mission
- sens visé :
  - lemmes anglais : Job, Book of Job
  - glose : a book in the Old Testament containing Job's pleas to God about his afflictions and God's reply
  - hyperonyme : (aucun)

### 450. `b4bab4ae`

- mot français : « Mr. » (nom)
- mot anglais : « Mr. »
- indication jointe à la traduction : Titre d’un anglophone
- sens visé :
  - lemmes anglais : Mister, Mr, Mr.
  - glose : a form of address for a man
  - hyperonyme : title, title of respect, form of address ; glose : an identifying appellation signifying status or function: e.g. `Mr.' or `General'; "the professor didn't like his friends to use his formal title"

### 451. `ca257820`

- mot français : « provocateur » (nom)
- mot anglais : « provocateur »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : agent provocateur, provocateur
  - glose : a secret agent who incites suspected persons to commit illegal acts
  - hyperonyme : secret agent, intelligence officer, intelligence agent, operative ; glose : a person secretly employed in espionage for a government

### 452. `ddeec03f`

- mot français : « ordre » (nom)
- mot anglais : « order »
- indication jointe à la traduction : (Biologie) Taxon | Demande impérative | Nombre de sommets d'un graphe | Relation entre des éléments d’un ensemble | Tranquillité, discipline, subordination aux règles établies
- sens visé :
  - lemmes anglais : Holy Order, Order
  - glose : (usually plural) the status or rank or office of a Christian clergyman in an ecclesiastical hierarchy; "theologians still disagree over whether `bishop' should or should not be a separate Order"
  - hyperonyme : status, position ; glose : the relative position or standing of things or especially persons in a society; "he had the status of a minor"; "the novel attained the status of a classic"; "atheists do not enjoy a favorable position in American life"

### 453. `fc163d35`

- mot français : « fax » (nom)
- mot anglais : « fax »
- indication jointe à la traduction : appareil | document numérisé
- sens visé :
  - lemmes anglais : facsimile, facsimile machine, fax
  - glose : duplicator that transmits the copy by wire or radio
  - hyperonyme : duplicator, copier ; glose : apparatus that makes copies of typed, written or drawn material

### 454. `d33ea7a4`

- mot français : « acharnement » (nom)
- mot anglais : « determination »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : determination
  - glose : deciding or controlling something's outcome or nature; "the determination of grammatical inflections"
  - hyperonyme : decision making, deciding ; glose : the cognitive process of reaching a decision; "a good executive must be good at decision making"

### 455. `cc20bbe8`

- mot français : « casse-pied » (nom)
- mot anglais : « gadfly »
- indication jointe à la traduction : Personne qui ennuie autrui
- sens visé :
  - lemmes anglais : gadfly
  - glose : any of various large flies that annoy livestock
  - hyperonyme : fly ; glose : two-winged insects characterized by active flight

### 456. `8581f12a`

- mot français : « av » (nom)
- mot anglais : « Ab »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : abdominal, abdominal muscle, ab
  - glose : the muscles of the abdomen
  - hyperonyme : skeletal muscle, striated muscle ; glose : a muscle that is connected at either or both ends to a bone and so move parts of the skeleton; a muscle that is characterized by transverse stripes

### 457. `16c83c10`

- mot français : « proportion » (nom)
- mot anglais : « proportion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : symmetry, proportion
  - glose : balance among the parts of something
  - hyperonyme : balance, equilibrium, equipoise, counterbalance ; glose : equality of distribution

### 458. `50407644`

- mot français : « piste » (nom)
- mot anglais : « lead »
- indication jointe à la traduction : Ce qui aide à découvrir
- sens visé :
  - lemmes anglais : lead, lead-in, lede
  - glose : the introductory section of a story; "it was an amusing lead-in to a very serious matter"
  - hyperonyme : section, subdivision ; glose : a self-contained part of a larger composition (written or musical); "he always turns first to the business section"; "the history of this work is discussed in the next section"

### 459. `faf8fb7d`

- mot français : « greffier » (nom)
- mot anglais : « registrar »
- indication jointe à la traduction : Officier public
- sens visé :
  - lemmes anglais : registrar, record-keeper, recorder
  - glose : someone responsible for keeping records
  - hyperonyme : official, functionary ; glose : a worker who holds or is invested with an office

### 460. `590489a2`

- mot français : « manche » (nom)
- mot anglais : « set »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Set, Seth
  - glose : evil Egyptian god with the head of a beast that has high square ears and a long snout; brother and murderer of Osiris
  - hyperonyme : (aucun)

### 461. `b736984d`

- mot français : « emplette » (nom)
- mot anglais : « buy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bargain, buy, steal
  - glose : an advantageous purchase; "she got a bargain at the auction"; "the stock was a real buy at that price"
  - hyperonyme : purchase ; glose : something acquired by purchase

### 462. `e36d08d8`

- mot français : « opprobre » (nom)
- mot anglais : « shame »
- indication jointe à la traduction : Très grande honte publique, déshonneur.
- sens visé :
  - lemmes anglais : shame
  - glose : a painful emotion resulting from an awareness of inadequacy or guilt
  - hyperonyme : feeling ; glose : the experiencing of affective and emotional states; "she had a feeling of euphoria"; "he had terrible feelings of guilt"; "I disliked him and the feeling was mutual"

### 463. `f1cb8903`

- mot français : « processus » (nom)
- mot anglais : « process »
- indication jointe à la traduction : Suite d’actions conduisant à un but défini.
- sens visé :
  - lemmes anglais : process, cognitive process, mental process, operation, cognitive operation
  - glose : (psychology) the performance of some composite cognitive activity; an operation that affects mental contents; "the process of thinking"; "the cognitive operation of remembering"
  - hyperonyme : cognition, knowledge, noesis ; glose : the psychological result of perception and learning and reasoning

### 464. `5800a444`

- mot français : « capteur » (nom)
- mot anglais : « sensor »
- indication jointe à la traduction : Appareil destiné à capter | Capteur électronique | Télédétection spatiale
- sens visé :
  - lemmes anglais : detector, sensor, sensing element
  - glose : any device that receives a signal or stimulus (as heat or pressure or light or motion etc.) and responds to it in a distinctive manner
  - hyperonyme : device ; glose : an instrumentality invented for a particular purpose; "the device is small enough to wear on your wrist"; "a device intended to conserve water"

### 465. `0f869ce9`

- mot français : « décharge » (nom)
- mot anglais : « unloading »
- indication jointe à la traduction : Action de décharger | Moment, endroit où se fait un déchargement
- sens visé :
  - lemmes anglais : unloading
  - glose : the labor of taking a load of something off of or out of a vehicle or ship or container etc.
  - hyperonyme : handling ; glose : manual (or mechanical) carrying or moving or delivering or working with something

### 466. `921269e2`

- mot français : « avènement » (nom)
- mot anglais : « coming »
- indication jointe à la traduction : Venue de Jésus-Christ sur terre.
- sens visé :
  - lemmes anglais : approach, approaching, coming
  - glose : the temporal property of becoming nearer in time; "the approach of winter"
  - hyperonyme : timing ; glose : the time when something happens

### 467. `6284d32d`

- mot français : « moustache » (nom)
- mot anglais : « whiskers »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : beard, face fungus, whiskers
  - glose : the hair growing on the lower part of a man's face
  - hyperonyme : facial hair ; glose : hair on the face (especially on the face of a man)

### 468. `a53ada3f`

- mot français : « remarque » (nom)
- mot anglais : « comment »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : comment, commentary
  - glose : a written explanation or criticism or illustration that is added to a book or other textual material; "he wrote an extended comment on the proposal"
  - hyperonyme : statement ; glose : a message that is stated or declared; a communication (oral or written) setting forth particulars or facts etc; "according to his statement he was in London on that day"

### 469. `69b2ec33`

- mot français : « étudiant » (nom)
- mot anglais : « student »
- indication jointe à la traduction : Personne étudiant à l’université
- sens visé :
  - lemmes anglais : student, pupil, educatee
  - glose : a learner who is enrolled in an educational institution
  - hyperonyme : enrollee ; glose : a person who enrolls in (or is enrolled in) a class or course of study

### 470. `be96a11a`

- mot français : « prémisse » (nom)
- mot anglais : « premise »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : premise, premiss, assumption
  - glose : a statement that is assumed to be true and from which a conclusion can be drawn; "on the assumption that he has been injured we can infer that he will not to play"
  - hyperonyme : postulate, posit ; glose : (logic) a proposition that is accepted as true in order to provide a basis for logical reasoning

### 471. `8cebfe43`

- mot français : « incertitude » (nom)
- mot anglais : « uncertainty »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : uncertainty, uncertainness, precariousness
  - glose : being unsettled or in doubt or dependent on chance; "the uncertainty of the outcome"; "the precariousness of his income"
  - hyperonyme : quality ; glose : an essential and distinguishing attribute of something or someone; "the quality of mercy is not strained"--Shakespeare

### 472. `16dbe024`

- mot français : « fusée » (nom)
- mot anglais : « rocket »
- indication jointe à la traduction : Fusée feux d’artifice | Fusée spatiale
- sens visé :
  - lemmes anglais : rocket, rocket engine
  - glose : a jet engine containing its own propellant and driven by reaction propulsion
  - hyperonyme : jet engine ; glose : a gas turbine produces a stream of hot gas that propels a jet plane by reaction propulsion

### 473. `f6fedeeb`

- mot français : « astronome » (nom)
- mot anglais : « astronomer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : astronomer, uranologist, stargazer
  - glose : a physicist who studies astronomy
  - hyperonyme : physicist ; glose : a scientist trained in physics

### 474. `fc35e6f9`

- mot français : « mars » (nom)
- mot anglais : « March »
- indication jointe à la traduction : Troisième mois
- sens visé :
  - lemmes anglais : march
  - glose : a steady advance; "the march of science"; "the march of time"
  - hyperonyme : progress, progression, procession, advance, advancement, forward motion, onward motion ; glose : the act of moving forward (as toward a goal)

### 475. `85122b37`

- mot français : « révélation » (nom)
- mot anglais : « disclosure »
- indication jointe à la traduction : Action de révéler.
- sens visé :
  - lemmes anglais : disclosure, revelation, revealing
  - glose : the speech act of making something evident
  - hyperonyme : speech act ; glose : the use of language to perform some act

### 476. `9a3a30a8`

- mot français : « cabane » (nom)
- mot anglais : « shed »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : shed
  - glose : an outbuilding with a single story; used for shelter or storage
  - hyperonyme : outbuilding ; glose : a building that is subordinate to and separate from a main building

### 477. `84c3a94d`

- mot français : « sacristie » (nom)
- mot anglais : « sacristy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : vestry, sacristy
  - glose : a room in a church where sacred vessels and vestments are kept or meetings are held
  - hyperonyme : room ; glose : an area within a building enclosed by walls and floor and ceiling; "the rooms were very small but they had a nice view"

### 478. `c620603f`

- mot français : « fils de pute » (nom)
- mot anglais : « motherfucker »
- indication jointe à la traduction : Personne méprisable
- sens visé :
  - lemmes anglais : asshole, bastard, cocksucker, dickhead, shit, mother fucker, motherfucker, prick, whoreson, son of a bitch, SOB
  - glose : insulting terms of address for people who are stupid or irritating or ridiculous
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 479. `df17087a`

- mot français : « creux » (nom)
- mot anglais : « cavity »
- indication jointe à la traduction : Concavité, trou
- sens visé :
  - lemmes anglais : pit, cavity
  - glose : a sizeable hole (usually in the ground); "they dug a pit to bury the body"
  - hyperonyme : hole, hollow ; glose : a depression hollowed out of solid matter

### 480. `39b97cfa`

- mot français : « mégère » (nom)
- mot anglais : « termagant »
- indication jointe à la traduction : Femme méchante
- sens visé :
  - lemmes anglais : shrew, termagant
  - glose : a scolding nagging bad-tempered woman
  - hyperonyme : unpleasant woman, disagreeable woman ; glose : a woman who is an unpleasant person

### 481. `1a30329f`

- mot français : « récréation » (nom)
- mot anglais : « recreation »
- indication jointe à la traduction : Dans les maisons d’éducation, temps accordé aux élèves, pour se délasser, pour se divertir. | Divers ouvrages où l’on tire de la science des sujets de récréation. | Occupation, exercice qui fait diversion au travail et qui sert de délassement.
- sens visé :
  - lemmes anglais : diversion, recreation
  - glose : an activity that diverts or amuses or stimulates; "scuba diving is provided as a diversion for tourists"; "for recreation he wrote poetry and solved crossword puzzles"; "drug abuse is often regarded as a form of recreation"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 482. `f00ed407`

- mot français : « coup de vent » (nom)
- mot anglais : « gale »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gale
  - glose : a strong wind moving 45-90 knots; force 7 to 10 on Beaufort scale
  - hyperonyme : wind, air current, current of air ; glose : air moving (sometimes with considerable force) from an area of high pressure to an area of low pressure; "trees bent under the fierce winds"; "when there is no wind, row"; "the radioactivity was being swept upwards by the air current and out into the atmosphere"

### 483. `c0e63ede`

- mot français : « coup » (nom)
- mot anglais : « gunshot »
- indication jointe à la traduction : Décharge et bruit que font les armes à feu lorsqu’on les tire.
- sens visé :
  - lemmes anglais : gunfire, gunshot
  - glose : the act of shooting a gun; "the gunfire endangered innocent bystanders"; "they retreated in the face of withering enemy fire"
  - hyperonyme : shooting, shot ; glose : the act of firing a projectile; "his shooting was slow but accurate"

### 484. `849b639c`

- mot français : « cinéma » (nom)
- mot anglais : « cinema »
- indication jointe à la traduction : Images animées | Lieu de projection
- sens visé :
  - lemmes anglais : film, cinema, celluloid
  - glose : a medium that disseminates moving pictures; "theater pieces transferred to celluloid"; "this story would be good cinema"; "film coverage of sporting events"
  - hyperonyme : medium ; glose : a means or instrumentality for storing or communicating information

### 485. `12c8a684`

- mot français : « épaule » (nom)
- mot anglais : « shoulder »
- indication jointe à la traduction : haut du bras | symbole de la solidité d’un caractère
- sens visé :
  - lemmes anglais : shoulder
  - glose : the part of a garment that covers or fits over the shoulder; "an ornamental gold braid on the shoulder of his uniform"
  - hyperonyme : cloth covering ; glose : a covering made of cloth

### 486. `20233da0`

- mot français : « Polonais » (nom)
- mot anglais : « Pole »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pole
  - glose : one of two antipodal points where the Earth's axis of rotation intersects the Earth's surface
  - hyperonyme : geographic point, geographical point ; glose : a point on the surface of the Earth

### 487. `b8034f58`

- mot français : « méthode » (nom)
- mot anglais : « technique »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : proficiency, technique
  - glose : skillfulness in the command of fundamentals deriving from practice and familiarity; "practice greatly improves proficiency"
  - hyperonyme : skillfulness ; glose : the state of being cognitively skillful

### 488. `17b4c72c`

- mot français : « distribution » (nom)
- mot anglais : « cast »
- indication jointe à la traduction : troupe d’acteurs
- sens visé :
  - lemmes anglais : cast, cast of characters, dramatis personae
  - glose : the actors in a play
  - hyperonyme : gathering, assemblage ; glose : a group of persons together in one place

### 489. `eb034bd1`

- mot français : « langue » (nom)
- mot anglais : « tongue »
- indication jointe à la traduction : (Anatomie) Organe musculaire charnu et mobile, situé à l’intérieur de la bouche | (Linguistique) Système d’expression orale ou écrite | (Par analogie) Chose qui a une forme longue, étroite et peu épaisse
- sens visé :
  - lemmes anglais : tongue
  - glose : a manner of speaking; "he spoke with a thick tongue"; "she has a glib tongue"
  - hyperonyme : manner of speaking, speech, delivery ; glose : your characteristic style or manner of expressing yourself orally; "his manner of speaking was quite abrupt"; "her speech was barren of southernisms"; "I detected a slight accent in his speech"

### 490. `e546585b`

- mot français : « Alsacien / alsacien » (nom)
- mot anglais : « Alsatian »
- indication jointe à la traduction : Gentilé d’Alsace | Langue régionale, dialecte d’Alsace
- sens visé :
  - lemmes anglais : German shepherd, German shepherd dog, German police dog, alsatian
  - glose : breed of large shepherd dogs used in police work and as a guide for the blind
  - hyperonyme : shepherd dog, sheepdog, sheep dog ; glose : any of various usually long-haired breeds of dog reared to herd and guard sheep

### 491. `4fb79d3d`

- mot français : « physique » (nom)
- mot anglais : « physique »
- indication jointe à la traduction : aspect
- sens visé :
  - lemmes anglais : human body, physical body, material body, soma, build, figure, physique, anatomy, shape, bod, chassis, frame, form, flesh
  - glose : alternative names for the body of a human being; "Leonardo studied the human body"; "he has a strong physique"; "the spirit is willing but the flesh is weak"
  - hyperonyme : body, organic structure, physical structure ; glose : the entire structure of an organism (an animal, plant, or human being); "he felt as if his whole body were on fire"

