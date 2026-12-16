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

## Lot 1 sur 8

Éléments 1 à 115 de la feuille (115 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_01.json`.

## Éléments (115)

### 1. `a25e14ff`

- mot français : « abc » (nom)
- sens proposé :
  - lemmes anglais : basics, rudiments
  - glose : a statement of fundamental facts or principles
  - hyperonyme : fact ; glose : a statement or assertion of verified information about something that is the case or has happened; "he supported his argument with an impressive array of facts"

### 2. `41c256ed`

- mot français : « coulisse » (nom)
- sens proposé :
  - lemmes anglais : groove, vallecula
  - glose : (anatomy) any furrow or channel on a bodily structure or part
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 3. `80d392ca`

- mot français : « héroïne » (nom)
- sens proposé :
  - lemmes anglais : Hero
  - glose : (Greek mythology) priestess of Aphrodite who killed herself when her lover Leander drowned while trying to swim the Hellespont to see her
  - hyperonyme : (aucun)

### 4. `47d68550`

- mot français : « intelligent » (adjectif)
- sens proposé :
  - lemmes anglais : healthy, intelligent, levelheaded, level-headed, sound
  - glose : exercising or showing good judgment; "healthy scepticism"; "a healthy fear of rattlesnakes"; "the healthy attitude of French laws"; "healthy relations between labor and management"; "an intelligent solution"; "a sound approach to the problem"; "sound advice"; "no sound explanation for his decision"
  - sens voisin (adjectif proche) : reasonable, sensible ; glose : showing reason or sound judgment; "a sensible choice"; "a sensible person"

### 5. `0c453344`

- mot français : « paternel » (adjectif)
- sens proposé :
  - lemmes anglais : paternal
  - glose : belonging to or inherited from one's father; "spent his childhood on the paternal farm"; "paternal traits"
  - hyperonyme : (aucun)

### 6. `0bf4fa8d`

- mot français : « droit » (adjectif)
- sens proposé :
  - lemmes anglais : direct
  - glose : direct in spatial dimensions; proceeding without deviation or interruption; straight and short; "a direct route"; "a direct flight"; "a direct hit"
  - sens voisin (adjectif proche) : door-to-door ; glose : (of e.g. journeys or deliveries) direct from point of origin to point of destination ; "the limousine offers door-to-door service"

### 7. `2ce62b0c`

- mot français : « brut » (adjectif)
- sens proposé :
  - lemmes anglais : crude, earthy, gross, vulgar
  - glose : conspicuously and tastelessly indecent; "coarse language"; "a crude joke"; "crude behavior"; "an earthy sense of humor"; "a revoltingly gross expletive"; "a vulgar gesture"; "full of language so vulgar it should have been edited"
  - sens voisin (adjectif proche) : indecent ; glose : offensive to good taste especially in sexual matters; "an earthy but not indecent story"; "an indecent gesture"

### 8. `6fcf4cc0`

- mot français : « tépide » (adjectif)
- sens proposé :
  - lemmes anglais : lukewarm, tepid
  - glose : moderately warm; "he hates lukewarm coffee"; "tepid bath water"
  - sens voisin (adjectif proche) : warm ; glose : having or producing a comfortable and agreeable degree of heat or imparting or maintaining heat; "a warm body"; "a warm room"; "a warm climate"; "a warm coat"

### 9. `450f77fc`

- mot français : « extension de nom de fichier » (nom)
- sens proposé :
  - lemmes anglais : extension, filename extension, file name extension
  - glose : a string of characters beginning with a period and followed by one or more letters; the optional second part of a PC computer filename; "most applications provide extensions for the files they create"; "most BASIC files use the filename extension .BAS"
  - hyperonyme : string ; glose : a linear sequence of symbols (characters or words or phrases)

### 10. `96d2ccff`

- mot français : « car » (nom)
- sens proposé :
  - lemmes anglais : coach, manager, handler
  - glose : (sports) someone in charge of training an athlete or a team
  - hyperonyme : trainer ; glose : one who trains other persons or animals

### 11. `f0558c66`

- mot français : « frère » (nom)
- sens proposé :
  - lemmes anglais : Brother
  - glose : (Roman Catholic Church) a title given to a monk and used as form of address; "a Benedictine Brother"
  - hyperonyme : monk, monastic ; glose : a male religious living in a cloister and devoting himself to contemplation and prayer and work

### 12. `5b47329d`

- mot français : « gazole » (nom)
- sens proposé :
  - lemmes anglais : Diesel, Rudolf Diesel, Rudolf Christian Karl Diesel
  - glose : German engineer (born in France) who invented the diesel engine (1858-1913)
  - hyperonyme : (aucun)

### 13. `9aa92989`

- mot français : « calcédoine » (nom)
- sens proposé :
  - lemmes anglais : chalcedony, calcedony
  - glose : a milky or greyish translucent to transparent quartz
  - hyperonyme : quartz ; glose : a hard glossy mineral consisting of silicon dioxide in crystal form; present in most rocks (especially sandstone and granite); yellow sand is quartz with iron oxide impurities
  - hyperonyme : transparent gem ; glose : a gemstone having the property of transmitting light without serious diffusion

### 14. `91d8c436`

- mot français : « sursaut » (nom)
- sens proposé :
  - lemmes anglais : spike
  - glose : a transient variation in voltage or current
  - hyperonyme : electrical discharge ; glose : a discharge of electricity

### 15. `49a35b74`

- mot français : « payer chacun sa part » (verbe)
- sens proposé :
  - lemmes anglais : go Dutch
  - glose : share expenses equally and split the cost of something; "My boyfriend and I always go Dutch"
  - hyperonyme : pay ; glose : give money, usually in exchange for goods or services; "I paid four dollars for this sandwich"; "Pay the waitress, please"

### 16. `502c13e8`

- mot français : « huile » (nom)
- sens proposé :
  - lemmes anglais : stuffed shirt
  - glose : a bore who is extremely formal, pompous, and old-fashioned
  - hyperonyme : bore, dullard ; glose : a person who evokes boredom

### 17. `9f4dcf3c`

- mot français : « importance » (nom)
- sens proposé :
  - lemmes anglais : importance
  - glose : the quality of being important and worthy of note; "the importance of a well-balanced diet"
  - hyperonyme : value ; glose : the quality (positive or negative) that renders something desirable or valuable; "the Shakespearean Shylock is of dubious value in the modern world"

### 18. `b5b7571b`

- mot français : « montagne » (nom)
- sens proposé :
  - lemmes anglais : Highlands, Highlands of Scotland
  - glose : a mountainous region of northern Scotland famous for its rugged beauty; known for the style of dress (the kilt and tartan) and the clan system (now in disuse)
  - hyperonyme : (aucun)

### 19. `0baa52a0`

- mot français : « panorama » (nom)
- sens proposé :
  - lemmes anglais : view, aspect, prospect, scene, vista, panorama
  - glose : the visual percept of a region; "the most desirable feature of the park are the beautiful views"
  - hyperonyme : visual percept, visual image ; glose : a percept that arises from the eyes; an image in the visual system

### 20. `2a3d0b98`

- mot français : « épiscopal » (nom)
- sens proposé :
  - lemmes anglais : Episcopalian
  - glose : a member of the Episcopal church
  - hyperonyme : Protestant ; glose : an adherent of Protestantism

### 21. `6be1c866`

- mot français : « ordre » (nom)
- sens proposé :
  - lemmes anglais : Holy Order, Order
  - glose : (usually plural) the status or rank or office of a Christian clergyman in an ecclesiastical hierarchy; "theologians still disagree over whether `bishop' should or should not be a separate Order"
  - hyperonyme : status, position ; glose : the relative position or standing of things or especially persons in a society; "he had the status of a minor"; "the novel attained the status of a classic"; "atheists do not enjoy a favorable position in American life"

### 22. `f6b50995`

- mot français : « pouls » (nom)
- sens proposé :
  - lemmes anglais : pulse, pulsation, heartbeat, beat
  - glose : the rhythmic contraction and expansion of the arteries with each beat of the heart; "he could feel the beat of her heart"
  - hyperonyme : periodic event, recurrent event ; glose : an event that recurs at intervals

### 23. `0b7aa191`

- mot français : « support » (nom)
- sens proposé :
  - lemmes anglais : prop
  - glose : a support placed beneath or against something to keep it from shaking or falling
  - hyperonyme : support ; glose : supporting structure that holds up or provides a foundation; "the statue stood on a marble support"

### 24. `53dbde5d`

- mot français : « coup » (nom)
- sens proposé :
  - lemmes anglais : gunfire, gunshot
  - glose : the act of shooting a gun; "the gunfire endangered innocent bystanders"; "they retreated in the face of withering enemy fire"
  - hyperonyme : shooting, shot ; glose : the act of firing a projectile; "his shooting was slow but accurate"

### 25. `79aec567`

- mot français : « convoi » (nom)
- sens proposé :
  - lemmes anglais : fleet
  - glose : a group of warships organized as a tactical unit
  - hyperonyme : collection, aggregation, accumulation, assemblage ; glose : several things grouped together or considered as a whole

### 26. `53d6b6eb`

- mot français : « argument » (nom)
- sens proposé :
  - lemmes anglais : inverse, opposite
  - glose : something inverted in sequence or character or effect; "when the direct approach failed he tried the inverse"
  - hyperonyme : opposition, oppositeness ; glose : the relation between opposed entities

### 27. `d002aa48`

- mot français : « gros bonnet » (nom)
- sens proposé :
  - lemmes anglais : big shot, big gun, big wheel, big cheese, big deal, big enchilada, big fish, head honcho
  - glose : an important influential person; "he thinks he's a big shot"; "she's a big deal in local politics"; "the Qaeda commander is a very big fish"
  - hyperonyme : important person, influential person, personage ; glose : a person whose actions and opinions strongly influence the course of events

### 28. `936e0eb7`

- mot français : « zéphyr » (nom)
- sens proposé :
  - lemmes anglais : Zephyr
  - glose : (Greek mythology) the Greek god of the west wind
  - hyperonyme : (aucun)

### 29. `0faded8b`

- mot français : « militaire » (nom)
- sens proposé :
  - lemmes anglais : military, armed forces, armed services, military machine, war machine
  - glose : the military forces of a nation; "their military is the largest in the region"; "the military machine is the same one we faced in 1991 but now it is weaker"
  - hyperonyme : force, personnel ; glose : group of people willing to obey orders; "a public force is necessary to give security to the rights of citizens"

### 30. `8d576f5e`

- mot français : « miche » (nom)
- sens proposé :
  - lemmes anglais : buttocks, nates, arse, butt, backside, bum, buns, can, fundament, hindquarters, hind end, keister, posterior, prat, rear, rear end, rump, stern, seat, tail, tail end, tooshie, tush, bottom, behind, derriere, fanny, ass
  - glose : the fleshy part of the human body that you sit on; "he deserves a good kick in the butt"; "are you going to sit on your fanny and do nothing?"
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 31. `b8d42e4c`

- mot français : « sonorisation » (nom)
- sens proposé :
  - lemmes anglais : protactinium, protoactinium, Pa, atomic number 91
  - glose : a short-lived radioactive metallic element formed from uranium and disintegrating into actinium and then into lead
  - hyperonyme : metallic element, metal ; glose : any of several chemical elements that are usually shiny solids that conduct heat or electricity and can be formed into sheets etc.

### 32. `7dde5447`

- mot français : « limier » (nom)
- sens proposé :
  - lemmes anglais : bloodhound, sleuthhound
  - glose : a breed of large powerful hound of European origin having very acute smell and used in tracking
  - hyperonyme : hound, hound dog ; glose : any of several breeds of dog used for hunting typically having large drooping ears

### 33. `e553f5d3`

- mot français : « chaud » (adjectif)
- sens proposé :
  - lemmes anglais : hot
  - glose : marked by excited activity; "a hot week on the stock market"
  - sens voisin (adjectif proche) : active ; glose : characterized by energetic activity; "an active toddler"; "active as a gazelle"; "an active man is a man of action"

### 34. `7d22a8fa`

- mot français : « dinghy » (nom)
- sens proposé :
  - lemmes anglais : dinghy, dory, rowboat
  - glose : a small boat of shallow draft with cross thwarts for seats and rowlocks for oars with which it is propelled
  - hyperonyme : small boat ; glose : a boat that is small

### 35. `bbdf6ff9`

- mot français : « Alsacien / alsacien » (nom)
- sens proposé :
  - lemmes anglais : German shepherd, German shepherd dog, German police dog, alsatian
  - glose : breed of large shepherd dogs used in police work and as a guide for the blind
  - hyperonyme : shepherd dog, sheepdog, sheep dog ; glose : any of various usually long-haired breeds of dog reared to herd and guard sheep

### 36. `88d6b106`

- mot français : « assaut » (nom)
- sens proposé :
  - lemmes anglais : Assault
  - glose : thoroughbred that won the triple crown in 1946
  - hyperonyme : (aucun)

### 37. `bec0435f`

- mot français : « navet » (nom)
- sens proposé :
  - lemmes anglais : turkey, Meleagris gallopavo
  - glose : large gallinaceous bird with fan-shaped tail; widely domesticated for food
  - hyperonyme : domestic fowl, fowl, poultry ; glose : a domesticated gallinaceous bird thought to be descended from the red jungle fowl

### 38. `762b97dc`

- mot français : « heures supplémentaires » (nom)
- sens proposé :
  - lemmes anglais : overtime, extra time
  - glose : playing time beyond regulation, to break a tie
  - hyperonyme : time period, period of time, period ; glose : an amount of time; "a time period of 30 years"; "hastened the period of time of his recovery"; "Picasso's blue period"

### 39. `9de48c4d`

- mot français : « boisseau » (nom)
- sens proposé :
  - lemmes anglais : bushel
  - glose : a British imperial capacity measure (liquid or dry) equal to 4 pecks
  - hyperonyme : British capacity unit, Imperial capacity unit ; glose : a unit of measure for capacity officially adopted in the British Imperial System; British units are both dry and wet

### 40. `49c2b898`

- mot français : « opaque » (adjectif)
- sens proposé :
  - lemmes anglais : opaque
  - glose : not transmitting or reflecting light or radiant energy; impenetrable to sight; "opaque windows of the jail"; "opaque to X-rays"
  - sens voisin (adjectif proche) : cloudy, muddy, mirky, murky, turbid ; glose : (of liquids) clouded as with sediment; "a cloudy liquid"; "muddy coffee"; "murky waters"

### 41. `879325cf`

- mot français : « apothicaire » (nom)
- sens proposé :
  - lemmes anglais : chemist
  - glose : a scientist who specializes in chemistry
  - hyperonyme : scientist ; glose : a person with advanced knowledge of one or more sciences

### 42. `035e55e9`

- mot français : « quart » (adjectif)
- sens proposé :
  - lemmes anglais : fourth, 4th, quaternary
  - glose : coming next after the third and just before the fifth in position or time or degree or magnitude; "the quaternary period of geologic time extends from the end of the tertiary period to the present"
  - sens voisin (adjectif proche) : ordinal ; glose : being or denoting a numerical order in a series; "ordinal numbers"; "held an ordinal rank of seventh"

### 43. `50cdece7`

- mot français : « carré » (nom)
- sens proposé :
  - lemmes anglais : square
  - glose : any artifact having a shape similar to a plane geometric figure with four equal sides and four right angles; "a checkerboard has 64 squares"
  - hyperonyme : artifact, artefact ; glose : a man-made object taken as a whole

### 44. `c2f9e26e`

- mot français : « stand » (nom)
- sens proposé :
  - lemmes anglais : bandstand, outdoor stage, stand
  - glose : a platform where a (brass) band can play in the open air
  - hyperonyme : platform ; glose : a raised horizontal surface; "the speaker mounted the platform"

### 45. `d8a62e50`

- mot français : « attribut » (nom)
- sens proposé :
  - lemmes anglais : complement
  - glose : one of a series of enzymes in the blood serum that are part of the immune response
  - hyperonyme : enzyme ; glose : any of several complex proteins that are produced by cells and act as catalysts in specific biochemical reactions

### 46. `5c5cf9d8`

- mot français : « trust » (nom)
- sens proposé :
  - lemmes anglais : confidence, trust
  - glose : a trustful relationship; "he took me into his confidence"; "he betrayed their trust"
  - hyperonyme : friendship, friendly relationship ; glose : the state of being friends (or friendly)

### 47. `8a955520`

- mot français : « variance » (nom)
- sens proposé :
  - lemmes anglais : variation, variance
  - glose : an activity that varies from a norm or standard; "any variation in his routine was immediately reported"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 48. `7ee6deee`

- mot français : « trouver » (verbe)
- sens proposé :
  - lemmes anglais : turn out
  - glose : produce quickly or regularly, usually with machinery; "This factory turns out saws"
  - hyperonyme : produce, make, create ; glose : create or manufacture a man-made product; "We produce more cars than we can sell"; "The company has been making toys for two centuries"

### 49. `3fdf5345`

- mot français : « Jonas » (nom)
- sens proposé :
  - lemmes anglais : Jonah
  - glose : (Old Testament) Jonah did not wish to become a prophet so God caused a great storm to throw him overboard from a ship; he was saved by being swallowed by a whale that vomited him out onto dry land
  - hyperonyme : (aucun)

### 50. `8767c2f6`

- mot français : « pauv'type » (nom)
- sens proposé :
  - lemmes anglais : bully, tough, hooligan, ruffian, roughneck, rowdy, yob, yobo, yobbo
  - glose : a cruel and brutal fellow
  - hyperonyme : attacker, aggressor, assailant, assaulter ; glose : someone who attacks

### 51. `bb1de58a`

- mot français : « voyage » (nom)
- sens proposé :
  - lemmes anglais : trip
  - glose : a hallucinatory experience induced by drugs; "an acid trip"
  - hyperonyme : hallucination ; glose : illusory perception; a common symptom of severe mental disorder

### 52. `9edc87fc`

- mot français : « James Clark Ross » (nom)
- sens proposé :
  - lemmes anglais : Ross, James Clark Ross, Sir James Clark Ross
  - glose : British explorer of the Arctic and Antarctic; located the north magnetic pole in 1831; discovered the Ross Sea in Antarctica; nephew of Sir John Ross (1800-1862)
  - hyperonyme : (aucun)

### 53. `05c5b2e6`

- mot français : « Lancelot du Lac » (nom)
- sens proposé :
  - lemmes anglais : Lancelot, Sir Lancelot
  - glose : (Arthurian legend) one of the knights of the Round Table; friend of King Arthur until (according to some versions of the legend) he became the lover of Arthur's wife Guinevere
  - hyperonyme : (aucun)

### 54. `7d1065e2`

- mot français : « cause » (nom)
- sens proposé :
  - lemmes anglais : question, head
  - glose : the subject matter at issue; "the question of disease merits serious discussion"; "under the head of minor Roman poets"
  - hyperonyme : subject, topic, theme ; glose : the subject matter of a conversation or discussion; "he didn't want to discuss that subject"; "it was a very sensitive topic"; "his letters were always on the theme of love"

### 55. `42b6f3c0`

- mot français : « trouver » (verbe)
- sens proposé :
  - lemmes anglais : locate, turn up
  - glose : discover the location of; determine the place of; find by searching or examining; "Can you locate your cousins in the Midwest?"; "My search turned up nothing"
  - hyperonyme : find, regain ; glose : come upon after searching; find the location of something that was missed or lost; "Did you find your glasses?"; "I cannot find my gloves!"

### 56. `e6377bd4`

- mot français : « force aérienne » (nom)
- sens proposé :
  - lemmes anglais : air force, airforce
  - glose : the airborne branch of a country's armed forces
  - hyperonyme : military service, armed service, service ; glose : a force that is a branch of the armed forces

### 57. `a30ee2b3`

- mot français : « juxtaposition » (nom)
- sens proposé :
  - lemmes anglais : juxtaposition
  - glose : a side-by-side position
  - hyperonyme : position, place ; glose : the particular portion of space occupied by something; "he put the lamp back in its place"

### 58. `9e8f7918`

- mot français : « rade » (nom)
- sens proposé :
  - lemmes anglais : honkytonk, dive
  - glose : a cheap disreputable nightclub or dance hall
  - hyperonyme : cabaret, nightclub, night club, club, nightspot ; glose : a spot that is open late at night and that provides entertainment (as singers or dancers) as well as dancing and food and drink; "don't expect a good meal at a cabaret"; "the gossip columnist got his information by visiting nightclubs every night"; "he played the drums at a jazz club"

### 59. `274bc3ef`

- mot français : « utilité » (nom)
- sens proposé :
  - lemmes anglais : instrumentality, instrumentation
  - glose : an artifact (or system of artifacts) that is instrumental in accomplishing some end
  - hyperonyme : artifact, artefact ; glose : a man-made object taken as a whole

### 60. `ec254e50`

- mot français : « embarras » (nom)
- sens proposé :
  - lemmes anglais : overplus, plethora, superfluity, embarrassment
  - glose : extreme excess; "an embarrassment of riches"
  - hyperonyme : excess, excessiveness, inordinateness ; glose : immoderation as a consequence of going beyond sufficient or permitted limits

### 61. `16ddd655`

- mot français : « discussion » (nom)
- sens proposé :
  - lemmes anglais : account
  - glose : the quality of taking advantage; "she turned her writing skills to good account"
  - hyperonyme : profit, gain ; glose : the advantageous quality of being beneficial

### 62. `9ad2a00c`

- mot français : « améliorer » (verbe)
- sens proposé :
  - lemmes anglais : better, improve, ameliorate, meliorate
  - glose : get better; "The weather improved toward evening"
  - hyperonyme : change state, turn ; glose : undergo a transformation or a change of position or action; "We turned from Socialism to Capitalism"; "The people turned against the President when he stole the election"

### 63. `11889b5b`

- mot français : « denté » (adjectif)
- sens proposé :
  - lemmes anglais : dentate
  - glose : having toothlike projections in the margin
  - sens voisin (adjectif proche) : rough ; glose : of the margin of a leaf shape; having the edge cut or fringed or scalloped

### 64. `e70c39fd`

- mot français : « toucher » (verbe)
- sens proposé :
  - lemmes anglais : twiddle, fiddle with
  - glose : manipulate, as in a nervous or unconscious manner; "He twiddled his thumbs while waiting for the interview"
  - hyperonyme : manipulate ; glose : hold something in one's hands and move it

### 65. `bc7d5edf`

- mot français : « clope » (nom)
- sens proposé :
  - lemmes anglais : roll of tobacco, smoke
  - glose : tobacco leaves that have been made into a cylinder
  - hyperonyme : tobacco, baccy ; glose : leaves of the tobacco plant dried and prepared for smoking or ingestion

### 66. `a5e9e8b1`

- mot français : « éclat » (nom)
- sens proposé :
  - lemmes anglais : splinter, sliver
  - glose : a small thin sharp bit or wood or glass or metal; "he got a splinter in his finger"; "it broke into slivers"
  - hyperonyme : bit, chip, flake, fleck, scrap ; glose : a small fragment of something broken off from the whole; "a bit of rock caught him in the eye"

### 67. `ca64d043`

- mot français : « cow-boy » (nom)
- sens proposé :
  - lemmes anglais : vaquero, buckaroo, buckeroo
  - glose : local names for a cowboy (`vaquero' is used especially in southwestern and central Texas and `buckaroo' is used especially in California)
  - hyperonyme : cowboy, cowpuncher, puncher, cowman, cattleman, cowpoke, cowhand, cowherd ; glose : a hired hand who tends cattle and performs other duties on horseback

### 68. `b0379609`

- mot français : « marin » (adjectif)
- sens proposé :
  - lemmes anglais : marine
  - glose : of or relating to the sea; "marine explorations"
  - hyperonyme : (aucun)

### 69. `146ccd8a`

- mot français : « dinde » (nom)
- sens proposé :
  - lemmes anglais : joker, turkey
  - glose : a person who does something thoughtless or annoying; "some joker is blocking the driveway"
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 70. `7537092d`

- mot français : « puissance » (nom)
- sens proposé :
  - lemmes anglais : force
  - glose : (physics) the influence that produces a change in a physical quantity; "force equals mass times acceleration"
  - hyperonyme : physical phenomenon ; glose : a natural phenomenon involving the physical properties of matter and energy

### 71. `ba37d69a`

- mot français : « défaut » (nom)
- sens proposé :
  - lemmes anglais : flaw
  - glose : defect or weakness in a person's character; "he had his flaws, but he was great nonetheless"
  - hyperonyme : failing, weakness ; glose : a flaw or weak point; "he was quick to point out his wife's failings"

### 72. `7128801c`

- mot français : « nu » (adjectif)
- sens proposé :
  - lemmes anglais : bare, unfinished
  - glose : lacking a surface finish such as paint; "bare wood"; "unfinished furniture"
  - sens voisin (adjectif proche) : unpainted ; glose : not having a coat of paint or badly in need of a fresh coat; "an unpainted house"; "unpainted furniture"

### 73. `e1779391`

- mot français : « origine » (nom)
- sens proposé :
  - lemmes anglais : origin, origination, inception
  - glose : an event that is a beginning; a first part or stage of subsequent events
  - hyperonyme : beginning ; glose : the event consisting of the start of something; "the beginning of the war"

### 74. `f75dac8b`

- mot français : « nature » (nom)
- sens proposé :
  - lemmes anglais : character, reference, character reference
  - glose : a formal recommendation by a former employer to a potential future employer describing the person's qualifications and dependability; "requests for character references are all too often answered evasively"
  - hyperonyme : recommendation, testimonial, good word ; glose : something that recommends (or expresses commendation of) a person or thing as worthy or desirable

### 75. `5695f36c`

- mot français : « anneau » (nom)
- sens proposé :
  - lemmes anglais : ring, halo, annulus, doughnut, anchor ring
  - glose : a toroidal shape; "a ring of ships in the harbor"; "a halo of smoke"
  - hyperonyme : toroid ; glose : the doughnut-shaped object enclosed by a torus

### 76. `84ac6a8c`

- mot français : « Semi-voyelle / semi-voyelle » (nom)
- sens proposé :
  - lemmes anglais : semivowel, glide
  - glose : a vowellike sound that serves as a consonant
  - hyperonyme : phone, speech sound, sound ; glose : (phonetics) an individual sound unit of speech without concern as to whether or not it is a phoneme of some language

### 77. `5692009d`

- mot français : « Messie / messie » (nom)
- sens proposé :
  - lemmes anglais : Messiah
  - glose : the awaited king of the Jews; the promised and expected deliverer of the Jewish people
  - hyperonyme : (aucun)

### 78. `122c7914`

- mot français : « piste » (nom)
- sens proposé :
  - lemmes anglais : lead, lead-in, lede
  - glose : the introductory section of a story; "it was an amusing lead-in to a very serious matter"
  - hyperonyme : section, subdivision ; glose : a self-contained part of a larger composition (written or musical); "he always turns first to the business section"; "the history of this work is discussed in the next section"

### 79. `f7e26d60`

- mot français : « château » (nom)
- sens proposé :
  - lemmes anglais : castle, castling
  - glose : interchanging the positions of the king and a rook
  - hyperonyme : chess move ; glose : the act of moving a chess piece

### 80. `89261419`

- mot français : « règlement » (nom)
- sens proposé :
  - lemmes anglais : payment, defrayal, defrayment
  - glose : the act of paying money
  - hyperonyme : commerce, commercialism, mercantilism ; glose : transactions (sales and purchases) having the objective of supplying commodities (goods and services)

### 81. `f96a9b90`

- mot français : « dire » (verbe)
- sens proposé :
  - lemmes anglais : say
  - glose : recite or repeat a fixed text; "Say grace"; "She said her `Hail Mary'"
  - hyperonyme : recite ; glose : repeat aloud from memory; "she recited a poem"; "The pupil recited his lesson for the day"

### 82. `96542f35`

- mot français : « Épiphanie / épiphanie » (nom)
- sens proposé :
  - lemmes anglais : epiphany
  - glose : a divine manifestation
  - hyperonyme : manifestation ; glose : a clear appearance; "a manifestation of great emotion"

### 83. `5f1df0b4`

- mot français : « av » (nom)
- sens proposé :
  - lemmes anglais : abdominal, abdominal muscle, ab
  - glose : the muscles of the abdomen
  - hyperonyme : skeletal muscle, striated muscle ; glose : a muscle that is connected at either or both ends to a bone and so move parts of the skeleton; a muscle that is characterized by transverse stripes

### 84. `13188180`

- mot français : « mégère » (nom)
- sens proposé :
  - lemmes anglais : shrew, termagant
  - glose : a scolding nagging bad-tempered woman
  - hyperonyme : unpleasant woman, disagreeable woman ; glose : a woman who is an unpleasant person

### 85. `4c08ff4e`

- mot français : « voilement » (nom)
- sens proposé :
  - lemmes anglais : warp, buckle
  - glose : a shape distorted by twisting or folding
  - hyperonyme : distorted shape, distortion ; glose : a shape resulting from distortion

### 86. `dbcf535c`

- mot français : « tare » (nom)
- sens proposé :
  - lemmes anglais : flaw
  - glose : defect or weakness in a person's character; "he had his flaws, but he was great nonetheless"
  - hyperonyme : failing, weakness ; glose : a flaw or weak point; "he was quick to point out his wife's failings"

### 87. `38a137fe`

- mot français : « camarade » (nom)
- sens proposé :
  - lemmes anglais : brother, comrade
  - glose : used as a term of address for those male persons engaged in the same movement; "Greetings, comrade!"
  - hyperonyme : friend ; glose : a person you know well and regard with affection and trust; "he was my best friend at the university"

### 88. `13e3fbe0`

- mot français : « dysharmonie » (nom)
- sens proposé :
  - lemmes anglais : disharmony, inharmoniousness
  - glose : a lack of harmony
  - hyperonyme : dissonance ; glose : disagreeable sounds

### 89. `b511d6d7`

- mot français : « transplant » (nom)
- sens proposé :
  - lemmes anglais : transplant, transplantation, organ transplant
  - glose : an operation moving an organ from one organism (the donor) to another (the recipient); "he had a kidney transplant"; "the long-term results of cardiac transplantation are now excellent"; "a child had a multiple organ transplant two months ago"
  - hyperonyme : operation, surgery, surgical operation, surgical procedure, surgical process ; glose : a medical procedure involving an incision with instruments; performed to repair damage or arrest disease in a living body; "they will schedule the operation as soon as an operating room is available"; "he died while undergoing surgery"

### 90. `75f7a2e4`

- mot français : « visite » (nom)
- sens proposé :
  - lemmes anglais : Call
  - glose : a special disposition (as if from a divine source) to pursue a particular course; "he was disappointed that he had not heard the Call"
  - hyperonyme : inclination, disposition, tendency ; glose : an attitude of mind especially one that favors one alternative over others; "he had an inclination to give up too easily"; "a tendency to be too strict"

### 91. `2b89bd57`

- mot français : « radiofréquence » (nom)
- sens proposé :
  - lemmes anglais : radio frequency
  - glose : an electromagnetic wave frequency between audio and infrared
  - hyperonyme : frequency, frequence, oftenness ; glose : the number of occurrences within a given time period; "the frequency of modulation was 40 cycles per second"; "the frequency of his seizures increased as he grew older"

### 92. `97b5f2ab`

- mot français : « gros » (adjectif)
- sens proposé :
  - lemmes anglais : bulky
  - glose : of large size for its weight
  - sens voisin (adjectif proche) : large, big ; glose : above average in size or number or quantity or magnitude or extent; "a large city"; "set out for the big city"; "a large sum"; "a big (or large) barn"; "a large family"; "big businesses"; "a big expenditure"; "a large number of newspapers"; "a big group of scientists"; "large areas of the world"

### 93. `07fb7731`

- mot français : « football américain » (nom)
- sens proposé :
  - lemmes anglais : American football, American football game
  - glose : a game played by two teams of 11 players on a rectangular field 100 yards long; teams try to get possession of the ball and advance it across the opponents goal line in a series of (running or passing) plays
  - hyperonyme : football, football game ; glose : any of various games played with a ball (round or oval) in which two teams try to kick or carry or propel the ball into each other's goal

### 94. `aff5ea5c`

- mot français : « faire » (verbe)
- sens proposé :
  - lemmes anglais : reach, make, get to, progress to
  - glose : reach a goal, e.g., "make the first team"; "We made it!"; "She may not make the grade"
  - hyperonyme : achieve, accomplish, attain, reach ; glose : to gain with effort; "she achieved her goal despite setbacks"

### 95. `d7b83fee`

- mot français : « réservation » (nom)
- sens proposé :
  - lemmes anglais : reservation
  - glose : something reserved in advance (as a hotel accommodation or a seat on a plane etc.)
  - hyperonyme : prearrangement ; glose : something arranged in advance

### 96. `1c7d74ee`

- mot français : « axe » (nom)
- sens proposé :
  - lemmes anglais : axis
  - glose : a straight line through a body or figure that satisfies certain conditions
  - hyperonyme : line ; glose : a spatial location defined by a real or imaginary unidimensional extent

### 97. `a1db486b`

- mot français : « mode » (nom)
- sens proposé :
  - lemmes anglais : template, templet, guide
  - glose : a model or standard for making comparisons
  - hyperonyme : model, example ; glose : a representative form or pattern; "I profited from his example"

### 98. `81e8ddb5`

- mot français : « mourir » (verbe)
- sens proposé :
  - lemmes anglais : kill
  - glose : be the source of great pain for; "These new shoes are killing me!"
  - hyperonyme : hurt, ache, suffer ; glose : feel physical pain; "Were you hurting after the accident?"

### 99. `9b584592`

- mot français : « suffoquer » (verbe)
- sens proposé :
  - lemmes anglais : suffocate, stifle, asphyxiate, choke
  - glose : impair the respiration of or obstruct the air passage of; "The foul air was slowly suffocating the children"
  - hyperonyme : obstruct, obturate, impede, occlude, jam, block, close up ; glose : block passage through; "obstruct the path"

### 100. `b22af17a`

- mot français : « bâton » (nom)
- sens proposé :
  - lemmes anglais : stick
  - glose : a small thin branch of a tree
  - hyperonyme : limb, tree branch ; glose : any of the main branches arising from the trunk or a bough of a tree

### 101. `12a652ca`

- mot français : « objurgation » (nom)
- sens proposé :
  - lemmes anglais : chiding, scolding, objurgation, tongue-lashing
  - glose : rebuking a person harshly
  - hyperonyme : rebuke, reproof, reproval, reprehension, reprimand ; glose : an act or expression of criticism and censure; "he had to take the rebuke with a smile on his face"

### 102. `e4d22f13`

- mot français : « noir » (adjectif)
- sens proposé :
  - lemmes anglais : black
  - glose : (of coffee) without cream or sugar
  - sens voisin (adjectif proche) : undiluted ; glose : not diluted; "undiluted milk"; "an undiluted racial strain"

### 103. `3d80ec0c`

- mot français : « céréale » (nom)
- sens proposé :
  - lemmes anglais : grain, food grain, cereal
  - glose : foodstuff prepared from the starchy grains of cereal grasses
  - hyperonyme : foodstuff, food product ; glose : a substance that can be used or prepared for use as food

### 104. `efa02569`

- mot français : « ordonnance » (nom)
- sens proposé :
  - lemmes anglais : Holy Order, Order
  - glose : (usually plural) the status or rank or office of a Christian clergyman in an ecclesiastical hierarchy; "theologians still disagree over whether `bishop' should or should not be a separate Order"
  - hyperonyme : status, position ; glose : the relative position or standing of things or especially persons in a society; "he had the status of a minor"; "the novel attained the status of a classic"; "atheists do not enjoy a favorable position in American life"

### 105. `14ffc96c`

- mot français : « cas instrumental » (adjectif)
- sens proposé :
  - lemmes anglais : implemental, instrumental, subservient
  - glose : serving or acting as a means or aid; "instrumental in solving the crime"
  - sens voisin (adjectif proche) : helpful ; glose : providing assistance or serving a useful function

### 106. `5cd6ed5d`

- mot français : « teinte » (nom)
- sens proposé :
  - lemmes anglais : tad, shade
  - glose : a slight amount or degree of difference; "a tad too expensive"; "not a tad of difference"; "the new model is a shade better than the old one"
  - hyperonyme : small indefinite quantity, small indefinite amount ; glose : an indefinite quantity that is below average size or magnitude

### 107. `f11e07fb`

- mot français : « plinthe » (nom)
- sens proposé :
  - lemmes anglais : pedestal, plinth, footstall
  - glose : an architectural support or base (as for a column or statue)
  - hyperonyme : support ; glose : supporting structure that holds up or provides a foundation; "the statue stood on a marble support"

### 108. `3e3b4c99`

- mot français : « exploitation laitière » (nom)
- sens proposé :
  - lemmes anglais : dairy, dairy farm
  - glose : a farm where dairy products are produced
  - hyperonyme : farm ; glose : workplace consisting of farm buildings and cultivated land as a unit; "it takes several people to work the farm"

### 109. `a8405f8e`

- mot français : « accord » (nom)
- sens proposé :
  - lemmes anglais : agreement
  - glose : the verbal act of agreeing
  - hyperonyme : speech act ; glose : the use of language to perform some act

### 110. `a85f3124`

- mot français : « greffier » (nom)
- sens proposé :
  - lemmes anglais : registrar, record-keeper, recorder
  - glose : someone responsible for keeping records
  - hyperonyme : official, functionary ; glose : a worker who holds or is invested with an office

### 111. `d0dfdcc0`

- mot français : « combinaison » (nom)
- sens proposé :
  - lemmes anglais : overall, boilersuit, boilers suit
  - glose : a loose protective coverall or smock worn over ordinary clothing for dirty work
  - hyperonyme : coverall ; glose : a loose-fitting protective garment that is worn over other clothing

### 112. `abc1e0e8`

- mot français : « pétard » (nom)
- sens proposé :
  - lemmes anglais : gunman, gunslinger, hired gun, gun, gun for hire, triggerman, hit man, hitman, torpedo, shooter
  - glose : a professional killer who uses a gun
  - hyperonyme : murderer, liquidator, manslayer ; glose : a criminal who commits homicide (who performs the unlawful premeditated killing of another human being)

### 113. `8e5d6f2b`

- mot français : « Chinoise » (adjectif)
- sens proposé :
  - lemmes anglais : Chinese
  - glose : of or pertaining to China or its peoples or cultures; "Chinese food"
  - hyperonyme : (aucun)

### 114. `0dcdff47`

- mot français : « orthodoxe » (adjectif)
- sens proposé :
  - lemmes anglais : orthodox
  - glose : adhering to what is commonly accepted; "an orthodox view of the world"
  - sens voisin (adjectif proche) : antiheretical ; glose : opposed to heresy

### 115. `4af5c676`

- mot français : « timon » (nom)
- sens proposé :
  - lemmes anglais : Pole
  - glose : a native or inhabitant of Poland
  - hyperonyme : European ; glose : a native or inhabitant of Europe

