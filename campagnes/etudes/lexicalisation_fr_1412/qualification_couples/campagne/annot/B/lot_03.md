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

## Lot 3 sur 8

Éléments 231 à 345 de la feuille (115 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_03.json`.

## Éléments (115)

### 231. `e863f4b5`

- mot français : « nid » (nom)
- sens proposé :
  - lemmes anglais : nest
  - glose : furniture pieces made to fit close together
  - hyperonyme : furniture, piece of furniture, article of furniture ; glose : furnishings that make a room or other area ready for occupancy; "they had too much furniture for the small apartment"; "there was only one piece of furniture in the room"

### 232. `e2c91bd9`

- mot français : « suçon » (nom)
- sens proposé :
  - lemmes anglais : hickey, love bite
  - glose : a temporary red mark on a person's skin resulting from kissing or sucking by their lover
  - hyperonyme : erythema ; glose : abnormal redness of the skin resulting from dilation of blood vessels (as in sunburn or inflammation)

### 233. `f9215249`

- mot français : « comité d'entreprise » (nom)
- sens proposé :
  - lemmes anglais : works council
  - glose : (chiefly Brit) a council representing employer and employees of a plant or business to discuss working conditions etc; also: a committee representing the workers elected to negotiate with management about grievances and wages etc
  - hyperonyme : council ; glose : a body serving in an administrative capacity; "student council"

### 234. `8c1c7a2b`

- mot français : « tâche » (nom)
- sens proposé :
  - lemmes anglais : Job, Book of Job
  - glose : a book in the Old Testament containing Job's pleas to God about his afflictions and God's reply
  - hyperonyme : (aucun)

### 235. `dace4f51`

- mot français : « schiste » (nom)
- sens proposé :
  - lemmes anglais : slate
  - glose : (formerly) a writing tablet made of slate
  - hyperonyme : tablet ; glose : a slab of stone or wood suitable for bearing an inscription

### 236. `0dcdff47`

- mot français : « orthodoxe » (adjectif)
- sens proposé :
  - lemmes anglais : orthodox
  - glose : adhering to what is commonly accepted; "an orthodox view of the world"
  - sens voisin (adjectif proche) : antiheretical ; glose : opposed to heresy

### 237. `e8978cbc`

- mot français : « broche » (nom)
- sens proposé :
  - lemmes anglais : spike
  - glose : a sharp-pointed projection along the top of a fence or wall (or a dinosaur)
  - hyperonyme : projection ; glose : any structure that branches out from a central support

### 238. `4a820aab`

- mot français : « Romain / romain » (nom)
- sens proposé :
  - lemmes anglais : roman, roman type, roman letters, roman print
  - glose : a typeface used in ancient Roman inscriptions
  - hyperonyme : proportional font ; glose : any font whose different characters have different widths

### 239. `7d06265a`

- mot français : « interdiction » (nom)
- sens proposé :
  - lemmes anglais : prohibition, ban, proscription
  - glose : a decree that prohibits something
  - hyperonyme : decree, edict, fiat, order, rescript ; glose : a legally binding command or decision entered on the court record (as if issued by a court or judge); "a friend in New Mexico said that the order caused no trouble out there"

### 240. `ff3f2339`

- mot français : « reproduction » (nom)
- sens proposé :
  - lemmes anglais : reproduction
  - glose : the process of generating offspring
  - hyperonyme : organic process, biological process ; glose : a process occurring in living organisms

### 241. `e51d85a5`

- mot français : « nourriture » (nom)
- sens proposé :
  - lemmes anglais : nosh
  - glose : (Yiddish) a snack or light meal
  - hyperonyme : bite, collation, snack ; glose : a light informal meal

### 242. `e556ac18`

- mot français : « fils de pute » (nom)
- sens proposé :
  - lemmes anglais : asshole, bastard, cocksucker, dickhead, shit, mother fucker, motherfucker, prick, whoreson, son of a bitch, SOB
  - glose : insulting terms of address for people who are stupid or irritating or ridiculous
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 243. `864c92b5`

- mot français : « exiger » (verbe)
- sens proposé :
  - lemmes anglais : necessitate, ask, postulate, need, require, take, involve, call for, demand
  - glose : require as useful, just, or proper; "It takes nerve to do what she did"; "success usually requires hard work"; "This job asks a lot of patience and skill"; "This position demands a lot of personal sacrifice"; "This dinner calls for a spectacular dessert"; "This intervention does not postulate a patient's consent"
  - hyperonyme : (aucun)

### 244. `b8143aca`

- mot français : « précédent » (adjectif)
- sens proposé :
  - lemmes anglais : previous, old
  - glose : just preceding something else in time or order; "the previous owner"; "my old house was larger"
  - sens voisin (adjectif proche) : preceding ; glose : existing or coming before

### 245. `b511d6d7`

- mot français : « transplant » (nom)
- sens proposé :
  - lemmes anglais : transplant, transplantation, organ transplant
  - glose : an operation moving an organ from one organism (the donor) to another (the recipient); "he had a kidney transplant"; "the long-term results of cardiac transplantation are now excellent"; "a child had a multiple organ transplant two months ago"
  - hyperonyme : operation, surgery, surgical operation, surgical procedure, surgical process ; glose : a medical procedure involving an incision with instruments; performed to repair damage or arrest disease in a living body; "they will schedule the operation as soon as an operating room is available"; "he died while undergoing surgery"

### 246. `21badda3`

- mot français : « piège » (nom)
- sens proposé :
  - lemmes anglais : bunker, sand trap, trap
  - glose : a hazard on a golf course
  - hyperonyme : hazard ; glose : an obstacle on a golf course

### 247. `1a71947a`

- mot français : « doric » (nom)
- sens proposé :
  - lemmes anglais : Doric, Doric dialect
  - glose : the dialect of Ancient Greek spoken in Doris
  - hyperonyme : Ancient Greek ; glose : the Greek language prior to the Roman Empire

### 248. `cd3e6aaf`

- mot français : « intimidation » (nom)
- sens proposé :
  - lemmes anglais : intimidation
  - glose : the feeling of discouragement in the face of someone's superior fame or wealth or status etc.
  - hyperonyme : discouragement, disheartenment, dismay ; glose : the feeling of despair in the face of obstacles

### 249. `4c7df4b5`

- mot français : « crawl » (nom)
- sens proposé :
  - lemmes anglais : crawl, front crawl, Australian crawl
  - glose : a swimming stroke; arms are moved alternately overhead accompanied by a flutter kick
  - hyperonyme : swimming stroke ; glose : a method of moving the arms and legs to push against the water and propel the swimmer forward

### 250. `0d526501`

- mot français : « sol » (nom)
- sens proposé :
  - lemmes anglais : gram, gramme, gm, g
  - glose : a metric unit of weight equal to one thousandth of a kilogram
  - hyperonyme : metric weight unit, weight unit ; glose : a decimal unit of weight based on the gram

### 251. `1c800f39`

- mot français : « boudoir » (nom)
- sens proposé :
  - lemmes anglais : ladyfinger
  - glose : small finger-shaped sponge cake
  - hyperonyme : cookie, cooky, biscuit ; glose : any of various small flat sweet cakes (`biscuit' is the British term)

### 252. `3b499043`

- mot français : « émission » (nom)
- sens proposé :
  - lemmes anglais : display, show
  - glose : something intended to communicate a particular impression; "made a display of strength"; "a show of impatience"; "a good show of looking interested"
  - hyperonyme : demonstration, demo ; glose : a visual presentation showing how something works; "the lecture was accompanied by dramatic demonstrations"; "the lecturer shot off a pistol as a demonstration of the startle response"

### 253. `1414053d`

- mot français : « manquer » (verbe)
- sens proposé :
  - lemmes anglais : miss, lose
  - glose : fail to perceive or to catch with the senses or the mind; "I missed that remark"; "She missed his point"; "We lost part of what he said"
  - hyperonyme : (aucun)

### 254. `ebaedc41`

- mot français : « tenir » (verbe)
- sens proposé :
  - lemmes anglais : retain, continue, keep, keep on
  - glose : allow to remain in a place or position or maintain a property or feature; "We cannot continue several servants any longer"; "She retains a lawyer"; "The family's fortune waned and they could not keep their household staff"; "Our grant has run out and we cannot keep you on"; "We kept the work going as long as we could"; "She retained her composure"; "this garment retains its shape even after many washings"
  - hyperonyme : prolong, sustain, keep up ; glose : lengthen or extend in duration or space; "We sustained the diplomatic negotiations as long as possible"; "prolong the treatment of the patient"; "keep up the good work"

### 255. `38ea2f60`

- mot français : « défaillance » (nom)
- sens proposé :
  - lemmes anglais : faint, swoon, syncope, deliquium
  - glose : a spontaneous loss of consciousness caused by insufficient blood to the brain
  - hyperonyme : loss of consciousness ; glose : the occurrence of a loss of the ability to perceive and respond

### 256. `26a8c25a`

- mot français : « vengeance » (nom)
- sens proposé :
  - lemmes anglais : vengeance, retribution, payback
  - glose : the act of taking revenge (harming someone in retaliation for something harmful that they have done) especially in the next life; "Vengeance is mine; I will repay, saith the Lord"--Romans 12:19; "For vengeance I would do nothing. This nation is too great to look for mere revenge"--James Garfield; "he swore vengeance on the man who betrayed him"; "the swiftness of divine retribution"
  - hyperonyme : retaliation, revenge ; glose : action taken in return for an injury or offense

### 257. `cce4ecab`

- mot français : « bagarre » (nom)
- sens proposé :
  - lemmes anglais : melee, scrimmage, battle royal
  - glose : a noisy riotous fight
  - hyperonyme : disturbance ; glose : the act of disturbing something or someone; setting something in motion

### 258. `d499fc2b`

- mot français : « platine » (nom)
- sens proposé :
  - lemmes anglais : platter
  - glose : a large shallow dish used for serving food
  - hyperonyme : flatware ; glose : tableware that is relatively flat and fashioned as a single piece

### 259. `85675ecb`

- mot français : « loutre » (nom)
- sens proposé :
  - lemmes anglais : Lutrinae, subfamily Lutrinae
  - glose : subdivision not used in some classifications: otters
  - hyperonyme : mammal family ; glose : a family of mammals

### 260. `ff47f0d5`

- mot français : « flaque » (verbe)
- sens proposé :
  - lemmes anglais : puddle
  - glose : subject to puddling or form by puddling; "puddle iron"
  - hyperonyme : shape, form, work, mold, mould, forge ; glose : make something, usually for a specific function; "She molded the rice balls carefully"; "Form cylinders from the dough"; "shape a figure"; "Work the metal into a sword"

### 261. `d3556fb9`

- mot français : « pride » (nom)
- sens proposé :
  - lemmes anglais : pride
  - glose : satisfaction with your (or another's) achievements; "he takes pride in his son's success"
  - hyperonyme : satisfaction ; glose : the contentment one feels when one has fulfilled a desire, need, or expectation; "the chef tasted the sauce with great satisfaction"

### 262. `7489b2fe`

- mot français : « poule » (nom)
- sens proposé :
  - lemmes anglais : hen
  - glose : adult female bird
  - hyperonyme : bird ; glose : warm-blooded egg-laying vertebrates characterized by feathers and forelimbs modified as wings

### 263. `6766dcf1`

- mot français : « chercheuse » (nom)
- sens proposé :
  - lemmes anglais : seeker, searcher, quester
  - glose : someone making a search or inquiry; "they are seekers after truth"
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 264. `cd1cca44`

- mot français : « vert » (adjectif)
- sens proposé :
  - lemmes anglais : raw, new
  - glose : lacking training or experience; "the new men were eager to fight"; "raw recruits"
  - sens voisin (adjectif proche) : inexperienced, inexperient ; glose : lacking practical experience or training

### 265. `c43d0555`

- mot français : « cuneus » (nom)
- sens proposé :
  - lemmes anglais : wedge, wedge shape, cuneus
  - glose : any shape that is triangular in cross section
  - hyperonyme : triangle, trigon, trilateral ; glose : a three-sided polygon

### 266. `62540787`

- mot français : « faire attention » (verbe)
- sens proposé :
  - lemmes anglais : heed, mind, listen
  - glose : pay close attention to; give heed to; "Heed the advice of the old men"
  - hyperonyme : obey ; glose : be obedient to

### 267. `6e08555e`

- mot français : « barre » (nom)
- sens proposé :
  - lemmes anglais : stave, lag
  - glose : one of several thin slats of wood forming the sides of a barrel or bucket
  - hyperonyme : slat, spline ; glose : a thin strip (wood or metal)

### 268. `0a9343df`

- mot français : « traditionnel » (adjectif)
- sens proposé :
  - lemmes anglais : traditional
  - glose : pertaining to time-honored orthodox doctrines; "the simple security of traditional assumptions has vanished"
  - sens voisin (adjectif proche) : orthodox ; glose : adhering to what is commonly accepted; "an orthodox view of the world"

### 269. `08155239`

- mot français : « artiste » (nom)
- sens proposé :
  - lemmes anglais : entertainer
  - glose : a person who tries to please or amuse
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 270. `6c263e3d`

- mot français : « collaborateur » (nom)
- sens proposé :
  - lemmes anglais : collaborator, cooperator, partner, pardner
  - glose : an associate in an activity or endeavor or sphere of common interest; "the musician and the librettist were collaborators"; "sexual partners"
  - hyperonyme : associate ; glose : a person who joins with others in some activity or endeavor; "he had to consult his associate before continuing"

### 271. `a41b34bd`

- mot français : « sacristie » (nom)
- sens proposé :
  - lemmes anglais : vestry, sacristy
  - glose : a room in a church where sacred vessels and vestments are kept or meetings are held
  - hyperonyme : room ; glose : an area within a building enclosed by walls and floor and ceiling; "the rooms were very small but they had a nice view"

### 272. `5ec20341`

- mot français : « arête » (nom)
- sens proposé :
  - lemmes anglais : ridge
  - glose : a long narrow natural elevation on the floor of the ocean
  - hyperonyme : geological formation, formation ; glose : (geology) the geological features of the earth

### 273. `33df91ae`

- mot français : « cabillaud » (adjectif)
- sens proposé :
  - lemmes anglais : collect, cod
  - glose : payable by the recipient on delivery; "a collect call"; "the letter came collect"; "a COD parcel"
  - sens voisin (adjectif proche) : due ; glose : owed and payable immediately or on demand; "payment is due"

### 274. `e2a447f2`

- mot français : « cuisinière » (nom)
- sens proposé :
  - lemmes anglais : cook
  - glose : someone who cooks food
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills

### 275. `e2e02fa1`

- mot français : « jeter » (verbe)
- sens proposé :
  - lemmes anglais : cough up, pony up, spit up
  - glose : give reluctantly; "He coughed up some money for his children's tuition"
  - hyperonyme : give ; glose : transfer possession of something concrete or abstract to somebody; "I gave her my money"; "can you give me lessons?"; "She gave the children lots of love and tender loving care"

### 276. `ca433fd6`

- mot français : « astronome » (nom)
- sens proposé :
  - lemmes anglais : astronomer, uranologist, stargazer
  - glose : a physicist who studies astronomy
  - hyperonyme : physicist ; glose : a scientist trained in physics

### 277. `eb046859`

- mot français : « badinage » (nom)
- sens proposé :
  - lemmes anglais : wisecrack, crack, sally, quip
  - glose : witty remark
  - hyperonyme : remark, comment, input ; glose : a statement that expresses a personal opinion or belief or adds information; "from time to time she contributed a personal comment on his account"

### 278. `5090a75a`

- mot français : « tourtereau » (nom)
- sens proposé :
  - lemmes anglais : Australian turtledove, turtledove, Stictopelia cuneata
  - glose : small Australian dove
  - hyperonyme : dove ; glose : any of numerous small pigeons

### 279. `dd7095ad`

- mot français : « capteur » (nom)
- sens proposé :
  - lemmes anglais : detector, sensor, sensing element
  - glose : any device that receives a signal or stimulus (as heat or pressure or light or motion etc.) and responds to it in a distinctive manner
  - hyperonyme : device ; glose : an instrumentality invented for a particular purpose; "the device is small enough to wear on your wrist"; "a device intended to conserve water"

### 280. `09a742e2`

- mot français : « biche » (nom)
- sens proposé :
  - lemmes anglais : Department of Energy, Energy Department, Energy, DOE
  - glose : the federal department responsible for maintaining a national energy policy of the United States; created in 1977
  - hyperonyme : executive department ; glose : a federal department in the executive branch of the government of the United States

### 281. `d7b83fee`

- mot français : « réservation » (nom)
- sens proposé :
  - lemmes anglais : reservation
  - glose : something reserved in advance (as a hotel accommodation or a seat on a plane etc.)
  - hyperonyme : prearrangement ; glose : something arranged in advance

### 282. `0baa52a0`

- mot français : « panorama » (nom)
- sens proposé :
  - lemmes anglais : view, aspect, prospect, scene, vista, panorama
  - glose : the visual percept of a region; "the most desirable feature of the park are the beautiful views"
  - hyperonyme : visual percept, visual image ; glose : a percept that arises from the eyes; an image in the visual system

### 283. `afa7ea84`

- mot français : « ensorceleur » (nom)
- sens proposé :
  - lemmes anglais : sorceress
  - glose : a woman sorcerer
  - hyperonyme : sorcerer, magician, wizard, necromancer, thaumaturge, thaumaturgist ; glose : one who practices magic or sorcery

### 284. `7af9be43`

- mot français : « Argus / argus » (nom)
- sens proposé :
  - lemmes anglais : Argus
  - glose : (Greek mythology) a giant with 100 eyes; was guardian of the heifer Io and was slain by Hermes
  - hyperonyme : giant ; glose : an imaginary figure of superhuman size and strength; appears in folklore and fairy tales

### 285. `afa84b22`

- mot français : « koudou » (nom)
- sens proposé :
  - lemmes anglais : kudu, koodoo, koudou
  - glose : either of two spiral-horned antelopes of the African bush
  - hyperonyme : antelope ; glose : graceful Old World ruminant with long legs and horns directed upward and backward; includes gazelles; springboks; impalas; addax; gerenuks; blackbucks; dik-diks

### 286. `291a0cbf`

- mot français : « de notre ère » (nom)
- sens proposé :
  - lemmes anglais : Christian era, Common era
  - glose : the time period beginning with the supposed year of Christ's birth
  - hyperonyme : (aucun)

### 287. `4dc6eb52`

- mot français : « inhibiteur » (nom)
- sens proposé :
  - lemmes anglais : liner, ocean liner
  - glose : a large commercial ship (especially one that carries passengers on a regular schedule)
  - hyperonyme : passenger ship ; glose : a ship built to carry passengers

### 288. `2ce62b0c`

- mot français : « brut » (adjectif)
- sens proposé :
  - lemmes anglais : crude, earthy, gross, vulgar
  - glose : conspicuously and tastelessly indecent; "coarse language"; "a crude joke"; "crude behavior"; "an earthy sense of humor"; "a revoltingly gross expletive"; "a vulgar gesture"; "full of language so vulgar it should have been edited"
  - sens voisin (adjectif proche) : indecent ; glose : offensive to good taste especially in sexual matters; "an earthy but not indecent story"; "an indecent gesture"

### 289. `d7cdac5c`

- mot français : « défaut » (nom)
- sens proposé :
  - lemmes anglais : defect, fault, flaw
  - glose : an imperfection in an object or machine; "a flaw caused the crystal to shatter"; "if there are any defects you should send it back to the manufacturer"
  - hyperonyme : imperfection, imperfectness ; glose : the state or an instance of being imperfect

### 290. `44b03894`

- mot français : « slick » (nom)
- sens proposé :
  - lemmes anglais : slickness, slick, slipperiness, slip
  - glose : a slippery smoothness; "he could feel the slickness of the tiller"
  - hyperonyme : smoothness ; glose : a texture without roughness; smooth to the touch; "admiring the slim smoothness of her thighs"; "some artists prefer the smoothness of a board"

### 291. `2fa2cec9`

- mot français : « clé de voûte » (nom)
- sens proposé :
  - lemmes anglais : keystone, key, headstone
  - glose : the central building block at the top of an arch or vault
  - hyperonyme : building block ; glose : a block of material used in construction work

### 292. `07fb7731`

- mot français : « football américain » (nom)
- sens proposé :
  - lemmes anglais : American football, American football game
  - glose : a game played by two teams of 11 players on a rectangular field 100 yards long; teams try to get possession of the ball and advance it across the opponents goal line in a series of (running or passing) plays
  - hyperonyme : football, football game ; glose : any of various games played with a ball (round or oval) in which two teams try to kick or carry or propel the ball into each other's goal

### 293. `3caca83f`

- mot français : « impression » (nom)
- sens proposé :
  - lemmes anglais : impression
  - glose : the act of pressing one thing on or into the surface of another; "he watched the impression of the seal on the hot wax"
  - hyperonyme : press, pressure, pressing ; glose : the act of pressing; the exertion of pressure; "he gave the button a press"; "he used pressure to stop the bleeding"; "at the pressing of a button"

### 294. `f1e71ccf`

- mot français : « frontière » (nom)
- sens proposé :
  - lemmes anglais : end
  - glose : the part you are expected to play; "he held up his end"
  - hyperonyme : contribution, part, share ; glose : the part played by a person in bringing about a result; "I am proud of my contribution in advancing the project"; "they all did their share of the work"

### 295. `001c2a8b`

- mot français : « continuer » (verbe)
- sens proposé :
  - lemmes anglais : restrain, keep, keep back, hold back
  - glose : keep under control; keep in check; "suppress a smile"; "Keep your temper"; "keep your cool"
  - hyperonyme : inhibit, bottle up, suppress ; glose : control and refrain from showing; of emotions, desires, impulses, or behavior

### 296. `a9bf74c7`

- mot français : « histoire » (nom)
- sens proposé :
  - lemmes anglais : report, news report, story, account, write up
  - glose : a short account of the news; "the report of his speech"; "the story was on the 11 o'clock news"; "the account of his speech that was given on the evening news made the governor furious"
  - hyperonyme : news ; glose : information reported in a newspaper or news magazine; "the news of my death was greatly exaggerated"

### 297. `46b3f816`

- mot français : « dépression » (nom)
- sens proposé :
  - lemmes anglais : blues, blue devils, megrims, vapors, vapours
  - glose : a state of depression; "he had a bad case of the blues"
  - hyperonyme : depression ; glose : a mental state characterized by a pessimistic sense of inadequacy and a despondent lack of activity

### 298. `478a8d2d`

- mot français : « fax » (nom)
- sens proposé :
  - lemmes anglais : facsimile, facsimile machine, fax
  - glose : duplicator that transmits the copy by wire or radio
  - hyperonyme : duplicator, copier ; glose : apparatus that makes copies of typed, written or drawn material

### 299. `48553de0`

- mot français : « incertitude » (nom)
- sens proposé :
  - lemmes anglais : uncertainty, uncertainness, precariousness
  - glose : being unsettled or in doubt or dependent on chance; "the uncertainty of the outcome"; "the precariousness of his income"
  - hyperonyme : quality ; glose : an essential and distinguishing attribute of something or someone; "the quality of mercy is not strained"--Shakespeare

### 300. `d7098480`

- mot français : « Florence » (nom)
- sens proposé :
  - lemmes anglais : Florence
  - glose : a town in northeast South Carolina; transportation center
  - hyperonyme : (aucun)

### 301. `7d46c5d0`

- mot français : « golfe » (nom)
- sens proposé :
  - lemmes anglais : gulf
  - glose : an arm of a sea or ocean partly enclosed by land; larger than a bay
  - hyperonyme : body of water, water ; glose : the part of the earth's surface covered with water (such as a river or lake or ocean); "they invaded our territorial waters"; "they were sitting by the water's edge"

### 302. `c7dd0f71`

- mot français : « réverbère » (nom)
- sens proposé :
  - lemmes anglais : streetlight, street lamp
  - glose : a lamp supported on a lamppost; for illuminating a street
  - hyperonyme : lamp ; glose : an artificial source of visible illumination

### 303. `42c90b1f`

- mot français : « positif » (adjectif)
- sens proposé :
  - lemmes anglais : positive
  - glose : reckoned, situated or tending in the direction which naturally or arbitrarily is taken to indicate increase or progress or onward motion; "positive increase in graduating students"
  - hyperonyme : (aucun)

### 304. `e8c8fbfb`

- mot français : « commerçant » (nom)
- sens proposé :
  - lemmes anglais : shopkeeper, tradesman, storekeeper, market keeper
  - glose : a merchant who owns or manages a shop
  - hyperonyme : merchant, merchandiser ; glose : a businessperson engaged in retail trade

### 305. `b64796a7`

- mot français : « milieu » (nom)
- sens proposé :
  - lemmes anglais : atmosphere, ambiance, ambience
  - glose : a particular environment or surrounding influence; "there was an atmosphere of excitement"
  - hyperonyme : condition, status ; glose : a state at a particular time; "a condition (or state) of disrepair"; "the current status of the arms negotiations"

### 306. `f6c74c17`

- mot français : « racine » (nom)
- sens proposé :
  - lemmes anglais : root
  - glose : a number that, when multiplied by itself some number of times, equals a given number
  - hyperonyme : number ; glose : a concept of quantity involving zero and units; "every number has a unique position in the sequence"

### 307. `01b23e30`

- mot français : « sillon » (nom)
- sens proposé :
  - lemmes anglais : track
  - glose : a groove on a phonograph recording
  - hyperonyme : groove, channel ; glose : a long narrow furrow cut either by a natural process (such as erosion) or by a tool (as e.g. a groove in a phonograph record)

### 308. `63b56df2`

- mot français : « maison » (nom)
- sens proposé :
  - lemmes anglais : home, nursing home, rest home
  - glose : an institution where people are cared for; "a home for the elderly"
  - hyperonyme : institution ; glose : an establishment consisting of a building or complex of buildings where an organization for the promotion of some cause is situated

### 309. `f1d7653a`

- mot français : « câble » (nom)
- sens proposé :
  - lemmes anglais : cable, cable length, cable's length
  - glose : a nautical unit of depth
  - hyperonyme : linear unit, linear measure ; glose : a unit of measurement of length

### 310. `3a72c788`

- mot français : « instant » (nom)
- sens proposé :
  - lemmes anglais : moment, mo, minute, second, bit
  - glose : an indefinitely short time; "wait just a moment"; "in a mo"; "it only takes a minute"; "in just a bit"
  - hyperonyme : time ; glose : an indefinite period (usually marked by specific attributes or activities); "he waited a long time"; "the time of year for planting"; "he was a great actor in his time"

### 311. `136fa5e4`

- mot français : « large » (adjectif)
- sens proposé :
  - lemmes anglais : voluminous
  - glose : large in volume or bulk; "a voluminous skirt"
  - sens voisin (adjectif proche) : large, big ; glose : above average in size or number or quantity or magnitude or extent; "a large city"; "set out for the big city"; "a large sum"; "a big (or large) barn"; "a large family"; "big businesses"; "a big expenditure"; "a large number of newspapers"; "a big group of scientists"; "large areas of the world"

### 312. `c6062ec0`

- mot français : « mettre » (verbe)
- sens proposé :
  - lemmes anglais : update
  - glose : bring up to date; supply with recent information
  - hyperonyme : inform ; glose : impart knowledge of some fact, state or affairs, or event to; "I informed him of his rights"

### 313. `88c11da2`

- mot français : « Tchécoslovaque / tchécoslovaque » (nom)
- sens proposé :
  - lemmes anglais : Czechoslovakian, Czechoslovak, Czech
  - glose : a native or inhabitant of the former republic of Czechoslovakia
  - hyperonyme : European ; glose : a native or inhabitant of Europe

### 314. `ed6ec13c`

- mot français : « dissident » (adjectif)
- sens proposé :
  - lemmes anglais : dissident, heretical, heterodox
  - glose : characterized by departure from accepted beliefs or standards
  - sens voisin (adjectif proche) : unorthodox ; glose : breaking with convention or tradition; "an unorthodox lifestyle"

### 315. `c5338b43`

- mot français : « choix » (nom)
- sens proposé :
  - lemmes anglais : call
  - glose : a request; "many calls for Christmas stories"; "not many calls for buggywhips"
  - hyperonyme : request, asking ; glose : the verbal act of requesting

### 316. `c485280e`

- mot français : « charge » (nom)
- sens proposé :
  - lemmes anglais : accusation, charge
  - glose : an assertion that someone is guilty of a fault or offence; "the newspaper published charges that Jones was guilty of drunken driving"
  - hyperonyme : assertion, averment, asseveration ; glose : a declaration that is made emphatically (as if no supporting evidence were necessary)

### 317. `938e9d6d`

- mot français : « décharge » (nom)
- sens proposé :
  - lemmes anglais : unloading
  - glose : the labor of taking a load of something off of or out of a vehicle or ship or container etc.
  - hyperonyme : handling ; glose : manual (or mechanical) carrying or moving or delivering or working with something

### 318. `f28315c2`

- mot français : « creux » (nom)
- sens proposé :
  - lemmes anglais : pit, cavity
  - glose : a sizeable hole (usually in the ground); "they dug a pit to bury the body"
  - hyperonyme : hole, hollow ; glose : a depression hollowed out of solid matter

### 319. `31223706`

- mot français : « assistance » (nom)
- sens proposé :
  - lemmes anglais : Service, Robert William Service
  - glose : Canadian writer (born in England) who wrote about life in the Yukon Territory (1874-1958)
  - hyperonyme : (aucun)

### 320. `b819d38e`

- mot français : « blanc » (nom)
- sens proposé :
  - lemmes anglais : space, blank space, place
  - glose : a blank area; "write your name in the space provided"
  - hyperonyme : area, expanse, surface area ; glose : the extent of a 2-dimensional surface enclosed within a boundary; "the area of a rectangle"; "it was about 500 square feet in area"

### 321. `26d51893`

- mot français : « mars » (nom)
- sens proposé :
  - lemmes anglais : march
  - glose : a steady advance; "the march of science"; "the march of time"
  - hyperonyme : progress, progression, procession, advance, advancement, forward motion, onward motion ; glose : the act of moving forward (as toward a goal)

### 322. `127cd83b`

- mot français : « marié » (adjectif)
- sens proposé :
  - lemmes anglais : married
  - glose : joined in matrimony; "a married man"; "a married couple"
  - sens voisin (adjectif proche) : joined, united ; glose : of or relating to two people who are married to each other

### 323. `d9ce6183`

- mot français : « socket » (nom)
- sens proposé :
  - lemmes anglais : socket
  - glose : a bony hollow into which a structure fits
  - hyperonyme : cavity, bodily cavity, cavum ; glose : (anatomy) a natural hollow or sinus within the body

### 324. `4dc4c099`

- mot français : « avancement » (nom)
- sens proposé :
  - lemmes anglais : advance, rise
  - glose : increase in price or value; "the news caused a general advance on the stock market"
  - hyperonyme : increase, step-up ; glose : the act of increasing something; "he gave me an increase in salary"

### 325. `9c07e3dd`

- mot français : « conspirateur » (nom)
- sens proposé :
  - lemmes anglais : conspirator, coconspirator, plotter, machinator
  - glose : a member of a conspiracy
  - hyperonyme : criminal, felon, crook, outlaw, malefactor ; glose : someone who has committed a crime or has been legally convicted of a crime

### 326. `f0b7a1bf`

- mot français : « sanction » (nom)
- sens proposé :
  - lemmes anglais : penalty
  - glose : (games) a handicap or disadvantage that is imposed on a competitor (or a team) for an infraction of the rules of the game
  - hyperonyme : handicap ; glose : advantage given to a competitor to equalize chances of winning

### 327. `f207d71d`

- mot français : « trouble » (nom)
- sens proposé :
  - lemmes anglais : disorderliness, disorder
  - glose : a condition in which things are not in their expected places; "the files are in complete disorder"
  - hyperonyme : condition, status ; glose : a state at a particular time; "a condition (or state) of disrepair"; "the current status of the arms negotiations"

### 328. `378b0a76`

- mot français : « éclairement » (nom)
- sens proposé :
  - lemmes anglais : illuminance, illumination
  - glose : the luminous flux incident on a unit area
  - hyperonyme : luminosity, brightness, brightness level, luminance, luminousness, light ; glose : the quality of being luminous; emitting or reflecting light; "its luminosity is measured relative to that of our sun"

### 329. `19e842fa`

- mot français : « semestre » (nom)
- sens proposé :
  - lemmes anglais : term
  - glose : a limited period of time; "a prison term"; "he left school before the end of term"
  - hyperonyme : time period, period of time, period ; glose : an amount of time; "a time period of 30 years"; "hastened the period of time of his recovery"; "Picasso's blue period"

### 330. `e3746146`

- mot français : « rond » (nom)
- sens proposé :
  - lemmes anglais : round of golf, round
  - glose : the activity of playing 18 holes of golf; "a round of golf takes about 4 hours"
  - hyperonyme : golf, golf game ; glose : a game played on a large open course with 9 or 18 holes; the object is use as few strokes as possible in playing all the holes

### 331. `ed63d045`

- mot français : « milieu » (nom)
- sens proposé :
  - lemmes anglais : center, centre, midpoint
  - glose : a point equidistant from the ends of a line or the extremities of a figure
  - hyperonyme : point ; glose : the precise location of something; a spatially limited location; "she walked to a point where she could survey the whole street"

### 332. `91c3df31`

- mot français : « tape » (nom)
- sens proposé :
  - lemmes anglais : flop, bust, fizzle
  - glose : a complete failure; "the play was a dismal flop"
  - hyperonyme : failure ; glose : an event that does not accomplish its intended purpose; "the surprise party was a complete failure"

### 333. `1b4ea10d`

- mot français : « module » (nom)
- sens proposé :
  - lemmes anglais : modulus
  - glose : the absolute value of a complex number
  - hyperonyme : absolute value, numerical value ; glose : a real number regardless of its sign

### 334. `678e641b`

- mot français : « intérêt » (nom)
- sens proposé :
  - lemmes anglais : weight
  - glose : the vertical force exerted by a mass as a result of gravity
  - hyperonyme : physical property ; glose : any property used to characterize matter and energy and their interactions

### 335. `013419dd`

- mot français : « révision » (nom)
- sens proposé :
  - lemmes anglais : rewriting, revising
  - glose : editing that involves writing something again
  - hyperonyme : editing, redaction ; glose : putting something (as a literary work or a legislative bill) into acceptable form

### 336. `14ffc96c`

- mot français : « cas instrumental » (adjectif)
- sens proposé :
  - lemmes anglais : implemental, instrumental, subservient
  - glose : serving or acting as a means or aid; "instrumental in solving the crime"
  - sens voisin (adjectif proche) : helpful ; glose : providing assistance or serving a useful function

### 337. `0aeef61c`

- mot français : « won » (nom)
- sens proposé :
  - lemmes anglais : North Korean won, won
  - glose : the basic unit of money in North Korea
  - hyperonyme : North Korean monetary unit ; glose : monetary unit in North Korea

### 338. `bc7d5edf`

- mot français : « clope » (nom)
- sens proposé :
  - lemmes anglais : roll of tobacco, smoke
  - glose : tobacco leaves that have been made into a cylinder
  - hyperonyme : tobacco, baccy ; glose : leaves of the tobacco plant dried and prepared for smoking or ingestion

### 339. `678b748b`

- mot français : « artifice » (nom)
- sens proposé :
  - lemmes anglais : trickery, chicanery, chicane, guile, wile, shenanigan
  - glose : the use of tricks to deceive someone (usually to extract money from them)
  - hyperonyme : deception, deceit, dissembling, dissimulation ; glose : the act of deceiving

### 340. `db6bede9`

- mot français : « pièce » (nom)
- sens proposé :
  - lemmes anglais : eagle
  - glose : a former gold coin in the United States worth 10 dollars
  - hyperonyme : coin ; glose : a flat metal piece (usually a disc) used as money

### 341. `2b70ec93`

- mot français : « jusquiame » (nom)
- sens proposé :
  - lemmes anglais : henbane, black henbane, stinking nightshade, Hyoscyamus niger
  - glose : poisonous fetid Old World herb having sticky hairy leaves and yellow-brown flowers; yields hyoscyamine and scopolamine
  - hyperonyme : herb, herbaceous plant ; glose : a plant lacking a permanent woody stem; many are flowering garden plants or potherbs; some having medicinal properties; some are pests

### 342. `a0d44638`

- mot français : « pile » (nom)
- sens proposé :
  - lemmes anglais : dress suit, full dress, tailcoat, tail coat, tails, white tie, white tie and tails
  - glose : formalwear consisting of full evening dress for men
  - hyperonyme : formalwear, eveningwear, evening dress, evening clothes ; glose : attire to wear on formal occasions in the evening

### 343. `94f3402b`

- mot français : « composer » (verbe)
- sens proposé :
  - lemmes anglais : dwell, consist, lie, lie in
  - glose : originate (in); "The problems dwell in the social injustices in this country"
  - hyperonyme : exist, be ; glose : have an existence, be extant; "Is there a God?"

### 344. `7dde5447`

- mot français : « limier » (nom)
- sens proposé :
  - lemmes anglais : bloodhound, sleuthhound
  - glose : a breed of large powerful hound of European origin having very acute smell and used in tracking
  - hyperonyme : hound, hound dog ; glose : any of several breeds of dog used for hunting typically having large drooping ears

### 345. `42653918`

- mot français : « conclave » (nom)
- sens proposé :
  - lemmes anglais : conclave
  - glose : a confidential or secret meeting
  - hyperonyme : meeting, group meeting ; glose : a formally arranged gathering; "next year the meeting will be in Chicago"; "the meeting elected a chairperson"

