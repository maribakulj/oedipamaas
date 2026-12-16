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

## Lot 7 sur 8

Éléments 688 à 801 de la feuille (114 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_07.json`.

## Éléments (114)

### 688. `ddd73f3b`

- mot français : « firme » (nom)
- sens proposé :
  - lemmes anglais : firm, house, business firm
  - glose : the members of a business organization that owns or operates one or more establishments; "he worked for a brokerage house"
  - hyperonyme : business, concern, business concern, business organization, business organisation ; glose : a commercial or industrial enterprise and the people who constitute it; "he bought his brother's business"; "a small mom-and-pop business"; "a racially integrated business concern"

### 689. `3d8391d2`

- mot français : « effort » (nom)
- sens proposé :
  - lemmes anglais : load
  - glose : the power output of a generator or power plant
  - hyperonyme : electrical power, electric power, wattage ; glose : the product of voltage and current

### 690. `9ac916e6`

- mot français : « moonshine » (nom)
- sens proposé :
  - lemmes anglais : moonlight, moonshine, Moon
  - glose : the light of the Moon; "moonlight is the smuggler's enemy"; "the Moon was bright enough to read by"
  - hyperonyme : light, visible light, visible radiation ; glose : (physics) electromagnetic radiation that can produce a visual sensation; "the light was filtered through a soft glass window"

### 691. `1496c9e2`

- mot français : « renseignement » (nom)
- sens proposé :
  - lemmes anglais : message, content, subject matter, substance
  - glose : what a communication that is about something is about
  - hyperonyme : communication ; glose : something that is communicated by or to or between people or groups

### 692. `29f51be8`

- mot français : « parc » (verbe)
- sens proposé :
  - lemmes anglais : park
  - glose : place temporarily; "park the car in the yard"; "park the children with the in-laws"; "park your bag in this locker"
  - hyperonyme : put, set, place, pose, position, lay ; glose : put into a certain place or abstract location; "Put your things here"; "Set the tray down"; "Set the dogs on the scent of the missing children"; "Place emphasis on a certain point"

### 693. `54d07468`

- mot français : « chose » (nom)
- sens proposé :
  - lemmes anglais : event, case
  - glose : a special set of circumstances; "in that event, the first possibility is excluded"; "it may rain in which case the picnic will be canceled"
  - hyperonyme : circumstance ; glose : a condition that accompanies or influences some event or activity

### 694. `fb2aa3b5`

- mot français : « unité » (nom)
- sens proposé :
  - lemmes anglais : unit, social unit
  - glose : an organization regarded as part of a larger social group; "the coach said the offensive unit did a good job"; "after the battle the soldier had trouble rejoining his unit"
  - hyperonyme : organization, organisation ; glose : a group of people who work together

### 695. `df02bf87`

- mot français : « donner » (verbe)
- sens proposé :
  - lemmes anglais : confer, confabulate, confab, consult
  - glose : have a conference in order to talk something over; "We conferred about a plan of action"
  - hyperonyme : hash out, discuss, talk over ; glose : speak with others about (something); talk (something) over in detail; have a discussion; "We discussed our household budget"

### 696. `e4ed082a`

- mot français : « houille » (nom)
- sens proposé :
  - lemmes anglais : anthracite, anthracite coal, hard coal
  - glose : a hard natural coal that burns slowly and gives intense heat
  - hyperonyme : coal ; glose : fossil fuel consisting of carbonized vegetable matter deposited in the Carboniferous period

### 697. `0645e0c1`

- mot français : « cri » (nom)
- sens proposé :
  - lemmes anglais : belly laugh, sidesplitter, howler, thigh-slapper, scream, wow, riot
  - glose : a joke that seems extremely funny
  - hyperonyme : joke, gag, laugh, jest, jape ; glose : a humorous anecdote or remark intended to provoke laughter; "he told a very funny joke"; "he knows a million gags"; "thanks for the laugh"; "he laughed unpleasantly at his own jest"; "even a schoolboy's jape is supposed to have some ascertainable point"

### 698. `ad20a8d0`

- mot français : « cinéma » (nom)
- sens proposé :
  - lemmes anglais : film, cinema, celluloid
  - glose : a medium that disseminates moving pictures; "theater pieces transferred to celluloid"; "this story would be good cinema"; "film coverage of sporting events"
  - hyperonyme : medium ; glose : a means or instrumentality for storing or communicating information

### 699. `2a4fb820`

- mot français : « spectral » (adjectif)
- sens proposé :
  - lemmes anglais : spectral
  - glose : of or relating to a spectrum; "spectral colors"; "spectral analysis"
  - hyperonyme : (aucun)

### 700. `bd37b88b`

- mot français : « aménité » (nom)
- sens proposé :
  - lemmes anglais : agreeableness, amenity
  - glose : pleasantness resulting from agreeable conditions; "a well trained staff saw to the agreeableness of our accommodations"; "he discovered the amenities of reading at an early age"
  - hyperonyme : pleasantness, sweetness ; glose : the quality of giving pleasure; "he was charmed by the sweetness of her manner"; "the pleasantness of a cool breeze on a hot summer day"

### 701. `0a9343df`

- mot français : « traditionnel » (adjectif)
- sens proposé :
  - lemmes anglais : traditional
  - glose : pertaining to time-honored orthodox doctrines; "the simple security of traditional assumptions has vanished"
  - sens voisin (adjectif proche) : orthodox ; glose : adhering to what is commonly accepted; "an orthodox view of the world"

### 702. `9f337f40`

- mot français : « organigramme » (nom)
- sens proposé :
  - lemmes anglais : organization chart
  - glose : a chart showing the lines of responsibility between departments of a large organization
  - hyperonyme : chart ; glose : a visual display of information

### 703. `81dd2118`

- mot français : « sceau » (nom)
- sens proposé :
  - lemmes anglais : seal
  - glose : any of numerous marine mammals that come on shore to breed; chiefly of cold regions
  - hyperonyme : pinniped mammal, pinniped, pinnatiped ; glose : aquatic carnivorous mammal having a streamlined body specialized for swimming with limbs modified as flippers

### 704. `aab108c9`

- mot français : « Juges » (nom)
- sens proposé :
  - lemmes anglais : Judges, Book of Judges
  - glose : a book of the Old Testament that tells the history of Israel under the leaders known as judges
  - hyperonyme : (aucun)

### 705. `8c9a9f7a`

- mot français : « vague » (nom)
- sens proposé :
  - lemmes anglais : Wave
  - glose : a member of the women's reserve of the United States Navy; originally organized during World War II but now no longer a separate branch
  - hyperonyme : reservist ; glose : a member of a military reserve
  - hyperonyme : woman, adult female ; glose : an adult female person (as opposed to a man); "the woman kept house while the man hunted"

### 706. `d189a135`

- mot français : « bizut » (adjectif)
- sens proposé :
  - lemmes anglais : freshman, first-year
  - glose : used of a person in the first year of an experience (especially in United States high school or college); "a freshman senator"; "freshman year in high school or college"
  - sens voisin (adjectif proche) : first ; glose : preceding all others in time or space or degree; "the first house on the right"; "the first day of spring"; "his first political race"; "her first baby"; "the first time"; "the first meetings of the new party"; "the first phase of his training"

### 707. `bce20379`

- mot français : « plantation » (nom)
- sens proposé :
  - lemmes anglais : Plantation
  - glose : a newly established colony (especially in the colonization of North America); "the practice of sending convicted criminals to serve on the Plantations was common in the 17th century"
  - hyperonyme : colony, settlement ; glose : a body of people who settle far from home but maintain ties with their homeland; inhabitants remain nationals of their home state but are not literally under the home state's system of government; "the American colony in Paris"

### 708. `13772d51`

- mot français : « labeur » (nom)
- sens proposé :
  - lemmes anglais : British Labour Party, Labour Party, Labour, Labor
  - glose : a political party formed in Great Britain in 1900; characterized by the promotion of labor's interests and formerly the socialization of key industries
  - hyperonyme : labor party, labour party ; glose : a left-of-center political party formed to represent the interest of ordinary working people

### 709. `932f15ac`

- mot français : « mode » (nom)
- sens proposé :
  - lemmes anglais : blueprint, design, pattern
  - glose : something intended as a guide for making something else; "a blueprint for a house"; "a pattern for a skirt"
  - hyperonyme : plan, program, programme ; glose : a series of steps to be carried out or goals to be accomplished; "they drew up a six-step plan"; "they discussed plans for a new bond issue"

### 710. `65d5eb0d`

- mot français : « fer à repasser » (nom)
- sens proposé :
  - lemmes anglais : iron, branding iron
  - glose : implement used to brand live stock
  - hyperonyme : implement ; glose : instrumentation (a piece of equipment or tool) used to effect an end

### 711. `3c75016d`

- mot français : « attarder » (verbe)
- sens proposé :
  - lemmes anglais : loiter, lounge, footle, lollygag, loaf, lallygag, hang around, mess about, tarry, linger, lurk, mill about, mill around
  - glose : be about; "The high school students like to loiter in the Central Square"; "Who is this man that is hanging around the department?"
  - hyperonyme : be ; glose : have the quality of being; (copula, used with an adjective or a predicate noun); "John is rich"; "This is not a good answer"

### 712. `46b3f816`

- mot français : « dépression » (nom)
- sens proposé :
  - lemmes anglais : blues, blue devils, megrims, vapors, vapours
  - glose : a state of depression; "he had a bad case of the blues"
  - hyperonyme : depression ; glose : a mental state characterized by a pessimistic sense of inadequacy and a despondent lack of activity

### 713. `c39f350f`

- mot français : « instauration » (nom)
- sens proposé :
  - lemmes anglais : initiation, founding, foundation, institution, origination, creation, innovation, introduction, instauration
  - glose : the act of starting something for the first time; introducing something new; "she looked forward to her initiation as an adult"; "the foundation of a new scientific society"
  - hyperonyme : beginning, start, commencement ; glose : the act of starting something; "he was responsible for the beginning of negotiations"

### 714. `e123075e`

- mot français : « croisé » (nom)
- sens proposé :
  - lemmes anglais : Crusader
  - glose : a warrior who engages in a holy war; "the Crusaders tried to recapture the Holy Land from the Muslims"
  - hyperonyme : warrior ; glose : someone engaged in or experienced in warfare

### 715. `de92259a`

- mot français : « abruti » (nom)
- sens proposé :
  - lemmes anglais : nincompoop, poop, ninny
  - glose : a stupid foolish person
  - hyperonyme : simpleton, simple ; glose : a person lacking intelligence or common sense

### 716. `f8cd25fd`

- mot français : « sexe » (nom)
- sens proposé :
  - lemmes anglais : sex
  - glose : either of the two categories (male or female) into which most organisms are divided; "the war between the sexes"
  - hyperonyme : class, category, family ; glose : a collection of things sharing a common attribute; "there are two classes of detergents"

### 717. `1deb14c6`

- mot français : « mathématique » (adjectif)
- sens proposé :
  - lemmes anglais : mathematical
  - glose : of or pertaining to or of the nature of mathematics; "a mathematical textbook"; "slide rules and other mathematical instruments"; "a mathematical solution to a problem"; "mathematical proof"
  - hyperonyme : (aucun)

### 718. `a9285314`

- mot français : « agneau » (nom)
- sens proposé :
  - lemmes anglais : lamb
  - glose : the flesh of a young domestic sheep eaten as food
  - hyperonyme : meat ; glose : the flesh of animals (including fishes and birds and snails) used as food

### 719. `1085f0e5`

- mot français : « gemme » (nom)
- sens proposé :
  - lemmes anglais : jewel, gem, precious stone
  - glose : a precious or semiprecious stone incorporated into a piece of jewelry
  - hyperonyme : jewelry, jewellery ; glose : an adornment (as a bracelet or ring or necklace) made of precious metals and set with gems (or imitation gems)

### 720. `94e2bbfa`

- mot français : « céramique » (nom)
- sens proposé :
  - lemmes anglais : ceramic
  - glose : an artifact made of hard brittle material produced from nonmetallic minerals by firing at high temperatures
  - hyperonyme : instrumentality, instrumentation ; glose : an artifact (or system of artifacts) that is instrumental in accomplishing some end

### 721. `eab88cae`

- mot français : « Herbert Ernst Karl Frahm » (nom)
- sens proposé :
  - lemmes anglais : Brandt, Willy Brandt
  - glose : German statesman who as chancellor of West Germany worked to reduce tensions with eastern Europe (1913-1992)
  - hyperonyme : (aucun)

### 722. `cb72a8ad`

- mot français : « nom » (nom)
- sens proposé :
  - lemmes anglais : name
  - glose : a person's reputation; "he wanted to protect his good name"
  - hyperonyme : repute, reputation ; glose : the state of being held in high esteem and honor

### 723. `90b6cdf0`

- mot français : « main » (nom)
- sens proposé :
  - lemmes anglais : hand
  - glose : a position given by its location to the side of an object; "objections were voiced on every hand"
  - hyperonyme : side ; glose : a place within a region identified relative to a center or reference location; "they always sat on the right side of the church"; "he never left my side"

### 724. `b864ff48`

- mot français : « homme » (nom)
- sens proposé :
  - lemmes anglais : youth
  - glose : the time of life between childhood and maturity
  - hyperonyme : time of life ; glose : a period of time during which a person is normally in a particular life state

### 725. `629ff813`

- mot français : « sabbat » (nom)
- sens proposé :
  - lemmes anglais : Sabbath
  - glose : a day of rest and worship: Sunday for most Christians; Saturday for the Jews and a few Christians; Friday for Muslims
  - hyperonyme : rest day, day of rest ; glose : a day set aside for rest

### 726. `7d06265a`

- mot français : « interdiction » (nom)
- sens proposé :
  - lemmes anglais : prohibition, ban, proscription
  - glose : a decree that prohibits something
  - hyperonyme : decree, edict, fiat, order, rescript ; glose : a legally binding command or decision entered on the court record (as if issued by a court or judge); "a friend in New Mexico said that the order caused no trouble out there"

### 727. `cca809db`

- mot français : « lance » (nom)
- sens proposé :
  - lemmes anglais : spear, lance, shaft
  - glose : a long pointed rod used as a tool or weapon
  - hyperonyme : weapon, arm, weapon system ; glose : any instrument or instrumentality used in fighting or hunting; "he was licensed to carry a weapon"

### 728. `f9faf0bc`

- mot français : « permis » (nom)
- sens proposé :
  - lemmes anglais : dispensation
  - glose : a share that has been dispensed or distributed
  - hyperonyme : share, portion, part, percentage ; glose : assets belonging to or due to or contributed by an individual person or group; "he wanted his share in cash"

### 729. `87d7a82f`

- mot français : « donner » (verbe)
- sens proposé :
  - lemmes anglais : pass
  - glose : accept or judge as acceptable; "The teacher passed the student although he was weak"
  - hyperonyme : evaluate, pass judgment, judge ; glose : form a critical opinion of; "I cannot judge some works of modern art"; "How do you evaluate this grant proposal?" "We shouldn't pass judgment on other people"

### 730. `9b1aef01`

- mot français : « dérober » (verbe)
- sens proposé :
  - lemmes anglais : pilfer, cabbage, purloin, pinch, abstract, snarf, swipe, hook, sneak, filch, nobble, lift
  - glose : make off with belongings of others
  - hyperonyme : steal ; glose : take without the owner's consent; "Someone stole my wallet on the train"; "This author stole entire paragraphs from my dissertation"

### 731. `fc8ca140`

- mot français : « brebis » (nom)
- sens proposé :
  - lemmes anglais : troop, flock
  - glose : an orderly crowd; "a troop of children"
  - hyperonyme : crowd ; glose : a large number of things or people considered together; "a crowd of insects assembled around the flowers"

### 732. `e9277bb8`

- mot français : « accepter » (verbe)
- sens proposé :
  - lemmes anglais : bear, take over, accept, assume
  - glose : take on as one's own the expenses or debts of another person; "I'll accept the charges"; "She agreed to bear the responsibility"
  - hyperonyme : take ; glose : take into one's possession; "We are taking an orphan from Romania"; "I'll take three salmon steaks"

### 733. `fa147fae`

- mot français : « Mat / mat » (nom)
- sens proposé :
  - lemmes anglais : abdominal, abdominal muscle, ab
  - glose : the muscles of the abdomen
  - hyperonyme : skeletal muscle, striated muscle ; glose : a muscle that is connected at either or both ends to a bone and so move parts of the skeleton; a muscle that is characterized by transverse stripes

### 734. `e58a2b73`

- mot français : « simulation » (nom)
- sens proposé :
  - lemmes anglais : model, simulation
  - glose : representation of something (sometimes on a smaller scale)
  - hyperonyme : representation ; glose : a creation that is a visual or tangible rendering of someone or something

### 735. `d2558b67`

- mot français : « bienveillance » (nom)
- sens proposé :
  - lemmes anglais : kindheartedness, kind-heartedness
  - glose : sympathy arising from a kind heart
  - hyperonyme : sympathy, fellow feeling ; glose : sharing the feelings of others (especially feelings of sorrow or anguish)

### 736. `9ac54104`

- mot français : « territoire » (nom)
- sens proposé :
  - lemmes anglais : turf
  - glose : range of jurisdiction or influence; "a bureaucracy...chiefly concerned with turf...and protecting the retirement system"
  - hyperonyme : jurisdiction ; glose : in law; the territory within which power can be exercised

### 737. `8db63032`

- mot français : « pas » (nom)
- sens proposé :
  - lemmes anglais : no
  - glose : a negative; "his no was loud and clear"
  - hyperonyme : negative ; glose : a reply of denial; "he answered in the negative"

### 738. `5281e065`

- mot français : « cinétique » (adjectif)
- sens proposé :
  - lemmes anglais : energizing, energising, kinetic
  - glose : supplying motive force; "the complex civilization of which Rome was the kinetic center"- H.O.Taylor
  - sens voisin (adjectif proche) : dynamic, dynamical ; glose : characterized by action or forcefulness or force of personality; "a dynamic market"; "a dynamic speaker"; "the dynamic president of the firm"

### 739. `684b3353`

- mot français : « culte » (nom)
- sens proposé :
  - lemmes anglais : cult
  - glose : followers of an exclusive system of religious beliefs and practices
  - hyperonyme : religion, faith, organized religion ; glose : an institution to express belief in a divine power; "he was raised in the Baptist religion"; "a member of his own faith contradicted him"

### 740. `57a3452a`

- mot français : « étendre » (verbe)
- sens proposé :
  - lemmes anglais : diffuse, spread, spread out, fan out
  - glose : move outward; "The soldiers fanned out"
  - hyperonyme : spread, distribute ; glose : distribute or disperse widely; "The invaders spread their language all over the country"

### 741. `17667c2c`

- mot français : « sinus » (nom)
- sens proposé :
  - lemmes anglais : sine, sin
  - glose : ratio of the length of the side opposite the given angle to the length of the hypotenuse of a right-angled triangle
  - hyperonyme : trigonometric function, circular function ; glose : function of an angle expressed as a ratio of the length of the sides of right-angled triangle containing the angle

### 742. `88ddca23`

- mot français : « barrot » (nom)
- sens proposé :
  - lemmes anglais : beam
  - glose : long thick piece of wood or metal or concrete, etc., used in construction
  - hyperonyme : piece ; glose : a separate part of a whole; "an important piece of the evidence"
  - hyperonyme : structural member ; glose : support that is a constituent part of any structure or building

### 743. `dcce275c`

- mot français : « objectif » (nom)
- sens proposé :
  - lemmes anglais : purpose, intent, intention, aim, design
  - glose : an anticipated outcome that is intended or that guides your planned actions; "his intent was to provide a new translation"; "good intentions are not enough"; "it was created with the conscious aim of answering immediate needs"; "he made no secret of his designs"
  - hyperonyme : goal, end ; glose : the state of affairs that a plan is intended to achieve and that (when achieved) terminates behavior intended to achieve it; "the ends justify the means"

### 744. `7f14b1dc`

- mot français : « endroit » (nom)
- sens proposé :
  - lemmes anglais : airfield, landing field, flying field, field
  - glose : a place where planes take off and land
  - hyperonyme : facility, installation ; glose : a building or place that provides a particular service or is used for a particular industry; "the assembly plant is an enormous facility"

### 745. `9f326565`

- mot français : « matériel » (nom)
- sens proposé :
  - lemmes anglais : hardware, computer hardware
  - glose : (computer science) the mechanical, magnetic, electronic, and electrical components making up a computer system
  - hyperonyme : component, constituent, element ; glose : an artifact that is one of the individual parts of which a composite entity is made up; especially a part that can be separated from or attached to a system; "spare components for cars"; "a component or constituent element of a system"

### 746. `1f9887d4`

- mot français : « tonalité » (nom)
- sens proposé :
  - lemmes anglais : tone, whole tone, step, whole step
  - glose : a musical interval of two semitones
  - hyperonyme : interval, musical interval ; glose : the difference in pitch between two notes

### 747. `d0409b54`

- mot français : « logiciel » (nom)
- sens proposé :
  - lemmes anglais : software, software program, computer software, software system, software package, package
  - glose : (computer science) written programs or procedures or rules and associated documentation pertaining to the operation of a computer system and that are stored in read/write memory; "the market for software is expected to expand"
  - hyperonyme : code, computer code ; glose : (computer science) the symbolic arrangement of data or instructions in a computer program or the set of such instructions

### 748. `88c11da2`

- mot français : « Tchécoslovaque / tchécoslovaque » (nom)
- sens proposé :
  - lemmes anglais : Czechoslovakian, Czechoslovak, Czech
  - glose : a native or inhabitant of the former republic of Czechoslovakia
  - hyperonyme : European ; glose : a native or inhabitant of Europe

### 749. `9d952418`

- mot français : « vitre » (nom)
- sens proposé :
  - lemmes anglais : glass
  - glose : glassware collectively; "She collected old glass"
  - hyperonyme : glassware, glasswork ; glose : an article of tableware made of glass

### 750. `0aeef61c`

- mot français : « won » (nom)
- sens proposé :
  - lemmes anglais : North Korean won, won
  - glose : the basic unit of money in North Korea
  - hyperonyme : North Korean monetary unit ; glose : monetary unit in North Korea

### 751. `bda3aadf`

- mot français : « flibustier » (nom)
- sens proposé :
  - lemmes anglais : plunderer, pillager, looter, spoiler, despoiler, raider, freebooter
  - glose : someone who takes spoils or plunder (as in war)
  - hyperonyme : thief, stealer ; glose : a criminal who takes property belonging to someone else with the intention of keeping it or selling it

### 752. `22ba967b`

- mot français : « armature » (nom)
- sens proposé :
  - lemmes anglais : model, theoretical account, framework
  - glose : a hypothetical description of a complex entity or process; "the computer program was based on a model of the circulatory and respiratory systems"
  - hyperonyme : hypothesis, possibility, theory ; glose : a tentative insight into the natural world; a concept that is not yet verified but that if true would explain certain facts or phenomena; "a scientific hypothesis that survives experimental testing becomes a scientific theory"; "he proposed a fresh theory of alkalis that later was accepted in chemical practices"

### 753. `bdf9fdd0`

- mot français : « étudiant » (nom)
- sens proposé :
  - lemmes anglais : student, pupil, educatee
  - glose : a learner who is enrolled in an educational institution
  - hyperonyme : enrollee ; glose : a person who enrolls in (or is enrolled in) a class or course of study

### 754. `085bad82`

- mot français : « Bel / bel » (nom)
- sens proposé :
  - lemmes anglais : Bel
  - glose : Babylonian god of the earth; one of the supreme triad including Anu and Ea; earlier identified with En-lil
  - hyperonyme : (aucun)

### 755. `ced23a4d`

- mot français : « Grâce / grâce » (nom)
- sens proposé :
  - lemmes anglais : Grace
  - glose : (Greek mythology) one of three sisters who were the givers of beauty and charm; a favorite subject for sculptors
  - hyperonyme : Greek deity ; glose : a deity worshipped by the ancient Greeks

### 756. `cb6428ea`

- mot français : « quinzième » (adjectif)
- sens proposé :
  - lemmes anglais : fifteenth, 15th
  - glose : coming next after the fourteenth and just before the sixteenth in position
  - sens voisin (adjectif proche) : ordinal ; glose : being or denoting a numerical order in a series; "ordinal numbers"; "held an ordinal rank of seventh"

### 757. `fece9246`

- mot français : « partir » (verbe)
- sens proposé :
  - lemmes anglais : impart, leave, give, pass on
  - glose : transmit (knowledge or skills); "give a secret to the Russians"; "leave your name and address here"; "impart a new skill to the students"
  - hyperonyme : tell ; glose : let something be known; "Tell them that you will be late"

### 758. `0ba315d4`

- mot français : « bleuet » (nom)
- sens proposé :
  - lemmes anglais : blueberry, blueberry bush
  - glose : any of numerous shrubs of the genus Vaccinium bearing blueberries
  - hyperonyme : shrub, bush ; glose : a low woody perennial plant usually having several major stems

### 759. `d3556fb9`

- mot français : « pride » (nom)
- sens proposé :
  - lemmes anglais : pride
  - glose : satisfaction with your (or another's) achievements; "he takes pride in his son's success"
  - hyperonyme : satisfaction ; glose : the contentment one feels when one has fulfilled a desire, need, or expectation; "the chef tasted the sauce with great satisfaction"

### 760. `59f8b59c`

- mot français : « malaise » (nom)
- sens proposé :
  - lemmes anglais : malaise, unease, uneasiness
  - glose : physical discomfort (as mild sickness or depression)
  - hyperonyme : discomfort, uncomfortableness ; glose : the state of being tense and feeling pain

### 761. `2a45ebc8`

- mot français : « disharmonie » (nom)
- sens proposé :
  - lemmes anglais : disharmony, inharmoniousness
  - glose : a lack of harmony
  - hyperonyme : dissonance ; glose : disagreeable sounds

### 762. `15c95e64`

- mot français : « concordance » (nom)
- sens proposé :
  - lemmes anglais : Concord
  - glose : town in eastern Massachusetts near Boston where the first battle of the American Revolution was fought
  - hyperonyme : (aucun)

### 763. `d993ab31`

- mot français : « combustible fossile » (nom)
- sens proposé :
  - lemmes anglais : fossil fuel
  - glose : fuel consisting of the remains of organisms preserved in rocks in the earth's crust with high carbon and hydrogen content
  - hyperonyme : fuel ; glose : a substance that can be consumed to produce energy; "more fuel is needed during the winter months"; "they developed alternative fuels for aircraft"

### 764. `077a9916`

- mot français : « Chien / chien » (nom)
- sens proposé :
  - lemmes anglais : dog
  - glose : informal term for a man; "you lucky dog"
  - hyperonyme : chap, fellow, feller, fella, lad, gent, blighter, cuss, bloke ; glose : a boy or man; "that chap is your host"; "there's a fellow at the door"; "he's a likable cuss"; "he's a good bloke"

### 765. `ada779a1`

- mot français : « carré » (nom)
- sens proposé :
  - lemmes anglais : rack
  - glose : rib section of a forequarter of veal or pork or especially lamb or mutton
  - hyperonyme : cut, cut of meat ; glose : a piece of meat that has been cut from an animal carcass

### 766. `c384d6d6`

- mot français : « formidable » (adjectif)
- sens proposé :
  - lemmes anglais : brilliant, glorious, magnificent, splendid
  - glose : characterized by grandeur; "the brilliant court life at Versailles"; "a glorious work of art"; "magnificent cathedrals"; "the splendid coronation ceremony"
  - sens voisin (adjectif proche) : impressive ; glose : making a strong or vivid impression; "an impressive ceremony"

### 767. `1a4836dd`

- mot français : « courir » (verbe)
- sens proposé :
  - lemmes anglais : run
  - glose : move about freely and without restraint, or act as if running around in an uncontrolled way; "who are these people running around in the building?"; "She runs around telling everyone of her troubles"; "let the dogs run free"
  - hyperonyme : travel, go, move, locomote ; glose : change location; move, travel, or proceed, also metaphorically; "How fast does your new car go?"; "We travelled from Rome to Naples by bus"; "The policemen went from door to door looking for the suspect"; "The soldiers moved towards the city in an attempt to take it before night fell"; "news travelled fast"

### 768. `ab35ab30`

- mot français : « maisonnette » (nom)
- sens proposé :
  - lemmes anglais : maisonette, maisonnette
  - glose : a small house
  - hyperonyme : house ; glose : a dwelling that serves as living quarters for one or more families; "he has a house on Cape Cod"; "she felt she had to get out of the house"

### 769. `ef2c3092`

- mot français : « consommation » (nom)
- sens proposé :
  - lemmes anglais : drink, drinking, boozing, drunkenness, crapulence
  - glose : the act of drinking alcoholic beverages to excess; "drink was his downfall"
  - hyperonyme : intemperance, intemperateness ; glose : consumption of alcoholic drinks

### 770. `5216a6fe`

- mot français : « point » (verbe)
- sens proposé :
  - lemmes anglais : sharpen, taper, point
  - glose : give a point to; "The candles are tapered"
  - hyperonyme : change shape, change form, deform ; glose : assume a different shape or form

### 771. `49715cfa`

- mot français : « axe » (nom)
- sens proposé :
  - lemmes anglais : axle
  - glose : a shaft on which a wheel rotates
  - hyperonyme : shaft ; glose : a long rod or pole (especially the handle of an implement or the body of a weapon like a spear or arrow)

### 772. `178fbfc9`

- mot français : « Hongrois / hongrois » (nom)
- sens proposé :
  - lemmes anglais : Hungarian, Magyar
  - glose : the official language of Hungary (also spoken in Rumania); belongs to the Ugric family of languages
  - hyperonyme : Ugric, Ugrian ; glose : one of the two branches of the Finno-Ugric family of languages; spoken in Hungary and northwestern Siberia

### 773. `76fda21b`

- mot français : « barre » (nom)
- sens proposé :
  - lemmes anglais : wheel
  - glose : a simple machine consisting of a circular frame with spokes (or a solid disc) that can rotate on a shaft or axle (as in vehicles or other machines)
  - hyperonyme : machine, simple machine ; glose : a device for overcoming resistance at one point by applying force at some other point

### 774. `ef4ad1e0`

- mot français : « rhume » (adjectif)
- sens proposé :
  - lemmes anglais : cold, frigid
  - glose : sexually unresponsive; "was cold to his advances"; "a frigid woman"
  - sens voisin (adjectif proche) : unloving ; glose : not giving or reciprocating affection

### 775. `5cd44494`

- mot français : « tribut » (nom)
- sens proposé :
  - lemmes anglais : cost
  - glose : the total spent for goods or services including money and time and labor
  - hyperonyme : outgo, spending, expenditure, outlay ; glose : money paid out; an amount spent

### 776. `7f885bfe`

- mot français : « canon » (nom)
- sens proposé :
  - lemmes anglais : round
  - glose : (often plural) a series of professional calls (usually in a set order); "the doctor goes on his rounds first thing every morning"; "the postman's rounds"; "we enjoyed our round of the local bars"
  - hyperonyme : call ; glose : a visit in an official or professional capacity; "the pastor's calls on his parishioners"; "the salesman's call on a customer"

### 777. `d900e402`

- mot français : « sorcellerie » (nom)
- sens proposé :
  - lemmes anglais : sorcery, black magic, black art, necromancy
  - glose : the belief in magical spells that harness occult forces or evil spirits to produce unnatural effects in the world
  - hyperonyme : magic, thaumaturgy ; glose : any art that invokes supernatural powers

### 778. `4035e68f`

- mot français : « bourgeon » (nom)
- sens proposé :
  - lemmes anglais : acne
  - glose : an inflammatory disease involving the sebaceous glands of the skin; characterized by papules or pustules or comedones
  - hyperonyme : inflammatory disease ; glose : a disease characterized by inflammation
  - hyperonyme : skin disease, disease of the skin, skin disorder ; glose : a disease affecting the skin

### 779. `77c4af0d`

- mot français : « potager » (nom)
- sens proposé :
  - lemmes anglais : garden
  - glose : a yard or lawn adjoining a house
  - hyperonyme : yard, grounds, curtilage ; glose : the enclosed land around a house or other building; "it was a small house with almost no yard"

### 780. `2e76c5da`

- mot français : « insérer » (verbe)
- sens proposé :
  - lemmes anglais : slip in, stick in, sneak in, insert
  - glose : insert casually; "She slipped in a reference to her own work"
  - hyperonyme : add, append, supply ; glose : state or say further; "`It doesn't matter,' he supplied"

### 781. `d9ce6183`

- mot français : « socket » (nom)
- sens proposé :
  - lemmes anglais : socket
  - glose : a bony hollow into which a structure fits
  - hyperonyme : cavity, bodily cavity, cavum ; glose : (anatomy) a natural hollow or sinus within the body

### 782. `7489b2fe`

- mot français : « poule » (nom)
- sens proposé :
  - lemmes anglais : hen
  - glose : adult female bird
  - hyperonyme : bird ; glose : warm-blooded egg-laying vertebrates characterized by feathers and forelimbs modified as wings

### 783. `480ac24e`

- mot français : « motif » (nom)
- sens proposé :
  - lemmes anglais : cause, reason, grounds
  - glose : a justification for something existing or happening; "he had no cause to complain"; "they had good reason to rejoice"
  - hyperonyme : justification ; glose : a statement in explanation of some action or belief

### 784. `cf500590`

- mot français : « témoigner » (verbe)
- sens proposé :
  - lemmes anglais : testify, attest, take the stand, bear witness
  - glose : give testimony in a court of law
  - hyperonyme : declare ; glose : state emphatically and authoritatively; "He declared that he needed more money to carry out the task he was charged with"

### 785. `cf82e609`

- mot français : « matériel » (nom)
- sens proposé :
  - lemmes anglais : material
  - glose : things needed for doing or making something; "writing materials"; "useful teaching materials"
  - hyperonyme : equipment ; glose : an instrumentality needed for an undertaking or to perform a service

### 786. `94f3402b`

- mot français : « composer » (verbe)
- sens proposé :
  - lemmes anglais : dwell, consist, lie, lie in
  - glose : originate (in); "The problems dwell in the social injustices in this country"
  - hyperonyme : exist, be ; glose : have an existence, be extant; "Is there a God?"

### 787. `ed63d045`

- mot français : « milieu » (nom)
- sens proposé :
  - lemmes anglais : center, centre, midpoint
  - glose : a point equidistant from the ends of a line or the extremities of a figure
  - hyperonyme : point ; glose : the precise location of something; a spatially limited location; "she walked to a point where she could survey the whole street"

### 788. `bf397f92`

- mot français : « patron » (nom)
- sens proposé :
  - lemmes anglais : owner, proprietor
  - glose : (law) someone who owns (is legal possessor of) a business; "he is the owner of a chain of restaurants"
  - hyperonyme : businessman, man of affairs ; glose : a person engaged in commercial or industrial business (especially an owner or executive)

### 789. `ac026020`

- mot français : « large » (adjectif)
- sens proposé :
  - lemmes anglais : abundant
  - glose : present in great quantity; "an abundant supply of water"
  - sens voisin (adjectif proche) : abounding, galore ; glose : existing in abundance; "abounding confidence"; "whiskey galore"

### 790. `48bcf221`

- mot français : « fonction » (nom)
- sens proposé :
  - lemmes anglais : capability, capacity
  - glose : the susceptibility of something to a particular treatment; "the capability of a metal to be fused"
  - hyperonyme : susceptibility, susceptibleness ; glose : the state of being susceptible; easily affected

### 791. `c5cfb3ba`

- mot français : « agitateur » (nom)
- sens proposé :
  - lemmes anglais : scaremonger, stirrer
  - glose : a person who spreads frightening rumors and stirs up trouble
  - hyperonyme : alarmist ; glose : a person who alarms others needlessly

### 792. `407f0fda`

- mot français : « praxis » (nom)
- sens proposé :
  - lemmes anglais : practice, praxis
  - glose : translating an idea into action; "a hard theory to put into practice"; "differences between theory and praxis of communism"
  - hyperonyme : implementation, effectuation ; glose : the act of implementing (providing a practical means for accomplishing something); carrying into effect

### 793. `8e721362`

- mot français : « hyperpigmentation » (nom)
- sens proposé :
  - lemmes anglais : hyperpigmentation
  - glose : unusual darkening of the skin
  - hyperonyme : physical condition, physiological state, physiological condition ; glose : the condition or state of the body or bodily functions

### 794. `abcce179`

- mot français : « redoutable » (adjectif)
- sens proposé :
  - lemmes anglais : insecure, unsafe
  - glose : lacking in security or safety; "his fortune was increasingly insecure"; "an insecure future"
  - sens voisin (adjectif proche) : precarious, shaky ; glose : not secure; beset with difficulties; "a shaky marriage"

### 795. `c6062ec0`

- mot français : « mettre » (verbe)
- sens proposé :
  - lemmes anglais : update
  - glose : bring up to date; supply with recent information
  - hyperonyme : inform ; glose : impart knowledge of some fact, state or affairs, or event to; "I informed him of his rights"

### 796. `a5885b8b`

- mot français : « PAT / pat » (nom)
- sens proposé :
  - lemmes anglais : pat, rap, tap
  - glose : the sound made by a gentle blow
  - hyperonyme : sound ; glose : the sudden occurrence of an audible event; "the sound awakened them"

### 797. `df274260`

- mot français : « tremplin » (nom)
- sens proposé :
  - lemmes anglais : stone
  - glose : an avoirdupois unit used to measure the weight of a human body; equal to 14 pounds; "a heavy chap who must have weighed more than twenty stone"
  - hyperonyme : avoirdupois unit ; glose : any of the units of the avoirdupois system of weights

### 798. `1b4ea10d`

- mot français : « module » (nom)
- sens proposé :
  - lemmes anglais : modulus
  - glose : the absolute value of a complex number
  - hyperonyme : absolute value, numerical value ; glose : a real number regardless of its sign

### 799. `2a595d57`

- mot français : « payer » (verbe)
- sens proposé :
  - lemmes anglais : pay
  - glose : make a compensation for; "a favor that cannot be paid back"
  - hyperonyme : requite, repay ; glose : make repayment for or return something

### 800. `3ee31fd4`

- mot français : « prémisse » (nom)
- sens proposé :
  - lemmes anglais : premise, premiss, assumption
  - glose : a statement that is assumed to be true and from which a conclusion can be drawn; "on the assumption that he has been injured we can infer that he will not to play"
  - hyperonyme : postulate, posit ; glose : (logic) a proposition that is accepted as true in order to provide a basis for logical reasoning

### 801. `1744cc05`

- mot français : « parcelle » (nom)
- sens proposé :
  - lemmes anglais : lot
  - glose : a parcel of land having fixed boundaries; "he bought a lot on the lake"
  - hyperonyme : tract, piece of land, piece of ground, parcel of land, parcel ; glose : an extended area of land

