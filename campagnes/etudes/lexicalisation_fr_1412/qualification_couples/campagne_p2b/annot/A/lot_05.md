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

### 492. `ca257820`

- mot français : « provocateur » (nom)
- mot anglais : « provocateur »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : agent provocateur, provocateur
  - glose : a secret agent who incites suspected persons to commit illegal acts
  - hyperonyme : secret agent, intelligence officer, intelligence agent, operative ; glose : a person secretly employed in espionage for a government

### 493. `17b4c72c`

- mot français : « distribution » (nom)
- mot anglais : « cast »
- indication jointe à la traduction : troupe d’acteurs
- sens visé :
  - lemmes anglais : cast, cast of characters, dramatis personae
  - glose : the actors in a play
  - hyperonyme : gathering, assemblage ; glose : a group of persons together in one place

### 494. `d33ea7a4`

- mot français : « acharnement » (nom)
- mot anglais : « determination »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : determination
  - glose : deciding or controlling something's outcome or nature; "the determination of grammatical inflections"
  - hyperonyme : decision making, deciding ; glose : the cognitive process of reaching a decision; "a good executive must be good at decision making"

### 495. `bb4f674e`

- mot français : « puissance » (nom)
- mot anglais : « force »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : force
  - glose : (physics) the influence that produces a change in a physical quantity; "force equals mass times acceleration"
  - hyperonyme : physical phenomenon ; glose : a natural phenomenon involving the physical properties of matter and energy

### 496. `4fb79d3d`

- mot français : « physique » (nom)
- mot anglais : « physique »
- indication jointe à la traduction : aspect
- sens visé :
  - lemmes anglais : human body, physical body, material body, soma, build, figure, physique, anatomy, shape, bod, chassis, frame, form, flesh
  - glose : alternative names for the body of a human being; "Leonardo studied the human body"; "he has a strong physique"; "the spirit is willing but the flesh is weak"
  - hyperonyme : body, organic structure, physical structure ; glose : the entire structure of an organism (an animal, plant, or human being); "he felt as if his whole body were on fire"

### 497. `58ec85cb`

- mot français : « phoque » (nom)
- mot anglais : « seal »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : seal
  - glose : a stamp affixed to a document (as to attest to its authenticity or to seal it); "the warrant bore the sheriff's seal"
  - hyperonyme : stamp, impression ; glose : a symbol that is the result of printing or engraving; "he put his stamp on the envelope"

### 498. `31da1329`

- mot français : « semi-voyelle » (nom)
- mot anglais : « semivowel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : semivowel, glide
  - glose : a vowellike sound that serves as a consonant
  - hyperonyme : phone, speech sound, sound ; glose : (phonetics) an individual sound unit of speech without concern as to whether or not it is a phoneme of some language

### 499. `89c6a2c2`

- mot français : « voilement » (nom)
- mot anglais : « warp »
- indication jointe à la traduction : déformation des plaques
- sens visé :
  - lemmes anglais : warp, buckle
  - glose : a shape distorted by twisting or folding
  - hyperonyme : distorted shape, distortion ; glose : a shape resulting from distortion

### 500. `f0c4165b`

- mot français : « sonorisation » (nom)
- mot anglais : « PA »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : protactinium, protoactinium, Pa, atomic number 91
  - glose : a short-lived radioactive metallic element formed from uranium and disintegrating into actinium and then into lead
  - hyperonyme : metallic element, metal ; glose : any of several chemical elements that are usually shiny solids that conduct heat or electricity and can be formed into sheets etc.

### 501. `0f7a47c7`

- mot français : « évidence » (nom)
- mot anglais : « obviousness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : obviousness, noticeability, noticeableness, patency
  - glose : the property of being easy to see and understand
  - hyperonyme : conspicuousness ; glose : high visibility

### 502. `bbb931b4`

- mot français : « friche » (nom)
- mot anglais : « vacant lot »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : vacant lot, building site
  - glose : a lot on which there are no permanent buildings
  - hyperonyme : lot ; glose : a parcel of land having fixed boundaries; "he bought a lot on the lake"

### 503. `7f35731b`

- mot français : « Allemande » (nom)
- mot anglais : « German »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : German
  - glose : a person of German nationality
  - hyperonyme : European ; glose : a native or inhabitant of Europe

### 504. `e025b77f`

- mot français : « balançoire à bascule » (nom)
- mot anglais : « teeter-totter »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : seesaw, teeter, teeter-totter, teetertotter, teeterboard, tilting board, dandle board
  - glose : a plaything consisting of a board balanced on a fulcrum; the board is ridden up and down by children at either end
  - hyperonyme : plaything, toy ; glose : an artifact designed to be played with

### 505. `da936ba7`

- mot français : « subversive » (nom)
- mot anglais : « subversive »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : revolutionist, revolutionary, subversive, subverter
  - glose : a radical supporter of political or social revolution
  - hyperonyme : radical ; glose : a person who has radical ideas or opinions

### 506. `f96cb3cf`

- mot français : « ecclésiastique » (nom)
- mot anglais : « ecclesiastic »
- indication jointe à la traduction : Membre du clergé
- sens visé :
  - lemmes anglais : cleric, churchman, divine, ecclesiastic
  - glose : a clergyman or other person in religious orders
  - hyperonyme : clergyman, reverend, man of the cloth ; glose : a member of the clergy and a spiritual leader of the Christian Church

### 507. `faca2237`

- mot français : « squall » (nom)
- mot anglais : « squall »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : squall
  - glose : sudden violent winds; often accompanied by precipitation
  - hyperonyme : wind, air current, current of air ; glose : air moving (sometimes with considerable force) from an area of high pressure to an area of low pressure; "trees bent under the fierce winds"; "when there is no wind, row"; "the radioactivity was being swept upwards by the air current and out into the atmosphere"

### 508. `04c04e47`

- mot français : « ladino » (nom)
- mot anglais : « Ladino »
- indication jointe à la traduction : Langue
- sens visé :
  - lemmes anglais : mestizo, ladino
  - glose : a person of mixed racial ancestry (especially mixed European and Native American ancestry)
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 509. `ef3b1d4a`

- mot français : « plantation » (nom)
- mot anglais : « plantation »
- indication jointe à la traduction : Établissement agricole
- sens visé :
  - lemmes anglais : Plantation
  - glose : a newly established colony (especially in the colonization of North America); "the practice of sending convicted criminals to serve on the Plantations was common in the 17th century"
  - hyperonyme : colony, settlement ; glose : a body of people who settle far from home but maintain ties with their homeland; inhabitants remain nationals of their home state but are not literally under the home state's system of government; "the American colony in Paris"

### 510. `5f354649`

- mot français : « suçon » (nom)
- mot anglais : « hickey »
- indication jointe à la traduction : marque sur la peau
- sens visé :
  - lemmes anglais : hickey, love bite
  - glose : a temporary red mark on a person's skin resulting from kissing or sucking by their lover
  - hyperonyme : erythema ; glose : abnormal redness of the skin resulting from dilation of blood vessels (as in sunburn or inflammation)

### 511. `ab366711`

- mot français : « glissade » (nom)
- mot anglais : « slip »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : slip, slip of paper
  - glose : a small sheet of paper; "a receipt slip"
  - hyperonyme : sheet, piece of paper, sheet of paper ; glose : paper used for writing or printing

### 512. `af9129ed`

- mot français : « gorge » (nom)
- mot anglais : « gorge »
- indication jointe à la traduction : Passage étroit entre deux montagnes
- sens visé :
  - lemmes anglais : esophagus, oesophagus, gorge, gullet
  - glose : the passage between the pharynx and the stomach
  - hyperonyme : passage, passageway ; glose : a path or channel or duct through or along which something may pass; "the nasal passages"
  - hyperonyme : muscular structure, musculature, muscle system ; glose : the muscular system of an organism

### 513. `12f134f3`

- mot français : « lutte » (nom)
- mot anglais : « struggle »
- indication jointe à la traduction : (Sens figuré) Guerre ; dispute ; controverse ; conflit.
- sens visé :
  - lemmes anglais : conflict, struggle, battle
  - glose : an open clash between two opposing groups (or individuals); "the harder the conflict the more glorious the triumph"--Thomas Paine; "police tried to control the battle between the pro- and anti-abortion mobs"
  - hyperonyme : group action ; glose : action taken by a group of people

### 514. `1d8f6a60`

- mot français : « suçon » (nom)
- mot anglais : « love bite »
- indication jointe à la traduction : marque sur la peau
- sens visé :
  - lemmes anglais : hickey, love bite
  - glose : a temporary red mark on a person's skin resulting from kissing or sucking by their lover
  - hyperonyme : erythema ; glose : abnormal redness of the skin resulting from dilation of blood vessels (as in sunburn or inflammation)

### 515. `387f234a`

- mot français : « gestalt » (nom)
- mot anglais : « gestalt »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gestalt
  - glose : a configuration or pattern of elements so unified as a whole that it cannot be described merely as a sum of its parts
  - hyperonyme : form, shape, pattern ; glose : a perceptual structure; "the composition presents problems for students of musical form"; "a visual pattern must include not only objects but the spaces between them"

### 516. `e3e4995e`

- mot français : « météo » (nom)
- mot anglais : « meteorology »
- indication jointe à la traduction : Conditions météorologiques
- sens visé :
  - lemmes anglais : meteorology
  - glose : the earth science dealing with phenomena of the atmosphere (especially weather)
  - hyperonyme : earth science ; glose : any of the sciences that deal with the earth or its parts

### 517. `55f50ccd`

- mot français : « tapage » (nom)
- mot anglais : « uproar »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : tumult, tumultuousness, uproar, garboil
  - glose : a state of commotion and noise and confusion
  - hyperonyme : disturbance, disruption, commotion, flutter, hurly burly, to-do, hoo-ha, hoo-hah, kerfuffle ; glose : a disorderly outburst or tumult; "they were amazed by the furious disturbance they had caused"

### 518. `045ae037`

- mot français : « défaut » (nom)
- mot anglais : « fault »
- indication jointe à la traduction : (En particulier) Ce qui n’est pas conforme aux règles de l’art | Imperfection morale
- sens visé :
  - lemmes anglais : defect, fault, flaw
  - glose : an imperfection in an object or machine; "a flaw caused the crystal to shatter"; "if there are any defects you should send it back to the manufacturer"
  - hyperonyme : imperfection, imperfectness ; glose : the state or an instance of being imperfect

### 519. `80b316f7`

- mot français : « consolation » (nom)
- mot anglais : « consolation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : consolation, comfort, solace
  - glose : the act of consoling; giving relief in affliction; "his presence was a consolation to her"
  - hyperonyme : relief, succor, succour, ministration ; glose : assistance in time of difficulty; "the contributions provided some relief for the victims"

### 520. `735e5bda`

- mot français : « contusion » (nom)
- mot anglais : « contusion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bruise, contusion
  - glose : an injury that doesn't break the skin but results in some discoloration
  - hyperonyme : injury, hurt, harm, trauma ; glose : any physical damage to the body caused by violence or accident or fracture etc.

### 521. `bbf41acf`

- mot français : « assertion » (nom)
- mot anglais : « assertion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : assertion, averment, asseveration
  - glose : a declaration that is made emphatically (as if no supporting evidence were necessary)
  - hyperonyme : declaration ; glose : a statement that is emphatic and explicit (spoken or written)

### 522. `160fe571`

- mot français : « puits » (nom)
- mot anglais : « well »
- indication jointe à la traduction : Trou dans le sol pour tirer un fluide
- sens visé :
  - lemmes anglais : well
  - glose : a cavity or vessel used to contain liquid
  - hyperonyme : vessel ; glose : an object used as a container (especially for liquids)

### 523. `8f4fcba3`

- mot français : « actualité » (nom)
- mot anglais : « news »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : news program, news show, news
  - glose : a program devoted to current events, often using interviews and commentary; "we watch the 7 o'clock news every night"
  - hyperonyme : broadcast, program, programme ; glose : a radio or television show; "did you see his program last night?"

### 524. `dbce2736`

- mot français : « coupe » (nom)
- mot anglais : « cut »
- indication jointe à la traduction : Action de couper
- sens visé :
  - lemmes anglais : baseball swing, swing, cut
  - glose : in baseball; a batter's attempt to hit a pitched ball; "he took a vicious cut at the ball"
  - hyperonyme : stroke, shot ; glose : (sports) the act of swinging or striking at a ball with a club or racket or bat or cue or hand; "it took two strokes to get out of the bunker"; "a good shot requires good balance and tempo"; "he left me an almost impossible shot"

### 525. `5b616c41`

- mot français : « retenue » (nom)
- mot anglais : « carry »
- indication jointe à la traduction : (Arithmétique) Chiffre, nombre que l’on retient.
- sens visé :
  - lemmes anglais : carry
  - glose : the act of carrying something
  - hyperonyme : transportation, transport, transfer, transferral, conveyance ; glose : the act of moving something from one location to another

### 526. `1cc418c2`

- mot français : « canon » (nom)
- mot anglais : « round »
- indication jointe à la traduction : polyphonie d’un thème se superposant à lui-même tout en étant décalé dans le temps
- sens visé :
  - lemmes anglais : round
  - glose : (often plural) a series of professional calls (usually in a set order); "the doctor goes on his rounds first thing every morning"; "the postman's rounds"; "we enjoyed our round of the local bars"
  - hyperonyme : call ; glose : a visit in an official or professional capacity; "the pastor's calls on his parishioners"; "the salesman's call on a customer"

### 527. `f9bedbaa`

- mot français : « congrès » (nom)
- mot anglais : « convention »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : convention, normal, pattern, rule, formula
  - glose : something regarded as a normative example; "the convention of not naming the main character"; "violence is the rule not the exception"; "his formula for impressing visitors"
  - hyperonyme : practice ; glose : knowledge of how something is usually done; "it is not the local practice to wear shorts to dinner"

### 528. `a62e9d05`

- mot français : « miche » (nom)
- mot anglais : « buns »
- indication jointe à la traduction : Fesse
- sens visé :
  - lemmes anglais : buttocks, nates, arse, butt, backside, bum, buns, can, fundament, hindquarters, hind end, keister, posterior, prat, rear, rear end, rump, stern, seat, tail, tail end, tooshie, tush, bottom, behind, derriere, fanny, ass
  - glose : the fleshy part of the human body that you sit on; "he deserves a good kick in the butt"; "are you going to sit on your fanny and do nothing?"
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 529. `4f0c7983`

- mot français : « conspirateur » (nom)
- mot anglais : « conspirator »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : conspirator, coconspirator, plotter, machinator
  - glose : a member of a conspiracy
  - hyperonyme : criminal, felon, crook, outlaw, malefactor ; glose : someone who has committed a crime or has been legally convicted of a crime

### 530. `5c0405ce`

- mot français : « équivalent » (nom)
- mot anglais : « equivalent »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : equivalent
  - glose : a person or thing equal to another in value or measure or force or effect or significance etc; "send two dollars or the equivalent in stamps"
  - hyperonyme : cognition, knowledge, noesis ; glose : the psychological result of perception and learning and reasoning

### 531. `5d737de3`

- mot français : « doric » (nom)
- mot anglais : « Doric »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Doric, Doric dialect
  - glose : the dialect of Ancient Greek spoken in Doris
  - hyperonyme : Ancient Greek ; glose : the Greek language prior to the Roman Empire

### 532. `495b46bf`

- mot français : « dinghy » (nom)
- mot anglais : « dinghy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dinghy, dory, rowboat
  - glose : a small boat of shallow draft with cross thwarts for seats and rowlocks for oars with which it is propelled
  - hyperonyme : small boat ; glose : a boat that is small

### 533. `7513a85b`

- mot français : « allumeuse » (nom)
- mot anglais : « flirt »
- indication jointe à la traduction : Femme qui cherche à exciter le désir
- sens visé :
  - lemmes anglais : flirt, flirting, flirtation, coquetry, dalliance, toying
  - glose : playful behavior intended to arouse sexual interest
  - hyperonyme : play, frolic, romp, gambol, caper ; glose : gay or light-hearted recreational activity for diversion or amusement; "it was all done in play"; "their frolic in the surf threatened to become ugly"

### 534. `6905dc69`

- mot français : « verge » (nom)
- mot anglais : « birch rod »
- indication jointe à la traduction : brins liés ensemble avec lesquels on fouette ou fustige
- sens visé :
  - lemmes anglais : birch, birch rod
  - glose : a switch consisting of a twig or a bundle of twigs from a birch tree; used to hit people as punishment; "my father never spared the birch"
  - hyperonyme : switch ; glose : a flexible implement used as an instrument of punishment

### 535. `849b639c`

- mot français : « cinéma » (nom)
- mot anglais : « cinema »
- indication jointe à la traduction : Images animées | Lieu de projection
- sens visé :
  - lemmes anglais : film, cinema, celluloid
  - glose : a medium that disseminates moving pictures; "theater pieces transferred to celluloid"; "this story would be good cinema"; "film coverage of sporting events"
  - hyperonyme : medium ; glose : a means or instrumentality for storing or communicating information

### 536. `115c7ec2`

- mot français : « pilier » (nom)
- mot anglais : « pillar »
- indication jointe à la traduction : (Architecture) (Maçonnerie) Ouvrage de maçonnerie en forme de grosse colonne ronde, carrée, etc. | (Sens figuré) Soutien
- sens visé :
  - lemmes anglais : column, pillar
  - glose : (architecture) a tall vertical cylindrical structure standing upright and used to support a structure
  - hyperonyme : upright, vertical ; glose : a vertical structural member as a post or stake; "the ball sailed between the uprights"

### 537. `b5fdb38a`

- mot français : « Épiphanie » (nom)
- mot anglais : « Epiphany »
- indication jointe à la traduction : Fête religieuse
- sens visé :
  - lemmes anglais : epiphany
  - glose : a divine manifestation
  - hyperonyme : manifestation ; glose : a clear appearance; "a manifestation of great emotion"

### 538. `435533fe`

- mot français : « curate » (nom)
- mot anglais : « curate »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : curate, minister of religion, minister, parson, pastor, rector
  - glose : a person authorized to conduct religious worship; "clergymen are usually called ministers in Protestant churches"
  - hyperonyme : clergyman, reverend, man of the cloth ; glose : a member of the clergy and a spiritual leader of the Christian Church

### 539. `07c251fe`

- mot français : « calotte » (nom)
- mot anglais : « cap »
- indication jointe à la traduction : chose qui a quelque rapport de forme ou de destination avec une calotte.
- sens visé :
  - lemmes anglais : cap, pileus
  - glose : a fruiting structure resembling an umbrella or a cone that forms the top of a stalked fleshy fungus such as a mushroom
  - hyperonyme : plant part, plant structure ; glose : any part of a plant or fungus

### 540. `6a2cdb41`

- mot français : « sexe » (nom)
- mot anglais : « sex »
- indication jointe à la traduction : Genre biologique | Rapport sexuel
- sens visé :
  - lemmes anglais : sex
  - glose : either of the two categories (male or female) into which most organisms are divided; "the war between the sexes"
  - hyperonyme : class, category, family ; glose : a collection of things sharing a common attribute; "there are two classes of detergents"

### 541. `1b3aca59`

- mot français : « faisceau » (nom)
- mot anglais : « bundle »
- indication jointe à la traduction : Anatomie : groupe de muscles, de nerfs… | Assemblage | Magnétisme, assemblage d’aimants | Mathématiques | Télécommunications, câble ou fibre multiple
- sens visé :
  - lemmes anglais : package, bundle, packet, parcel
  - glose : a collection of things wrapped or boxed together
  - hyperonyme : collection, aggregation, accumulation, assemblage ; glose : several things grouped together or considered as a whole

### 542. `eee29b44`

- mot français : « hémisphère est » (nom)
- mot anglais : « Eastern Hemisphere »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : eastern hemisphere, orient
  - glose : the hemisphere that includes Eurasia and Africa and Australia
  - hyperonyme : hemisphere ; glose : half of the terrestrial globe

### 543. `30eaad9f`

- mot français : « artifice » (nom)
- mot anglais : « wile »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : trickery, chicanery, chicane, guile, wile, shenanigan
  - glose : the use of tricks to deceive someone (usually to extract money from them)
  - hyperonyme : deception, deceit, dissembling, dissimulation ; glose : the act of deceiving

### 544. `4f6142d4`

- mot français : « geste » (nom)
- mot anglais : « deed »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : deed, deed of conveyance, title
  - glose : a legal document signed and sealed and delivered to effect a transfer of property and to show the legal right to possess it; "he signed the deed"; "he kept the title to his car in the glove compartment"
  - hyperonyme : legal document, legal instrument, official document, instrument ; glose : (law) a document that states some contractual relationship or grants some right

### 545. `966766a2`

- mot français : « épiphanie » (nom)
- mot anglais : « epiphany »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : epiphany
  - glose : a divine manifestation
  - hyperonyme : manifestation ; glose : a clear appearance; "a manifestation of great emotion"

### 546. `7f298492`

- mot français : « chinois » (nom)
- mot anglais : « strainer »
- indication jointe à la traduction : Passoire
- sens visé :
  - lemmes anglais : strainer
  - glose : a filter to retain larger pieces while smaller pieces and liquids pass through
  - hyperonyme : filter ; glose : device that removes something from whatever passes through it

### 547. `9c86bd2f`

- mot français : « tentative » (nom)
- mot anglais : « attempt »
- indication jointe à la traduction : action par laquelle on tente
- sens visé :
  - lemmes anglais : attempt, effort, endeavor, endeavour, try
  - glose : earnest and conscientious activity intended to do or accomplish something; "made an effort to cover all the reading material"; "wished him luck in his endeavor"; "she gave it a good try"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 548. `462fcbb1`

- mot français : « épistolier » (nom)
- mot anglais : « correspondent »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : correspondent, letter writer
  - glose : someone who communicates by means of letters
  - hyperonyme : communicator ; glose : a person who communicates with others

### 549. `6a80b297`

- mot français : « délit » (nom)
- mot anglais : « misdemeanor »
- indication jointe à la traduction : Infraction pénale moyenne.
- sens visé :
  - lemmes anglais : misdemeanor, misdemeanour, infraction, violation, infringement
  - glose : a crime less serious than a felony
  - hyperonyme : crime, offense, criminal offense, criminal offence, offence, law-breaking ; glose : (criminal law) an act punishable by law; usually considered an evil act; "a long record of crimes"

### 550. `867608a7`

- mot français : « axe » (nom)
- mot anglais : « axis »
- indication jointe à la traduction : Pièce de fer ou de bois qui passe par le centre d’un corps et qui sert à faire tourner ce corps sur lui-même
- sens visé :
  - lemmes anglais : axis
  - glose : a straight line through a body or figure that satisfies certain conditions
  - hyperonyme : line ; glose : a spatial location defined by a real or imaginary unidimensional extent

### 551. `021e7c1d`

- mot français : « feinte » (nom)
- mot anglais : « feint »
- indication jointe à la traduction : Action de feindre | Terme de sport
- sens visé :
  - lemmes anglais : feint
  - glose : any distracting or deceptive maneuver (as a mock attack)
  - hyperonyme : maneuver, manoeuvre, tactical maneuver, tactical manoeuvre ; glose : a move made to gain a tactical end

### 552. `30e538ad`

- mot français : « motif » (nom)
- mot anglais : « reason »
- indication jointe à la traduction : Justification d’un acte
- sens visé :
  - lemmes anglais : cause, reason, grounds
  - glose : a justification for something existing or happening; "he had no cause to complain"; "they had good reason to rejoice"
  - hyperonyme : justification ; glose : a statement in explanation of some action or belief

### 553. `e2a1b9db`

- mot français : « cuvelage » (nom)
- mot anglais : « casing »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : casing
  - glose : the outermost covering of a pneumatic tire
  - hyperonyme : covering ; glose : an artifact that covers something else (usually to protect or shelter or conceal it)

### 554. `9774531e`

- mot français : « malaise » (nom)
- mot anglais : « malaise »
- indication jointe à la traduction : (Figuré) Sorte d’inquiétude ou de gêne résultant de causes obscures. | Trouble plus ou moins léger de la santé, qui ne peut guère se localiser avec précision.
- sens visé :
  - lemmes anglais : malaise, unease, uneasiness
  - glose : physical discomfort (as mild sickness or depression)
  - hyperonyme : discomfort, uncomfortableness ; glose : the state of being tense and feeling pain

### 555. `da5b494d`

- mot français : « impératoire » (nom)
- mot anglais : « masterwort »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : astrantia, masterwort
  - glose : any plant of the genus Astrantia
  - hyperonyme : herb, herbaceous plant ; glose : a plant lacking a permanent woody stem; many are flowering garden plants or potherbs; some having medicinal properties; some are pests

### 556. `7aea5b73`

- mot français : « semestre » (nom)
- mot anglais : « term »
- indication jointe à la traduction : (Université) Partie de l’année universitaire
- sens visé :
  - lemmes anglais : term
  - glose : a limited period of time; "a prison term"; "he left school before the end of term"
  - hyperonyme : time period, period of time, period ; glose : an amount of time; "a time period of 30 years"; "hastened the period of time of his recovery"; "Picasso's blue period"

### 557. `bdbc75c7`

- mot français : « réverbère » (nom)
- mot anglais : « streetlight »
- indication jointe à la traduction : Lanterne contenant une lampe munie d’un ou de plusieurs réflecteurs
- sens visé :
  - lemmes anglais : streetlight, street lamp
  - glose : a lamp supported on a lamppost; for illuminating a street
  - hyperonyme : lamp ; glose : an artificial source of visible illumination

### 558. `3ae60b9a`

- mot français : « femme au foyer » (nom)
- mot anglais : « housewife »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : housewife, homemaker, lady of the house, woman of the house
  - glose : a wife who manages a household while her husband earns the family income
  - hyperonyme : wife, married woman ; glose : a married woman; a man's partner in marriage

### 559. `ccd8bd2c`

- mot français : « slick » (nom)
- mot anglais : « slick »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : slickness, slick, slipperiness, slip
  - glose : a slippery smoothness; "he could feel the slickness of the tiller"
  - hyperonyme : smoothness ; glose : a texture without roughness; smooth to the touch; "admiring the slim smoothness of her thighs"; "some artists prefer the smoothness of a board"

### 560. `e546585b`

- mot français : « Alsacien / alsacien » (nom)
- mot anglais : « Alsatian »
- indication jointe à la traduction : Gentilé d’Alsace | Langue régionale, dialecte d’Alsace
- sens visé :
  - lemmes anglais : German shepherd, German shepherd dog, German police dog, alsatian
  - glose : breed of large shepherd dogs used in police work and as a guide for the blind
  - hyperonyme : shepherd dog, sheepdog, sheep dog ; glose : any of various usually long-haired breeds of dog reared to herd and guard sheep

### 561. `8581f12a`

- mot français : « av » (nom)
- mot anglais : « Ab »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : abdominal, abdominal muscle, ab
  - glose : the muscles of the abdomen
  - hyperonyme : skeletal muscle, striated muscle ; glose : a muscle that is connected at either or both ends to a bone and so move parts of the skeleton; a muscle that is characterized by transverse stripes

### 562. `15a41fb2`

- mot français : « crawl » (nom)
- mot anglais : « front crawl »
- indication jointe à la traduction : (Natation)
- sens visé :
  - lemmes anglais : crawl, front crawl, Australian crawl
  - glose : a swimming stroke; arms are moved alternately overhead accompanied by a flutter kick
  - hyperonyme : swimming stroke ; glose : a method of moving the arms and legs to push against the water and propel the swimmer forward

### 563. `eae4ced5`

- mot français : « vulcain » (nom)
- mot anglais : « red admiral »
- indication jointe à la traduction : Papillon
- sens visé :
  - lemmes anglais : red admiral, Vanessa atalanta
  - glose : of temperate Europe and Asia; having black wings with red and white markings
  - hyperonyme : nymphalid, nymphalid butterfly, brush-footed butterfly, four-footed butterfly ; glose : medium to large butterflies found worldwide typically having brightly colored wings and much-reduced nonfunctional forelegs carried folded on the breast

### 564. `feef8675`

- mot français : « nomenclature » (nom)
- mot anglais : « nomenclature »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : terminology, nomenclature, language
  - glose : a system of words used to name things in a particular discipline; "legal terminology"; "biological nomenclature"; "the language of sociology"
  - hyperonyme : word ; glose : a unit of language that native speakers can identify; "words are the blocks from which sentences are made"; "he hardly said ten words all morning"

### 565. `fb37c957`

- mot français : « mariage mixte » (nom)
- mot anglais : « mixed marriage »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : mixed marriage
  - glose : marriage of two people from different races or different religions or different cultures; "the families of both partners in a mixed marriage often disapprove"
  - hyperonyme : marriage, married couple, man and wife ; glose : two people who are married to each other; "his second marriage was happier than the first"; "a married couple without love"

### 566. `54e873c5`

- mot français : « défaut » (nom)
- mot anglais : « flaw »
- indication jointe à la traduction : (Arts) Parties faibles ou défectueuses | Imperfection morale | Imperfection physique
- sens visé :
  - lemmes anglais : flaw
  - glose : defect or weakness in a person's character; "he had his flaws, but he was great nonetheless"
  - hyperonyme : failing, weakness ; glose : a flaw or weak point; "he was quick to point out his wife's failings"

### 567. `594db8c6`

- mot français : « gros bonnet » (nom)
- mot anglais : « big cheese »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : big shot, big gun, big wheel, big cheese, big deal, big enchilada, big fish, head honcho
  - glose : an important influential person; "he thinks he's a big shot"; "she's a big deal in local politics"; "the Qaeda commander is a very big fish"
  - hyperonyme : important person, influential person, personage ; glose : a person whose actions and opinions strongly influence the course of events

### 568. `fb476b49`

- mot français : « valet » (nom)
- mot anglais : « knave »
- indication jointe à la traduction : Carte
- sens visé :
  - lemmes anglais : jack, knave
  - glose : one of four face cards in a deck bearing a picture of a young prince
  - hyperonyme : face card, picture card, court card ; glose : one of the twelve cards in a deck bearing a picture of a face

### 569. `86c8aa19`

- mot français : « houille » (nom)
- mot anglais : « hard coal »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : anthracite, anthracite coal, hard coal
  - glose : a hard natural coal that burns slowly and gives intense heat
  - hyperonyme : coal ; glose : fossil fuel consisting of carbonized vegetable matter deposited in the Carboniferous period

### 570. `e998bbc3`

- mot français : « rutabaga » (nom)
- mot anglais : « Swedish turnip »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : rutabaga, turnip cabbage, swede, Swedish turnip, rutabaga plant, Brassica napus napobrassica
  - glose : a cruciferous plant with a thick bulbous edible yellow root
  - hyperonyme : turnip plant ; glose : any of several widely cultivated plants having edible roots

### 571. `30c6ec92`

- mot français : « bide » (nom)
- mot anglais : « belly »
- indication jointe à la traduction : Gros ventre : voyez bedaine
- sens visé :
  - lemmes anglais : belly
  - glose : the underpart of the body of certain vertebrates such as snakes or fish
  - hyperonyme : underpart ; glose : a part lying on the lower side or underneath an animal's body; "the warbler has a white throat and underparts"; "a woodland mouse with white underparts"

### 572. `c65e2670`

- mot français : « Polonais » (nom)
- mot anglais : « Pole »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : perch, rod, pole
  - glose : a linear measure of 16.5 feet
  - hyperonyme : linear unit, linear measure ; glose : a unit of measurement of length

### 573. `fb8f5f22`

- mot français : « céréale » (nom)
- mot anglais : « cereal »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : grain, food grain, cereal
  - glose : foodstuff prepared from the starchy grains of cereal grasses
  - hyperonyme : foodstuff, food product ; glose : a substance that can be used or prepared for use as food

### 574. `54d21178`

- mot français : « égout » (nom)
- mot anglais : « sewer »
- indication jointe à la traduction : Conduit par où s’écoulent les eaux et les immondices d’une ville.
- sens visé :
  - lemmes anglais : sewer
  - glose : someone who sews; "a sewer of fine gowns"
  - hyperonyme : needleworker ; glose : someone who does work (as sewing or embroidery) with a needle

### 575. `04a81c98`

- mot français : « verre » (nom)
- mot anglais : « glass »
- indication jointe à la traduction : Matière | Récipient pour boisson
- sens visé :
  - lemmes anglais : field glass, glass, spyglass
  - glose : a small refracting telescope
  - hyperonyme : refracting telescope ; glose : optical telescope that has a large convex lens that produces an image that is viewed through the eyepiece

### 576. `beb1a7eb`

- mot français : « plat » (nom)
- mot anglais : « platter »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : phonograph record, phonograph recording, record, disk, disc, platter
  - glose : sound recording consisting of a disk with a continuous groove; used to reproduce music by rotating while a phonograph needle tracks in the groove
  - hyperonyme : sound recording, audio recording, audio ; glose : a recording of acoustic signals

### 577. `34ad3717`

- mot français : « vague » (nom)
- mot anglais : « wave »
- indication jointe à la traduction : Masse d’eau agitée
- sens visé :
  - lemmes anglais : Wave
  - glose : a member of the women's reserve of the United States Navy; originally organized during World War II but now no longer a separate branch
  - hyperonyme : reservist ; glose : a member of a military reserve
  - hyperonyme : woman, adult female ; glose : an adult female person (as opposed to a man); "the woman kept house while the man hunted"

### 578. `ecfeaeb1`

- mot français : « crochet » (nom)
- mot anglais : « hook »
- indication jointe à la traduction : Coup en boxe | Morceau de métal recourbé
- sens visé :
  - lemmes anglais : hook
  - glose : a curved or bent implement for suspending or pulling something
  - hyperonyme : implement ; glose : instrumentation (a piece of equipment or tool) used to effect an end

### 579. `2c8a80f4`

- mot français : « pêche » (nom)
- mot anglais : « Fish »
- indication jointe à la traduction : Jeu de cartes
- sens visé :
  - lemmes anglais : fish
  - glose : any of various mostly cold-blooded aquatic vertebrates usually having scales and breathing through gills; "the shark is a large fish"; "in the living room there was a tank of colorful fish"
  - hyperonyme : aquatic vertebrate ; glose : animal living wholly or chiefly in or on water

### 580. `06760e2f`

- mot français : « conclave » (nom)
- mot anglais : « conclave »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : conclave
  - glose : a confidential or secret meeting
  - hyperonyme : meeting, group meeting ; glose : a formally arranged gathering; "next year the meeting will be in Chicago"; "the meeting elected a chairperson"

### 581. `6f67626b`

- mot français : « affrontement » (nom)
- mot anglais : « clash »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : clang, clangor, clangour, clangoring, clank, clash, crash
  - glose : a loud resonant repeating noise; "he could hear the clang of distant bells"
  - hyperonyme : noise ; glose : sound of any kind (especially unintelligible or dissonant sound); "he enjoyed the street noises"; "they heard indistinct noises of people talking"; "during the firework display that ended the gala the noise reached 98 decibels"

### 582. `fdb80fe0`

- mot français : « chercheuse » (nom)
- mot anglais : « searcher »
- indication jointe à la traduction : Femme qui cherche
- sens visé :
  - lemmes anglais : seeker, searcher, quester
  - glose : someone making a search or inquiry; "they are seekers after truth"
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 583. `2fb5d1a2`

- mot français : « chimie » (nom)
- mot anglais : « chemistry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : chemistry, chemical science
  - glose : the science of matter; the branch of the natural sciences dealing with the composition of substances and their properties and reactions
  - hyperonyme : natural science ; glose : the sciences involved in the study of the physical world and its phenomena

### 584. `5fe03ff1`

- mot français : « bois » (nom)
- mot anglais : « timber »
- indication jointe à la traduction : Substance dure et fibreuse des arbres
- sens visé :
  - lemmes anglais : forest, woodland, timberland, timber
  - glose : land that is covered with trees and shrubs
  - hyperonyme : biome ; glose : a major biotic community characterized by the dominant forms of plant life and the prevailing climate
  - hyperonyme : land, dry land, earth, ground, solid ground, terra firma ; glose : the solid part of the earth's surface; "the plane turned away from the sea and moved back over land"; "the earth shook for several minutes"; "he dropped the logs on the ground"

### 585. `76fa78ea`

- mot français : « tare » (nom)
- mot anglais : « flaw »
- indication jointe à la traduction : Vice, défaut ou imperfection qui diminue la valeur d’un objet.
- sens visé :
  - lemmes anglais : flaw
  - glose : defect or weakness in a person's character; "he had his flaws, but he was great nonetheless"
  - hyperonyme : failing, weakness ; glose : a flaw or weak point; "he was quick to point out his wife's failings"

### 586. `e57e3ca3`

- mot français : « épisode » (nom)
- mot anglais : « episode »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : episode, installment, instalment
  - glose : a part of a broadcast serial
  - hyperonyme : broadcast, program, programme ; glose : a radio or television show; "did you see his program last night?"

### 587. `9806c3d5`

- mot français : « plongée » (nom)
- mot anglais : « plunge »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dip, plunge
  - glose : a brief swim in water
  - hyperonyme : swimming, swim ; glose : the act of swimming; "it was the swimming they enjoyed most": "they took a short swim in the pool"

### 588. `77faae50`

- mot français : « fervent » (nom)
- mot anglais : « admirer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : admirer, adorer
  - glose : someone who admires a young woman; "she had many admirers"
  - hyperonyme : lover ; glose : a person who loves someone or is loved by someone

### 589. `565ea6cd`

- mot français : « château » (nom)
- mot anglais : « castle »
- indication jointe à la traduction : Forteresse entourée de tours et de bastions
- sens visé :
  - lemmes anglais : castle, castling
  - glose : interchanging the positions of the king and a rook
  - hyperonyme : chess move ; glose : the act of moving a chess piece

### 590. `340a587b`

- mot français : « épicéa » (nom)
- mot anglais : « spruce »
- indication jointe à la traduction : Genre de conifères
- sens visé :
  - lemmes anglais : spruce
  - glose : any coniferous tree of the genus Picea
  - hyperonyme : conifer, coniferous tree ; glose : any gymnospermous tree or shrub bearing cones

### 591. `3985dc61`

- mot français : « armature » (nom)
- mot anglais : « framework »
- indication jointe à la traduction : Composants qui maintiennent un ouvrage
- sens visé :
  - lemmes anglais : model, theoretical account, framework
  - glose : a hypothetical description of a complex entity or process; "the computer program was based on a model of the circulatory and respiratory systems"
  - hyperonyme : hypothesis, possibility, theory ; glose : a tentative insight into the natural world; a concept that is not yet verified but that if true would explain certain facts or phenomena; "a scientific hypothesis that survives experimental testing becomes a scientific theory"; "he proposed a fresh theory of alkalis that later was accepted in chemical practices"

### 592. `4ded770c`

- mot français : « patron » (nom)
- mot anglais : « owner »
- indication jointe à la traduction : Celui qui dirige une petite entreprise artisanale ou commerciale
- sens visé :
  - lemmes anglais : owner, proprietor
  - glose : (law) someone who owns (is legal possessor of) a business; "he is the owner of a chain of restaurants"
  - hyperonyme : businessman, man of affairs ; glose : a person engaged in commercial or industrial business (especially an owner or executive)

### 593. `da35d0b3`

- mot français : « tonalité » (nom)
- mot anglais : « tone »
- indication jointe à la traduction : Caractère d’un ton
- sens visé :
  - lemmes anglais : tone, whole tone, step, whole step
  - glose : a musical interval of two semitones
  - hyperonyme : interval, musical interval ; glose : the difference in pitch between two notes

### 594. `09fa614d`

- mot français : « tricherie » (nom)
- mot anglais : « deceit »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : deception, deceit, dissembling, dissimulation
  - glose : the act of deceiving
  - hyperonyme : falsification, misrepresentation ; glose : a willful perversion of facts

### 595. `df17087a`

- mot français : « creux » (nom)
- mot anglais : « cavity »
- indication jointe à la traduction : Concavité, trou
- sens visé :
  - lemmes anglais : pit, cavity
  - glose : a sizeable hole (usually in the ground); "they dug a pit to bury the body"
  - hyperonyme : hole, hollow ; glose : a depression hollowed out of solid matter

### 596. `05246df6`

- mot français : « crosse » (nom)
- mot anglais : « trail »
- indication jointe à la traduction : Partie d’une arme de poing
- sens visé :
  - lemmes anglais : lead, track, trail
  - glose : evidence pointing to a possible solution; "the police are following a promising lead"; "the trail led straight to the perpetrator"
  - hyperonyme : evidence, grounds ; glose : your basis for belief or disbelief; knowledge on which to base belief; "the evidence that smoking causes lung cancer is very compelling"

### 597. `f9395213`

- mot français : « angle » (nom)
- mot anglais : « angle »
- indication jointe à la traduction : (Géométrie) Espace entre deux lignes ou deux plans qui se croisent
- sens visé :
  - lemmes anglais : slant, angle
  - glose : a biased way of looking at or presenting something
  - hyperonyme : point of view, viewpoint, stand, standpoint ; glose : a mental position from which things are viewed; "we should consider this problem from the viewpoint of the Russians"; "teaching history gave him a special point of view toward current events"

### 598. `b7a0ad5e`

- mot français : « pouls » (nom)
- mot anglais : « pulse »
- indication jointe à la traduction : Battement des artères...
- sens visé :
  - lemmes anglais : pulse, pulsation, heartbeat, beat
  - glose : the rhythmic contraction and expansion of the arteries with each beat of the heart; "he could feel the beat of her heart"
  - hyperonyme : periodic event, recurrent event ; glose : an event that recurs at intervals

### 599. `dd912e4b`

- mot français : « solidité » (nom)
- mot anglais : « solidity »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : solidity, solidness
  - glose : the quality of being solid and reliable financially or factually or morally; "the solidity of the evidence worked in his favor"; "the solidness of her faith gave her enduring hope"
  - hyperonyme : dependability, dependableness, reliability, reliableness ; glose : the quality of being dependable or reliable

### 600. `3673be53`

- mot français : « consommation » (nom)
- mot anglais : « drink »
- indication jointe à la traduction : Ce que l’on a bu
- sens visé :
  - lemmes anglais : drink, drinking, boozing, drunkenness, crapulence
  - glose : the act of drinking alcoholic beverages to excess; "drink was his downfall"
  - hyperonyme : intemperance, intemperateness ; glose : consumption of alcoholic drinks

### 601. `ec848752`

- mot français : « fils de pute » (nom)
- mot anglais : « bastard »
- indication jointe à la traduction : Personne méprisable
- sens visé :
  - lemmes anglais : asshole, bastard, cocksucker, dickhead, shit, mother fucker, motherfucker, prick, whoreson, son of a bitch, SOB
  - glose : insulting terms of address for people who are stupid or irritating or ridiculous
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 602. `642bf403`

- mot français : « continuation » (nom)
- mot anglais : « continuation »
- indication jointe à la traduction : Action de continuer | Le fait d’être continué, de se continuer | résultat de cette action | suite d’instructions qui reste à executer
- sens visé :
  - lemmes anglais : continuance, continuation
  - glose : the act of continuing an activity without interruption
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 603. `85122b37`

- mot français : « révélation » (nom)
- mot anglais : « disclosure »
- indication jointe à la traduction : Action de révéler.
- sens visé :
  - lemmes anglais : disclosure, revelation, revealing
  - glose : the speech act of making something evident
  - hyperonyme : speech act ; glose : the use of language to perform some act

### 604. `fc74fdcb`

- mot français : « nord-est » (nom)
- mot anglais : « northeast »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : northeast, nor'-east, northeastward, NE
  - glose : the compass point midway between north and east; at 45 degrees
  - hyperonyme : compass point, point ; glose : any of 32 horizontal directions indicated on the card of a compass; "he checked the point on his compass"

### 605. `5307fe73`

- mot français : « défaut » (nom)
- mot anglais : « defect »
- indication jointe à la traduction : (Arts) Parties faibles ou défectueuses | Imperfection morale | Imperfection physique
- sens visé :
  - lemmes anglais : defect, fault, flaw
  - glose : an imperfection in an object or machine; "a flaw caused the crystal to shatter"; "if there are any defects you should send it back to the manufacturer"
  - hyperonyme : imperfection, imperfectness ; glose : the state or an instance of being imperfect

### 606. `69ee9e3b`

- mot français : « cas » (nom)
- mot anglais : « case »
- indication jointe à la traduction : Grammaire | Jurisprudence | Occasion
- sens visé :
  - lemmes anglais : case, pillowcase, slip, pillow slip
  - glose : bed linen consisting of a cover for a pillow; "the burglar carried his loot in a pillowcase"
  - hyperonyme : bed linen ; glose : linen or cotton articles for a bed (as sheets and pillowcases)

### 607. `8c73531a`

- mot français : « bombe » (nom)
- mot anglais : « babe »
- indication jointe à la traduction : Très belle personne
- sens visé :
  - lemmes anglais : baby, babe, sister
  - glose : (slang) sometimes used as a term of address for attractive young women
  - hyperonyme : girl, miss, missy, young lady, young woman, fille ; glose : a young woman; "a young lady of 18"

### 608. `5632256c`

- mot français : « origine » (nom)
- mot anglais : « origin »
- indication jointe à la traduction : (Mathématiques) En géométrie, singularité d’un espace repéré correspondant à l’intersection des axes. | Commencement. | Milieu de naissance ; lieu ou condition de création. | Point de départ ; première cause.
- sens visé :
  - lemmes anglais : origin, origination, inception
  - glose : an event that is a beginning; a first part or stage of subsequent events
  - hyperonyme : beginning ; glose : the event consisting of the start of something; "the beginning of the war"

### 609. `c782198b`

- mot français : « bogue » (nom)
- mot anglais : « bug »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bug
  - glose : a small hidden microphone; for listening secretly
  - hyperonyme : microphone, mike ; glose : device for converting sound waves into electrical energy

### 610. `012bcc42`

- mot français : « interdiction » (nom)
- mot anglais : « proscription »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : prohibition, ban, proscription
  - glose : a decree that prohibits something
  - hyperonyme : decree, edict, fiat, order, rescript ; glose : a legally binding command or decision entered on the court record (as if issued by a court or judge); "a friend in New Mexico said that the order caused no trouble out there"

### 611. `6aeca89e`

- mot français : « ennui » (nom)
- mot anglais : « lassitude »
- indication jointe à la traduction : Lassitude, langueur temporaire
- sens visé :
  - lemmes anglais : lethargy, lassitude, sluggishness
  - glose : a state of comatose torpor (as found in sleeping sickness)
  - hyperonyme : torpor, torpidity ; glose : a state of motor and mental inactivity with a partial suspension of sensibility; "he fell into a deep torpor"

### 612. `c790873d`

- mot français : « cime » (nom)
- mot anglais : « summit »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : acme, height, elevation, peak, pinnacle, summit, superlative, meridian, tiptop, top
  - glose : the highest level or degree attainable; the highest stage of development; "his landscapes were deemed the acme of beauty"; "the artist's gifts are at their acme"; "at the height of her career"; "the peak of perfection"; "summer was at its peak"; "...catapulted Einstein to the pinnacle of fame"; "the summit of his ambition"; "so many highest superlatives achieved by man"; "at the top of his profession"
  - hyperonyme : degree, level, stage, point ; glose : a specific identifiable position in a continuum or series or especially in a process; "a remarkable degree of frankness"; "at what stage are the social sciences?"

### 613. `4759b201`

- mot français : « rédacteur en chef » (nom)
- mot anglais : « editor in chief »
- indication jointe à la traduction : Responsable de la rédaction
- sens visé :
  - lemmes anglais : editor, editor in chief
  - glose : a person responsible for the editorial aspects of publication; the person who determines the final content of a text (especially of a newspaper or magazine)
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills
