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

## Lot 6 sur 8

Éléments 574 à 687 de la feuille (114 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_06.json`.

## Éléments (114)

### 574. `66bf7eb3`

- mot français : « gala » (nom)
- sens proposé :
  - lemmes anglais : gala, gala affair, jamboree, blowout
  - glose : a gay festivity
  - hyperonyme : celebration, festivity ; glose : any joyous diversion

### 575. `999e998b`

- mot français : « lépreux » (adjectif)
- sens proposé :
  - lemmes anglais : leprous
  - glose : relating to or resembling or having leprosy
  - hyperonyme : (aucun)

### 576. `5f8a69c6`

- mot français : « feinte » (nom)
- sens proposé :
  - lemmes anglais : ruse, artifice
  - glose : a deceptive maneuver (especially to avoid capture)
  - hyperonyme : maneuver, manoeuvre, tactical maneuver, tactical manoeuvre ; glose : a move made to gain a tactical end

### 577. `cbc1b3cb`

- mot français : « Géant / géant » (nom)
- sens proposé :
  - lemmes anglais : giant, goliath, behemoth, monster, colossus
  - glose : someone or something that is abnormally large and powerful
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 578. `3343eb8d`

- mot français : « abord » (nom)
- sens proposé :
  - lemmes anglais : connection, connexion
  - glose : shifting from one form of transportation to another; "the plane was late and he missed his connection in Atlanta"
  - hyperonyme : transportation, transport, transfer, transferral, conveyance ; glose : the act of moving something from one location to another

### 579. `528ffa7a`

- mot français : « surréaliste » (nom)
- sens proposé :
  - lemmes anglais : surrealist
  - glose : an artist who is a member of the movement called surrealism
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 580. `eb37e728`

- mot français : « constipation » (nom)
- sens proposé :
  - lemmes anglais : constipation, irregularity
  - glose : irregular and infrequent or difficult evacuation of the bowels; can be a symptom of intestinal obstruction or diverticulitis
  - hyperonyme : symptom ; glose : (medicine) any sensation or change in bodily function that is experienced by a patient and is associated with a particular disease

### 581. `38d67ace`

- mot français : « arrestation » (nom)
- sens proposé :
  - lemmes anglais : arrest, check, halt, hitch, stay, stop, stoppage
  - glose : the state of inactivity following an interruption; "the negotiations were in arrest"; "held them in check"; "during the halt he got some lunch"; "the momentary stay enabled him to escape the blow"; "he spent the entire stop in his seat"
  - hyperonyme : inaction, inactivity, inactiveness ; glose : the state of being inactive

### 582. `8829a0a1`

- mot français : « impératoire » (nom)
- sens proposé :
  - lemmes anglais : astrantia, masterwort
  - glose : any plant of the genus Astrantia
  - hyperonyme : herb, herbaceous plant ; glose : a plant lacking a permanent woody stem; many are flowering garden plants or potherbs; some having medicinal properties; some are pests

### 583. `a90f3093`

- mot français : « camarilla » (nom)
- sens proposé :
  - lemmes anglais : cabal, faction, junto, camarilla
  - glose : a clique (often secret) that seeks power usually through intrigue
  - hyperonyme : clique, coterie, ingroup, inner circle, pack, camp ; glose : an exclusive circle of people with a common purpose

### 584. `afa84b22`

- mot français : « koudou » (nom)
- sens proposé :
  - lemmes anglais : kudu, koodoo, koudou
  - glose : either of two spiral-horned antelopes of the African bush
  - hyperonyme : antelope ; glose : graceful Old World ruminant with long legs and horns directed upward and backward; includes gazelles; springboks; impalas; addax; gerenuks; blackbucks; dik-diks

### 585. `4886c6f5`

- mot français : « taux » (nom)
- sens proposé :
  - lemmes anglais : pace, rate
  - glose : the relative speed of progress or change; "he lived at a fast pace"; "he works at a great rate"; "the pace of events accelerated"
  - hyperonyme : temporal property ; glose : a property relating to time

### 586. `efdf9388`

- mot français : « marche » (nom)
- sens proposé :
  - lemmes anglais : March, Mar
  - glose : the month following February and preceding April
  - hyperonyme : Gregorian calendar month ; glose : a month in the Gregorian calendar

### 587. `172e9a00`

- mot français : « ardeur » (nom)
- sens proposé :
  - lemmes anglais : love, passion
  - glose : any object of warm affection or devotion; "the theater was her first love"; "he has a passion for cock fighting";
  - hyperonyme : object ; glose : the focus of cognitions or feelings; "objects of thought"; "the object of my affection"

### 588. `361d0819`

- mot français : « puits » (nom)
- sens proposé :
  - lemmes anglais : well
  - glose : a cavity or vessel used to contain liquid
  - hyperonyme : vessel ; glose : an object used as a container (especially for liquids)

### 589. `08d7b7ef`

- mot français : « transfert » (nom)
- sens proposé :
  - lemmes anglais : transfer, transferee
  - glose : someone who transfers or is transferred from one position to another; "the best student was a transfer from LSU"
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 590. `a5ef6b8d`

- mot français : « terrestre » (adjectif)
- sens proposé :
  - lemmes anglais : terrestrial
  - glose : operating or living or growing on land
  - sens voisin (adjectif proche) : onshore ; glose : on the edge of the land; "an onshore lighthouse"

### 591. `b46968fc`

- mot français : « mouchard » (nom)
- sens proposé :
  - lemmes anglais : microbe, bug, germ
  - glose : a minute life form (especially a disease-causing bacterium); the term is not in technical use
  - hyperonyme : microorganism, micro-organism ; glose : any organism of microscopic size

### 592. `48b8a155`

- mot français : « ascétisme » (nom)
- sens proposé :
  - lemmes anglais : asceticism, ascesis
  - glose : rigorous self-denial and active self-restraint
  - hyperonyme : self-denial, self-discipline, self-control ; glose : the act of denying yourself; controlling your impulses

### 593. `67513495`

- mot français : « honteux » (adjectif)
- sens proposé :
  - lemmes anglais : black, disgraceful, ignominious, inglorious, opprobrious, shameful
  - glose : (used of conduct or character) deserving or bringing disgrace or shame; "Man...has written one of his blackest records as a destroyer on the oceanic islands"- Rachel Carson; "an ignominious retreat"; "inglorious defeat"; "an opprobrious monument to human greed"; "a shameful display of cowardice"
  - sens voisin (adjectif proche) : dishonorable, dishonourable ; glose : lacking honor or integrity; deserving dishonor; "dishonorable in thought and deed"

### 594. `6c27e92c`

- mot français : « sous-vêtement » (nom)
- sens proposé :
  - lemmes anglais : bloomers, pants, drawers, knickers
  - glose : underpants worn by women; "she was afraid that her bloomers might have been showing"
  - hyperonyme : underpants ; glose : an undergarment that covers the body from the waist no further than to the thighs; usually worn next to the skin

### 595. `874c83f8`

- mot français : « gestalt » (nom)
- sens proposé :
  - lemmes anglais : gestalt
  - glose : a configuration or pattern of elements so unified as a whole that it cannot be described merely as a sum of its parts
  - hyperonyme : form, shape, pattern ; glose : a perceptual structure; "the composition presents problems for students of musical form"; "a visual pattern must include not only objects but the spaces between them"

### 596. `8b409131`

- mot français : « belle-fille » (nom)
- sens proposé :
  - lemmes anglais : stepdaughter
  - glose : a daughter of your spouse by a former marriage
  - hyperonyme : stepchild ; glose : a child of your spouse by a former marriage

### 597. `4a28f0cd`

- mot français : « allumeuse » (nom)
- sens proposé :
  - lemmes anglais : flirt, flirting, flirtation, coquetry, dalliance, toying
  - glose : playful behavior intended to arouse sexual interest
  - hyperonyme : play, frolic, romp, gambol, caper ; glose : gay or light-hearted recreational activity for diversion or amusement; "it was all done in play"; "their frolic in the surf threatened to become ugly"

### 598. `0f3cba88`

- mot français : « interdiction » (nom)
- sens proposé :
  - lemmes anglais : Bachelor of Arts in Nursing, BAN
  - glose : a bachelor's degree in nursing
  - hyperonyme : bachelor's degree, baccalaureate ; glose : an academic degree conferred on someone who has successfully completed undergraduate studies

### 599. `4b2d7fd0`

- mot français : « blâmer » (verbe)
- sens proposé :
  - lemmes anglais : blame, find fault, pick
  - glose : harass with constant criticism; "Don't always pick on your little brother"
  - hyperonyme : knock, criticize, criticise, pick apart ; glose : find fault with; express criticism of; point out real or perceived flaws; "The paper criticized the new movie"; "Don't knock the food--it's free"

### 600. `c22ef7f4`

- mot français : « dédicace » (nom)
- sens proposé :
  - lemmes anglais : commitment, dedication
  - glose : a message that makes a pledge
  - hyperonyme : message, content, subject matter, substance ; glose : what a communication that is about something is about

### 601. `36f16158`

- mot français : « nombreux » (adjectif)
- sens proposé :
  - lemmes anglais : multiple
  - glose : having or involving or consisting of more than one part or entity or individual; "multiple birth"; "multiple ownership"; "made multiple copies of the speech"; "his multiple achievements in public life"; "her multiple personalities"; "a pineapple is a multiple fruit"
  - sens voisin (adjectif proche) : aggregate ; glose : composed of a dense cluster of separate units such as carpels or florets or drupelets; "raspberries are aggregate fruits"

### 602. `eb046859`

- mot français : « badinage » (nom)
- sens proposé :
  - lemmes anglais : wisecrack, crack, sally, quip
  - glose : witty remark
  - hyperonyme : remark, comment, input ; glose : a statement that expresses a personal opinion or belief or adds information; "from time to time she contributed a personal comment on his account"

### 603. `bd787af6`

- mot français : « lierre grimpant » (nom)
- sens proposé :
  - lemmes anglais : ivy, common ivy, English ivy, Hedera helix
  - glose : Old World vine with lobed evergreen leaves and black berrylike fruits
  - hyperonyme : vine ; glose : a plant with a weak stem that derives support from climbing, twining, or creeping along a surface

### 604. `c5b3c44f`

- mot français : « inhiber » (verbe)
- sens proposé :
  - lemmes anglais : suppress, stamp down, inhibit, subdue, conquer, curb
  - glose : to put down by force or authority; "suppress a nascent uprising"; "stamp down on littering"; "conquer one's desires"
  - hyperonyme : control, hold in, hold, contain, check, curb, moderate ; glose : lessen the intensity of; temper; hold in restraint; hold or keep within limits; "moderate your alcohol intake"; "hold your tongue"; "hold your temper"; "control your anger"

### 605. `dcde6cc7`

- mot français : « marin » (nom)
- sens proposé :
  - lemmes anglais : sailor, crewman
  - glose : any member of a ship's crew
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills

### 606. `a0d44638`

- mot français : « pile » (nom)
- sens proposé :
  - lemmes anglais : dress suit, full dress, tailcoat, tail coat, tails, white tie, white tie and tails
  - glose : formalwear consisting of full evening dress for men
  - hyperonyme : formalwear, eveningwear, evening dress, evening clothes ; glose : attire to wear on formal occasions in the evening

### 607. `b76e826f`

- mot français : « mortel » (adjectif)
- sens proposé :
  - lemmes anglais : deadly, mortal
  - glose : involving loss of divine grace or spiritual death; "the seven deadly sins"
  - sens voisin (adjectif proche) : unpardonable ; glose : not admitting of pardon; "unpardonable behavior"

### 608. `f298b9a4`

- mot français : « celtis » (nom)
- sens proposé :
  - lemmes anglais : Celtis, genus Celtis
  - glose : large genus of trees and shrubs with berrylike fruit
  - hyperonyme : dicot genus, magnoliopsid genus ; glose : genus of flowering plants having two cotyledons (embryonic leaves) in the seed which usually appear at germination

### 609. `17a8c06a`

- mot français : « navet » (nom)
- sens proposé :
  - lemmes anglais : joker, turkey
  - glose : a person who does something thoughtless or annoying; "some joker is blocking the driveway"
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 610. `ad5a06ab`

- mot français : « collège » (nom)
- sens proposé :
  - lemmes anglais : secondary school, lyceum, lycee, Gymnasium, middle school
  - glose : a school for students intermediate between elementary school and college; usually grades 9 to 12
  - hyperonyme : school ; glose : an educational institution; "the school was founded in 1900"

### 611. `f6ed59f9`

- mot français : « fossé » (nom)
- sens proposé :
  - lemmes anglais : chasm
  - glose : a deep opening in the earth's surface
  - hyperonyme : opening, gap ; glose : an open or empty space in or between things; "there was a small opening between the trees"; "the explosion made a gap in the wall"

### 612. `a854ab91`

- mot français : « rang » (nom)
- sens proposé :
  - lemmes anglais : ranking
  - glose : position on a scale in relation to others in a sport
  - hyperonyme : standing ; glose : social or financial or professional status or reputation; "of equal standing"; "a member in good standing"

### 613. `0d56b2dc`

- mot français : « déification » (nom)
- sens proposé :
  - lemmes anglais : deification, exaltation, apotheosis
  - glose : the elevation of a person (as to the status of a god)
  - hyperonyme : worship ; glose : the activity of worshipping

### 614. `145095f2`

- mot français : « cuvelage » (nom)
- sens proposé :
  - lemmes anglais : casing
  - glose : the outermost covering of a pneumatic tire
  - hyperonyme : covering ; glose : an artifact that covers something else (usually to protect or shelter or conceal it)

### 615. `c3b21852`

- mot français : « sens » (nom)
- sens proposé :
  - lemmes anglais : smell, smelling
  - glose : the act of perceiving the odor of something
  - hyperonyme : sensing, perception ; glose : becoming aware of something via the senses

### 616. `5cca2d64`

- mot français : « romani » (nom)
- sens proposé :
  - lemmes anglais : Gypsy, Gipsy, Romany, Rommany, Romani, Roma, Bohemian
  - glose : a member of a people with dark skin and hair who speak Romany and who traditionally live by seasonal work and fortunetelling; they are believed to have originated in northern India but now are living on all continents (but mostly in Europe, North Africa, and North America)
  - hyperonyme : Indian ; glose : a native or inhabitant of India

### 617. `c14fdc6b`

- mot français : « aigre » (adjectif)
- sens proposé :
  - lemmes anglais : acrimonious, bitter
  - glose : marked by strong resentment or cynicism; "an acrimonious dispute"; "bitter about the divorce"
  - sens voisin (adjectif proche) : resentful ; glose : full of or marked by resentment or indignant ill will; "resentful at the way he was treated"; "a sullen resentful attitude"

### 618. `a0636551`

- mot français : « nutritionnel » (adjectif)
- sens proposé :
  - lemmes anglais : nutritional, nutritionary
  - glose : of or relating to or providing nutrition; "nutritional information"
  - hyperonyme : (aucun)

### 619. `a637857c`

- mot français : « dehors » (adjectif)
- sens proposé :
  - lemmes anglais : external, extraneous, outside
  - glose : coming from the outside; "extraneous light in the camera spoiled the photograph"; "relying upon an extraneous income"; "disdaining outside pressure groups"
  - sens voisin (adjectif proche) : extrinsic ; glose : not forming an essential part of a thing or arising or originating from the outside; "extrinsic evidence"; "an extrinsic feature of the new building"; "that style is something extrinsic to the subject"; "looking for extrinsic aid"

### 620. `f7fa3c4f`

- mot français : « emplette » (nom)
- sens proposé :
  - lemmes anglais : bargain, buy, steal
  - glose : an advantageous purchase; "she got a bargain at the auction"; "the stock was a real buy at that price"
  - hyperonyme : purchase ; glose : something acquired by purchase

### 621. `48553de0`

- mot français : « incertitude » (nom)
- sens proposé :
  - lemmes anglais : uncertainty, uncertainness, precariousness
  - glose : being unsettled or in doubt or dependent on chance; "the uncertainty of the outcome"; "the precariousness of his income"
  - hyperonyme : quality ; glose : an essential and distinguishing attribute of something or someone; "the quality of mercy is not strained"--Shakespeare

### 622. `47c0fafa`

- mot français : « empirer » (verbe)
- sens proposé :
  - lemmes anglais : worsen, aggravate, exacerbate, exasperate
  - glose : make worse; "This drug aggravates the pain"
  - hyperonyme : change, alter, modify ; glose : cause to change; make different; cause a transformation; "The advent of the automobile may have altered the growth pattern of the city"; "The discussion has changed my thinking about the issue"

### 623. `afe1d3f2`

- mot français : « ré » (nom)
- sens proposé :
  - lemmes anglais : re, ray
  - glose : the syllable naming the second (supertonic) note of any major scale in solmization
  - hyperonyme : solfa syllable ; glose : one of the names for notes of a musical scale in solmization

### 624. `87866b0f`

- mot français : « feuillage » (nom)
- sens proposé :
  - lemmes anglais : leaf, leafage, foliage
  - glose : the main organ of photosynthesis and transpiration in higher plants
  - hyperonyme : plant organ ; glose : a functional and structural unit of a plant or fungus

### 625. `9152a224`

- mot français : « dégoutant » (adjectif)
- sens proposé :
  - lemmes anglais : fetid, foetid, foul, foul-smelling, funky, noisome, smelly, stinking, ill-scented
  - glose : offensively malodorous; "a foul odor"; "the kitchen smelled really funky"
  - sens voisin (adjectif proche) : malodorous, malodourous, unpleasant-smelling, ill-smelling, stinky ; glose : having an unpleasant smell

### 626. `7090d963`

- mot français : « faucon » (nom)
- sens proposé :
  - lemmes anglais : falcon
  - glose : diurnal birds of prey having long pointed powerful wings adapted for swift flight
  - hyperonyme : hawk ; glose : diurnal bird of prey typically having short rounded wings and a long tail

### 627. `cdc45659`

- mot français : « robert » (nom)
- sens proposé :
  - lemmes anglais : titmouse, tit
  - glose : small insectivorous birds
  - hyperonyme : oscine, oscine bird ; glose : passerine bird having specialized vocal apparatus

### 628. `33e95428`

- mot français : « Lab / lab » (nom)
- sens proposé :
  - lemmes anglais : lab, laboratory, research lab, research laboratory, science lab, science laboratory
  - glose : a workplace for the conduct of scientific research
  - hyperonyme : workplace, work ; glose : a place where work is done; "he arrived at work early today"

### 629. `17bd0c96`

- mot français : « magnificence » (nom)
- sens proposé :
  - lemmes anglais : magnificence, brilliance, splendor, splendour, grandeur, grandness
  - glose : the quality of being magnificent or splendid or grand; "for magnificence and personal service there is the Queen's hotel"; "his `Hamlet' lacks the brilliance that one expects"; "it is the university that gives the scene its stately splendor"; "an imaginative mix of old-fashioned grandeur and colorful art"; "advertisers capitalize on the grandness and elegance it brings to their products"
  - hyperonyme : elegance ; glose : a refined quality of gracefulness and good taste; "she conveys an aura of elegance and gentility"

### 630. `0f792741`

- mot français : « jeu » (nom)
- sens proposé :
  - lemmes anglais : looseness
  - glose : a lack of strict accuracy; laxity of practice; "misunderstandings can often be traced to a looseness of expression"
  - hyperonyme : inaccuracy ; glose : the quality of being inaccurate and having errors

### 631. `94e3d970`

- mot français : « appeler » (verbe)
- sens proposé :
  - lemmes anglais : name, identify
  - glose : give the name or identifying characteristics of; refer to by name or some other identifying characteristic property; "Many senators were named in connection with the scandal"; "The almanac identifies the auspicious months"
  - hyperonyme : denote, refer ; glose : have as a meaning; "`multi-' denotes `many' "

### 632. `c6dba3f1`

- mot français : « poilu » (adjectif)
- sens proposé :
  - lemmes anglais : furred, furry
  - glose : covered with a dense coat of fine silky hairs; "furred animals"; "a furry teddy bear"
  - sens voisin (adjectif proche) : hairy, haired, hirsute ; glose : having or covered with hair; "Jacob was a hairy man"; "a hairy caterpillar"

### 633. `3d2ca584`

- mot français : « physique » (nom)
- sens proposé :
  - lemmes anglais : human body, physical body, material body, soma, build, figure, physique, anatomy, shape, bod, chassis, frame, form, flesh
  - glose : alternative names for the body of a human being; "Leonardo studied the human body"; "he has a strong physique"; "the spirit is willing but the flesh is weak"
  - hyperonyme : body, organic structure, physical structure ; glose : the entire structure of an organism (an animal, plant, or human being); "he felt as if his whole body were on fire"

### 634. `bb7e7f83`

- mot français : « enquêteur » (nom)
- sens proposé :
  - lemmes anglais : detective, investigator, tec, police detective
  - glose : a police officer who investigates crimes
  - hyperonyme : policeman, police officer, officer ; glose : a member of a police force; "it was an accident, officer"

### 635. `aca6db51`

- mot français : « moustache » (nom)
- sens proposé :
  - lemmes anglais : beard, face fungus, whiskers
  - glose : the hair growing on the lower part of a man's face
  - hyperonyme : facial hair ; glose : hair on the face (especially on the face of a man)

### 636. `9bcfdcfc`

- mot français : « réprimer » (verbe)
- sens proposé :
  - lemmes anglais : clamp down, crack down
  - glose : repress or suppress (something regarded as undesirable); "The police clamped down on illegal drugs"
  - hyperonyme : restrict, restrain, trammel, limit, bound, confine, throttle ; glose : place limits on (extent or access); "restrict the use of this parking lot"; "limit the time you can spend with your friends"

### 637. `9039e100`

- mot français : « mimétisme » (nom)
- sens proposé :
  - lemmes anglais : apery, mimicry
  - glose : the act of mimicking; imitative behavior
  - hyperonyme : impersonation, personation ; glose : imitating the mannerisms of another person

### 638. `e37e9595`

- mot français : « standard » (adjectif)
- sens proposé :
  - lemmes anglais : standard
  - glose : commonly used or supplied; "standard procedure"; "standard car equipment"
  - sens voisin (adjectif proche) : common ; glose : having no special distinction or quality; widely known or commonly encountered; average or ordinary or usual; "the common man"; "a common sailor"; "the common cold"; "a common nuisance"; "followed common procedure"; "it is common knowledge that she lives alone"; "the common housefly"; "a common brand of soap"

### 639. `1e0a54e9`

- mot français : « commissariat » (nom)
- sens proposé :
  - lemmes anglais : police station, police headquarters, station house
  - glose : a station that serves as headquarters for police in a particular district; serves as a place from which policemen are dispatched and to which arrested persons are brought
  - hyperonyme : station ; glose : a facility equipped with special equipment and personnel for a particular purpose; "he started looking for a gas station"; "the train pulled into the station"

### 640. `8775d54c`

- mot français : « Polonais » (nom)
- sens proposé :
  - lemmes anglais : pole
  - glose : one of two divergent or mutually exclusive opinions; "they are at opposite poles"; "they are poles apart"
  - hyperonyme : opinion, sentiment, persuasion, view, thought ; glose : a personal belief or judgment that is not founded on proof or certainty; "my opinion differs from yours"; "I am not of your persuasion"; "what are your thoughts on Haiti?"

### 641. `106582e1`

- mot français : « jaguar » (nom)
- sens proposé :
  - lemmes anglais : jaguar, panther, Panthera onca, Felis onca
  - glose : a large spotted feline of tropical America similar to the leopard; in some classifications considered a member of the genus Felis
  - hyperonyme : big cat, cat ; glose : any of several large cats typically able to roar and living in the wild

### 642. `4dc4c099`

- mot français : « avancement » (nom)
- sens proposé :
  - lemmes anglais : advance, rise
  - glose : increase in price or value; "the news caused a general advance on the stock market"
  - hyperonyme : increase, step-up ; glose : the act of increasing something; "he gave me an increase in salary"

### 643. `0193e12a`

- mot français : « albino » (nom)
- sens proposé :
  - lemmes anglais : albino
  - glose : a person with congenital albinism: white hair and milky skin; eyes are usually pink
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 644. `39031f4f`

- mot français : « Polonais » (nom)
- sens proposé :
  - lemmes anglais : pole
  - glose : one of two antipodal points where the Earth's axis of rotation intersects the Earth's surface
  - hyperonyme : geographic point, geographical point ; glose : a point on the surface of the Earth

### 645. `251b69af`

- mot français : « glacière » (nom)
- sens proposé :
  - lemmes anglais : cooler, ice chest
  - glose : a refrigerator for cooling liquids
  - hyperonyme : refrigerator, icebox ; glose : white goods in which food can be stored at low temperatures

### 646. `ffa572ba`

- mot français : « retenue » (nom)
- sens proposé :
  - lemmes anglais : carry
  - glose : the act of carrying something
  - hyperonyme : transportation, transport, transfer, transferral, conveyance ; glose : the act of moving something from one location to another

### 647. `d347b671`

- mot français : « quotient » (nom)
- sens proposé :
  - lemmes anglais : quotient
  - glose : the ratio of two quantities to be divided
  - hyperonyme : ratio ; glose : the relative magnitudes of two quantities (usually expressed as a quotient)

### 648. `f932c153`

- mot français : « abîme » (nom)
- sens proposé :
  - lemmes anglais : black hole
  - glose : a region of space resulting from the collapse of a star; extremely high gravitational field
  - hyperonyme : region, part ; glose : the extended spatial location of something; "the farming regions of France"; "religions in all parts of the world"; "regions of outer space"

### 649. `582a79c7`

- mot français : « amphisbène » (nom)
- sens proposé :
  - lemmes anglais : Amphisbaena, genus Amphisbaena, Amphisbaenia, genus Amphisbaenia
  - glose : type genus of the Amphisbaenidae
  - hyperonyme : reptile genus ; glose : a genus of reptiles

### 650. `fafb2ff5`

- mot français : « dessus-de-lit » (nom)
- sens proposé :
  - lemmes anglais : bedspread, bedcover, bed cover, bed covering, counterpane, spread
  - glose : decorative cover for a bed
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 651. `21badda3`

- mot français : « piège » (nom)
- sens proposé :
  - lemmes anglais : bunker, sand trap, trap
  - glose : a hazard on a golf course
  - hyperonyme : hazard ; glose : an obstacle on a golf course

### 652. `73e2bc04`

- mot français : « matière » (nom)
- sens proposé :
  - lemmes anglais : esteem, regard, respect
  - glose : the condition of being honored (esteemed or respected or well regarded); "it is held in esteem"; "a man who has earned high regard"
  - hyperonyme : honor, honour, laurels ; glose : the state of being honored

### 653. `8ed07a71`

- mot français : « marteau » (nom)
- sens proposé :
  - lemmes anglais : hammer throw
  - glose : an athletic competition in which a heavy metal ball that is attached to a flexible wire is hurled as far as possible
  - hyperonyme : field event ; glose : a competition that takes place on a field rather than on a running track

### 654. `63647786`

- mot français : « échantillonnage » (nom)
- sens proposé :
  - lemmes anglais : sample distribution, sample, sampling
  - glose : items selected at random from a population and used to test hypotheses about the population
  - hyperonyme : distribution, statistical distribution ; glose : (statistics) an arrangement of values of a variable showing their observed or theoretical frequency of occurrence

### 655. `886c74c4`

- mot français : « pêche » (nom)
- sens proposé :
  - lemmes anglais : fish
  - glose : any of various mostly cold-blooded aquatic vertebrates usually having scales and breathing through gills; "the shark is a large fish"; "in the living room there was a tank of colorful fish"
  - hyperonyme : aquatic vertebrate ; glose : animal living wholly or chiefly in or on water

### 656. `5c641062`

- mot français : « inspection » (nom)
- sens proposé :
  - lemmes anglais : inspection, review
  - glose : a formal or official examination; "the platoon stood ready for review"; "we had to wait for the inspection before we could use the elevator"
  - hyperonyme : examination, scrutiny ; glose : the act of examining something closely (as for mistakes)

### 657. `127cd83b`

- mot français : « marié » (adjectif)
- sens proposé :
  - lemmes anglais : married
  - glose : joined in matrimony; "a married man"; "a married couple"
  - sens voisin (adjectif proche) : joined, united ; glose : of or relating to two people who are married to each other

### 658. `f3ce9877`

- mot français : « abat-jour » (nom)
- sens proposé :
  - lemmes anglais : nuance, nicety, shade, subtlety, refinement
  - glose : a subtle difference in meaning or opinion or attitude; "without understanding the finer nuances you can't enjoy the humor"; "don't argue about shades of meaning"
  - hyperonyme : meaning, significance, signification, import ; glose : the message that is intended or expressed or signified; "what is the meaning of this sentence"; "the significance of a red traffic light"; "the signification of Chinese characters"; "the import of his announcement was ambiguous"

### 659. `0fdb62c0`

- mot français : « réalisateur » (nom)
- sens proposé :
  - lemmes anglais : director, theater director, theatre director
  - glose : someone who supervises the actors and directs the action in the production of a show
  - hyperonyme : supervisor ; glose : one who supervises or has charge and direction of

### 660. `1130702b`

- mot français : « pêche » (nom)
- sens proposé :
  - lemmes anglais : fish
  - glose : the flesh of fish used as food; "in Japan most fish is eaten raw"; "after the scare about foot-and-mouth disease a lot of people started eating fish instead of meat"; "they have a chef who specializes in fish"
  - hyperonyme : food, solid food ; glose : any solid substance (as opposed to liquid) that is used as a source of nourishment; "food and drink"

### 661. `14524a1b`

- mot français : « purifier » (verbe)
- sens proposé :
  - lemmes anglais : wash, launder
  - glose : cleanse with a cleaning agent, such as soap, and water; "Wash the towels, please!"
  - hyperonyme : clean, make clean ; glose : make clean by removing dirt, filth, or unwanted substances from; "Clean the stove!"; "The dentist cleaned my teeth"

### 662. `6a4bc696`

- mot français : « œuf » (nom)
- sens proposé :
  - lemmes anglais : ovum, egg cell
  - glose : the female reproductive cell; the female gamete
  - hyperonyme : gamete ; glose : a mature sexual reproductive cell having a single set of unpaired chromosomes

### 663. `67d4127d`

- mot français : « Rock / rock » (nom)
- sens proposé :
  - lemmes anglais : Rock, John Rock
  - glose : United States gynecologist and devout Catholic who conducted the first clinical trials of the oral contraceptive pill (1890-1984)
  - hyperonyme : (aucun)

### 664. `98ac2993`

- mot français : « passer » (verbe)
- sens proposé :
  - lemmes anglais : cycle
  - glose : recur in repeating sequences
  - hyperonyme : recur, repeat ; glose : happen or occur again; "This is a recurring story"

### 665. `dace4f51`

- mot français : « schiste » (nom)
- sens proposé :
  - lemmes anglais : slate
  - glose : (formerly) a writing tablet made of slate
  - hyperonyme : tablet ; glose : a slab of stone or wood suitable for bearing an inscription

### 666. `35630344`

- mot français : « bal » (nom)
- sens proposé :
  - lemmes anglais : Ball, Lucille Ball
  - glose : United States comedienne best known as the star of a popular television program (1911-1989)
  - hyperonyme : (aucun)

### 667. `998142bc`

- mot français : « dominer » (verbe)
- sens proposé :
  - lemmes anglais : surpass, outstrip, outmatch, outgo, exceed, outdo, surmount, outperform
  - glose : be or do something to a greater degree; "her performance surpasses that of any other student I know"; "She outdoes all other athletes"; "This exceeds all my expectations"; "This car outperforms all others in its class"
  - hyperonyme : beat, beat out, crush, shell, trounce, vanquish ; glose : come out better in a competition, race, or conflict; "Agassi beat Becker in the tennis championship"; "We beat the competition"; "Harvard defeated Yale in the last football game"

### 668. `efd58db9`

- mot français : « fléau » (nom)
- sens proposé :
  - lemmes anglais : plague
  - glose : any large scale calamity (especially when thought to be sent by God)
  - hyperonyme : calamity, catastrophe, disaster, tragedy, cataclysm ; glose : an event resulting in great loss and misfortune; "the whole city was affected by the irremediable calamity"; "the earthquake was a disaster"

### 669. `ce4e8d76`

- mot français : « sombre » (adjectif)
- sens proposé :
  - lemmes anglais : drab, dreary
  - glose : lacking in liveliness or charm or surprise; "her drab personality"; "life was drab compared with the more exciting life style overseas"; "a series of dreary dinner parties"
  - sens voisin (adjectif proche) : dull ; glose : lacking in liveliness or animation; "he was so dull at parties"; "a dull political campaign"; "a large dull impassive man"; "dull days with nothing to do"; "how dull and dreary the world is"; "fell back into one of her dull moods"

### 670. `2502d706`

- mot français : « vitre » (nom)
- sens proposé :
  - lemmes anglais : glass
  - glose : a brittle transparent solid with irregular atomic structure
  - hyperonyme : solid ; glose : matter that is solid at room temperature and pressure

### 671. `8321117b`

- mot français : « psychique » (adjectif)
- sens proposé :
  - lemmes anglais : psychic, psychical
  - glose : affecting or influenced by the human mind; "psychic energy"; "psychic trauma"
  - sens voisin (adjectif proche) : mental ; glose : involving the mind or an intellectual process; "mental images of happy times"; "mental calculations"; "in a terrible mental state"; "mental suffering"; "free from mental defects"

### 672. `593e1c6d`

- mot français : « python » (nom)
- sens proposé :
  - lemmes anglais : python
  - glose : large Old World boas
  - hyperonyme : boa ; glose : any of several chiefly tropical constrictors with vestigial hind limbs

### 673. `56f7b831`

- mot français : « judo » (nom)
- sens proposé :
  - lemmes anglais : judo
  - glose : a sport adapted from jujitsu (using principles of not resisting) and similar to wrestling; developed in Japan
  - hyperonyme : sport, athletics ; glose : an active diversion requiring physical exertion and competition
  - hyperonyme : martial art ; glose : any of several Oriental arts of weaponless self-defense; usually practiced as a sport; "he had a black belt in the martial arts"

### 674. `dea0b22d`

- mot français : « rappeler » (verbe)
- sens proposé :
  - lemmes anglais : out, come out
  - glose : be made known; be disclosed or revealed; "The truth will out"
  - hyperonyme : (aucun)

### 675. `3a72c788`

- mot français : « instant » (nom)
- sens proposé :
  - lemmes anglais : moment, mo, minute, second, bit
  - glose : an indefinitely short time; "wait just a moment"; "in a mo"; "it only takes a minute"; "in just a bit"
  - hyperonyme : time ; glose : an indefinite period (usually marked by specific attributes or activities); "he waited a long time"; "the time of year for planting"; "he was a great actor in his time"

### 676. `dc153a08`

- mot français : « coup de vent » (nom)
- sens proposé :
  - lemmes anglais : gale
  - glose : a strong wind moving 45-90 knots; force 7 to 10 on Beaufort scale
  - hyperonyme : wind, air current, current of air ; glose : air moving (sometimes with considerable force) from an area of high pressure to an area of low pressure; "trees bent under the fierce winds"; "when there is no wind, row"; "the radioactivity was being swept upwards by the air current and out into the atmosphere"

### 677. `6f8a4d2c`

- mot français : « avoir » (verbe)
- sens proposé :
  - lemmes anglais : receive, get, find, obtain, incur
  - glose : receive a specified treatment (abstract); "These aspects of civilization do not find expression or receive an interpretation"; "His movie received a good review"; "I got nothing but trouble for my good intentions"
  - hyperonyme : change ; glose : undergo a change; become different in essence; losing one's or its original nature; "She changed completely as she grew older"; "The weather changed last night"

### 678. `a8443d9c`

- mot français : « actif » (adjectif)
- sens proposé :
  - lemmes anglais : chirpy
  - glose : (birds or insects) characterized by or tending to chirp
  - hyperonyme : (aucun)

### 679. `6aafed36`

- mot français : « pique » (nom)
- sens proposé :
  - lemmes anglais : pike
  - glose : medieval weapon consisting of a spearhead attached to a long pole or pikestaff; superseded by the bayonet
  - hyperonyme : weapon, arm, weapon system ; glose : any instrument or instrumentality used in fighting or hunting; "he was licensed to carry a weapon"

### 680. `d9e7080a`

- mot français : « indulgence » (nom)
- sens proposé :
  - lemmes anglais : clemency, mercifulness, mercy
  - glose : leniency and compassion shown toward offenders by a person or agency charged with administering justice; "he threw himself on the mercy of the court"
  - hyperonyme : lenience, leniency ; glose : lightening a penalty or excusing from a chore by judges or parents or teachers

### 681. `6284effb`

- mot français : « démolir » (verbe)
- sens proposé :
  - lemmes anglais : demolish, destroy
  - glose : defeat soundly; "The home team demolished the visitors"
  - hyperonyme : get the better of, overcome, defeat ; glose : win a victory over; "You must overcome all difficulties"; "defeat your enemies"; "He overcame his shyness"; "He overcame his infirmity"; "Her anger got the better of her and she blew up"

### 682. `e8c8fbfb`

- mot français : « commerçant » (nom)
- sens proposé :
  - lemmes anglais : shopkeeper, tradesman, storekeeper, market keeper
  - glose : a merchant who owns or manages a shop
  - hyperonyme : merchant, merchandiser ; glose : a businessperson engaged in retail trade

### 683. `a0342494`

- mot français : « radiation » (nom)
- sens proposé :
  - lemmes anglais : radiation
  - glose : the spread of a group of organisms into new habitats
  - hyperonyme : spread, spreading ; glose : process or result of distributing or extending over a wide expanse of space
  - hyperonyme : natural process, natural action, action, activity ; glose : a process existing in or produced by nature (rather than by the intent of human beings); "the action of natural forces"; "volcanic activity"

### 684. `c1fd0948`

- mot français : « curate » (nom)
- sens proposé :
  - lemmes anglais : curate, minister of religion, minister, parson, pastor, rector
  - glose : a person authorized to conduct religious worship; "clergymen are usually called ministers in Protestant churches"
  - hyperonyme : clergyman, reverend, man of the cloth ; glose : a member of the clergy and a spiritual leader of the Christian Church

### 685. `4d0a1b1a`

- mot français : « face » (nom)
- sens proposé :
  - lemmes anglais : face
  - glose : a vertical surface of a building or cliff
  - hyperonyme : vertical surface ; glose : a surface that is vertical

### 686. `94be06a3`

- mot français : « fléau » (nom)
- sens proposé :
  - lemmes anglais : scourge, flagellum
  - glose : a whip used to inflict punishment (often used for pedantic humor)
  - hyperonyme : whip ; glose : an instrument with a handle and a flexible lash that is used for whipping

### 687. `c4a356cc`

- mot français : « faire » (verbe)
- sens proposé :
  - lemmes anglais : do, manage
  - glose : carry on or function; "We could do with a little more help around here"
  - hyperonyme : (aucun)

