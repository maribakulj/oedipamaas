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

## Lot 8 sur 8

Éléments 802 à 915 de la feuille (114 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_08.json`.

## Éléments (114)

### 802. `d9215d08`

- mot français : « gouffre » (nom)
- sens proposé :
  - lemmes anglais : pit, cavity
  - glose : a sizeable hole (usually in the ground); "they dug a pit to bury the body"
  - hyperonyme : hole, hollow ; glose : a depression hollowed out of solid matter

### 803. `729b476f`

- mot français : « glissade » (nom)
- sens proposé :
  - lemmes anglais : slip, slip of paper
  - glose : a small sheet of paper; "a receipt slip"
  - hyperonyme : sheet, piece of paper, sheet of paper ; glose : paper used for writing or printing

### 804. `d1863fa6`

- mot français : « Hollandais volant » (nom)
- sens proposé :
  - lemmes anglais : Flying Dutchman
  - glose : a phantom ship that is said to appear in storms near the Cape of Good Hope
  - hyperonyme : apparition, phantom, phantasm, phantasma, fantasm, shadow ; glose : something existing in perception only; "a ghostly apparition at midnight"

### 805. `6287be48`

- mot français : « Nord-Est / nord-est » (nom)
- sens proposé :
  - lemmes anglais : northeast, nor'-east, northeastward, NE
  - glose : the compass point midway between north and east; at 45 degrees
  - hyperonyme : compass point, point ; glose : any of 32 horizontal directions indicated on the card of a compass; "he checked the point on his compass"

### 806. `76751a8b`

- mot français : « congénital » (adjectif)
- sens proposé :
  - lemmes anglais : autochthonal, autochthonic, autochthonous, endemic, indigenous
  - glose : originating where it is found; "the autochthonal fauna of Australia includes the kangaroo"; "autochthonous rocks and people and folktales"; "endemic folkways"; "the Ainu are indigenous to the northernmost islands of Japan"
  - sens voisin (adjectif proche) : native ; glose : characteristic of or existing by virtue of geographic origin; "the native North American sugar maple"; "many native artists studied abroad"

### 807. `da3c3044`

- mot français : « exemple » (nom)
- sens proposé :
  - lemmes anglais : sample
  - glose : all or part of a natural object that is collected and preserved as an example of its class
  - hyperonyme : natural object ; glose : an object occurring naturally; not made by man

### 808. `4dc6eb52`

- mot français : « inhibiteur » (nom)
- sens proposé :
  - lemmes anglais : liner, ocean liner
  - glose : a large commercial ship (especially one that carries passengers on a regular schedule)
  - hyperonyme : passenger ship ; glose : a ship built to carry passengers

### 809. `fe9377cd`

- mot français : « absorption » (nom)
- sens proposé :
  - lemmes anglais : pickings, taking
  - glose : the act of someone who picks up or takes something; "the pickings were easy"; "clothing could be had for the taking"
  - hyperonyme : action ; glose : something done (usually as opposed to something said); "there were stories of murders and other unnatural actions"

### 810. `dcfffd46`

- mot français : « dérive » (nom)
- sens proposé :
  - lemmes anglais : diversion, recreation
  - glose : an activity that diverts or amuses or stimulates; "scuba diving is provided as a diversion for tourists"; "for recreation he wrote poetry and solved crossword puzzles"; "drug abuse is often regarded as a form of recreation"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 811. `fffad770`

- mot français : « crosse » (nom)
- sens proposé :
  - lemmes anglais : lead, track, trail
  - glose : evidence pointing to a possible solution; "the police are following a promising lead"; "the trail led straight to the perpetrator"
  - hyperonyme : evidence, grounds ; glose : your basis for belief or disbelief; knowledge on which to base belief; "the evidence that smoking causes lung cancer is very compelling"

### 812. `63099819`

- mot français : « feinte » (nom)
- sens proposé :
  - lemmes anglais : feint
  - glose : any distracting or deceptive maneuver (as a mock attack)
  - hyperonyme : maneuver, manoeuvre, tactical maneuver, tactical manoeuvre ; glose : a move made to gain a tactical end

### 813. `75a7cdba`

- mot français : « faucon » (nom)
- sens proposé :
  - lemmes anglais : Falco, genus Falco
  - glose : a genus of Falconidae
  - hyperonyme : bird genus ; glose : a genus of birds

### 814. `2ef6fea8`

- mot français : « notation » (nom)
- sens proposé :
  - lemmes anglais : credit rating, credit
  - glose : an estimate, based on previous dealings, of a person's or an organization's ability to fulfill their financial commitments
  - hyperonyme : estimate, estimation, approximation, idea ; glose : an approximate calculation of quantity or degree or worth; "an estimate of what it would cost"; "a rough idea how long it would take"

### 815. `dd7095ad`

- mot français : « capteur » (nom)
- sens proposé :
  - lemmes anglais : detector, sensor, sensing element
  - glose : any device that receives a signal or stimulus (as heat or pressure or light or motion etc.) and responds to it in a distinctive manner
  - hyperonyme : device ; glose : an instrumentality invented for a particular purpose; "the device is small enough to wear on your wrist"; "a device intended to conserve water"

### 816. `4db6f3b6`

- mot français : « Anglais » (nom)
- sens proposé :
  - lemmes anglais : Englishwoman
  - glose : a woman who is a native or inhabitant of England
  - hyperonyme : English person ; glose : a native or inhabitant of England

### 817. `a4fd65c7`

- mot français : « Angle / angle » (nom)
- sens proposé :
  - lemmes anglais : slant, angle
  - glose : a biased way of looking at or presenting something
  - hyperonyme : point of view, viewpoint, stand, standpoint ; glose : a mental position from which things are viewed; "we should consider this problem from the viewpoint of the Russians"; "teaching history gave him a special point of view toward current events"

### 818. `1b108316`

- mot français : « plongée » (nom)
- sens proposé :
  - lemmes anglais : dip, plunge
  - glose : a brief swim in water
  - hyperonyme : swimming, swim ; glose : the act of swimming; "it was the swimming they enjoyed most": "they took a short swim in the pool"

### 819. `ebaedc41`

- mot français : « tenir » (verbe)
- sens proposé :
  - lemmes anglais : retain, continue, keep, keep on
  - glose : allow to remain in a place or position or maintain a property or feature; "We cannot continue several servants any longer"; "She retains a lawyer"; "The family's fortune waned and they could not keep their household staff"; "Our grant has run out and we cannot keep you on"; "We kept the work going as long as we could"; "She retained her composure"; "this garment retains its shape even after many washings"
  - hyperonyme : prolong, sustain, keep up ; glose : lengthen or extend in duration or space; "We sustained the diplomatic negotiations as long as possible"; "prolong the treatment of the patient"; "keep up the good work"

### 820. `97b54bab`

- mot français : « arrondi » (nom)
- sens proposé :
  - lemmes anglais : roundness, rotundity
  - glose : the fullness of a tone of voice; "there is a musky roundness to his wordiness"
  - hyperonyme : tone, tone of voice ; glose : the quality of a person's voice; "he began in a conversational tone"; "he spoke in a nervous tone of voice"

### 821. `5a32b7a6`

- mot français : « mouchard » (nom)
- sens proposé :
  - lemmes anglais : peephole, spyhole, eyehole
  - glose : a hole (in a door or an oven etc) through which you can peep
  - hyperonyme : hole ; glose : an opening deliberately made in or through something

### 822. `ff47f0d5`

- mot français : « flaque » (verbe)
- sens proposé :
  - lemmes anglais : puddle
  - glose : subject to puddling or form by puddling; "puddle iron"
  - hyperonyme : shape, form, work, mold, mould, forge ; glose : make something, usually for a specific function; "She molded the rice balls carefully"; "Form cylinders from the dough"; "shape a figure"; "Work the metal into a sword"

### 823. `92878975`

- mot français : « arriver » (verbe)
- sens proposé :
  - lemmes anglais : reach, hit, attain
  - glose : reach a point in time, or a certain state or level; "The thermometer hit 100 degrees"; "This car can reach a speed of 140 miles per hour"
  - hyperonyme : arrive, get, come ; glose : reach a destination; arrive by movement or progress; "She arrived home at 7 o'clock"; "She didn't get to Chicago until after midnight"

### 824. `517139cb`

- mot français : « infection » (nom)
- sens proposé :
  - lemmes anglais : contagion, infection
  - glose : the communication of an attitude or emotional state among a number of people; "a contagion of mirth"; "the infection of his enthusiasm for poetry"
  - hyperonyme : communication ; glose : something that is communicated by or to or between people or groups

### 825. `5d5a16de`

- mot français : « pyramide » (nom)
- sens proposé :
  - lemmes anglais : pyramid
  - glose : (stock market) a series of transactions in which the speculator increases his holdings by using the rising market value of those holdings as margin for further purchases
  - hyperonyme : speculation, venture ; glose : an investment that is very risky but could yield great profits; "he knew the stock was a speculation when he bought it"

### 826. `4663b585`

- mot français : « tendre » (verbe)
- sens proposé :
  - lemmes anglais : drive, get, aim
  - glose : move into a desired direction of discourse; "What are you driving at?"
  - hyperonyme : mean, intend ; glose : mean or intend to express or convey; "You never understand what I mean!"; "what do his words intend?"

### 827. `ab38fb8b`

- mot français : « paragraphe » (nom)
- sens proposé :
  - lemmes anglais : respect, regard
  - glose : (usually preceded by `in') a detail or point; "it differs in that respect"
  - hyperonyme : detail, item, point ; glose : an isolated fact that is considered separately from the whole; "several of the details are similar"; "a point of information"

### 828. `c2ff45f6`

- mot français : « monsieur » (nom)
- sens proposé :
  - lemmes anglais : maestro, master
  - glose : an artist of consummate skill; "a master of the violin"; "one of the old masters"
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 829. `16bc7fbd`

- mot français : « casse-pied » (nom)
- sens proposé :
  - lemmes anglais : gadfly
  - glose : any of various large flies that annoy livestock
  - hyperonyme : fly ; glose : two-winged insects characterized by active flight

### 830. `c11f134e`

- mot français : « solive » (nom)
- sens proposé :
  - lemmes anglais : beam, beam of light, light beam, ray, ray of light, shaft, shaft of light, irradiation
  - glose : a column of light (as from a beacon)
  - hyperonyme : light, visible light, visible radiation ; glose : (physics) electromagnetic radiation that can produce a visual sensation; "the light was filtered through a soft glass window"

### 831. `cf5d58d3`

- mot français : « geste » (nom)
- sens proposé :
  - lemmes anglais : deed, deed of conveyance, title
  - glose : a legal document signed and sealed and delivered to effect a transfer of property and to show the legal right to possess it; "he signed the deed"; "he kept the title to his car in the glove compartment"
  - hyperonyme : legal document, legal instrument, official document, instrument ; glose : (law) a document that states some contractual relationship or grants some right

### 832. `c6d367a0`

- mot français : « pur » (adjectif)
- sens proposé :
  - lemmes anglais : clean, clean-living
  - glose : morally pure; "led a clean life"
  - sens voisin (adjectif proche) : moral ; glose : concerned with principles of right and wrong or conforming to standards of behavior and character based on those principles; "moral sense"; "a moral scrutiny"; "a moral lesson"; "a moral quandary"; "moral convictions"; "a moral life"

### 833. `acb02418`

- mot français : « profusion » (nom)
- sens proposé :
  - lemmes anglais : excess, surplus, surplusage, nimiety
  - glose : a quantity much larger than is needed
  - hyperonyme : overabundance, overmuch, overmuchness, superabundance ; glose : a quantity that is more than what is appropriate; "four-year-olds have an overabundance of energy"; "we received an inundation of email"

### 834. `896b97bc`

- mot français : « tycoon » (nom)
- sens proposé :
  - lemmes anglais : baron, big businessman, business leader, king, magnate, mogul, power, top executive, tycoon
  - glose : a very wealthy or powerful businessman; "an oil baron"
  - hyperonyme : businessman, man of affairs ; glose : a person engaged in commercial or industrial business (especially an owner or executive)

### 835. `6c263e3d`

- mot français : « collaborateur » (nom)
- sens proposé :
  - lemmes anglais : collaborator, cooperator, partner, pardner
  - glose : an associate in an activity or endeavor or sphere of common interest; "the musician and the librettist were collaborators"; "sexual partners"
  - hyperonyme : associate ; glose : a person who joins with others in some activity or endeavor; "he had to consult his associate before continuing"

### 836. `5cc617ed`

- mot français : « wattage » (nom)
- sens proposé :
  - lemmes anglais : electrical power, electric power, wattage
  - glose : the product of voltage and current
  - hyperonyme : power ; glose : (physics) the rate of doing work; measured in watts (= joules/second)

### 837. `e32f65e9`

- mot français : « refuser » (verbe)
- sens proposé :
  - lemmes anglais : reject, spurn, freeze off, scorn, pooh-pooh, disdain, turn down
  - glose : reject with contempt; "She spurned his advances"
  - hyperonyme : refuse, decline ; glose : show unwillingness towards; "he declined to join the group on a hike"

### 838. `50fc801b`

- mot français : « enfant » (nom)
- sens proposé :
  - lemmes anglais : baby
  - glose : a very young mammal; "baby rabbits"
  - hyperonyme : young mammal ; glose : any immature mammal

### 839. `48c573e5`

- mot français : « épisode » (nom)
- sens proposé :
  - lemmes anglais : episode, installment, instalment
  - glose : a part of a broadcast serial
  - hyperonyme : broadcast, program, programme ; glose : a radio or television show; "did you see his program last night?"

### 840. `99cc9315`

- mot français : « involontaire » (adjectif)
- sens proposé :
  - lemmes anglais : unintended
  - glose : not deliberate
  - sens voisin (adjectif proche) : accidental, inadvertent ; glose : happening by chance or unexpectedly or unintentionally ; "with an inadvertent gesture she swept the vase off the table"; "accidental poisoning"; "an accidental shooting"

### 841. `6060dc60`

- mot français : « Rois mages » (nom)
- sens proposé :
  - lemmes anglais : Wise Men, Magi
  - glose : (New Testament) the sages who visited Jesus and Mary and Joseph shortly after Jesus was born; the Gospel According to Matthew says they were guided by a star and brought gifts of gold and frankincense and myrrh; because there were three gifts it is usually assumed that there were three of them
  - hyperonyme : (aucun)

### 842. `c2898f26`

- mot français : « trouver » (verbe)
- sens proposé :
  - lemmes anglais : situate, locate
  - glose : determine or indicate the place, site, or limits of, as if by an instrument or by a survey; "Our sense of sight enables us to locate objects in space"; "Locate the boundaries of the property"
  - hyperonyme : determine, find, find out, ascertain ; glose : establish after a calculation, investigation, experiment, survey, or study; "find the product of two numbers"; "The physicist who found the elusive particle won the Nobel Prize"

### 843. `c0fdd245`

- mot français : « préalable » (adjectif)
- sens proposé :
  - lemmes anglais : prerequisite
  - glose : required as a prior condition or course of study
  - sens voisin (adjectif proche) : obligatory ; glose : morally or legally constraining or binding; "attendance is obligatory"; "an obligatory contribution"

### 844. `d23c7aab`

- mot français : « provocateur » (nom)
- sens proposé :
  - lemmes anglais : agent provocateur, provocateur
  - glose : a secret agent who incites suspected persons to commit illegal acts
  - hyperonyme : secret agent, intelligence officer, intelligence agent, operative ; glose : a person secretly employed in espionage for a government

### 845. `52eb16d2`

- mot français : « nouvelle lune » (nom)
- sens proposé :
  - lemmes anglais : new moon, new phase of the moon
  - glose : the time at which the Moon appears as a narrow waxing crescent
  - hyperonyme : phase of the moon ; glose : a time when the Moon presents a particular recurring appearance

### 846. `c68f3273`

- mot français : « hémisphère est » (nom)
- sens proposé :
  - lemmes anglais : eastern hemisphere, orient
  - glose : the hemisphere that includes Eurasia and Africa and Australia
  - hyperonyme : hemisphere ; glose : half of the terrestrial globe

### 847. `5640e715`

- mot français : « mante religieuse » (nom)
- sens proposé :
  - lemmes anglais : praying mantis, praying mantid, Mantis religioso
  - glose : the common mantis
  - hyperonyme : mantis, mantid ; glose : predacious long-bodied large-eyed insect of warm regions; rests with forelimbs raised as in prayer

### 848. `f23063e9`

- mot français : « cantique » (nom)
- sens proposé :
  - lemmes anglais : Sung, Sung dynasty, Song, Song dynasty
  - glose : the imperial dynasty of China from 960 to 1279; noted for art and literature and philosophy
  - hyperonyme : dynasty ; glose : a sequence of powerful leaders in the same family

### 849. `1abd87ee`

- mot français : « effet » (nom)
- sens proposé :
  - lemmes anglais : impression, printing
  - glose : all the copies of a work printed at one time; "they ran off an initial printing of 2000 copies"
  - hyperonyme : publication ; glose : a copy of a printed work offered for distribution

### 850. `de1ec7e6`

- mot français : « localité » (nom)
- sens proposé :
  - lemmes anglais : residence, abode
  - glose : any address at which you dwell more than temporarily; "a person can have several residences"
  - hyperonyme : address ; glose : the place where a person or organization can be found or communicated with

### 851. `6766dcf1`

- mot français : « chercheuse » (nom)
- sens proposé :
  - lemmes anglais : seeker, searcher, quester
  - glose : someone making a search or inquiry; "they are seekers after truth"
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 852. `864c92b5`

- mot français : « exiger » (verbe)
- sens proposé :
  - lemmes anglais : necessitate, ask, postulate, need, require, take, involve, call for, demand
  - glose : require as useful, just, or proper; "It takes nerve to do what she did"; "success usually requires hard work"; "This job asks a lot of patience and skill"; "This position demands a lot of personal sacrifice"; "This dinner calls for a spectacular dessert"; "This intervention does not postulate a patient's consent"
  - hyperonyme : (aucun)

### 853. `a4738fcb`

- mot français : « affliction » (nom)
- sens proposé :
  - lemmes anglais : gloominess, lugubriousness, sadness
  - glose : the quality of excessive mournfulness and uncheerfulness
  - hyperonyme : uncheerfulness ; glose : not conducive to cheer or good spirits

### 854. `d4869bd4`

- mot français : « noir » (adjectif)
- sens proposé :
  - lemmes anglais : black, smutty
  - glose : soiled with dirt or soot; "with feet black from playing outdoors"; "his shirt was black within an hour"
  - sens voisin (adjectif proche) : dirty, soiled, unclean ; glose : soiled or likely to soil with dirt or grime; "dirty unswept sidewalks"; "a child in dirty overalls"; "dirty slums"; "piles of dirty dishes"; "put his dirty feet on the clean sheet"; "wore an unclean shirt"; "mining is a dirty job"; "Cinderella did the dirty work while her sisters preened themselves"

### 855. `f9215249`

- mot français : « comité d'entreprise » (nom)
- sens proposé :
  - lemmes anglais : works council
  - glose : (chiefly Brit) a council representing employer and employees of a plant or business to discuss working conditions etc; also: a committee representing the workers elected to negotiate with management about grievances and wages etc
  - hyperonyme : council ; glose : a body serving in an administrative capacity; "student council"

### 856. `c258956d`

- mot français : « ficelle » (nom)
- sens proposé :
  - lemmes anglais : Strand
  - glose : a street in west central London famous for its theaters and hotels
  - hyperonyme : (aucun)

### 857. `e2053def`

- mot français : « contrôler » (verbe)
- sens proposé :
  - lemmes anglais : check
  - glose : place into check; "He checked my kings"
  - hyperonyme : attack, aggress ; glose : take the initiative and go on the offensive; "The Serbs attacked the village at night"; "The visiting team started to attack"

### 858. `bab54f45`

- mot français : « bassine » (nom)
- sens proposé :
  - lemmes anglais : tub, vat
  - glose : a large open vessel for holding or storing liquids
  - hyperonyme : vessel ; glose : an object used as a container (especially for liquids)

### 859. `dc562dd2`

- mot français : « fissure » (nom)
- sens proposé :
  - lemmes anglais : fissure
  - glose : (anatomy) a long narrow slit or groove that divides an organ into lobes
  - hyperonyme : groove, vallecula ; glose : (anatomy) any furrow or channel on a bodily structure or part

### 860. `cd3e6aaf`

- mot français : « intimidation » (nom)
- sens proposé :
  - lemmes anglais : intimidation
  - glose : the feeling of discouragement in the face of someone's superior fame or wealth or status etc.
  - hyperonyme : discouragement, disheartenment, dismay ; glose : the feeling of despair in the face of obstacles

### 861. `adf2e12d`

- mot français : « cercle » (nom)
- sens proposé :
  - lemmes anglais : round
  - glose : an outburst of applause; "there was a round of applause"
  - hyperonyme : applause, hand clapping, clapping ; glose : a demonstration of approval by clapping the hands together

### 862. `38ea2f60`

- mot français : « défaillance » (nom)
- sens proposé :
  - lemmes anglais : faint, swoon, syncope, deliquium
  - glose : a spontaneous loss of consciousness caused by insufficient blood to the brain
  - hyperonyme : loss of consciousness ; glose : the occurrence of a loss of the ability to perceive and respond

### 863. `eaa3e9d8`

- mot français : « recueillir » (verbe)
- sens proposé :
  - lemmes anglais : prevail, hold, obtain
  - glose : be valid, applicable, or true; "This theory still holds"
  - hyperonyme : exist, be ; glose : have an existence, be extant; "Is there a God?"

### 864. `5aaf0b42`

- mot français : « menuisier » (nom)
- sens proposé :
  - lemmes anglais : cabinetmaker, furniture maker
  - glose : a woodworker who specializes in making furniture
  - hyperonyme : woodworker, woodsman, woodman ; glose : makes things out of wood

### 865. `7f23e739`

- mot français : « esthétique » (adjectif)
- sens proposé :
  - lemmes anglais : aesthetic, esthetic
  - glose : relating to or dealing with the subject of aesthetics; "aesthetic values"
  - hyperonyme : (aucun)

### 866. `dd7be1a6`

- mot français : « balançoire à bascule » (nom)
- sens proposé :
  - lemmes anglais : seesaw, teeter, teeter-totter, teetertotter, teeterboard, tilting board, dandle board
  - glose : a plaything consisting of a board balanced on a fulcrum; the board is ridden up and down by children at either end
  - hyperonyme : plaything, toy ; glose : an artifact designed to be played with

### 867. `1597dd69`

- mot français : « utilisation » (nom)
- sens proposé :
  - lemmes anglais : manipulation, use
  - glose : exerting shrewd or devious influence especially for one's own advantage; "his manipulation of his friends was scandalous"
  - hyperonyme : influence ; glose : causing something without any direct or apparent effort

### 868. `d981a305`

- mot français : « galerie » (nom)
- sens proposé :
  - lemmes anglais : hallway, hall
  - glose : an interior passage or corridor onto which rooms open; "the elevators were at the end of the hall"
  - hyperonyme : corridor ; glose : an enclosed passageway; rooms usually open onto it

### 869. `b7263fa9`

- mot français : « malsain » (adjectif)
- sens proposé :
  - lemmes anglais : ailing, indisposed, peaked, poorly, sickly, unwell, under the weather, seedy
  - glose : somewhat ill or prone to illness; "my poor ailing grandmother"; "feeling a bit indisposed today"; "you look a little peaked"; "feeling poorly"; "a sickly child"; "is unwell and can't come to work"
  - sens voisin (adjectif proche) : ill, sick ; glose : affected by an impairment of normal physical or mental function; "ill from the monotony of his suffering"

### 870. `ea3f733f`

- mot français : « automate » (nom)
- sens proposé :
  - lemmes anglais : automaton, zombi, zombie
  - glose : someone who acts or responds in a mechanical or apathetic way; "only an automaton wouldn't have noticed"
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 871. `4902974e`

- mot français : « désactiver » (verbe)
- sens proposé :
  - lemmes anglais : inactivate, deactivate
  - glose : make inactive; "they deactivated the file"
  - hyperonyme : change, alter, modify ; glose : cause to change; make different; cause a transformation; "The advent of the automobile may have altered the growth pattern of the city"; "The discussion has changed my thinking about the issue"

### 872. `1a71947a`

- mot français : « doric » (nom)
- sens proposé :
  - lemmes anglais : Doric, Doric dialect
  - glose : the dialect of Ancient Greek spoken in Doris
  - hyperonyme : Ancient Greek ; glose : the Greek language prior to the Roman Empire

### 873. `47fd64c1`

- mot français : « capitaine de vaisseau » (nom)
- sens proposé :
  - lemmes anglais : captain, skipper
  - glose : the naval officer in command of a military ship
  - hyperonyme : commissioned naval officer ; glose : a commissioned officer in the navy

### 874. `cbc1c0ae`

- mot français : « illustrateur » (nom)
- sens proposé :
  - lemmes anglais : illustrator
  - glose : an artist who makes illustrations (for books or magazines or advertisements etc.)
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 875. `26a8c25a`

- mot français : « vengeance » (nom)
- sens proposé :
  - lemmes anglais : vengeance, retribution, payback
  - glose : the act of taking revenge (harming someone in retaliation for something harmful that they have done) especially in the next life; "Vengeance is mine; I will repay, saith the Lord"--Romans 12:19; "For vengeance I would do nothing. This nation is too great to look for mere revenge"--James Garfield; "he swore vengeance on the man who betrayed him"; "the swiftness of divine retribution"
  - hyperonyme : retaliation, revenge ; glose : action taken in return for an injury or offense

### 876. `b322cb6e`

- mot français : « boléro » (nom)
- sens proposé :
  - lemmes anglais : bolero
  - glose : music written in the rhythm of the bolero dance
  - hyperonyme : dance music ; glose : music to dance to

### 877. `fa78b6c1`

- mot français : « cas » (nom)
- sens proposé :
  - lemmes anglais : case, pillowcase, slip, pillow slip
  - glose : bed linen consisting of a cover for a pillow; "the burglar carried his loot in a pillowcase"
  - hyperonyme : bed linen ; glose : linen or cotton articles for a bed (as sheets and pillowcases)

### 878. `f0dee294`

- mot français : « fléau » (nom)
- sens proposé :
  - lemmes anglais : blight
  - glose : a state or condition being blighted
  - hyperonyme : devastation, desolation ; glose : the state of being decayed or destroyed

### 879. `dd395e3e`

- mot français : « locating » (nom)
- sens proposé :
  - lemmes anglais : personal identification number, PIN, PIN number
  - glose : a number you choose and use to gain access to various accounts
  - hyperonyme : number, identification number ; glose : a numeral or string of numerals that is used for identification; "she refused to give them her Social Security number"

### 880. `53fd6dac`

- mot français : « découpe » (nom)
- sens proposé :
  - lemmes anglais : cut, cutting
  - glose : the division of a deck of cards before dealing; "he insisted that we give him the last cut before every deal"; "the cutting of the cards soon became a ritual"
  - hyperonyme : division ; glose : the act or process of dividing

### 881. `cefa78b7`

- mot français : « phoque » (nom)
- sens proposé :
  - lemmes anglais : seal
  - glose : a stamp affixed to a document (as to attest to its authenticity or to seal it); "the warrant bore the sheriff's seal"
  - hyperonyme : stamp, impression ; glose : a symbol that is the result of printing or engraving; "he put his stamp on the envelope"

### 882. `d1d99237`

- mot français : « gaule » (nom)
- sens proposé :
  - lemmes anglais : spar
  - glose : any of various nonmetallic minerals (calcite or feldspar) that are light in color and transparent or translucent and cleavable
  - hyperonyme : mineral ; glose : solid homogeneous inorganic substances occurring in nature having a definite chemical composition

### 883. `6e83c785`

- mot français : « antécédent » (nom)
- sens proposé :
  - lemmes anglais : antecedent, forerunner
  - glose : anything that precedes something similar in time; "phrenology was an antecedent of modern neuroscience"
  - hyperonyme : temporal relation ; glose : a relation involving time

### 884. `477e76e9`

- mot français : « judiciaire » (adjectif)
- sens proposé :
  - lemmes anglais : judicial
  - glose : belonging or appropriate to the office of a judge; "judicial robes"
  - hyperonyme : (aucun)

### 885. `9471ba38`

- mot français : « approfondir » (verbe)
- sens proposé :
  - lemmes anglais : detail
  - glose : provide details for
  - hyperonyme : elaborate, lucubrate, expatiate, exposit, enlarge, flesh out, expand, expound, dilate ; glose : add details, as to an account or idea; clarify the meaning of and discourse in a learned way, usually in writing; "She elaborated on the main ideas in her dissertation"

### 886. `688e9f00`

- mot français : « ascenseur » (nom)
- sens proposé :
  - lemmes anglais : aerodynamic lift, lift
  - glose : the component of the aerodynamic forces acting on an airfoil that opposes gravity
  - hyperonyme : aerodynamic force ; glose : forces acting on airfoils in motion relative to the air (or other gaseous fluids)

### 887. `d320083d`

- mot français : « épistolier » (nom)
- sens proposé :
  - lemmes anglais : correspondent, letter writer
  - glose : someone who communicates by means of letters
  - hyperonyme : communicator ; glose : a person who communicates with others

### 888. `9e9c0870`

- mot français : « solidité » (nom)
- sens proposé :
  - lemmes anglais : solidity, solidness
  - glose : the quality of being solid and reliable financially or factually or morally; "the solidity of the evidence worked in his favor"; "the solidness of her faith gave her enduring hope"
  - hyperonyme : dependability, dependableness, reliability, reliableness ; glose : the quality of being dependable or reliable

### 889. `1d1fd3f3`

- mot français : « périodique » (adjectif)
- sens proposé :
  - lemmes anglais : perennial, recurrent, repeated
  - glose : recurring again and again; "perennial efforts to stipulate the requirements"
  - sens voisin (adjectif proche) : continual ; glose : occurring without interruption; chiefly restricted to what recurs regularly or frequently in a prolonged and closely spaced series; "the continual banging of the shutters"

### 890. `eb428bf1`

- mot français : « secret » (adjectif)
- sens proposé :
  - lemmes anglais : secret
  - glose : communicated covertly; "their secret signal was a wink"; "secret messages"
  - sens voisin (adjectif proche) : covert ; glose : secret or hidden; not openly practiced or engaged in or shown or avowed; "covert actions by the CIA"; "covert funding for the rebels"

### 891. `0165241f`

- mot français : « premier » (adjectif)
- sens proposé :
  - lemmes anglais : first
  - glose : preceding all others in time or space or degree; "the first house on the right"; "the first day of spring"; "his first political race"; "her first baby"; "the first time"; "the first meetings of the new party"; "the first phase of his training"
  - sens voisin (adjectif proche) : archetypal, archetypical, prototypal, prototypic, prototypical ; glose : representing or constituting an original type after which other similar things are patterned; "archetypal patterns"; "she was the prototypal student activist"

### 892. `8460c1f1`

- mot français : « régiment » (nom)
- sens proposé :
  - lemmes anglais : infantry, foot
  - glose : an army unit consisting of soldiers who fight on foot; "there came ten thousand horsemen and as many fully-armed foot"
  - hyperonyme : army unit ; glose : a military unit that is part of an army

### 893. `b2bc46c6`

- mot français : « manche » (nom)
- sens proposé :
  - lemmes anglais : Set, Seth
  - glose : evil Egyptian god with the head of a beast that has high square ears and a long snout; brother and murderer of Osiris
  - hyperonyme : (aucun)

### 894. `7e125570`

- mot français : « crique » (nom)
- sens proposé :
  - lemmes anglais : intake, inlet
  - glose : an opening through which fluid is admitted to a tube or container
  - hyperonyme : opening ; glose : a vacant or unobstructed space that is man-made; "they left a small opening for the cat at the bottom of the door"

### 895. `8a355341`

- mot français : « piratage » (nom)
- sens proposé :
  - lemmes anglais : plagiarism, plagiarization, plagiarisation, piracy
  - glose : the act of plagiarizing; taking someone's words or ideas as if they were your own
  - hyperonyme : copyright infringement, infringement of copyright ; glose : a violation of the rights secured by a copyright

### 896. `d026bea0`

- mot français : « physicien physicienne » (nom)
- sens proposé :
  - lemmes anglais : physicist
  - glose : a scientist trained in physics
  - hyperonyme : scientist ; glose : a person with advanced knowledge of one or more sciences

### 897. `a2a9fc44`

- mot français : « teneur » (nom)
- sens proposé :
  - lemmes anglais : tenor
  - glose : an adult male with a tenor voice
  - hyperonyme : singer, vocalist, vocalizer, vocaliser ; glose : a person who sings

### 898. `8406dec6`

- mot français : « large » (adjectif)
- sens proposé :
  - lemmes anglais : bulky
  - glose : of large size for its weight
  - sens voisin (adjectif proche) : large, big ; glose : above average in size or number or quantity or magnitude or extent; "a large city"; "set out for the big city"; "a large sum"; "a big (or large) barn"; "a large family"; "big businesses"; "a big expenditure"; "a large number of newspapers"; "a big group of scientists"; "large areas of the world"

### 899. `d7098480`

- mot français : « Florence » (nom)
- sens proposé :
  - lemmes anglais : Florence
  - glose : a town in northeast South Carolina; transportation center
  - hyperonyme : (aucun)

### 900. `0e616f20`

- mot français : « Galilée / galilée » (nom)
- sens proposé :
  - lemmes anglais : Galilee
  - glose : an area of northern Israel; formerly the northern part of Palestine and the ancient kingdom of Israel; the scene of Jesus's ministry
  - hyperonyme : (aucun)

### 901. `a9bb856b`

- mot français : « bide » (nom)
- sens proposé :
  - lemmes anglais : belly
  - glose : the underpart of the body of certain vertebrates such as snakes or fish
  - hyperonyme : underpart ; glose : a part lying on the lower side or underneath an animal's body; "the warbler has a white throat and underparts"; "a woodland mouse with white underparts"

### 902. `37a57d37`

- mot français : « transmettre » (verbe)
- sens proposé :
  - lemmes anglais : hand
  - glose : guide or conduct or usher somewhere; "hand the elderly lady into the taxi"
  - hyperonyme : lead, take, direct, conduct, guide ; glose : take somebody somewhere; "We lead him to our chief"; "can you take me to the main entrance?"; "He conducted us to the palace"

### 903. `08badc6e`

- mot français : « curry » (nom)
- sens proposé :
  - lemmes anglais : curry
  - glose : (East Indian cookery) a pungent dish of vegetables or meats flavored with curry powder and usually eaten with rice
  - hyperonyme : dish ; glose : a particular item of prepared food; "she prepared a special dish for dinner"

### 904. `54b39b14`

- mot français : « Nomenclature / nomenclature » (nom)
- sens proposé :
  - lemmes anglais : terminology, nomenclature, language
  - glose : a system of words used to name things in a particular discipline; "legal terminology"; "biological nomenclature"; "the language of sociology"
  - hyperonyme : word ; glose : a unit of language that native speakers can identify; "words are the blocks from which sentences are made"; "he hardly said ten words all morning"

### 905. `ca433fd6`

- mot français : « astronome » (nom)
- sens proposé :
  - lemmes anglais : astronomer, uranologist, stargazer
  - glose : a physicist who studies astronomy
  - hyperonyme : physicist ; glose : a scientist trained in physics

### 906. `97033e3a`

- mot français : « kebap » (nom)
- sens proposé :
  - lemmes anglais : kabob, kebab, shish kebab
  - glose : cubes of meat marinated and cooked on a skewer usually with vegetables
  - hyperonyme : dish ; glose : a particular item of prepared food; "she prepared a special dish for dinner"

### 907. `ad84c19d`

- mot français : « merde » (nom)
- sens proposé :
  - lemmes anglais : drivel, garbage
  - glose : a worthless message
  - hyperonyme : message, content, subject matter, substance ; glose : what a communication that is about something is about

### 908. `e3746146`

- mot français : « rond » (nom)
- sens proposé :
  - lemmes anglais : round of golf, round
  - glose : the activity of playing 18 holes of golf; "a round of golf takes about 4 hours"
  - hyperonyme : golf, golf game ; glose : a game played on a large open course with 9 or 18 holes; the object is use as few strokes as possible in playing all the holes

### 909. `040607f0`

- mot français : « mousse » (nom)
- sens proposé :
  - lemmes anglais : Bryophyta, division Bryophyta
  - glose : a division of nonflowering plants characterized by rhizoids rather than true roots and having little or no organized vascular tissue and showing alternation of generations between gamete-bearing forms and spore-bearing forms; comprises true mosses (Bryopsida) and liverworts (Hepaticopsida) and hornworts (Anthoceropsida)
  - hyperonyme : division ; glose : (botany) taxonomic unit of plants corresponding to a phylum

### 910. `5a49a233`

- mot français : « verge » (nom)
- sens proposé :
  - lemmes anglais : birch, birch rod
  - glose : a switch consisting of a twig or a bundle of twigs from a birch tree; used to hit people as punishment; "my father never spared the birch"
  - hyperonyme : switch ; glose : a flexible implement used as an instrument of punishment

### 911. `5ea3eba6`

- mot français : « inachis io » (nom)
- sens proposé :
  - lemmes anglais : peacock, peacock butterfly, Inachis io
  - glose : European butterfly having reddish-brown wings each marked with a purple eyespot
  - hyperonyme : nymphalid, nymphalid butterfly, brush-footed butterfly, four-footed butterfly ; glose : medium to large butterflies found worldwide typically having brightly colored wings and much-reduced nonfunctional forelegs carried folded on the breast

### 912. `b19bf804`

- mot français : « gérance » (nom)
- sens proposé :
  - lemmes anglais : management, direction
  - glose : the act of managing something; "he was given overall management of the program"; "is the direction of the economy a function of government?"
  - hyperonyme : social control ; glose : control exerted (actively or passively) by group action

### 913. `1cd0519b`

- mot français : « consolation » (nom)
- sens proposé :
  - lemmes anglais : consolation, comfort, solace
  - glose : the act of consoling; giving relief in affliction; "his presence was a consolation to her"
  - hyperonyme : relief, succor, succour, ministration ; glose : assistance in time of difficulty; "the contributions provided some relief for the victims"

### 914. `f61eada5`

- mot français : « Sécurité juridique / sécurité juridique » (nom)
- sens proposé :
  - lemmes anglais : due process, due process of law
  - glose : (law) the administration of justice according to established rules and principles; based on the principle that a person cannot be deprived of life or liberty or property without appropriate legal procedures and safeguards
  - hyperonyme : group action ; glose : action taken by a group of people

### 915. `2e5c9806`

- mot français : « turcie » (nom)
- sens proposé :
  - lemmes anglais : levee
  - glose : a formal reception of visitors or guests (as at a royal court)
  - hyperonyme : reception ; glose : a formal party of people; as after a wedding
