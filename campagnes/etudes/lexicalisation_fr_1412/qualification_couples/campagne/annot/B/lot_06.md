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

### 574. `42b6f3c0`

- mot français : « trouver » (verbe)
- sens proposé :
  - lemmes anglais : locate, turn up
  - glose : discover the location of; determine the place of; find by searching or examining; "Can you locate your cousins in the Midwest?"; "My search turned up nothing"
  - hyperonyme : find, regain ; glose : come upon after searching; find the location of something that was missed or lost; "Did you find your glasses?"; "I cannot find my gloves!"

### 575. `7d1065e2`

- mot français : « cause » (nom)
- sens proposé :
  - lemmes anglais : question, head
  - glose : the subject matter at issue; "the question of disease merits serious discussion"; "under the head of minor Roman poets"
  - hyperonyme : subject, topic, theme ; glose : the subject matter of a conversation or discussion; "he didn't want to discuss that subject"; "it was a very sensitive topic"; "his letters were always on the theme of love"

### 576. `92878975`

- mot français : « arriver » (verbe)
- sens proposé :
  - lemmes anglais : reach, hit, attain
  - glose : reach a point in time, or a certain state or level; "The thermometer hit 100 degrees"; "This car can reach a speed of 140 miles per hour"
  - hyperonyme : arrive, get, come ; glose : reach a destination; arrive by movement or progress; "She arrived home at 7 o'clock"; "She didn't get to Chicago until after midnight"

### 577. `2ac6ae5b`

- mot français : « cercueil » (nom)
- sens proposé :
  - lemmes anglais : casket, jewel casket
  - glose : small and often ornate box for holding jewels or other valuables
  - hyperonyme : box ; glose : a (usually rectangular) container; may have a lid; "he rummaged through a box of spare parts"

### 578. `a9285314`

- mot français : « agneau » (nom)
- sens proposé :
  - lemmes anglais : lamb
  - glose : the flesh of a young domestic sheep eaten as food
  - hyperonyme : meat ; glose : the flesh of animals (including fishes and birds and snails) used as food

### 579. `bbce686d`

- mot français : « mariage mixte » (nom)
- sens proposé :
  - lemmes anglais : mixed marriage
  - glose : marriage of two people from different races or different religions or different cultures; "the families of both partners in a mixed marriage often disapprove"
  - hyperonyme : marriage, married couple, man and wife ; glose : two people who are married to each other; "his second marriage was happier than the first"; "a married couple without love"

### 580. `4db6f3b6`

- mot français : « Anglais » (nom)
- sens proposé :
  - lemmes anglais : Englishwoman
  - glose : a woman who is a native or inhabitant of England
  - hyperonyme : English person ; glose : a native or inhabitant of England

### 581. `6a46d259`

- mot français : « pie » (nom)
- sens proposé :
  - lemmes anglais : loudmouth, blusterer
  - glose : a person who causes trouble by speaking indiscreetly
  - hyperonyme : troublemaker, trouble maker, troubler, mischief-maker, bad hat ; glose : someone who deliberately stirs up trouble

### 582. `459a9ceb`

- mot français : « nuitée » (nom)
- sens proposé :
  - lemmes anglais : Nox, Night
  - glose : Roman goddess of night; daughter of Erebus; counterpart of Greek Nyx
  - hyperonyme : (aucun)

### 583. `6284effb`

- mot français : « démolir » (verbe)
- sens proposé :
  - lemmes anglais : demolish, destroy
  - glose : defeat soundly; "The home team demolished the visitors"
  - hyperonyme : get the better of, overcome, defeat ; glose : win a victory over; "You must overcome all difficulties"; "defeat your enemies"; "He overcame his shyness"; "He overcame his infirmity"; "Her anger got the better of her and she blew up"

### 584. `37a29e1b`

- mot français : « jaune citron » (nom)
- sens proposé :
  - lemmes anglais : gamboge, lemon, lemon yellow, maize
  - glose : a strong yellow color
  - hyperonyme : yellow, yellowness ; glose : yellow color or pigment; the chromatic color resembling the hue of sunflowers or ripe lemons

### 585. `a85f3124`

- mot français : « greffier » (nom)
- sens proposé :
  - lemmes anglais : registrar, record-keeper, recorder
  - glose : someone responsible for keeping records
  - hyperonyme : official, functionary ; glose : a worker who holds or is invested with an office

### 586. `53fd6dac`

- mot français : « découpe » (nom)
- sens proposé :
  - lemmes anglais : cut, cutting
  - glose : the division of a deck of cards before dealing; "he insisted that we give him the last cut before every deal"; "the cutting of the cards soon became a ritual"
  - hyperonyme : division ; glose : the act or process of dividing

### 587. `8460c1f1`

- mot français : « régiment » (nom)
- sens proposé :
  - lemmes anglais : infantry, foot
  - glose : an army unit consisting of soldiers who fight on foot; "there came ten thousand horsemen and as many fully-armed foot"
  - hyperonyme : army unit ; glose : a military unit that is part of an army

### 588. `99cc9315`

- mot français : « involontaire » (adjectif)
- sens proposé :
  - lemmes anglais : unintended
  - glose : not deliberate
  - sens voisin (adjectif proche) : accidental, inadvertent ; glose : happening by chance or unexpectedly or unintentionally ; "with an inadvertent gesture she swept the vase off the table"; "accidental poisoning"; "an accidental shooting"

### 589. `a5e9e8b1`

- mot français : « éclat » (nom)
- sens proposé :
  - lemmes anglais : splinter, sliver
  - glose : a small thin sharp bit or wood or glass or metal; "he got a splinter in his finger"; "it broke into slivers"
  - hyperonyme : bit, chip, flake, fleck, scrap ; glose : a small fragment of something broken off from the whole; "a bit of rock caught him in the eye"

### 590. `2a595d57`

- mot français : « payer » (verbe)
- sens proposé :
  - lemmes anglais : pay
  - glose : make a compensation for; "a favor that cannot be paid back"
  - hyperonyme : requite, repay ; glose : make repayment for or return something

### 591. `5f026583`

- mot français : « dominion » (nom)
- sens proposé :
  - lemmes anglais : Dominion
  - glose : one of the self-governing nations in the British Commonwealth
  - hyperonyme : state, nation, country, land, commonwealth, res publica, body politic ; glose : a politically organized body of people under a single government; "the state has elected a new president"; "African nations"; "students who had come to the nation's capitol"; "the country's largest manufacturer"; "an industrialized land"

### 592. `1eb0bcf1`

- mot français : « ennui » (nom)
- sens proposé :
  - lemmes anglais : lethargy, lassitude, sluggishness
  - glose : a state of comatose torpor (as found in sleeping sickness)
  - hyperonyme : torpor, torpidity ; glose : a state of motor and mental inactivity with a partial suspension of sensibility; "he fell into a deep torpor"

### 593. `9039e100`

- mot français : « mimétisme » (nom)
- sens proposé :
  - lemmes anglais : apery, mimicry
  - glose : the act of mimicking; imitative behavior
  - hyperonyme : impersonation, personation ; glose : imitating the mannerisms of another person

### 594. `1ba8c3bb`

- mot français : « chirurgical » (adjectif)
- sens proposé :
  - lemmes anglais : surgical
  - glose : performed with great precision; "a surgical air strike"
  - sens voisin (adjectif proche) : accurate ; glose : conforming exactly or almost exactly to fact or to a standard or performing with total accuracy; "an accurate reproduction"; "the accounting was accurate"; "accurate measurements"; "an accurate scale"

### 595. `c69f0b0b`

- mot français : « enseignement » (nom)
- sens proposé :
  - lemmes anglais : education, instruction, teaching, pedagogy, didactics, educational activity
  - glose : the activities of educating or instructing; activities that impart knowledge or skill; "he received no formal education"; "our instruction was carefully programmed"; "good classroom teaching is seldom rewarded"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 596. `f6ed59f9`

- mot français : « fossé » (nom)
- sens proposé :
  - lemmes anglais : chasm
  - glose : a deep opening in the earth's surface
  - hyperonyme : opening, gap ; glose : an open or empty space in or between things; "there was a small opening between the trees"; "the explosion made a gap in the wall"

### 597. `dcfffd46`

- mot français : « dérive » (nom)
- sens proposé :
  - lemmes anglais : diversion, recreation
  - glose : an activity that diverts or amuses or stimulates; "scuba diving is provided as a diversion for tourists"; "for recreation he wrote poetry and solved crossword puzzles"; "drug abuse is often regarded as a form of recreation"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 598. `3b64b147`

- mot français : « directeur » (nom)
- sens proposé :
  - lemmes anglais : administrator, decision maker
  - glose : someone who administers a business
  - hyperonyme : head, chief, top dog ; glose : a person who is in charge; "the head of the whole operation"

### 599. `e372d7c3`

- mot français : « quintette » (nom)
- sens proposé :
  - lemmes anglais : quintet, quintette, quintuplet, quintuple
  - glose : a set of five similar things considered as a unit
  - hyperonyme : set ; glose : a group of things of the same kind that belong together and are so used; "a set of books"; "a set of golf clubs"; "a set of teeth"

### 600. `cca809db`

- mot français : « lance » (nom)
- sens proposé :
  - lemmes anglais : spear, lance, shaft
  - glose : a long pointed rod used as a tool or weapon
  - hyperonyme : weapon, arm, weapon system ; glose : any instrument or instrumentality used in fighting or hunting; "he was licensed to carry a weapon"

### 601. `4cbfa1b9`

- mot français : « saucisse » (nom)
- sens proposé :
  - lemmes anglais : banger
  - glose : (British informal) pork sausage
  - hyperonyme : pork sausage ; glose : sausage containing pork

### 602. `6a777812`

- mot français : « mécène » (nom)
- sens proposé :
  - lemmes anglais : patron
  - glose : the proprietor of an inn
  - hyperonyme : owner, proprietor ; glose : (law) someone who owns (is legal possessor of) a business; "he is the owner of a chain of restaurants"

### 603. `7ff62d0f`

- mot français : « courge » (nom)
- sens proposé :
  - lemmes anglais : squash, squash vine
  - glose : any of numerous annual trailing plants of the genus Cucurbita grown for their fleshy edible fruits
  - hyperonyme : vine ; glose : a plant with a weak stem that derives support from climbing, twining, or creeping along a surface

### 604. `4035e68f`

- mot français : « bourgeon » (nom)
- sens proposé :
  - lemmes anglais : acne
  - glose : an inflammatory disease involving the sebaceous glands of the skin; characterized by papules or pustules or comedones
  - hyperonyme : inflammatory disease ; glose : a disease characterized by inflammation
  - hyperonyme : skin disease, disease of the skin, skin disorder ; glose : a disease affecting the skin

### 605. `c6d367a0`

- mot français : « pur » (adjectif)
- sens proposé :
  - lemmes anglais : clean, clean-living
  - glose : morally pure; "led a clean life"
  - sens voisin (adjectif proche) : moral ; glose : concerned with principles of right and wrong or conforming to standards of behavior and character based on those principles; "moral sense"; "a moral scrutiny"; "a moral lesson"; "a moral quandary"; "moral convictions"; "a moral life"

### 606. `d002aa48`

- mot français : « gros bonnet » (nom)
- sens proposé :
  - lemmes anglais : big shot, big gun, big wheel, big cheese, big deal, big enchilada, big fish, head honcho
  - glose : an important influential person; "he thinks he's a big shot"; "she's a big deal in local politics"; "the Qaeda commander is a very big fish"
  - hyperonyme : important person, influential person, personage ; glose : a person whose actions and opinions strongly influence the course of events

### 607. `dc153a08`

- mot français : « coup de vent » (nom)
- sens proposé :
  - lemmes anglais : gale
  - glose : a strong wind moving 45-90 knots; force 7 to 10 on Beaufort scale
  - hyperonyme : wind, air current, current of air ; glose : air moving (sometimes with considerable force) from an area of high pressure to an area of low pressure; "trees bent under the fierce winds"; "when there is no wind, row"; "the radioactivity was being swept upwards by the air current and out into the atmosphere"

### 608. `d2033037`

- mot français : « correcteur » (adjectif)
- sens proposé :
  - lemmes anglais : corrective
  - glose : tending or intended to correct or counteract or restore to a normal condition; "corrective measures"; "corrective lenses"
  - sens voisin (adjectif proche) : bettering ; glose : changing for the better

### 609. `3866f062`

- mot français : « girafe » (nom)
- sens proposé :
  - lemmes anglais : giraffe, camelopard, Giraffa camelopardalis
  - glose : tallest living quadruped; having a spotted coat and small horns and very long neck and legs; of savannahs of tropical Africa
  - hyperonyme : ruminant ; glose : any of various cud-chewing hoofed mammals having a stomach divided into four (occasionally three) compartments

### 610. `ef987176`

- mot français : « donner » (verbe)
- sens proposé :
  - lemmes anglais : leave, leave alone, leave behind
  - glose : leave unchanged or undisturbed or refrain from taking; "leave it as is"; "leave the young fawn alone"; "leave the flowers that you see in the park behind"
  - hyperonyme : refrain, forbear ; glose : resist doing something; "He refrained from hitting him back"; "she could not forbear weeping"

### 611. `9f326565`

- mot français : « matériel » (nom)
- sens proposé :
  - lemmes anglais : hardware, computer hardware
  - glose : (computer science) the mechanical, magnetic, electronic, and electrical components making up a computer system
  - hyperonyme : component, constituent, element ; glose : an artifact that is one of the individual parts of which a composite entity is made up; especially a part that can be separated from or attached to a system; "spare components for cars"; "a component or constituent element of a system"

### 612. `49715cfa`

- mot français : « axe » (nom)
- sens proposé :
  - lemmes anglais : axle
  - glose : a shaft on which a wheel rotates
  - hyperonyme : shaft ; glose : a long rod or pole (especially the handle of an implement or the body of a weapon like a spear or arrow)

### 613. `6ecb8a7c`

- mot français : « moral » (adjectif)
- sens proposé :
  - lemmes anglais : moral
  - glose : concerned with principles of right and wrong or conforming to standards of behavior and character based on those principles; "moral sense"; "a moral scrutiny"; "a moral lesson"; "a moral quandary"; "moral convictions"; "a moral life"
  - sens voisin (adjectif proche) : chaste ; glose : abstaining from unlawful sexual intercourse

### 614. `75a7cdba`

- mot français : « faucon » (nom)
- sens proposé :
  - lemmes anglais : Falco, genus Falco
  - glose : a genus of Falconidae
  - hyperonyme : bird genus ; glose : a genus of birds

### 615. `7db3a4e2`

- mot français : « plomb » (verbe)
- sens proposé :
  - lemmes anglais : lead
  - glose : tend to or result in; "This remark lead to further arguments among the guests"
  - hyperonyme : leave, result, lead ; glose : have as a result or residue; "The water left a mark on the silk dress"; "Her blood left a stain on the napkin"

### 616. `f334c1b2`

- mot français : « sophiste » (nom)
- sens proposé :
  - lemmes anglais : sophism, sophistry, sophistication
  - glose : a deliberately invalid argument displaying ingenuity in reasoning in the hope of deceiving someone
  - hyperonyme : fallacy, false belief ; glose : a misconception resulting from incorrect reasoning

### 617. `990ef4e4`

- mot français : « camarade » (nom)
- sens proposé :
  - lemmes anglais : mate, fellow
  - glose : one of a pair; "he lost the mate to his shoe"; "one eye was blue but its fellow was brown"
  - hyperonyme : singleton ; glose : a single object (as distinguished from a pair)

### 618. `f0dee294`

- mot français : « fléau » (nom)
- sens proposé :
  - lemmes anglais : blight
  - glose : a state or condition being blighted
  - hyperonyme : devastation, desolation ; glose : the state of being decayed or destroyed

### 619. `57a3452a`

- mot français : « étendre » (verbe)
- sens proposé :
  - lemmes anglais : diffuse, spread, spread out, fan out
  - glose : move outward; "The soldiers fanned out"
  - hyperonyme : spread, distribute ; glose : distribute or disperse widely; "The invaders spread their language all over the country"

### 620. `eb428bf1`

- mot français : « secret » (adjectif)
- sens proposé :
  - lemmes anglais : secret
  - glose : communicated covertly; "their secret signal was a wink"; "secret messages"
  - sens voisin (adjectif proche) : covert ; glose : secret or hidden; not openly practiced or engaged in or shown or avowed; "covert actions by the CIA"; "covert funding for the rebels"

### 621. `c1fd0948`

- mot français : « curate » (nom)
- sens proposé :
  - lemmes anglais : curate, minister of religion, minister, parson, pastor, rector
  - glose : a person authorized to conduct religious worship; "clergymen are usually called ministers in Protestant churches"
  - hyperonyme : clergyman, reverend, man of the cloth ; glose : a member of the clergy and a spiritual leader of the Christian Church

### 622. `49c2b898`

- mot français : « opaque » (adjectif)
- sens proposé :
  - lemmes anglais : opaque
  - glose : not transmitting or reflecting light or radiant energy; impenetrable to sight; "opaque windows of the jail"; "opaque to X-rays"
  - sens voisin (adjectif proche) : cloudy, muddy, mirky, murky, turbid ; glose : (of liquids) clouded as with sediment; "a cloudy liquid"; "muddy coffee"; "murky waters"

### 623. `78c1fb9b`

- mot français : « mantelet » (nom)
- sens proposé :
  - lemmes anglais : mantelet, mantlet
  - glose : portable bulletproof shelter
  - hyperonyme : shelter ; glose : a structure that provides privacy and protection from danger

### 624. `9de48c4d`

- mot français : « boisseau » (nom)
- sens proposé :
  - lemmes anglais : bushel
  - glose : a British imperial capacity measure (liquid or dry) equal to 4 pecks
  - hyperonyme : British capacity unit, Imperial capacity unit ; glose : a unit of measure for capacity officially adopted in the British Imperial System; British units are both dry and wet

### 625. `a8405f8e`

- mot français : « accord » (nom)
- sens proposé :
  - lemmes anglais : agreement
  - glose : the verbal act of agreeing
  - hyperonyme : speech act ; glose : the use of language to perform some act

### 626. `c70cfd2b`

- mot français : « répertoire » (nom)
- sens proposé :
  - lemmes anglais : directory
  - glose : an alphabetical list of names and addresses
  - hyperonyme : reference book, reference, reference work, book of facts ; glose : a book to which you can refer for authoritative facts; "he contributed articles to the basic reference work on that topic"

### 627. `67183638`

- mot français : « sobriété » (nom)
- sens proposé :
  - lemmes anglais : autonomy, self-direction, self-reliance, self-sufficiency
  - glose : personal independence
  - hyperonyme : independence, independency ; glose : freedom from control or influence of another or others

### 628. `fa065836`

- mot français : « floraison » (nom)
- sens proposé :
  - lemmes anglais : blossoming, flowering, florescence, inflorescence, anthesis, efflorescence
  - glose : the time and process of budding and unfolding of blossoms
  - hyperonyme : growth, growing, maturation, development, ontogeny, ontogenesis ; glose : (biology) the process of an individual organism growing organically; a purely biological unfolding of events involved in an organism changing gradually from a simple to a more complex level; "he proposed an indicator of osseous development in children"

### 629. `97b54bab`

- mot français : « arrondi » (nom)
- sens proposé :
  - lemmes anglais : roundness, rotundity
  - glose : the fullness of a tone of voice; "there is a musky roundness to his wordiness"
  - hyperonyme : tone, tone of voice ; glose : the quality of a person's voice; "he began in a conversational tone"; "he spoke in a nervous tone of voice"

### 630. `e1207fe1`

- mot français : « Bar'hes / bar'hes » (nom)
- sens proposé :
  - lemmes anglais : challah, hallah
  - glose : (Judaism) a loaf of white bread containing eggs and leavened with yeast; often formed into braided loaves and glazed with eggs before baking
  - hyperonyme : bread, breadstuff, staff of life ; glose : food made from dough of flour or meal and usually raised with yeast or baking powder and then baked

### 631. `54ec4e6c`

- mot français : « malchance » (nom)
- sens proposé :
  - lemmes anglais : adversity, hardship, hard knocks
  - glose : a state of misfortune or affliction; "debt-ridden farmers struggling with adversity"; "a life of hardship"
  - hyperonyme : misfortune, bad luck, tough luck, ill luck ; glose : an unfortunate state resulting from unfavorable outcomes

### 632. `4a28f0cd`

- mot français : « allumeuse » (nom)
- sens proposé :
  - lemmes anglais : flirt, flirting, flirtation, coquetry, dalliance, toying
  - glose : playful behavior intended to arouse sexual interest
  - hyperonyme : play, frolic, romp, gambol, caper ; glose : gay or light-hearted recreational activity for diversion or amusement; "it was all done in play"; "their frolic in the surf threatened to become ugly"

### 633. `975c8ddc`

- mot français : « Renaissance / renaissance » (nom)
- sens proposé :
  - lemmes anglais : Renaissance, Renascence
  - glose : the period of European history at the close of the Middle Ages and the rise of the modern world; a cultural rebirth from the 14th through the middle of the 17th centuries
  - hyperonyme : (aucun)

### 634. `aca6db51`

- mot français : « moustache » (nom)
- sens proposé :
  - lemmes anglais : beard, face fungus, whiskers
  - glose : the hair growing on the lower part of a man's face
  - hyperonyme : facial hair ; glose : hair on the face (especially on the face of a man)

### 635. `94e2bbfa`

- mot français : « céramique » (nom)
- sens proposé :
  - lemmes anglais : ceramic
  - glose : an artifact made of hard brittle material produced from nonmetallic minerals by firing at high temperatures
  - hyperonyme : instrumentality, instrumentation ; glose : an artifact (or system of artifacts) that is instrumental in accomplishing some end

### 636. `8ed07a71`

- mot français : « marteau » (nom)
- sens proposé :
  - lemmes anglais : hammer throw
  - glose : an athletic competition in which a heavy metal ball that is attached to a flexible wire is hurled as far as possible
  - hyperonyme : field event ; glose : a competition that takes place on a field rather than on a running track

### 637. `39822e76`

- mot français : « pétrin » (nom)
- sens proposé :
  - lemmes anglais : trouble
  - glose : an event causing distress or pain; "what is the trouble?"; "heart trouble"
  - hyperonyme : happening, occurrence, occurrent, natural event ; glose : an event that happens

### 638. `8c8fc296`

- mot français : « opprobre » (nom)
- sens proposé :
  - lemmes anglais : shame
  - glose : a painful emotion resulting from an awareness of inadequacy or guilt
  - hyperonyme : feeling ; glose : the experiencing of affective and emotional states; "she had a feeling of euphoria"; "he had terrible feelings of guilt"; "I disliked him and the feeling was mutual"

### 639. `7cd0e921`

- mot français : « météo » (nom)
- sens proposé :
  - lemmes anglais : meteorology
  - glose : the earth science dealing with phenomena of the atmosphere (especially weather)
  - hyperonyme : earth science ; glose : any of the sciences that deal with the earth or its parts

### 640. `8ca58f98`

- mot français : « stellaires » (nom)
- sens proposé :
  - lemmes anglais : Stellaria, genus Stellaria
  - glose : common chickweed; stitchwort
  - hyperonyme : caryophylloid dicot family ; glose : family of relatively early dicotyledonous plants including mostly flowers

### 641. `79f6d27e`

- mot français : « Mr. » (nom)
- sens proposé :
  - lemmes anglais : Mister, Mr, Mr.
  - glose : a form of address for a man
  - hyperonyme : title, title of respect, form of address ; glose : an identifying appellation signifying status or function: e.g. `Mr.' or `General'; "the professor didn't like his friends to use his formal title"

### 642. `4b2d7fd0`

- mot français : « blâmer » (verbe)
- sens proposé :
  - lemmes anglais : blame, find fault, pick
  - glose : harass with constant criticism; "Don't always pick on your little brother"
  - hyperonyme : knock, criticize, criticise, pick apart ; glose : find fault with; express criticism of; point out real or perceived flaws; "The paper criticized the new movie"; "Don't knock the food--it's free"

### 643. `a0eaa7fe`

- mot français : « élaborer » (verbe)
- sens proposé :
  - lemmes anglais : explicate, formulate, develop
  - glose : elaborate, as of theories and hypotheses; "Could you develop the ideas in your thesis"
  - hyperonyme : speculate, theorize, theorise, conjecture, hypothesize, hypothesise, hypothecate, suppose ; glose : to believe especially on uncertain or tentative grounds; "Scientists supposed that large dinosaurs lived in swamps"

### 644. `cb6428ea`

- mot français : « quinzième » (adjectif)
- sens proposé :
  - lemmes anglais : fifteenth, 15th
  - glose : coming next after the fourteenth and just before the sixteenth in position
  - sens voisin (adjectif proche) : ordinal ; glose : being or denoting a numerical order in a series; "ordinal numbers"; "held an ordinal rank of seventh"

### 645. `5692009d`

- mot français : « Messie / messie » (nom)
- sens proposé :
  - lemmes anglais : Messiah
  - glose : the awaited king of the Jews; the promised and expected deliverer of the Jewish people
  - hyperonyme : (aucun)

### 646. `33e95428`

- mot français : « Lab / lab » (nom)
- sens proposé :
  - lemmes anglais : lab, laboratory, research lab, research laboratory, science lab, science laboratory
  - glose : a workplace for the conduct of scientific research
  - hyperonyme : workplace, work ; glose : a place where work is done; "he arrived at work early today"

### 647. `53dbde5d`

- mot français : « coup » (nom)
- sens proposé :
  - lemmes anglais : gunfire, gunshot
  - glose : the act of shooting a gun; "the gunfire endangered innocent bystanders"; "they retreated in the face of withering enemy fire"
  - hyperonyme : shooting, shot ; glose : the act of firing a projectile; "his shooting was slow but accurate"

### 648. `c384d6d6`

- mot français : « formidable » (adjectif)
- sens proposé :
  - lemmes anglais : brilliant, glorious, magnificent, splendid
  - glose : characterized by grandeur; "the brilliant court life at Versailles"; "a glorious work of art"; "magnificent cathedrals"; "the splendid coronation ceremony"
  - sens voisin (adjectif proche) : impressive ; glose : making a strong or vivid impression; "an impressive ceremony"

### 649. `66bf7eb3`

- mot français : « gala » (nom)
- sens proposé :
  - lemmes anglais : gala, gala affair, jamboree, blowout
  - glose : a gay festivity
  - hyperonyme : celebration, festivity ; glose : any joyous diversion

### 650. `84ac6a8c`

- mot français : « Semi-voyelle / semi-voyelle » (nom)
- sens proposé :
  - lemmes anglais : semivowel, glide
  - glose : a vowellike sound that serves as a consonant
  - hyperonyme : phone, speech sound, sound ; glose : (phonetics) an individual sound unit of speech without concern as to whether or not it is a phoneme of some language

### 651. `7020eb27`

- mot français : « comparable » (adjectif)
- sens proposé :
  - lemmes anglais : comparable, corresponding, like
  - glose : conforming in every respect; "boxes with corresponding dimensions"; "the like period of the preceding year"
  - sens voisin (adjectif proche) : same ; glose : closely similar or comparable in kind or quality or quantity or degree; "curtains the same color as the walls"; "two girls of the same age"; "mother and son have the same blue eyes"; "animals of the same species"; "the same rules as before"; "two boxes having the same dimensions"; "the same day next year"

### 652. `0f792741`

- mot français : « jeu » (nom)
- sens proposé :
  - lemmes anglais : looseness
  - glose : a lack of strict accuracy; laxity of practice; "misunderstandings can often be traced to a looseness of expression"
  - hyperonyme : inaccuracy ; glose : the quality of being inaccurate and having errors

### 653. `4f0fefe2`

- mot français : « fouet » (nom)
- sens proposé :
  - lemmes anglais : whisk, whisk broom
  - glose : a small short-handled broom used to brush clothes
  - hyperonyme : broom ; glose : a cleaning implement for sweeping; bundle of straws or twigs attached to a long handle

### 654. `aff5ea5c`

- mot français : « faire » (verbe)
- sens proposé :
  - lemmes anglais : reach, make, get to, progress to
  - glose : reach a goal, e.g., "make the first team"; "We made it!"; "She may not make the grade"
  - hyperonyme : achieve, accomplish, attain, reach ; glose : to gain with effort; "she achieved her goal despite setbacks"

### 655. `e32f65e9`

- mot français : « refuser » (verbe)
- sens proposé :
  - lemmes anglais : reject, spurn, freeze off, scorn, pooh-pooh, disdain, turn down
  - glose : reject with contempt; "She spurned his advances"
  - hyperonyme : refuse, decline ; glose : show unwillingness towards; "he declined to join the group on a hike"

### 656. `2bb5af4b`

- mot français : « chambre noire » (nom)
- sens proposé :
  - lemmes anglais : darkroom
  - glose : a room in which photographs are developed
  - hyperonyme : room ; glose : an area within a building enclosed by walls and floor and ceiling; "the rooms were very small but they had a nice view"

### 657. `f0558c66`

- mot français : « frère » (nom)
- sens proposé :
  - lemmes anglais : Brother
  - glose : (Roman Catholic Church) a title given to a monk and used as form of address; "a Benedictine Brother"
  - hyperonyme : monk, monastic ; glose : a male religious living in a cloister and devoting himself to contemplation and prayer and work

### 658. `4af5c676`

- mot français : « timon » (nom)
- sens proposé :
  - lemmes anglais : Pole
  - glose : a native or inhabitant of Poland
  - hyperonyme : European ; glose : a native or inhabitant of Europe

### 659. `6ddf1c77`

- mot français : « objectif » (nom)
- sens proposé :
  - lemmes anglais : goal, end
  - glose : the state of affairs that a plan is intended to achieve and that (when achieved) terminates behavior intended to achieve it; "the ends justify the means"
  - hyperonyme : content, cognitive content, mental object ; glose : the sum or range of what has been perceived, discovered, or learned

### 660. `65d5eb0d`

- mot français : « fer à repasser » (nom)
- sens proposé :
  - lemmes anglais : iron, branding iron
  - glose : implement used to brand live stock
  - hyperonyme : implement ; glose : instrumentation (a piece of equipment or tool) used to effect an end

### 661. `dea0b22d`

- mot français : « rappeler » (verbe)
- sens proposé :
  - lemmes anglais : out, come out
  - glose : be made known; be disclosed or revealed; "The truth will out"
  - hyperonyme : (aucun)

### 662. `9152a224`

- mot français : « dégoutant » (adjectif)
- sens proposé :
  - lemmes anglais : fetid, foetid, foul, foul-smelling, funky, noisome, smelly, stinking, ill-scented
  - glose : offensively malodorous; "a foul odor"; "the kitchen smelled really funky"
  - sens voisin (adjectif proche) : malodorous, malodourous, unpleasant-smelling, ill-smelling, stinky ; glose : having an unpleasant smell

### 663. `abc1e0e8`

- mot français : « pétard » (nom)
- sens proposé :
  - lemmes anglais : gunman, gunslinger, hired gun, gun, gun for hire, triggerman, hit man, hitman, torpedo, shooter
  - glose : a professional killer who uses a gun
  - hyperonyme : murderer, liquidator, manslayer ; glose : a criminal who commits homicide (who performs the unlawful premeditated killing of another human being)

### 664. `fece9246`

- mot français : « partir » (verbe)
- sens proposé :
  - lemmes anglais : impart, leave, give, pass on
  - glose : transmit (knowledge or skills); "give a secret to the Russians"; "leave your name and address here"; "impart a new skill to the students"
  - hyperonyme : tell ; glose : let something be known; "Tell them that you will be late"

### 665. `db38cd5f`

- mot français : « lurcher » (nom)
- sens proposé :
  - lemmes anglais : lurker, skulker, lurcher
  - glose : someone waiting in concealment
  - hyperonyme : waiter ; glose : a person who waits or awaits

### 666. `5ea3eba6`

- mot français : « inachis io » (nom)
- sens proposé :
  - lemmes anglais : peacock, peacock butterfly, Inachis io
  - glose : European butterfly having reddish-brown wings each marked with a purple eyespot
  - hyperonyme : nymphalid, nymphalid butterfly, brush-footed butterfly, four-footed butterfly ; glose : medium to large butterflies found worldwide typically having brightly colored wings and much-reduced nonfunctional forelegs carried folded on the breast

### 667. `83aacfde`

- mot français : « Henry / henry » (nom)
- sens proposé :
  - lemmes anglais : Henry, Patrick Henry
  - glose : a leader of the American Revolution and a famous orator who spoke out against British rule of the American colonies (1736-1799)
  - hyperonyme : (aucun)

### 668. `77c4af0d`

- mot français : « potager » (nom)
- sens proposé :
  - lemmes anglais : garden
  - glose : a yard or lawn adjoining a house
  - hyperonyme : yard, grounds, curtilage ; glose : the enclosed land around a house or other building; "it was a small house with almost no yard"

### 669. `7e125570`

- mot français : « crique » (nom)
- sens proposé :
  - lemmes anglais : intake, inlet
  - glose : an opening through which fluid is admitted to a tube or container
  - hyperonyme : opening ; glose : a vacant or unobstructed space that is man-made; "they left a small opening for the cat at the bottom of the door"

### 670. `a1db486b`

- mot français : « mode » (nom)
- sens proposé :
  - lemmes anglais : template, templet, guide
  - glose : a model or standard for making comparisons
  - hyperonyme : model, example ; glose : a representative form or pattern; "I profited from his example"

### 671. `39872577`

- mot français : « spire » (nom)
- sens proposé :
  - lemmes anglais : turn
  - glose : taking a short walk out and back; "we took a turn in the park"
  - hyperonyme : walk ; glose : the act of walking somewhere; "he took a walk after lunch"

### 672. `1e0a54e9`

- mot français : « commissariat » (nom)
- sens proposé :
  - lemmes anglais : police station, police headquarters, station house
  - glose : a station that serves as headquarters for police in a particular district; serves as a place from which policemen are dispatched and to which arrested persons are brought
  - hyperonyme : station ; glose : a facility equipped with special equipment and personnel for a particular purpose; "he started looking for a gas station"; "the train pulled into the station"

### 673. `9039ef44`

- mot français : « diagramme » (verbe)
- sens proposé :
  - lemmes anglais : diagram, plot
  - glose : make a schematic or technical drawing of that shows interactions among variables or how something is constructed
  - hyperonyme : draw ; glose : represent by making a drawing of, as with a pencil, chalk, etc. on a surface; "She drew an elephant"; "Draw me a horse"

### 674. `ae7fcb4e`

- mot français : « restreindre » (verbe)
- sens proposé :
  - lemmes anglais : reduce
  - glose : undergo meiosis; "The cells reduce"
  - hyperonyme : separate, divide, part ; glose : come apart; "The two pieces that we had glued separated"

### 675. `a7a56712`

- mot français : « twin » (nom)
- sens proposé :
  - lemmes anglais : Gemini, Twin
  - glose : (astrology) a person who is born while the sun is in Gemini
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 676. `433b665d`

- mot français : « écart » (nom)
- sens proposé :
  - lemmes anglais : passing, loss, departure, exit, expiration, going, release
  - glose : euphemistic expressions for death; "thousands mourned his passing"
  - hyperonyme : death, decease, expiry ; glose : the event of dying or departure from life; "her death came as a terrible shock"; "upon your decease the capital will pass to your grandchildren"

### 677. `d900e402`

- mot français : « sorcellerie » (nom)
- sens proposé :
  - lemmes anglais : sorcery, black magic, black art, necromancy
  - glose : the belief in magical spells that harness occult forces or evil spirits to produce unnatural effects in the world
  - hyperonyme : magic, thaumaturgy ; glose : any art that invokes supernatural powers

### 678. `8775d54c`

- mot français : « Polonais » (nom)
- sens proposé :
  - lemmes anglais : pole
  - glose : one of two divergent or mutually exclusive opinions; "they are at opposite poles"; "they are poles apart"
  - hyperonyme : opinion, sentiment, persuasion, view, thought ; glose : a personal belief or judgment that is not founded on proof or certainty; "my opinion differs from yours"; "I am not of your persuasion"; "what are your thoughts on Haiti?"

### 679. `ca64d043`

- mot français : « cow-boy » (nom)
- sens proposé :
  - lemmes anglais : vaquero, buckaroo, buckeroo
  - glose : local names for a cowboy (`vaquero' is used especially in southwestern and central Texas and `buckaroo' is used especially in California)
  - hyperonyme : cowboy, cowpuncher, puncher, cowman, cattleman, cowpoke, cowhand, cowherd ; glose : a hired hand who tends cattle and performs other duties on horseback

### 680. `13188180`

- mot français : « mégère » (nom)
- sens proposé :
  - lemmes anglais : shrew, termagant
  - glose : a scolding nagging bad-tempered woman
  - hyperonyme : unpleasant woman, disagreeable woman ; glose : a woman who is an unpleasant person

### 681. `a16933a2`

- mot français : « accouchement » (nom)
- sens proposé :
  - lemmes anglais : British Labour Party, Labour Party, Labour, Labor
  - glose : a political party formed in Great Britain in 1900; characterized by the promotion of labor's interests and formerly the socialization of key industries
  - hyperonyme : labor party, labour party ; glose : a left-of-center political party formed to represent the interest of ordinary working people

### 682. `9590587f`

- mot français : « réaliser » (verbe)
- sens proposé :
  - lemmes anglais : understand, realize, realise, see
  - glose : perceive (an idea or situation) mentally; "Now I see!"; "I just can't see your point"; "Does she realize how important this decision is?"; "I don't understand the idea"
  - hyperonyme : (aucun)

### 683. `1496c9e2`

- mot français : « renseignement » (nom)
- sens proposé :
  - lemmes anglais : message, content, subject matter, substance
  - glose : what a communication that is about something is about
  - hyperonyme : communication ; glose : something that is communicated by or to or between people or groups

### 684. `b5b7571b`

- mot français : « montagne » (nom)
- sens proposé :
  - lemmes anglais : Highlands, Highlands of Scotland
  - glose : a mountainous region of northern Scotland famous for its rugged beauty; known for the style of dress (the kilt and tartan) and the clan system (now in disuse)
  - hyperonyme : (aucun)

### 685. `9ad2a00c`

- mot français : « améliorer » (verbe)
- sens proposé :
  - lemmes anglais : better, improve, ameliorate, meliorate
  - glose : get better; "The weather improved toward evening"
  - hyperonyme : change state, turn ; glose : undergo a transformation or a change of position or action; "We turned from Socialism to Capitalism"; "The people turned against the President when he stole the election"

### 686. `c0b0b985`

- mot français : « hostilité » (nom)
- sens proposé :
  - lemmes anglais : hostilities, belligerency
  - glose : fighting; acts of overt warfare; "the outbreak of hostilities"
  - hyperonyme : combat, armed combat ; glose : an engagement fought between two military forces

### 687. `a0636551`

- mot français : « nutritionnel » (adjectif)
- sens proposé :
  - lemmes anglais : nutritional, nutritionary
  - glose : of or relating to or providing nutrition; "nutritional information"
  - hyperonyme : (aucun)

