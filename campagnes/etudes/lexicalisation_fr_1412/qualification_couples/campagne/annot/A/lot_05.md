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

### 460. `101c9249`

- mot français : « henry » (nom)
- sens proposé :
  - lemmes anglais : henry, H
  - glose : a unit of inductance in which an induced electromotive force of one volt is produced when the current is varied at the rate of one ampere per second
  - hyperonyme : inductance unit ; glose : a measure of the property of an electric circuit by which an electromotive force is induced in it

### 461. `fa065836`

- mot français : « floraison » (nom)
- sens proposé :
  - lemmes anglais : blossoming, flowering, florescence, inflorescence, anthesis, efflorescence
  - glose : the time and process of budding and unfolding of blossoms
  - hyperonyme : growth, growing, maturation, development, ontogeny, ontogenesis ; glose : (biology) the process of an individual organism growing organically; a purely biological unfolding of events involved in an organism changing gradually from a simple to a more complex level; "he proposed an indicator of osseous development in children"

### 462. `d39f354b`

- mot français : « estamper » (verbe)
- sens proposé :
  - lemmes anglais : wangle, finagle, manage
  - glose : achieve something by means of trickery or devious methods
  - hyperonyme : achieve, accomplish, attain, reach ; glose : to gain with effort; "she achieved her goal despite setbacks"

### 463. `e9e7482c`

- mot français : « distribution » (nom)
- sens proposé :
  - lemmes anglais : cast, cast of characters, dramatis personae
  - glose : the actors in a play
  - hyperonyme : gathering, assemblage ; glose : a group of persons together in one place

### 464. `239d7d9c`

- mot français : « drapeau » (nom)
- sens proposé :
  - lemmes anglais : iris, flag, fleur-de-lis, sword lily
  - glose : plants with sword-shaped leaves and erect stalks bearing bright-colored flowers composed of three petals and three drooping sepals
  - hyperonyme : iridaceous plant ; glose : any bulbous plant of the family Iridaceae

### 465. `8b33397f`

- mot français : « houblon » (nom)
- sens proposé :
  - lemmes anglais : hop, hops
  - glose : twining perennials having cordate leaves and flowers arranged in conelike spikes; the dried flowers of this plant are used in brewing to add the characteristic bitter taste to beer
  - hyperonyme : vine ; glose : a plant with a weak stem that derives support from climbing, twining, or creeping along a surface

### 466. `5ec20341`

- mot français : « arête » (nom)
- sens proposé :
  - lemmes anglais : ridge
  - glose : a long narrow natural elevation on the floor of the ocean
  - hyperonyme : geological formation, formation ; glose : (geology) the geological features of the earth

### 467. `26d51893`

- mot français : « mars » (nom)
- sens proposé :
  - lemmes anglais : march
  - glose : a steady advance; "the march of science"; "the march of time"
  - hyperonyme : progress, progression, procession, advance, advancement, forward motion, onward motion ; glose : the act of moving forward (as toward a goal)

### 468. `1b6ba2b1`

- mot français : « pride » (nom)
- sens proposé :
  - lemmes anglais : pride, pridefulness
  - glose : a feeling of self-respect and personal worth
  - hyperonyme : feeling ; glose : the experiencing of affective and emotional states; "she had a feeling of euphoria"; "he had terrible feelings of guilt"; "I disliked him and the feeling was mutual"

### 469. `3c4cbb36`

- mot français : « désamiantage » (nom)
- sens proposé :
  - lemmes anglais : removal, remotion
  - glose : the act of removing; "he had surgery for the removal of a malignancy"
  - hyperonyme : separation ; glose : the act of dividing or disconnecting

### 470. `26320132`

- mot français : « opposé » (nom)
- sens proposé :
  - lemmes anglais : reverse, contrary, opposite
  - glose : a relation of direct opposition; "we thought Sue was older than Bill but just the reverse was true"
  - hyperonyme : opposition, oppositeness ; glose : the relation between opposed entities

### 471. `83aacfde`

- mot français : « Henry / henry » (nom)
- sens proposé :
  - lemmes anglais : Henry, Patrick Henry
  - glose : a leader of the American Revolution and a famous orator who spoke out against British rule of the American colonies (1736-1799)
  - hyperonyme : (aucun)

### 472. `c8c99e5e`

- mot français : « tronçon » (nom)
- sens proposé :
  - lemmes anglais : dais, podium, pulpit, rostrum, ambo, stump, soapbox
  - glose : a platform raised above the surrounding level to give prominence to the person on it
  - hyperonyme : platform ; glose : a raised horizontal surface; "the speaker mounted the platform"

### 473. `31a78f79`

- mot français : « débrouiller » (verbe)
- sens proposé :
  - lemmes anglais : unravel, unknot, unscramble, untangle, unpick
  - glose : become or cause to become undone by separating the fibers or threads of; "unravel the thread"
  - hyperonyme : undo ; glose : cancel, annul, or reverse an action or its effect; "I wish I could undo my actions"

### 474. `757cec02`

- mot français : « dentition » (nom)
- sens proposé :
  - lemmes anglais : teething, dentition, odontiasis
  - glose : the eruption through the gums of baby teeth
  - hyperonyme : growth, growing, maturation, development, ontogeny, ontogenesis ; glose : (biology) the process of an individual organism growing organically; a purely biological unfolding of events involved in an organism changing gradually from a simple to a more complex level; "he proposed an indicator of osseous development in children"

### 475. `3b499043`

- mot français : « émission » (nom)
- sens proposé :
  - lemmes anglais : display, show
  - glose : something intended to communicate a particular impression; "made a display of strength"; "a show of impatience"; "a good show of looking interested"
  - hyperonyme : demonstration, demo ; glose : a visual presentation showing how something works; "the lecture was accompanied by dramatic demonstrations"; "the lecturer shot off a pistol as a demonstration of the startle response"

### 476. `640e0317`

- mot français : « familier » (adjectif)
- sens proposé :
  - lemmes anglais : familiar
  - glose : well known or easily recognized; "a familiar figure"; "familiar songs"; "familiar guests"
  - sens voisin (adjectif proche) : acquainted ; glose : having fair knowledge of; "they were acquainted"; "fully acquainted with the facts"

### 477. `64626fdd`

- mot français : « désert » (adjectif)
- sens proposé :
  - lemmes anglais : godforsaken, waste, wild
  - glose : located in a dismal or remote area; desolate; "a desert island"; "a godforsaken wilderness crossroads"; "a wild stretch of land"; "waste places"
  - sens voisin (adjectif proche) : inhospitable ; glose : unfavorable to life or growth; "the barren inhospitable desert"; "inhospitable mountain areas"

### 478. `3b0db156`

- mot français : « T » (nom)
- sens proposé :
  - lemmes anglais : metric ton, MT, tonne, t
  - glose : a unit of weight equivalent to 1000 kilograms
  - hyperonyme : metric weight unit, weight unit ; glose : a decimal unit of weight based on the gram

### 479. `f1d7653a`

- mot français : « câble » (nom)
- sens proposé :
  - lemmes anglais : cable, cable length, cable's length
  - glose : a nautical unit of depth
  - hyperonyme : linear unit, linear measure ; glose : a unit of measurement of length

### 480. `5063e195`

- mot français : « divergence » (nom)
- sens proposé :
  - lemmes anglais : separation
  - glose : the space where a division or parting occurs; "he hid in the separation between walls"
  - hyperonyme : space ; glose : an area reserved for some particular purpose; "the laboratory's floor space"

### 481. `ee3f4c48`

- mot français : « tricherie » (nom)
- sens proposé :
  - lemmes anglais : deception, deceit, dissembling, dissimulation
  - glose : the act of deceiving
  - hyperonyme : falsification, misrepresentation ; glose : a willful perversion of facts

### 482. `31c47340`

- mot français : « chambranle » (nom)
- sens proposé :
  - lemmes anglais : skeleton, skeletal frame, frame, underframe
  - glose : the internal supporting structure that gives an artifact its shape; "the building has a steel skeleton"
  - hyperonyme : supporting structure ; glose : a structure that serves to support something

### 483. `1df7a3be`

- mot français : « gare » (nom)
- sens proposé :
  - lemmes anglais : station
  - glose : a facility equipped with special equipment and personnel for a particular purpose; "he started looking for a gas station"; "the train pulled into the station"
  - hyperonyme : facility, installation ; glose : a building or place that provides a particular service or is used for a particular industry; "the assembly plant is an enormous facility"

### 484. `7db3a4e2`

- mot français : « plomb » (verbe)
- sens proposé :
  - lemmes anglais : lead
  - glose : tend to or result in; "This remark lead to further arguments among the guests"
  - hyperonyme : leave, result, lead ; glose : have as a result or residue; "The water left a mark on the silk dress"; "Her blood left a stain on the napkin"

### 485. `f52aded9`

- mot français : « équilibre » (nom)
- sens proposé :
  - lemmes anglais : proportion, proportionality, balance
  - glose : harmonious arrangement or relation of parts or elements within a whole (as in a design); "in all perfectly beautiful objects there is found the opposition of one part to another and a reciprocal balance"- John Ruskin
  - hyperonyme : placement, arrangement ; glose : the spatial property of the way in which something is placed; "the arrangement of the furniture"; "the placement of the chairs"

### 486. `86a5c605`

- mot français : « sauvetage » (nom)
- sens proposé :
  - lemmes anglais : save
  - glose : (sports) the act of preventing the opposition from scoring; "the goalie made a brilliant save"; "the relief pitcher got credit for a save"
  - hyperonyme : prevention, bar ; glose : the act of preventing; "there was no bar against leaving"; "money was allocated to study the cause and prevention of influenza"

### 487. `e2a447f2`

- mot français : « cuisinière » (nom)
- sens proposé :
  - lemmes anglais : cook
  - glose : someone who cooks food
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills

### 488. `b0a5d59c`

- mot français : « fervent » (nom)
- sens proposé :
  - lemmes anglais : admirer, adorer
  - glose : someone who admires a young woman; "she had many admirers"
  - hyperonyme : lover ; glose : a person who loves someone or is loved by someone

### 489. `c43d0555`

- mot français : « cuneus » (nom)
- sens proposé :
  - lemmes anglais : wedge, wedge shape, cuneus
  - glose : any shape that is triangular in cross section
  - hyperonyme : triangle, trigon, trilateral ; glose : a three-sided polygon

### 490. `a41b34bd`

- mot français : « sacristie » (nom)
- sens proposé :
  - lemmes anglais : vestry, sacristy
  - glose : a room in a church where sacred vessels and vestments are kept or meetings are held
  - hyperonyme : room ; glose : an area within a building enclosed by walls and floor and ceiling; "the rooms were very small but they had a nice view"

### 491. `ad63359a`

- mot français : « stupéfaction » (nom)
- sens proposé :
  - lemmes anglais : fear, reverence, awe, veneration
  - glose : a feeling of profound respect for someone or something; "the fear of God"; "the Chinese reverence for the dead"; "the French treat food with gentle reverence"; "his respect for the law bordered on veneration"
  - hyperonyme : emotion ; glose : any strong feeling

### 492. `5f026583`

- mot français : « dominion » (nom)
- sens proposé :
  - lemmes anglais : Dominion
  - glose : one of the self-governing nations in the British Commonwealth
  - hyperonyme : state, nation, country, land, commonwealth, res publica, body politic ; glose : a politically organized body of people under a single government; "the state has elected a new president"; "African nations"; "students who had come to the nation's capitol"; "the country's largest manufacturer"; "an industrialized land"

### 493. `aa692053`

- mot français : « augure » (nom)
- sens proposé :
  - lemmes anglais : augur, auspex
  - glose : (ancient Rome) a religious official who interpreted omens to guide public policy
  - hyperonyme : prophet, prophesier, oracle, seer, vaticinator ; glose : an authoritative person who divines the future

### 494. `afa7ea84`

- mot français : « ensorceleur » (nom)
- sens proposé :
  - lemmes anglais : sorceress
  - glose : a woman sorcerer
  - hyperonyme : sorcerer, magician, wizard, necromancer, thaumaturge, thaumaturgist ; glose : one who practices magic or sorcery

### 495. `1e7bb1ee`

- mot français : « embargo » (nom)
- sens proposé :
  - lemmes anglais : boycott
  - glose : a group's refusal to have commercial dealings with some organization in protest against its policies
  - hyperonyme : protest, objection, dissent ; glose : the act of protesting; a public (often organized) manifestation of dissent

### 496. `990ef4e4`

- mot français : « camarade » (nom)
- sens proposé :
  - lemmes anglais : mate, fellow
  - glose : one of a pair; "he lost the mate to his shoe"; "one eye was blue but its fellow was brown"
  - hyperonyme : singleton ; glose : a single object (as distinguished from a pair)

### 497. `54ec4e6c`

- mot français : « malchance » (nom)
- sens proposé :
  - lemmes anglais : adversity, hardship, hard knocks
  - glose : a state of misfortune or affliction; "debt-ridden farmers struggling with adversity"; "a life of hardship"
  - hyperonyme : misfortune, bad luck, tough luck, ill luck ; glose : an unfortunate state resulting from unfavorable outcomes

### 498. `fdaebb0c`

- mot français : « connivence » (nom)
- sens proposé :
  - lemmes anglais : complicity
  - glose : guilt as an accomplice in a crime or offense
  - hyperonyme : guilt, guiltiness ; glose : the state of having committed an offense

### 499. `938e9d6d`

- mot français : « décharge » (nom)
- sens proposé :
  - lemmes anglais : unloading
  - glose : the labor of taking a load of something off of or out of a vehicle or ship or container etc.
  - hyperonyme : handling ; glose : manual (or mechanical) carrying or moving or delivering or working with something

### 500. `f0b7a1bf`

- mot français : « sanction » (nom)
- sens proposé :
  - lemmes anglais : penalty
  - glose : (games) a handicap or disadvantage that is imposed on a competitor (or a team) for an infraction of the rules of the game
  - hyperonyme : handicap ; glose : advantage given to a competitor to equalize chances of winning

### 501. `6c4f5731`

- mot français : « petit » (adjectif)
- sens proposé :
  - lemmes anglais : microscopic, microscopical
  - glose : visible under a microscope; using a microscope
  - sens voisin (adjectif proche) : visible, seeable ; glose : capable of being seen; or open to easy view; "a visible object"; "visible stars"; "mountains visible in the distance"; "a visible change of expression"; "visible files"

### 502. `a46f589a`

- mot français : « Allemande » (nom)
- sens proposé :
  - lemmes anglais : German
  - glose : a person of German nationality
  - hyperonyme : European ; glose : a native or inhabitant of Europe

### 503. `034f98fa`

- mot français : « castor » (nom)
- sens proposé :
  - lemmes anglais : beaver, beaver fur
  - glose : the soft brown fur of the beaver
  - hyperonyme : fur, pelt ; glose : the dressed hairy coat of a mammal

### 504. `7c9e9a2b`

- mot français : « noyau » (nom)
- sens proposé :
  - lemmes anglais : core
  - glose : the chamber of a nuclear reactor containing the fissile material where the reaction takes place
  - hyperonyme : chamber ; glose : a natural or artificial enclosed space

### 505. `08b81787`

- mot français : « affrontement » (nom)
- sens proposé :
  - lemmes anglais : clang, clangor, clangour, clangoring, clank, clash, crash
  - glose : a loud resonant repeating noise; "he could hear the clang of distant bells"
  - hyperonyme : noise ; glose : sound of any kind (especially unintelligible or dissonant sound); "he enjoyed the street noises"; "they heard indistinct noises of people talking"; "during the firework display that ended the gala the noise reached 98 decibels"

### 506. `e8978cbc`

- mot français : « broche » (nom)
- sens proposé :
  - lemmes anglais : spike
  - glose : a sharp-pointed projection along the top of a fence or wall (or a dinosaur)
  - hyperonyme : projection ; glose : any structure that branches out from a central support

### 507. `ea969846`

- mot français : « intérieur » (adjectif)
- sens proposé :
  - lemmes anglais : inward
  - glose : relating to or existing in the mind or thoughts; "a concern with inward reflections"
  - sens voisin (adjectif proche) : indwelling ; glose : existing or residing as an inner activating spirit or force or principle; "an indwelling divinity"; "an indwelling goodness"

### 508. `91c3df31`

- mot français : « tape » (nom)
- sens proposé :
  - lemmes anglais : flop, bust, fizzle
  - glose : a complete failure; "the play was a dismal flop"
  - hyperonyme : failure ; glose : an event that does not accomplish its intended purpose; "the surprise party was a complete failure"

### 509. `df2953bd`

- mot français : « pierre » (nom)
- sens proposé :
  - lemmes anglais : Stone, Oliver Stone
  - glose : United States filmmaker (born in 1946)
  - hyperonyme : (aucun)

### 510. `b5f028ca`

- mot français : « dixième » (nom)
- sens proposé :
  - lemmes anglais : one-tenth, tenth, tenth part, ten percent
  - glose : a tenth part; one part in ten equal parts
  - hyperonyme : common fraction, simple fraction ; glose : the quotient of two integers

### 511. `0ac3a209`

- mot français : « avoir » (verbe)
- sens proposé :
  - lemmes anglais : flim-flam, play a joke on, play tricks, trick, fob, fox, pull a fast one on, play a trick on
  - glose : deceive somebody; "We tricked the teacher into thinking that class would be cancelled next week"
  - hyperonyme : deceive, lead on, delude, cozen ; glose : be false to; be dishonest with

### 512. `34530fa4`

- mot français : « évaluer » (verbe)
- sens proposé :
  - lemmes anglais : evaluate, pass judgment, judge
  - glose : form a critical opinion of; "I cannot judge some works of modern art"; "How do you evaluate this grant proposal?" "We shouldn't pass judgment on other people"
  - hyperonyme : think, cogitate, cerebrate ; glose : use or exercise the mind or one's power of reason in order to make inferences, decisions, or arrive at a solution or judgments; "I've been thinking all day and getting nowhere"

### 513. `051c10bd`

- mot français : « coutume » (nom)
- sens proposé :
  - lemmes anglais : mores
  - glose : (sociology) the conventions that embody the fundamental values of a group
  - hyperonyme : convention, normal, pattern, rule, formula ; glose : something regarded as a normative example; "the convention of not naming the main character"; "violence is the rule not the exception"; "his formula for impressing visitors"

### 514. `7d8cb830`

- mot français : « contusion » (nom)
- sens proposé :
  - lemmes anglais : bruise, contusion
  - glose : an injury that doesn't break the skin but results in some discoloration
  - hyperonyme : injury, hurt, harm, trauma ; glose : any physical damage to the body caused by violence or accident or fracture etc.

### 515. `2c451a2f`

- mot français : « député » (nom)
- sens proposé :
  - lemmes anglais : congressman, congresswoman, representative
  - glose : a member of the United States House of Representatives
  - hyperonyme : legislator ; glose : someone who makes or enacts laws

### 516. `7506cb1d`

- mot français : « coureur » (nom)
- sens proposé :
  - lemmes anglais : runner
  - glose : a long narrow carpet
  - hyperonyme : rug, carpet, carpeting ; glose : floor covering consisting of a piece of thick heavy fabric (usually with nap or pile)

### 517. `7dda2382`

- mot français : « terrestre » (adjectif)
- sens proposé :
  - lemmes anglais : sublunar, sublunary, terrestrial
  - glose : of this earth; "transcendental motives for sublunary actions"; "fleeting sublunary pleasures"; "the nearest to an angelic being that treads this terrestrial ball"
  - sens voisin (adjectif proche) : earthly ; glose : of or belonging to or characteristic of this earth as distinguished from heaven; "earthly beings"; "believed that our earthly life is all that matters"; "earthly love"; "our earthly home"

### 518. `148a5279`

- mot français : « puissance » (nom)
- sens proposé :
  - lemmes anglais : load
  - glose : the power output of a generator or power plant
  - hyperonyme : electrical power, electric power, wattage ; glose : the product of voltage and current

### 519. `c0b0b985`

- mot français : « hostilité » (nom)
- sens proposé :
  - lemmes anglais : hostilities, belligerency
  - glose : fighting; acts of overt warfare; "the outbreak of hostilities"
  - hyperonyme : combat, armed combat ; glose : an engagement fought between two military forces

### 520. `f28315c2`

- mot français : « creux » (nom)
- sens proposé :
  - lemmes anglais : pit, cavity
  - glose : a sizeable hole (usually in the ground); "they dug a pit to bury the body"
  - hyperonyme : hole, hollow ; glose : a depression hollowed out of solid matter

### 521. `2ac6ae5b`

- mot français : « cercueil » (nom)
- sens proposé :
  - lemmes anglais : casket, jewel casket
  - glose : small and often ornate box for holding jewels or other valuables
  - hyperonyme : box ; glose : a (usually rectangular) container; may have a lid; "he rummaged through a box of spare parts"

### 522. `dc79fab2`

- mot français : « tour de contrôle » (nom)
- sens proposé :
  - lemmes anglais : control tower
  - glose : a tower with an elevated workspace enclosed in glass for the visual observation of aircraft around an airport
  - hyperonyme : tower ; glose : a structure taller than its diameter; can stand alone or be attached to a larger building

### 523. `df066691`

- mot français : « chevaucher » (verbe)
- sens proposé :
  - lemmes anglais : ride, mount
  - glose : copulate with; "The bull was riding the cow"
  - hyperonyme : copulate, mate, pair, couple ; glose : engage in sexual intercourse; "Birds mate in the Spring"

### 524. `480fc111`

- mot français : « loup de mer » (nom)
- sens proposé :
  - lemmes anglais : Strategic Arms Limitation Talks, SALT
  - glose : negotiations between the United States and the Union of Soviet Socialist Republics opened in 1969 in Helsinki designed to limit both countries' stock of nuclear weapons
  - hyperonyme : (aucun)

### 525. `3399ad66`

- mot français : « alambic » (nom)
- sens proposé :
  - lemmes anglais : hush, stillness, still
  - glose : (poetic) tranquil silence; "the still of the night"
  - hyperonyme : silence, quiet ; glose : the absence of sound; "he needed silence in order to sleep"; "the street was quiet"

### 526. `6a7e9cc7`

- mot français : « émettre » (verbe)
- sens proposé :
  - lemmes anglais : voice
  - glose : give voice to; "He voiced his concern"
  - hyperonyme : express, verbalize, verbalise, utter, give tongue to ; glose : articulate; either verbally or with a cry, shout, or noise; "She expressed her anger"; "He uttered a curse"

### 527. `e0286731`

- mot français : « squall » (nom)
- sens proposé :
  - lemmes anglais : squall
  - glose : sudden violent winds; often accompanied by precipitation
  - hyperonyme : wind, air current, current of air ; glose : air moving (sometimes with considerable force) from an area of high pressure to an area of low pressure; "trees bent under the fierce winds"; "when there is no wind, row"; "the radioactivity was being swept upwards by the air current and out into the atmosphere"

### 528. `1da30b00`

- mot français : « fretin » (nom)
- sens proposé :
  - lemmes anglais : pip-squeak, squirt, small fry
  - glose : someone who is small and insignificant
  - hyperonyme : cipher, cypher, nobody, nonentity ; glose : a person of no influence

### 529. `c9b98ae9`

- mot français : « cime » (nom)
- sens proposé :
  - lemmes anglais : acme, height, elevation, peak, pinnacle, summit, superlative, meridian, tiptop, top
  - glose : the highest level or degree attainable; the highest stage of development; "his landscapes were deemed the acme of beauty"; "the artist's gifts are at their acme"; "at the height of her career"; "the peak of perfection"; "summer was at its peak"; "...catapulted Einstein to the pinnacle of fame"; "the summit of his ambition"; "so many highest superlatives achieved by man"; "at the top of his profession"
  - hyperonyme : degree, level, stage, point ; glose : a specific identifiable position in a continuum or series or especially in a process; "a remarkable degree of frankness"; "at what stage are the social sciences?"

### 530. `5e804374`

- mot français : « intérêt » (nom)
- sens proposé :
  - lemmes anglais : stake
  - glose : instrument of execution consisting of a vertical post that a victim is tied to for burning
  - hyperonyme : instrument of execution ; glose : an instrument designed and used to take the life of a condemned person

### 531. `67183638`

- mot français : « sobriété » (nom)
- sens proposé :
  - lemmes anglais : autonomy, self-direction, self-reliance, self-sufficiency
  - glose : personal independence
  - hyperonyme : independence, independency ; glose : freedom from control or influence of another or others

### 532. `d2033037`

- mot français : « correcteur » (adjectif)
- sens proposé :
  - lemmes anglais : corrective
  - glose : tending or intended to correct or counteract or restore to a normal condition; "corrective measures"; "corrective lenses"
  - sens voisin (adjectif proche) : bettering ; glose : changing for the better

### 533. `cd1cca44`

- mot français : « vert » (adjectif)
- sens proposé :
  - lemmes anglais : raw, new
  - glose : lacking training or experience; "the new men were eager to fight"; "raw recruits"
  - sens voisin (adjectif proche) : inexperienced, inexperient ; glose : lacking practical experience or training

### 534. `c432dab3`

- mot français : « recherche » (nom)
- sens proposé :
  - lemmes anglais : pursuit, pursuance, quest
  - glose : a search for an alternative that meets cognitive criteria; "the pursuit of love"; "life is more than the pursuance of fame"; "a quest for wealth"
  - hyperonyme : search ; glose : the examination of alternative hypotheses; "his search for a move that would avoid checkmate was unsuccessful"

### 535. `3eec8c7d`

- mot français : « révélation » (nom)
- sens proposé :
  - lemmes anglais : disclosure, revelation, revealing
  - glose : the speech act of making something evident
  - hyperonyme : speech act ; glose : the use of language to perform some act

### 536. `184afecc`

- mot français : « trou » (nom)
- sens proposé :
  - lemmes anglais : fix, hole, jam, mess, muddle, pickle, kettle of fish
  - glose : informal terms for a difficult situation; "he got into a terrible fix"; "he made a muddle of his marriage"
  - hyperonyme : difficulty ; glose : a condition or state of affairs almost beyond one's ability to deal with and requiring great effort to bear or overcome; "grappling with financial difficulties"

### 537. `1c2b5811`

- mot français : « irritation » (nom)
- sens proposé :
  - lemmes anglais : aggravation, irritation, provocation
  - glose : unfriendly behavior that causes anger or resentment
  - hyperonyme : aggression ; glose : deliberately unfriendly behavior

### 538. `97e8592c`

- mot français : « Junior / junior » (nom)
- sens proposé :
  - lemmes anglais : Junior, Jr, Jnr
  - glose : a son who has the same first name as his father
  - hyperonyme : son, boy ; glose : a male human offspring; "their son became a famous judge"; "his boy is taller than he is"

### 539. `4174f505`

- mot français : « restaurer » (verbe)
- sens proposé :
  - lemmes anglais : dine
  - glose : give dinner to; host for dinner; "I'm wining and dining my friends"
  - hyperonyme : feed, give ; glose : give food to; "Feed the starving children in India"; "don't give the child this tough meat"

### 540. `20218004`

- mot français : « journal » (nom)
- sens proposé :
  - lemmes anglais : journal
  - glose : the part of the axle contained by a bearing
  - hyperonyme : axle ; glose : a shaft on which a wheel rotates

### 541. `f391d7c7`

- mot français : « trajectoire » (nom)
- sens proposé :
  - lemmes anglais : trajectory, flight
  - glose : the path followed by an object moving through space
  - hyperonyme : mechanical phenomenon ; glose : a physical phenomenon associated with the equilibrium or motion of objects

### 542. `3b64b147`

- mot français : « directeur » (nom)
- sens proposé :
  - lemmes anglais : administrator, decision maker
  - glose : someone who administers a business
  - hyperonyme : head, chief, top dog ; glose : a person who is in charge; "the head of the whole operation"

### 543. `4eb9b70c`

- mot français : « rouge » (nom)
- sens proposé :
  - lemmes anglais : Red, Red River
  - glose : a tributary of the Mississippi River that flows eastward from Texas along the southern boundary of Oklahoma and through Louisiana
  - hyperonyme : (aucun)

### 544. `79db147d`

- mot français : « altération » (nom)
- sens proposé :
  - lemmes anglais : conversion
  - glose : interchange of subject and predicate of a proposition
  - hyperonyme : rhetorical device ; glose : a use of language that creates a literary effect (but often without regard for literal significance)

### 545. `941451b9`

- mot français : « analogue » (adjectif)
- sens proposé :
  - lemmes anglais : analogous, correspondent
  - glose : similar or equivalent in some respects though otherwise dissimilar; "brains and computers are often considered analogous"; "salmon roe is marketed as analogous to caviar"
  - sens voisin (adjectif proche) : similar ; glose : marked by correspondence or resemblance; "similar food at similar prices"; "problems similar to mine"; "they wore similar coats"

### 546. `dfba6aa0`

- mot français : « remarque » (nom)
- sens proposé :
  - lemmes anglais : comment, commentary
  - glose : a written explanation or criticism or illustration that is added to a book or other textual material; "he wrote an extended comment on the proposal"
  - hyperonyme : statement ; glose : a message that is stated or declared; a communication (oral or written) setting forth particulars or facts etc; "according to his statement he was in London on that day"

### 547. `82d49214`

- mot français : « dialecte » (nom)
- sens proposé :
  - lemmes anglais : dialect, idiom, accent
  - glose : the usage or vocabulary that is characteristic of a specific group of people; "the immigrants spoke an odd dialect of English"; "he has a strong German accent"; "it has been said that a language is a dialect with an army and navy"
  - hyperonyme : non-standard speech ; glose : speech that differs from the usual accepted, easily recognizable speech of native adult members of a speech community

### 548. `09a742e2`

- mot français : « biche » (nom)
- sens proposé :
  - lemmes anglais : Department of Energy, Energy Department, Energy, DOE
  - glose : the federal department responsible for maintaining a national energy policy of the United States; created in 1977
  - hyperonyme : executive department ; glose : a federal department in the executive branch of the government of the United States

### 549. `5e59138a`

- mot français : « lutte » (nom)
- sens proposé :
  - lemmes anglais : conflict, struggle, battle
  - glose : an open clash between two opposing groups (or individuals); "the harder the conflict the more glorious the triumph"--Thomas Paine; "police tried to control the battle between the pro- and anti-abortion mobs"
  - hyperonyme : group action ; glose : action taken by a group of people

### 550. `f8c682d0`

- mot français : « accusatif » (adjectif)
- sens proposé :
  - lemmes anglais : accusative, accusatory, accusing, accusive
  - glose : containing or expressing accusation; "an accusitive forefinger"; "black accusatory looks"; "accusive shoes and telltale trousers"- O.Henry; "his accusing glare"
  - sens voisin (adjectif proche) : inculpatory, inculpative ; glose : causing blame to be imputed to

### 551. `b55b49d5`

- mot français : « terre » (nom)
- sens proposé :
  - lemmes anglais : reason, ground
  - glose : a rational motive for a belief or action; "the reason that war was declared"; "the grounds for their declaration"
  - hyperonyme : rational motive ; glose : a motive that can be defended by reasoning or logical argument

### 552. `ec16a255`

- mot français : « exceptionnel » (adjectif)
- sens proposé :
  - lemmes anglais : exceptional
  - glose : deviating widely from a norm of physical or mental ability; used especially of children below normal in intelligence; "special educational provisions for exceptional children"
  - sens voisin (adjectif proche) : abnormal ; glose : departing from the normal in e.g. intelligence and development; "they were heartbroken when they learned their child was abnormal"; "an abnormal personality"

### 553. `abf1e3c7`

- mot français : « échec » (nom)
- sens proposé :
  - lemmes anglais : about-face, volte-face, reversal, policy change
  - glose : a major change in attitude or principle or point of view; "an about-face on foreign policy"
  - hyperonyme : change ; glose : the action of changing something; "the change of government had no impact on the economy"; "his change on abortion cost him the election"

### 554. `ba636531`

- mot français : « cane » (nom)
- sens proposé :
  - lemmes anglais : duck
  - glose : a heavy cotton fabric of plain weave; used for clothing and tents
  - hyperonyme : fabric, cloth, material, textile ; glose : artifact made by weaving or felting or knitting or crocheting natural or synthetic fibers; "the fabric in the curtains was light and semitransparent"; "woven cloth originated in Mesopotamia around 5000 BC"; "she measured off enough material for a dress"

### 555. `ee8b1c5c`

- mot français : « processus » (nom)
- sens proposé :
  - lemmes anglais : process, cognitive process, mental process, operation, cognitive operation
  - glose : (psychology) the performance of some composite cognitive activity; an operation that affects mental contents; "the process of thinking"; "the cognitive operation of remembering"
  - hyperonyme : cognition, knowledge, noesis ; glose : the psychological result of perception and learning and reasoning

### 556. `08155239`

- mot français : « artiste » (nom)
- sens proposé :
  - lemmes anglais : entertainer
  - glose : a person who tries to please or amuse
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 557. `7ccc7e50`

- mot français : « plat » (nom)
- sens proposé :
  - lemmes anglais : phonograph record, phonograph recording, record, disk, disc, platter
  - glose : sound recording consisting of a disk with a continuous groove; used to reproduce music by rotating while a phonograph needle tracks in the groove
  - hyperonyme : sound recording, audio recording, audio ; glose : a recording of acoustic signals

### 558. `7d46c5d0`

- mot français : « golfe » (nom)
- sens proposé :
  - lemmes anglais : gulf
  - glose : an arm of a sea or ocean partly enclosed by land; larger than a bay
  - hyperonyme : body of water, water ; glose : the part of the earth's surface covered with water (such as a river or lake or ocean); "they invaded our territorial waters"; "they were sitting by the water's edge"

### 559. `e6ac7a16`

- mot français : « eubacterium » (nom)
- sens proposé :
  - lemmes anglais : eubacteria, eubacterium, true bacteria
  - glose : a large group of bacteria having rigid cell walls; motile types have flagella
  - hyperonyme : moneran, moneron ; glose : organisms that typically reproduce by asexual budding or fission and whose nutritional mode is absorption or photosynthesis or chemosynthesis
  - hyperonyme : bacteria, bacterium ; glose : (microbiology) single-celled or noncellular spherical or spiral or rod-shaped organisms lacking chlorophyll that reproduce by fission; important as pathogens and for biochemical properties; taxonomy is difficult; often considered to be plants

### 560. `ecee8bb4`

- mot français : « stratification » (nom)
- sens proposé :
  - lemmes anglais : stratification
  - glose : a layered configuration
  - hyperonyme : shape, form, configuration, contour, conformation ; glose : any spatial attributes (especially as defined by outline); "he could barely make out their shapes"

### 561. `61703770`

- mot français : « bosse » (nom)
- sens proposé :
  - lemmes anglais : dent
  - glose : an appreciable consequence (especially a lessening); "it made a dent in my bank account"
  - hyperonyme : consequence, effect, outcome, result, event, issue, upshot ; glose : a phenomenon that follows and is caused by some previous phenomenon; "the magnetic effect was greater when the rod was lengthwise"; "his decision had depressing consequences for business"; "he acted very wise after the event"

### 562. `c8eeec8a`

- mot français : « structure » (nom)
- sens proposé :
  - lemmes anglais : structure, anatomical structure, complex body part, bodily structure, body structure
  - glose : a particular complex anatomical part of a living thing; "he has good bone structure"
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 563. `fabe19cd`

- mot français : « dessiner » (verbe)
- sens proposé :
  - lemmes anglais : withdraw, draw, take out, draw off
  - glose : remove (a commodity) from (a supply source); "She drew $2,000 from the account"; "The doctors drew medical supplies from the hospital's emergency bank"
  - hyperonyme : remove, take, take away, withdraw ; glose : remove something concrete, as by lifting, pushing, or taking off, or remove something abstract; "remove a threat"; "remove a wrapper"; "Remove the dirty dishes from the table"; "take the gun from your pocket"; "This machine withdraws heat from the environment"

### 564. `66663d3d`

- mot français : « office » (nom)
- sens proposé :
  - lemmes anglais : job
  - glose : the responsibility to do something; "it is their job to print the truth"
  - hyperonyme : duty, responsibility, obligation ; glose : the social force that binds you to the courses of action demanded by that force; "we must instill a sense of duty in our children"; "every right implies a responsibility; every opportunity, an obligation; every possession, a duty"- John D.Rockefeller Jr

### 565. `afc48a77`

- mot français : « dilapider » (verbe)
- sens proposé :
  - lemmes anglais : dilapidate
  - glose : bring into a condition of decay or partial ruin by neglect or misuse
  - hyperonyme : destroy, destruct ; glose : do away with, cause the destruction or undoing of; "The fire destroyed the house"

### 566. `bec56cde`

- mot français : « déductible » (nom)
- sens proposé :
  - lemmes anglais : deductible
  - glose : (taxes) an amount that can be deducted (especially for the purposes of calculating income tax)
  - hyperonyme : sum, sum of money, amount, amount of money ; glose : a quantity of money; "he borrowed a large sum"; "the amount he had in cash was insufficient"

### 567. `433b665d`

- mot français : « écart » (nom)
- sens proposé :
  - lemmes anglais : passing, loss, departure, exit, expiration, going, release
  - glose : euphemistic expressions for death; "thousands mourned his passing"
  - hyperonyme : death, decease, expiry ; glose : the event of dying or departure from life; "her death came as a terrible shock"; "upon your decease the capital will pass to your grandchildren"

### 568. `d5039148`

- mot français : « étain » (verbe)
- sens proposé :
  - lemmes anglais : tin
  - glose : plate with tin
  - hyperonyme : plate ; glose : coat with a layer of metal; "plate spoons with silver"

### 569. `26630185`

- mot français : « colophane » (nom)
- sens proposé :
  - lemmes anglais : resin, rosin
  - glose : any of a class of solid or semisolid viscous substances obtained either as exudations from certain plants or prepared by polymerization of simple molecules
  - hyperonyme : organic compound ; glose : any compound of carbon and another element or a radical

### 570. `9b2cb9f8`

- mot français : « dégoûtant » (adjectif)
- sens proposé :
  - lemmes anglais : disgusting, disgustful, distasteful, foul, loathly, loathsome, repellent, repellant, repelling, revolting, skanky, wicked, yucky
  - glose : highly offensive; arousing aversion or disgust; "a disgusting smell"; "distasteful language"; "a loathsome disease"; "the idea of eating meat is repellent to me"; "revolting food"; "a wicked stench"
  - sens voisin (adjectif proche) : offensive ; glose : unpleasant or disgusting especially to the senses; "offensive odors"

### 571. `2fa2cec9`

- mot français : « clé de voûte » (nom)
- sens proposé :
  - lemmes anglais : keystone, key, headstone
  - glose : the central building block at the top of an arch or vault
  - hyperonyme : building block ; glose : a block of material used in construction work

### 572. `bdb4b7e2`

- mot français : « grincheux » (nom)
- sens proposé :
  - lemmes anglais : grouch, grump, crank, churl, crosspatch
  - glose : a bad-tempered person
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 573. `efa70832`

- mot français : « combustion » (nom)
- sens proposé :
  - lemmes anglais : incineration
  - glose : the act of burning something completely; reducing it to ashes
  - hyperonyme : burning, combustion ; glose : the act of burning something; "the burning of leaves was prohibited by a town ordinance"

