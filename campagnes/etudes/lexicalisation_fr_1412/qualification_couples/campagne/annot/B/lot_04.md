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

## Lot 4 sur 8

Éléments 346 à 459 de la feuille (114 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_04.json`.

## Éléments (114)

### 346. `ef2c3092`

- mot français : « consommation » (nom)
- sens proposé :
  - lemmes anglais : drink, drinking, boozing, drunkenness, crapulence
  - glose : the act of drinking alcoholic beverages to excess; "drink was his downfall"
  - hyperonyme : intemperance, intemperateness ; glose : consumption of alcoholic drinks

### 347. `8321117b`

- mot français : « psychique » (adjectif)
- sens proposé :
  - lemmes anglais : psychic, psychical
  - glose : affecting or influenced by the human mind; "psychic energy"; "psychic trauma"
  - sens voisin (adjectif proche) : mental ; glose : involving the mind or an intellectual process; "mental images of happy times"; "mental calculations"; "in a terrible mental state"; "mental suffering"; "free from mental defects"

### 348. `bce20379`

- mot français : « plantation » (nom)
- sens proposé :
  - lemmes anglais : Plantation
  - glose : a newly established colony (especially in the colonization of North America); "the practice of sending convicted criminals to serve on the Plantations was common in the 17th century"
  - hyperonyme : colony, settlement ; glose : a body of people who settle far from home but maintain ties with their homeland; inhabitants remain nationals of their home state but are not literally under the home state's system of government; "the American colony in Paris"

### 349. `a4738fcb`

- mot français : « affliction » (nom)
- sens proposé :
  - lemmes anglais : gloominess, lugubriousness, sadness
  - glose : the quality of excessive mournfulness and uncheerfulness
  - hyperonyme : uncheerfulness ; glose : not conducive to cheer or good spirits

### 350. `17bd0c96`

- mot français : « magnificence » (nom)
- sens proposé :
  - lemmes anglais : magnificence, brilliance, splendor, splendour, grandeur, grandness
  - glose : the quality of being magnificent or splendid or grand; "for magnificence and personal service there is the Queen's hotel"; "his `Hamlet' lacks the brilliance that one expects"; "it is the university that gives the scene its stately splendor"; "an imaginative mix of old-fashioned grandeur and colorful art"; "advertisers capitalize on the grandness and elegance it brings to their products"
  - hyperonyme : elegance ; glose : a refined quality of gracefulness and good taste; "she conveys an aura of elegance and gentility"

### 351. `59f8b59c`

- mot français : « malaise » (nom)
- sens proposé :
  - lemmes anglais : malaise, unease, uneasiness
  - glose : physical discomfort (as mild sickness or depression)
  - hyperonyme : discomfort, uncomfortableness ; glose : the state of being tense and feeling pain

### 352. `9bcfdcfc`

- mot français : « réprimer » (verbe)
- sens proposé :
  - lemmes anglais : clamp down, crack down
  - glose : repress or suppress (something regarded as undesirable); "The police clamped down on illegal drugs"
  - hyperonyme : restrict, restrain, trammel, limit, bound, confine, throttle ; glose : place limits on (extent or access); "restrict the use of this parking lot"; "limit the time you can spend with your friends"

### 353. `3c4cbb36`

- mot français : « désamiantage » (nom)
- sens proposé :
  - lemmes anglais : removal, remotion
  - glose : the act of removing; "he had surgery for the removal of a malignancy"
  - hyperonyme : separation ; glose : the act of dividing or disconnecting

### 354. `79db147d`

- mot français : « altération » (nom)
- sens proposé :
  - lemmes anglais : conversion
  - glose : interchange of subject and predicate of a proposition
  - hyperonyme : rhetorical device ; glose : a use of language that creates a literary effect (but often without regard for literal significance)

### 355. `bf397f92`

- mot français : « patron » (nom)
- sens proposé :
  - lemmes anglais : owner, proprietor
  - glose : (law) someone who owns (is legal possessor of) a business; "he is the owner of a chain of restaurants"
  - hyperonyme : businessman, man of affairs ; glose : a person engaged in commercial or industrial business (especially an owner or executive)

### 356. `de1ec7e6`

- mot français : « localité » (nom)
- sens proposé :
  - lemmes anglais : residence, abode
  - glose : any address at which you dwell more than temporarily; "a person can have several residences"
  - hyperonyme : address ; glose : the place where a person or organization can be found or communicated with

### 357. `9adf10fa`

- mot français : « intromission » (nom)
- sens proposé :
  - lemmes anglais : insertion, introduction, intromission
  - glose : the act of putting one thing into another
  - hyperonyme : movement ; glose : the act of changing the location of something; "the movement of cargo onto the vessel"

### 358. `e553f5d3`

- mot français : « chaud » (adjectif)
- sens proposé :
  - lemmes anglais : hot
  - glose : marked by excited activity; "a hot week on the stock market"
  - sens voisin (adjectif proche) : active ; glose : characterized by energetic activity; "an active toddler"; "active as a gazelle"; "an active man is a man of action"

### 359. `d1863fa6`

- mot français : « Hollandais volant » (nom)
- sens proposé :
  - lemmes anglais : Flying Dutchman
  - glose : a phantom ship that is said to appear in storms near the Cape of Good Hope
  - hyperonyme : apparition, phantom, phantasm, phantasma, fantasm, shadow ; glose : something existing in perception only; "a ghostly apparition at midnight"

### 360. `51cf1a01`

- mot français : « coquille » (nom)
- sens proposé :
  - lemmes anglais : shell
  - glose : the material that forms the hard outer covering of many animals
  - hyperonyme : animal material ; glose : material derived from animals

### 361. `6060dc60`

- mot français : « Rois mages » (nom)
- sens proposé :
  - lemmes anglais : Wise Men, Magi
  - glose : (New Testament) the sages who visited Jesus and Mary and Joseph shortly after Jesus was born; the Gospel According to Matthew says they were guided by a star and brought gifts of gold and frankincense and myrrh; because there were three gifts it is usually assumed that there were three of them
  - hyperonyme : (aucun)

### 362. `a2a675e7`

- mot français : « sol » (nom)
- sens proposé :
  - lemmes anglais : sol, colloidal solution, colloidal suspension
  - glose : a colloid that has a continuous liquid phase in which a solid is suspended in a liquid
  - hyperonyme : colloid ; glose : a mixture with properties between those of a solution and fine suspension

### 363. `ddd73f3b`

- mot français : « firme » (nom)
- sens proposé :
  - lemmes anglais : firm, house, business firm
  - glose : the members of a business organization that owns or operates one or more establishments; "he worked for a brokerage house"
  - hyperonyme : business, concern, business concern, business organization, business organisation ; glose : a commercial or industrial enterprise and the people who constitute it; "he bought his brother's business"; "a small mom-and-pop business"; "a racially integrated business concern"

### 364. `1e7bb1ee`

- mot français : « embargo » (nom)
- sens proposé :
  - lemmes anglais : boycott
  - glose : a group's refusal to have commercial dealings with some organization in protest against its policies
  - hyperonyme : protest, objection, dissent ; glose : the act of protesting; a public (often organized) manifestation of dissent

### 365. `67513495`

- mot français : « honteux » (adjectif)
- sens proposé :
  - lemmes anglais : black, disgraceful, ignominious, inglorious, opprobrious, shameful
  - glose : (used of conduct or character) deserving or bringing disgrace or shame; "Man...has written one of his blackest records as a destroyer on the oceanic islands"- Rachel Carson; "an ignominious retreat"; "inglorious defeat"; "an opprobrious monument to human greed"; "a shameful display of cowardice"
  - sens voisin (adjectif proche) : dishonorable, dishonourable ; glose : lacking honor or integrity; deserving dishonor; "dishonorable in thought and deed"

### 366. `08b81787`

- mot français : « affrontement » (nom)
- sens proposé :
  - lemmes anglais : clang, clangor, clangour, clangoring, clank, clash, crash
  - glose : a loud resonant repeating noise; "he could hear the clang of distant bells"
  - hyperonyme : noise ; glose : sound of any kind (especially unintelligible or dissonant sound); "he enjoyed the street noises"; "they heard indistinct noises of people talking"; "during the firework display that ended the gala the noise reached 98 decibels"

### 367. `5aaf0b42`

- mot français : « menuisier » (nom)
- sens proposé :
  - lemmes anglais : cabinetmaker, furniture maker
  - glose : a woodworker who specializes in making furniture
  - hyperonyme : woodworker, woodsman, woodman ; glose : makes things out of wood

### 368. `0bf4fa8d`

- mot français : « droit » (adjectif)
- sens proposé :
  - lemmes anglais : direct
  - glose : direct in spatial dimensions; proceeding without deviation or interruption; straight and short; "a direct route"; "a direct flight"; "a direct hit"
  - sens voisin (adjectif proche) : door-to-door ; glose : (of e.g. journeys or deliveries) direct from point of origin to point of destination ; "the limousine offers door-to-door service"

### 369. `868a1baf`

- mot français : « cap » (nom)
- sens proposé :
  - lemmes anglais : detonator, detonating device, cap
  - glose : a mechanical or electrical explosive device or a small amount of explosive; can be used to initiate the reaction of a disrupting explosive
  - hyperonyme : explosive device ; glose : device that bursts with sudden violence from internal energy

### 370. `13e1928c`

- mot français : « charrette » (nom)
- sens proposé :
  - lemmes anglais : streetcar, tram, tramcar, trolley, trolley car
  - glose : a wheeled vehicle that runs on rails and is propelled by electricity
  - hyperonyme : self-propelled vehicle ; glose : a wheeled vehicle that carries in itself a means of propulsion

### 371. `33e49208`

- mot français : « amorçage » (nom)
- sens proposé :
  - lemmes anglais : boot
  - glose : British term for the luggage compartment in a car
  - hyperonyme : luggage compartment, automobile trunk, trunk ; glose : compartment in an automobile that carries luggage or shopping or tools; "he put his golf bag in the trunk"

### 372. `757cec02`

- mot français : « dentition » (nom)
- sens proposé :
  - lemmes anglais : teething, dentition, odontiasis
  - glose : the eruption through the gums of baby teeth
  - hyperonyme : growth, growing, maturation, development, ontogeny, ontogenesis ; glose : (biology) the process of an individual organism growing organically; a purely biological unfolding of events involved in an organism changing gradually from a simple to a more complex level; "he proposed an indicator of osseous development in children"

### 373. `6b86fb38`

- mot français : « abrogation » (nom)
- sens proposé :
  - lemmes anglais : cancellation
  - glose : the speech act of revoking or annulling or making void
  - hyperonyme : negation ; glose : the speech act of negating

### 374. `fbca5be9`

- mot français : « vice » (nom)
- sens proposé :
  - lemmes anglais : frailty, vice
  - glose : moral weakness
  - hyperonyme : evil, evilness ; glose : the quality of being morally wrong in principle or practice; "attempts to explain the origin of evil in the world"

### 375. `a90f3093`

- mot français : « camarilla » (nom)
- sens proposé :
  - lemmes anglais : cabal, faction, junto, camarilla
  - glose : a clique (often secret) that seeks power usually through intrigue
  - hyperonyme : clique, coterie, ingroup, inner circle, pack, camp ; glose : an exclusive circle of people with a common purpose

### 376. `38d67ace`

- mot français : « arrestation » (nom)
- sens proposé :
  - lemmes anglais : arrest, check, halt, hitch, stay, stop, stoppage
  - glose : the state of inactivity following an interruption; "the negotiations were in arrest"; "held them in check"; "during the halt he got some lunch"; "the momentary stay enabled him to escape the blow"; "he spent the entire stop in his seat"
  - hyperonyme : inaction, inactivity, inactiveness ; glose : the state of being inactive

### 377. `6bfb934f`

- mot français : « bureaucrate » (nom)
- sens proposé :
  - lemmes anglais : bureaucrat, administrative official
  - glose : an official of a bureaucracy
  - hyperonyme : official, functionary ; glose : a worker who holds or is invested with an office

### 378. `6244ad09`

- mot français : « vitellus » (nom)
- sens proposé :
  - lemmes anglais : egg yolk, yolk
  - glose : the yellow spherical part of an egg that is surrounded by the albumen
  - hyperonyme : ingredient, fixings ; glose : food that is a component of a mixture in cooking; "the recipe lists all the fixings for a salad"

### 379. `ad5a06ab`

- mot français : « collège » (nom)
- sens proposé :
  - lemmes anglais : secondary school, lyceum, lycee, Gymnasium, middle school
  - glose : a school for students intermediate between elementary school and college; usually grades 9 to 12
  - hyperonyme : school ; glose : an educational institution; "the school was founded in 1900"

### 380. `f6b50995`

- mot français : « pouls » (nom)
- sens proposé :
  - lemmes anglais : pulse, pulsation, heartbeat, beat
  - glose : the rhythmic contraction and expansion of the arteries with each beat of the heart; "he could feel the beat of her heart"
  - hyperonyme : periodic event, recurrent event ; glose : an event that recurs at intervals

### 381. `9f4dcf3c`

- mot français : « importance » (nom)
- sens proposé :
  - lemmes anglais : importance
  - glose : the quality of being important and worthy of note; "the importance of a well-balanced diet"
  - hyperonyme : value ; glose : the quality (positive or negative) that renders something desirable or valuable; "the Shakespearean Shylock is of dubious value in the modern world"

### 382. `477e76e9`

- mot français : « judiciaire » (adjectif)
- sens proposé :
  - lemmes anglais : judicial
  - glose : belonging or appropriate to the office of a judge; "judicial robes"
  - hyperonyme : (aucun)

### 383. `1f9887d4`

- mot français : « tonalité » (nom)
- sens proposé :
  - lemmes anglais : tone, whole tone, step, whole step
  - glose : a musical interval of two semitones
  - hyperonyme : interval, musical interval ; glose : the difference in pitch between two notes

### 384. `55d1a0c1`

- mot français : « chimie » (nom)
- sens proposé :
  - lemmes anglais : chemistry, chemical science
  - glose : the science of matter; the branch of the natural sciences dealing with the composition of substances and their properties and reactions
  - hyperonyme : natural science ; glose : the sciences involved in the study of the physical world and its phenomena

### 385. `20b3e49b`

- mot français : « sénat » (nom)
- sens proposé :
  - lemmes anglais : senate
  - glose : assembly possessing high legislative powers
  - hyperonyme : legislature, legislative assembly, legislative body, general assembly, law-makers ; glose : persons who make or amend or repeal laws

### 386. `8b43af00`

- mot français : « plume » (nom)
- sens proposé :
  - lemmes anglais : plume
  - glose : a feather or cluster of feathers worn as an ornament
  - hyperonyme : adornment ; glose : a decoration of color or interest that is added to relieve plainness

### 387. `f3ce9877`

- mot français : « abat-jour » (nom)
- sens proposé :
  - lemmes anglais : nuance, nicety, shade, subtlety, refinement
  - glose : a subtle difference in meaning or opinion or attitude; "without understanding the finer nuances you can't enjoy the humor"; "don't argue about shades of meaning"
  - hyperonyme : meaning, significance, signification, import ; glose : the message that is intended or expressed or signified; "what is the meaning of this sentence"; "the significance of a red traffic light"; "the signification of Chinese characters"; "the import of his announcement was ambiguous"

### 388. `03a6970d`

- mot français : « couverture » (verbe)
- sens proposé :
  - lemmes anglais : blanket
  - glose : cover as if with a blanket; "snow blanketed the fields"
  - hyperonyme : cover ; glose : provide with a covering or cause to be covered; "cover her face with a handkerchief"; "cover the child with a blanket"; "cover the grave with flowers"

### 389. `0ba315d4`

- mot français : « bleuet » (nom)
- sens proposé :
  - lemmes anglais : blueberry, blueberry bush
  - glose : any of numerous shrubs of the genus Vaccinium bearing blueberries
  - hyperonyme : shrub, bush ; glose : a low woody perennial plant usually having several major stems

### 390. `cacf5771`

- mot français : « étrille » (nom)
- sens proposé :
  - lemmes anglais : currycomb
  - glose : a square comb with rows of small teeth; used to curry horses
  - hyperonyme : comb ; glose : a flat device with narrow pointed teeth on one edge; disentangles or arranges hair

### 391. `6c27e92c`

- mot français : « sous-vêtement » (nom)
- sens proposé :
  - lemmes anglais : bloomers, pants, drawers, knickers
  - glose : underpants worn by women; "she was afraid that her bloomers might have been showing"
  - hyperonyme : underpants ; glose : an undergarment that covers the body from the waist no further than to the thighs; usually worn next to the skin

### 392. `114fc627`

- mot français : « chapeau melon » (nom)
- sens proposé :
  - lemmes anglais : bowler hat, bowler, derby hat, derby, plug hat
  - glose : a felt hat that is round and hard with a narrow brim
  - hyperonyme : hat, chapeau, lid ; glose : headdress that protects the head from bad weather; has shaped crown and usually a brim

### 393. `0f3cba88`

- mot français : « interdiction » (nom)
- sens proposé :
  - lemmes anglais : Bachelor of Arts in Nursing, BAN
  - glose : a bachelor's degree in nursing
  - hyperonyme : bachelor's degree, baccalaureate ; glose : an academic degree conferred on someone who has successfully completed undergraduate studies

### 394. `c2f9e26e`

- mot français : « stand » (nom)
- sens proposé :
  - lemmes anglais : bandstand, outdoor stage, stand
  - glose : a platform where a (brass) band can play in the open air
  - hyperonyme : platform ; glose : a raised horizontal surface; "the speaker mounted the platform"

### 395. `122c7914`

- mot français : « piste » (nom)
- sens proposé :
  - lemmes anglais : lead, lead-in, lede
  - glose : the introductory section of a story; "it was an amusing lead-in to a very serious matter"
  - hyperonyme : section, subdivision ; glose : a self-contained part of a larger composition (written or musical); "he always turns first to the business section"; "the history of this work is discussed in the next section"

### 396. `f61eada5`

- mot français : « Sécurité juridique / sécurité juridique » (nom)
- sens proposé :
  - lemmes anglais : due process, due process of law
  - glose : (law) the administration of justice according to established rules and principles; based on the principle that a person cannot be deprived of life or liberty or property without appropriate legal procedures and safeguards
  - hyperonyme : group action ; glose : action taken by a group of people

### 397. `eaa3e9d8`

- mot français : « recueillir » (verbe)
- sens proposé :
  - lemmes anglais : prevail, hold, obtain
  - glose : be valid, applicable, or true; "This theory still holds"
  - hyperonyme : exist, be ; glose : have an existence, be extant; "Is there a God?"

### 398. `d347b671`

- mot français : « quotient » (nom)
- sens proposé :
  - lemmes anglais : quotient
  - glose : the ratio of two quantities to be divided
  - hyperonyme : ratio ; glose : the relative magnitudes of two quantities (usually expressed as a quotient)

### 399. `14524a1b`

- mot français : « purifier » (verbe)
- sens proposé :
  - lemmes anglais : wash, launder
  - glose : cleanse with a cleaning agent, such as soap, and water; "Wash the towels, please!"
  - hyperonyme : clean, make clean ; glose : make clean by removing dirt, filth, or unwanted substances from; "Clean the stove!"; "The dentist cleaned my teeth"

### 400. `1ac555f9`

- mot français : « succint » (adjectif)
- sens proposé :
  - lemmes anglais : compendious, compact, succinct, summary
  - glose : briefly giving the gist of something; "a short and compendious book"; "a compact style is brief and pithy"; "succinct comparisons"; "a summary formulation of a wide-ranging subject"
  - sens voisin (adjectif proche) : concise ; glose : expressing much in few words; "a concise explanation"

### 401. `820f9f09`

- mot français : « EDGE » (nom)
- sens proposé :
  - lemmes anglais : edge
  - glose : a sharp side formed by the intersection of two surfaces of an object; "he rounded the edges of the box"
  - hyperonyme : side ; glose : an extended outer surface of an object; "he turned the box over to examine the bottom side"; "they painted all four sides of the house"

### 402. `3399ad66`

- mot français : « alambic » (nom)
- sens proposé :
  - lemmes anglais : hush, stillness, still
  - glose : (poetic) tranquil silence; "the still of the night"
  - hyperonyme : silence, quiet ; glose : the absence of sound; "he needed silence in order to sleep"; "the street was quiet"

### 403. `b0a5d59c`

- mot français : « fervent » (nom)
- sens proposé :
  - lemmes anglais : admirer, adorer
  - glose : someone who admires a young woman; "she had many admirers"
  - hyperonyme : lover ; glose : a person who loves someone or is loved by someone

### 404. `8e1bac57`

- mot français : « terrestre » (adjectif)
- sens proposé :
  - lemmes anglais : planetary, terrestrial
  - glose : of or relating to or characteristic of the planet Earth or its inhabitants; "planetary rumblings and eructations"- L.C.Eiseley ; "the planetary tilt"; "this terrestrial ball"
  - hyperonyme : (aucun)

### 405. `7537092d`

- mot français : « puissance » (nom)
- sens proposé :
  - lemmes anglais : force
  - glose : (physics) the influence that produces a change in a physical quantity; "force equals mass times acceleration"
  - hyperonyme : physical phenomenon ; glose : a natural phenomenon involving the physical properties of matter and energy

### 406. `38210793`

- mot français : « flotteur » (nom)
- sens proposé :
  - lemmes anglais : raftsman, raftman, rafter
  - glose : someone who travels by raft
  - hyperonyme : traveler, traveller ; glose : a person who changes location

### 407. `08e7c2ec`

- mot français : « proportion » (nom)
- sens proposé :
  - lemmes anglais : symmetry, proportion
  - glose : balance among the parts of something
  - hyperonyme : balance, equilibrium, equipoise, counterbalance ; glose : equality of distribution

### 408. `b46968fc`

- mot français : « mouchard » (nom)
- sens proposé :
  - lemmes anglais : microbe, bug, germ
  - glose : a minute life form (especially a disease-causing bacterium); the term is not in technical use
  - hyperonyme : microorganism, micro-organism ; glose : any organism of microscopic size

### 409. `3617d358`

- mot français : « économiser » (nom)
- sens proposé :
  - lemmes anglais : save
  - glose : (sports) the act of preventing the opposition from scoring; "the goalie made a brilliant save"; "the relief pitcher got credit for a save"
  - hyperonyme : prevention, bar ; glose : the act of preventing; "there was no bar against leaving"; "money was allocated to study the cause and prevention of influenza"

### 410. `ba674445`

- mot français : « tâche » (nom)
- sens proposé :
  - lemmes anglais : problem, job
  - glose : a state of difficulty that needs to be resolved; "she and her husband are having problems"; "it is always a job to contact him"; "urban problems such as traffic congestion and smog"
  - hyperonyme : difficulty ; glose : a condition or state of affairs almost beyond one's ability to deal with and requiring great effort to bear or overcome; "grappling with financial difficulties"

### 411. `037db90d`

- mot français : « sommation » (nom)
- sens proposé :
  - lemmes anglais : admonition, monition, warning, word of advice
  - glose : cautionary advice about something imminent (especially imminent danger or other unpleasantness); "a letter of admonition about the dangers of immorality"; "the warning was to beware of surprises"; "his final word of advice was not to play with matches"
  - hyperonyme : advice ; glose : a proposal for an appropriate course of action

### 412. `ea3f733f`

- mot français : « automate » (nom)
- sens proposé :
  - lemmes anglais : automaton, zombi, zombie
  - glose : someone who acts or responds in a mechanical or apathetic way; "only an automaton wouldn't have noticed"
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 413. `1fcdf494`

- mot français : « étendre » (verbe)
- sens proposé :
  - lemmes anglais : embroider, pad, lard, embellish, aggrandize, aggrandise, blow up, dramatize, dramatise
  - glose : add details to
  - hyperonyme : overstate, exaggerate, overdraw, hyperbolize, hyperbolise, magnify, amplify ; glose : to enlarge beyond bounds or the truth; "tended to romanticize and exaggerate this `gracious Old South' imagery"

### 414. `7ccd876e`

- mot français : « de courses » (nom)
- sens proposé :
  - lemmes anglais : racetrack, racecourse, raceway, track
  - glose : a course over which races are run
  - hyperonyme : course ; glose : facility consisting of a circumscribed area of land or water laid out for a sport; "the course had only nine holes"; "the course was less than a mile"

### 415. `a2a9fc44`

- mot français : « teneur » (nom)
- sens proposé :
  - lemmes anglais : tenor
  - glose : an adult male with a tenor voice
  - hyperonyme : singer, vocalist, vocalizer, vocaliser ; glose : a person who sings

### 416. `86be918a`

- mot français : « prestation » (nom)
- sens proposé :
  - lemmes anglais : Service, Robert William Service
  - glose : Canadian writer (born in England) who wrote about life in the Yukon Territory (1874-1958)
  - hyperonyme : (aucun)

### 417. `ecb5538a`

- mot français : « dauphin » (nom)
- sens proposé :
  - lemmes anglais : crown prince
  - glose : a male heir apparent to a throne
  - hyperonyme : prince ; glose : a male member of a royal family other than the sovereign (especially the son of a sovereign)

### 418. `bfc34b11`

- mot français : « actuel » (adjectif)
- sens proposé :
  - lemmes anglais : current
  - glose : occurring in or belonging to the present time; "current events"; "the current topic"; "current negotiations"; "current psychoanalytic theories"; "the ship's current position"
  - sens voisin (adjectif proche) : actual ; glose : being or existing at the present moment; "the ship's actual position is 22 miles due south of Key West"

### 419. `ad84c19d`

- mot français : « merde » (nom)
- sens proposé :
  - lemmes anglais : drivel, garbage
  - glose : a worthless message
  - hyperonyme : message, content, subject matter, substance ; glose : what a communication that is about something is about

### 420. `b5a09b64`

- mot français : « chlorophytes » (nom)
- sens proposé :
  - lemmes anglais : green algae, chlorophyte
  - glose : algae that are clear green in color; often growing on wet ricks or damp wood or the surface of stagnant water
  - hyperonyme : alga, algae ; glose : primitive chlorophyll-containing mainly aquatic eukaryotic organisms lacking true stems and roots and leaves

### 421. `7da69f5c`

- mot français : « squash » (nom)
- sens proposé :
  - lemmes anglais : squash, squash racquets, squash rackets
  - glose : a game played in an enclosed court by two or four players who strike the ball with long-handled rackets
  - hyperonyme : court game ; glose : an athletic game played on a court

### 422. `cf5d58d3`

- mot français : « geste » (nom)
- sens proposé :
  - lemmes anglais : deed, deed of conveyance, title
  - glose : a legal document signed and sealed and delivered to effect a transfer of property and to show the legal right to possess it; "he signed the deed"; "he kept the title to his car in the glove compartment"
  - hyperonyme : legal document, legal instrument, official document, instrument ; glose : (law) a document that states some contractual relationship or grants some right

### 423. `8b409131`

- mot français : « belle-fille » (nom)
- sens proposé :
  - lemmes anglais : stepdaughter
  - glose : a daughter of your spouse by a former marriage
  - hyperonyme : stepchild ; glose : a child of your spouse by a former marriage

### 424. `7128801c`

- mot français : « nu » (adjectif)
- sens proposé :
  - lemmes anglais : bare, unfinished
  - glose : lacking a surface finish such as paint; "bare wood"; "unfinished furniture"
  - sens voisin (adjectif proche) : unpainted ; glose : not having a coat of paint or badly in need of a fresh coat; "an unpainted house"; "unpainted furniture"

### 425. `146ccd8a`

- mot français : « dinde » (nom)
- sens proposé :
  - lemmes anglais : joker, turkey
  - glose : a person who does something thoughtless or annoying; "some joker is blocking the driveway"
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 426. `9b2cb9f8`

- mot français : « dégoûtant » (adjectif)
- sens proposé :
  - lemmes anglais : disgusting, disgustful, distasteful, foul, loathly, loathsome, repellent, repellant, repelling, revolting, skanky, wicked, yucky
  - glose : highly offensive; arousing aversion or disgust; "a disgusting smell"; "distasteful language"; "a loathsome disease"; "the idea of eating meat is repellent to me"; "revolting food"; "a wicked stench"
  - sens voisin (adjectif proche) : offensive ; glose : unpleasant or disgusting especially to the senses; "offensive odors"

### 427. `16ddd655`

- mot français : « discussion » (nom)
- sens proposé :
  - lemmes anglais : account
  - glose : the quality of taking advantage; "she turned her writing skills to good account"
  - hyperonyme : profit, gain ; glose : the advantageous quality of being beneficial

### 428. `7b7415d1`

- mot français : « fusée » (nom)
- sens proposé :
  - lemmes anglais : rocket, rocket engine
  - glose : a jet engine containing its own propellant and driven by reaction propulsion
  - hyperonyme : jet engine ; glose : a gas turbine produces a stream of hot gas that propels a jet plane by reaction propulsion

### 429. `159c7df3`

- mot français : « gaule » (nom)
- sens proposé :
  - lemmes anglais : stave, lag
  - glose : one of several thin slats of wood forming the sides of a barrel or bucket
  - hyperonyme : slat, spline ; glose : a thin strip (wood or metal)

### 430. `08cd4dc0`

- mot français : « vaccin » (nom)
- sens proposé :
  - lemmes anglais : jab, jabbing, poke, poking, thrust, thrusting
  - glose : a sharp hand gesture (resembling a blow); "he warned me with a jab with his finger"; "he made a thrusting motion with his fist"
  - hyperonyme : gesture ; glose : motion of hands or body to emphasize or help to express a thought or feeling

### 431. `9661925a`

- mot français : « patriarcat » (nom)
- sens proposé :
  - lemmes anglais : patriarchy, patriarchate
  - glose : a form of social organization in which a male is the family head and title is traced through the male line
  - hyperonyme : social organization, social organisation, social structure, social system, structure ; glose : the people in a society considered as a system organized by a characteristic pattern of relationships; "the social organization of England and America is very different"; "sociologists have studied the changing structure of the family"

### 432. `623576a6`

- mot français : « lumière » (adjectif)
- sens proposé :
  - lemmes anglais : light
  - glose : intended primarily as entertainment; not serious or profound; "light verse"; "a light comedy"
  - sens voisin (adjectif proche) : frivolous ; glose : not serious in content or attitude or behavior; "a frivolous novel"; "a frivolous remark"; "a frivolous young woman"

### 433. `ef4ad1e0`

- mot français : « rhume » (adjectif)
- sens proposé :
  - lemmes anglais : cold, frigid
  - glose : sexually unresponsive; "was cold to his advances"; "a frigid woman"
  - sens voisin (adjectif proche) : unloving ; glose : not giving or reciprocating affection

### 434. `61703770`

- mot français : « bosse » (nom)
- sens proposé :
  - lemmes anglais : dent
  - glose : an appreciable consequence (especially a lessening); "it made a dent in my bank account"
  - hyperonyme : consequence, effect, outcome, result, event, issue, upshot ; glose : a phenomenon that follows and is caused by some previous phenomenon; "the magnetic effect was greater when the rod was lengthwise"; "his decision had depressing consequences for business"; "he acted very wise after the event"

### 435. `89ff8950`

- mot français : « délit » (nom)
- sens proposé :
  - lemmes anglais : misdemeanor, misdemeanour, infraction, violation, infringement
  - glose : a crime less serious than a felony
  - hyperonyme : crime, offense, criminal offense, criminal offence, offence, law-breaking ; glose : (criminal law) an act punishable by law; usually considered an evil act; "a long record of crimes"

### 436. `08badc6e`

- mot français : « curry » (nom)
- sens proposé :
  - lemmes anglais : curry
  - glose : (East Indian cookery) a pungent dish of vegetables or meats flavored with curry powder and usually eaten with rice
  - hyperonyme : dish ; glose : a particular item of prepared food; "she prepared a special dish for dinner"

### 437. `fc944ec0`

- mot français : « territoire » (nom)
- sens proposé :
  - lemmes anglais : territory, soil
  - glose : the geographical area under the jurisdiction of a sovereign state; "American troops were stationed on Japanese soil"
  - hyperonyme : geographical area, geographic area, geographical region, geographic region ; glose : a demarcated area of the Earth

### 438. `4902974e`

- mot français : « désactiver » (verbe)
- sens proposé :
  - lemmes anglais : inactivate, deactivate
  - glose : make inactive; "they deactivated the file"
  - hyperonyme : change, alter, modify ; glose : cause to change; make different; cause a transformation; "The advent of the automobile may have altered the growth pattern of the city"; "The discussion has changed my thinking about the issue"

### 439. `87d7a82f`

- mot français : « donner » (verbe)
- sens proposé :
  - lemmes anglais : pass
  - glose : accept or judge as acceptable; "The teacher passed the student although he was weak"
  - hyperonyme : evaluate, pass judgment, judge ; glose : form a critical opinion of; "I cannot judge some works of modern art"; "How do you evaluate this grant proposal?" "We shouldn't pass judgment on other people"

### 440. `75ac075e`

- mot français : « bois » (nom)
- sens proposé :
  - lemmes anglais : timber
  - glose : a beam made of wood
  - hyperonyme : beam ; glose : long thick piece of wood or metal or concrete, etc., used in construction

### 441. `d189a135`

- mot français : « bizut » (adjectif)
- sens proposé :
  - lemmes anglais : freshman, first-year
  - glose : used of a person in the first year of an experience (especially in United States high school or college); "a freshman senator"; "freshman year in high school or college"
  - sens voisin (adjectif proche) : first ; glose : preceding all others in time or space or degree; "the first house on the right"; "the first day of spring"; "his first political race"; "her first baby"; "the first time"; "the first meetings of the new party"; "the first phase of his training"

### 442. `9edc87fc`

- mot français : « James Clark Ross » (nom)
- sens proposé :
  - lemmes anglais : Ross, James Clark Ross, Sir James Clark Ross
  - glose : British explorer of the Arctic and Antarctic; located the north magnetic pole in 1831; discovered the Ross Sea in Antarctica; nephew of Sir John Ross (1800-1862)
  - hyperonyme : (aucun)

### 443. `448f86a8`

- mot français : « valet » (nom)
- sens proposé :
  - lemmes anglais : jack, knave
  - glose : one of four face cards in a deck bearing a picture of a young prince
  - hyperonyme : face card, picture card, court card ; glose : one of the twelve cards in a deck bearing a picture of a face

### 444. `874c83f8`

- mot français : « gestalt » (nom)
- sens proposé :
  - lemmes anglais : gestalt
  - glose : a configuration or pattern of elements so unified as a whole that it cannot be described merely as a sum of its parts
  - hyperonyme : form, shape, pattern ; glose : a perceptual structure; "the composition presents problems for students of musical form"; "a visual pattern must include not only objects but the spaces between them"

### 445. `82d49214`

- mot français : « dialecte » (nom)
- sens proposé :
  - lemmes anglais : dialect, idiom, accent
  - glose : the usage or vocabulary that is characteristic of a specific group of people; "the immigrants spoke an odd dialect of English"; "he has a strong German accent"; "it has been said that a language is a dialect with an army and navy"
  - hyperonyme : non-standard speech ; glose : speech that differs from the usual accepted, easily recognizable speech of native adult members of a speech community

### 446. `792b72db`

- mot français : « bois » (nom)
- sens proposé :
  - lemmes anglais : Wood, Natalie Wood
  - glose : United States film actress (1938-1981)
  - hyperonyme : (aucun)

### 447. `040607f0`

- mot français : « mousse » (nom)
- sens proposé :
  - lemmes anglais : Bryophyta, division Bryophyta
  - glose : a division of nonflowering plants characterized by rhizoids rather than true roots and having little or no organized vascular tissue and showing alternation of generations between gamete-bearing forms and spore-bearing forms; comprises true mosses (Bryopsida) and liverworts (Hepaticopsida) and hornworts (Anthoceropsida)
  - hyperonyme : division ; glose : (botany) taxonomic unit of plants corresponding to a phylum

### 448. `22821777`

- mot français : « habituel » (adjectif)
- sens proposé :
  - lemmes anglais : common, usual
  - glose : commonly encountered; "a common (or familiar) complaint"; "the usual greeting"
  - sens voisin (adjectif proche) : familiar ; glose : within normal everyday experience; common and ordinary; not strange; "familiar ordinary objects found in every home"; "a familiar everyday scene"; "a familiar excuse"; "a day like any other filled with familiar duties and experiences"

### 449. `aab108c9`

- mot français : « Juges » (nom)
- sens proposé :
  - lemmes anglais : Judges, Book of Judges
  - glose : a book of the Old Testament that tells the history of Israel under the leaders known as judges
  - hyperonyme : (aucun)

### 450. `ab38fb8b`

- mot français : « paragraphe » (nom)
- sens proposé :
  - lemmes anglais : respect, regard
  - glose : (usually preceded by `in') a detail or point; "it differs in that respect"
  - hyperonyme : detail, item, point ; glose : an isolated fact that is considered separately from the whole; "several of the details are similar"; "a point of information"

### 451. `31c47340`

- mot français : « chambranle » (nom)
- sens proposé :
  - lemmes anglais : skeleton, skeletal frame, frame, underframe
  - glose : the internal supporting structure that gives an artifact its shape; "the building has a steel skeleton"
  - hyperonyme : supporting structure ; glose : a structure that serves to support something

### 452. `8a77f185`

- mot français : « légumes verts » (nom)
- sens proposé :
  - lemmes anglais : greens, green, leafy vegetable
  - glose : any of various leafy plants or their leaves and stems eaten as vegetables
  - hyperonyme : vegetable, veggie, veg ; glose : edible seeds or roots or stems or leaves or bulbs or tubers or nonsweet fruits of any of numerous herbaceous plant

### 453. `f5f6e3f2`

- mot français : « correspondre » (verbe)
- sens proposé :
  - lemmes anglais : represent, stand for, correspond
  - glose : take the place of or be parallel or equivalent to; "Because of the sound changes in the course of history, an 'h' in Greek stands for an 's' in Latin"
  - hyperonyme : equal, be ; glose : be identical or equivalent to; "One dollar equals 1,000 rubles these days!"

### 454. `e2053def`

- mot français : « contrôler » (verbe)
- sens proposé :
  - lemmes anglais : check
  - glose : place into check; "He checked my kings"
  - hyperonyme : attack, aggress ; glose : take the initiative and go on the offensive; "The Serbs attacked the village at night"; "The visiting team started to attack"

### 455. `5cc617ed`

- mot français : « wattage » (nom)
- sens proposé :
  - lemmes anglais : electrical power, electric power, wattage
  - glose : the product of voltage and current
  - hyperonyme : power ; glose : (physics) the rate of doing work; measured in watts (= joules/second)

### 456. `a25e14ff`

- mot français : « abc » (nom)
- sens proposé :
  - lemmes anglais : basics, rudiments
  - glose : a statement of fundamental facts or principles
  - hyperonyme : fact ; glose : a statement or assertion of verified information about something that is the case or has happened; "he supported his argument with an impressive array of facts"

### 457. `8868b31c`

- mot français : « conférence » (nom)
- sens proposé :
  - lemmes anglais : manner of speaking, speech, delivery
  - glose : your characteristic style or manner of expressing yourself orally; "his manner of speaking was quite abrupt"; "her speech was barren of southernisms"; "I detected a slight accent in his speech"
  - hyperonyme : expressive style, style ; glose : a way of expressing something (in language or art or music etc.) that is characteristic of a particular person or group of people or period; "all the reporters were expected to adopt the style of the newspaper"

### 458. `2d7912ea`

- mot français : « loin » (adjectif)
- sens proposé :
  - lemmes anglais : far
  - glose : being of a considerable distance or length; "a far trek"
  - sens voisin (adjectif proche) : long ; glose : primarily spatial sense; of relatively great or greater than average spatial extension or extension as specified; "a long road"; "a long distance"; "contained many long words"; "ten miles long"

### 459. `41c256ed`

- mot français : « coulisse » (nom)
- sens proposé :
  - lemmes anglais : groove, vallecula
  - glose : (anatomy) any furrow or channel on a bodily structure or part
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

