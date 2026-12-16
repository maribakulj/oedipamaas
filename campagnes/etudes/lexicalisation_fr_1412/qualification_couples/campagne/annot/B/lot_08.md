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

### 802. `d5039148`

- mot français : « étain » (verbe)
- sens proposé :
  - lemmes anglais : tin
  - glose : plate with tin
  - hyperonyme : plate ; glose : coat with a layer of metal; "plate spoons with silver"

### 803. `c14648d3`

- mot français : « équivalent » (nom)
- sens proposé :
  - lemmes anglais : equivalent
  - glose : a person or thing equal to another in value or measure or force or effect or significance etc; "send two dollars or the equivalent in stamps"
  - hyperonyme : cognition, knowledge, noesis ; glose : the psychological result of perception and learning and reasoning

### 804. `45ff2d15`

- mot français : « enfermer » (verbe)
- sens proposé :
  - lemmes anglais : close in, draw in
  - glose : advance or converge on; "The police were closing in on him"
  - hyperonyme : advance, progress, pass on, move on, march on, go on ; glose : move forward, also in the metaphorical sense; "Time marches on"

### 805. `74b16fc9`

- mot français : « menora » (nom)
- sens proposé :
  - lemmes anglais : menorah
  - glose : (Judaism) a candelabrum with nine branches; used during the Hanukkah festival
  - hyperonyme : candelabrum, candelabra ; glose : branched candlestick; ornamental; has several lights

### 806. `c14fdc6b`

- mot français : « aigre » (adjectif)
- sens proposé :
  - lemmes anglais : acrimonious, bitter
  - glose : marked by strong resentment or cynicism; "an acrimonious dispute"; "bitter about the divorce"
  - sens voisin (adjectif proche) : resentful ; glose : full of or marked by resentment or indignant ill will; "resentful at the way he was treated"; "a sullen resentful attitude"

### 807. `14d5f5cc`

- mot français : « caraïbe » (nom)
- sens proposé :
  - lemmes anglais : Caribbean, Caribbean Sea
  - glose : an arm of the Atlantic Ocean between North and South America; the origin of the Gulf stream
  - hyperonyme : (aucun)

### 808. `d23c7aab`

- mot français : « provocateur » (nom)
- sens proposé :
  - lemmes anglais : agent provocateur, provocateur
  - glose : a secret agent who incites suspected persons to commit illegal acts
  - hyperonyme : secret agent, intelligence officer, intelligence agent, operative ; glose : a person secretly employed in espionage for a government

### 809. `bb68a38d`

- mot français : « aérostat » (nom)
- sens proposé :
  - lemmes anglais : lighter-than-air craft
  - glose : aircraft supported by its own buoyancy
  - hyperonyme : aircraft ; glose : a vehicle that can fly

### 810. `762b97dc`

- mot français : « heures supplémentaires » (nom)
- sens proposé :
  - lemmes anglais : overtime, extra time
  - glose : playing time beyond regulation, to break a tie
  - hyperonyme : time period, period of time, period ; glose : an amount of time; "a time period of 30 years"; "hastened the period of time of his recovery"; "Picasso's blue period"

### 811. `64626fdd`

- mot français : « désert » (adjectif)
- sens proposé :
  - lemmes anglais : godforsaken, waste, wild
  - glose : located in a dismal or remote area; desolate; "a desert island"; "a godforsaken wilderness crossroads"; "a wild stretch of land"; "waste places"
  - sens voisin (adjectif proche) : inhospitable ; glose : unfavorable to life or growth; "the barren inhospitable desert"; "inhospitable mountain areas"

### 812. `1d4c5ea0`

- mot français : « heel » (nom)
- sens proposé :
  - lemmes anglais : heel
  - glose : the bottom of a shoe or boot; the back part of a shoe or boot that touches the ground and provides elevation
  - hyperonyme : bottom, underside, undersurface ; glose : the lower side of anything

### 813. `dbcf535c`

- mot français : « tare » (nom)
- sens proposé :
  - lemmes anglais : flaw
  - glose : defect or weakness in a person's character; "he had his flaws, but he was great nonetheless"
  - hyperonyme : failing, weakness ; glose : a flaw or weak point; "he was quick to point out his wife's failings"

### 814. `c0fdd245`

- mot français : « préalable » (adjectif)
- sens proposé :
  - lemmes anglais : prerequisite
  - glose : required as a prior condition or course of study
  - sens voisin (adjectif proche) : obligatory ; glose : morally or legally constraining or binding; "attendance is obligatory"; "an obligatory contribution"

### 815. `6287be48`

- mot français : « Nord-Est / nord-est » (nom)
- sens proposé :
  - lemmes anglais : northeast, nor'-east, northeastward, NE
  - glose : the compass point midway between north and east; at 45 degrees
  - hyperonyme : compass point, point ; glose : any of 32 horizontal directions indicated on the card of a compass; "he checked the point on his compass"

### 816. `b8f77008`

- mot français : « support » (nom)
- sens proposé :
  - lemmes anglais : basis, base, foundation, fundament, groundwork, cornerstone
  - glose : the fundamental assumptions from which something is begun or developed or calculated or explained; "the whole argument rested on a basis of conjecture"
  - hyperonyme : assumption, supposition, supposal ; glose : a hypothesis that is taken for granted; "any society is built upon certain assumptions"

### 817. `1744cc05`

- mot français : « parcelle » (nom)
- sens proposé :
  - lemmes anglais : lot
  - glose : a parcel of land having fixed boundaries; "he bought a lot on the lake"
  - hyperonyme : tract, piece of land, piece of ground, parcel of land, parcel ; glose : an extended area of land

### 818. `a8443d9c`

- mot français : « actif » (adjectif)
- sens proposé :
  - lemmes anglais : chirpy
  - glose : (birds or insects) characterized by or tending to chirp
  - hyperonyme : (aucun)

### 819. `e40230b7`

- mot français : « Lycie » (nom)
- sens proposé :
  - lemmes anglais : Lycia
  - glose : an ancient region on the coast of southwest Asia Minor
  - hyperonyme : (aucun)

### 820. `528ffa7a`

- mot français : « surréaliste » (nom)
- sens proposé :
  - lemmes anglais : surrealist
  - glose : an artist who is a member of the movement called surrealism
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 821. `2376eacc`

- mot français : « tubercule » (nom)
- sens proposé :
  - lemmes anglais : tubercle
  - glose : a swelling that is the characteristic lesion of tuberculosis
  - hyperonyme : lesion ; glose : any localized abnormal structural change in a bodily part

### 822. `8a355341`

- mot français : « piratage » (nom)
- sens proposé :
  - lemmes anglais : plagiarism, plagiarization, plagiarisation, piracy
  - glose : the act of plagiarizing; taking someone's words or ideas as if they were your own
  - hyperonyme : copyright infringement, infringement of copyright ; glose : a violation of the rights secured by a copyright

### 823. `0645e0c1`

- mot français : « cri » (nom)
- sens proposé :
  - lemmes anglais : belly laugh, sidesplitter, howler, thigh-slapper, scream, wow, riot
  - glose : a joke that seems extremely funny
  - hyperonyme : joke, gag, laugh, jest, jape ; glose : a humorous anecdote or remark intended to provoke laughter; "he told a very funny joke"; "he knows a million gags"; "thanks for the laugh"; "he laughed unpleasantly at his own jest"; "even a schoolboy's jape is supposed to have some ascertainable point"

### 824. `8b33397f`

- mot français : « houblon » (nom)
- sens proposé :
  - lemmes anglais : hop, hops
  - glose : twining perennials having cordate leaves and flowers arranged in conelike spikes; the dried flowers of this plant are used in brewing to add the characteristic bitter taste to beer
  - hyperonyme : vine ; glose : a plant with a weak stem that derives support from climbing, twining, or creeping along a surface

### 825. `88ddca23`

- mot français : « barrot » (nom)
- sens proposé :
  - lemmes anglais : beam
  - glose : long thick piece of wood or metal or concrete, etc., used in construction
  - hyperonyme : piece ; glose : a separate part of a whole; "an important piece of the evidence"
  - hyperonyme : structural member ; glose : support that is a constituent part of any structure or building

### 826. `3b0db156`

- mot français : « T » (nom)
- sens proposé :
  - lemmes anglais : metric ton, MT, tonne, t
  - glose : a unit of weight equivalent to 1000 kilograms
  - hyperonyme : metric weight unit, weight unit ; glose : a decimal unit of weight based on the gram

### 827. `96542f35`

- mot français : « Épiphanie / épiphanie » (nom)
- sens proposé :
  - lemmes anglais : epiphany
  - glose : a divine manifestation
  - hyperonyme : manifestation ; glose : a clear appearance; "a manifestation of great emotion"

### 828. `650217a2`

- mot français : « arête » (nom)
- sens proposé :
  - lemmes anglais : bridge
  - glose : the hard ridge that forms the upper part of the nose; "her glasses left marks on the bridge of her nose"
  - hyperonyme : structure, anatomical structure, complex body part, bodily structure, body structure ; glose : a particular complex anatomical part of a living thing; "he has good bone structure"

### 829. `0c34fc7b`

- mot français : « tapage » (nom)
- sens proposé :
  - lemmes anglais : tumult, tumultuousness, uproar, garboil
  - glose : a state of commotion and noise and confusion
  - hyperonyme : disturbance, disruption, commotion, flutter, hurly burly, to-do, hoo-ha, hoo-hah, kerfuffle ; glose : a disorderly outburst or tumult; "they were amazed by the furious disturbance they had caused"

### 830. `61be33a4`

- mot français : « contretemps » (nom)
- sens proposé :
  - lemmes anglais : contretemps
  - glose : an awkward clash; "he tried to smooth over his contretemps with the policeman"
  - hyperonyme : brush, clash, encounter, skirmish ; glose : a minor short-term fight

### 831. `31a78f79`

- mot français : « débrouiller » (verbe)
- sens proposé :
  - lemmes anglais : unravel, unknot, unscramble, untangle, unpick
  - glose : become or cause to become undone by separating the fibers or threads of; "unravel the thread"
  - hyperonyme : undo ; glose : cancel, annul, or reverse an action or its effect; "I wish I could undo my actions"

### 832. `7aa63c36`

- mot français : « combinaison » (nom)
- sens proposé :
  - lemmes anglais : petticoat, half-slip, underskirt
  - glose : undergarment worn under a skirt
  - hyperonyme : undergarment, unmentionable ; glose : a garment worn under other garments

### 833. `fb2aa3b5`

- mot français : « unité » (nom)
- sens proposé :
  - lemmes anglais : unit, social unit
  - glose : an organization regarded as part of a larger social group; "the coach said the offensive unit did a good job"; "after the battle the soldier had trouble rejoining his unit"
  - hyperonyme : organization, organisation ; glose : a group of people who work together

### 834. `ba46a378`

- mot français : « enculé » (nom)
- sens proposé :
  - lemmes anglais : sodomite, sodomist, sod, bugger
  - glose : someone who engages in anal copulation (especially a male who engages in anal copulation with another male)
  - hyperonyme : pervert, deviant, deviate, degenerate ; glose : a person whose behavior deviates from what is acceptable especially in sexual behavior

### 835. `ac026020`

- mot français : « large » (adjectif)
- sens proposé :
  - lemmes anglais : abundant
  - glose : present in great quantity; "an abundant supply of water"
  - sens voisin (adjectif proche) : abounding, galore ; glose : existing in abundance; "abounding confidence"; "whiskey galore"

### 836. `a9bb856b`

- mot français : « bide » (nom)
- sens proposé :
  - lemmes anglais : belly
  - glose : the underpart of the body of certain vertebrates such as snakes or fish
  - hyperonyme : underpart ; glose : a part lying on the lower side or underneath an animal's body; "the warbler has a white throat and underparts"; "a woodland mouse with white underparts"

### 837. `81dd2118`

- mot français : « sceau » (nom)
- sens proposé :
  - lemmes anglais : seal
  - glose : any of numerous marine mammals that come on shore to breed; chiefly of cold regions
  - hyperonyme : pinniped mammal, pinniped, pinnatiped ; glose : aquatic carnivorous mammal having a streamlined body specialized for swimming with limbs modified as flippers

### 838. `cbc1b3cb`

- mot français : « Géant / géant » (nom)
- sens proposé :
  - lemmes anglais : giant, goliath, behemoth, monster, colossus
  - glose : someone or something that is abnormally large and powerful
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 839. `512151ab`

- mot français : « affolement » (nom)
- sens proposé :
  - lemmes anglais : folly, foolishness, craziness, madness
  - glose : the quality of being rash and foolish; "trying to drive through a blizzard is the height of folly"; "adjusting to an insane society is total foolishness"
  - hyperonyme : stupidity ; glose : a poor ability to understand or to profit from experience

### 840. `d682b05e`

- mot français : « transmission » (nom)
- sens proposé :
  - lemmes anglais : transmission
  - glose : communication by means of transmitted signals
  - hyperonyme : communication, communicating ; glose : the activity of communicating; the activity of conveying information; "they could not act without official communication from Moscow"

### 841. `f7e26d60`

- mot français : « château » (nom)
- sens proposé :
  - lemmes anglais : castle, castling
  - glose : interchanging the positions of the king and a rook
  - hyperonyme : chess move ; glose : the act of moving a chess piece

### 842. `6c4b44c3`

- mot français : « statut » (nom)
- sens proposé :
  - lemmes anglais : article, clause
  - glose : a separate section of a legal document (as a statute or contract or will)
  - hyperonyme : section, subdivision ; glose : a self-contained part of a larger composition (written or musical); "he always turns first to the business section"; "the history of this work is discussed in the next section"

### 843. `cdc45659`

- mot français : « robert » (nom)
- sens proposé :
  - lemmes anglais : titmouse, tit
  - glose : small insectivorous birds
  - hyperonyme : oscine, oscine bird ; glose : passerine bird having specialized vocal apparatus

### 844. `c5b3c44f`

- mot français : « inhiber » (verbe)
- sens proposé :
  - lemmes anglais : suppress, stamp down, inhibit, subdue, conquer, curb
  - glose : to put down by force or authority; "suppress a nascent uprising"; "stamp down on littering"; "conquer one's desires"
  - hyperonyme : control, hold in, hold, contain, check, curb, moderate ; glose : lessen the intensity of; temper; hold in restraint; hold or keep within limits; "moderate your alcohol intake"; "hold your tongue"; "hold your temper"; "control your anger"

### 845. `cbc1c0ae`

- mot français : « illustrateur » (nom)
- sens proposé :
  - lemmes anglais : illustrator
  - glose : an artist who makes illustrations (for books or magazines or advertisements etc.)
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 846. `4eb9b70c`

- mot français : « rouge » (nom)
- sens proposé :
  - lemmes anglais : Red, Red River
  - glose : a tributary of the Mississippi River that flows eastward from Texas along the southern boundary of Oklahoma and through Louisiana
  - hyperonyme : (aucun)

### 847. `bec56cde`

- mot français : « déductible » (nom)
- sens proposé :
  - lemmes anglais : deductible
  - glose : (taxes) an amount that can be deducted (especially for the purposes of calculating income tax)
  - hyperonyme : sum, sum of money, amount, amount of money ; glose : a quantity of money; "he borrowed a large sum"; "the amount he had in cash was insufficient"

### 848. `7f23e739`

- mot français : « esthétique » (adjectif)
- sens proposé :
  - lemmes anglais : aesthetic, esthetic
  - glose : relating to or dealing with the subject of aesthetics; "aesthetic values"
  - hyperonyme : (aucun)

### 849. `801aa589`

- mot français : « aurige » (nom)
- sens proposé :
  - lemmes anglais : Auriga, Charioteer
  - glose : a conspicuous constellation in the northern hemisphere; between Great Bear and Orion at edge of Milky Way
  - hyperonyme : (aucun)

### 850. `c39f350f`

- mot français : « instauration » (nom)
- sens proposé :
  - lemmes anglais : initiation, founding, foundation, institution, origination, creation, innovation, introduction, instauration
  - glose : the act of starting something for the first time; introducing something new; "she looked forward to her initiation as an adult"; "the foundation of a new scientific society"
  - hyperonyme : beginning, start, commencement ; glose : the act of starting something; "he was responsible for the beginning of negotiations"

### 851. `ee3f4c48`

- mot français : « tricherie » (nom)
- sens proposé :
  - lemmes anglais : deception, deceit, dissembling, dissimulation
  - glose : the act of deceiving
  - hyperonyme : falsification, misrepresentation ; glose : a willful perversion of facts

### 852. `2f9bebaf`

- mot français : « méthode » (nom)
- sens proposé :
  - lemmes anglais : proficiency, technique
  - glose : skillfulness in the command of fundamentals deriving from practice and familiarity; "practice greatly improves proficiency"
  - hyperonyme : skillfulness ; glose : the state of being cognitively skillful

### 853. `c2898f26`

- mot français : « trouver » (verbe)
- sens proposé :
  - lemmes anglais : situate, locate
  - glose : determine or indicate the place, site, or limits of, as if by an instrument or by a survey; "Our sense of sight enables us to locate objects in space"; "Locate the boundaries of the property"
  - hyperonyme : determine, find, find out, ascertain ; glose : establish after a calculation, investigation, experiment, survey, or study; "find the product of two numbers"; "The physicist who found the elusive particle won the Nobel Prize"

### 854. `6be1c866`

- mot français : « ordre » (nom)
- sens proposé :
  - lemmes anglais : Holy Order, Order
  - glose : (usually plural) the status or rank or office of a Christian clergyman in an ecclesiastical hierarchy; "theologians still disagree over whether `bishop' should or should not be a separate Order"
  - hyperonyme : status, position ; glose : the relative position or standing of things or especially persons in a society; "he had the status of a minor"; "the novel attained the status of a classic"; "atheists do not enjoy a favorable position in American life"

### 855. `3343eb8d`

- mot français : « abord » (nom)
- sens proposé :
  - lemmes anglais : connection, connexion
  - glose : shifting from one form of transportation to another; "the plane was late and he missed his connection in Atlanta"
  - hyperonyme : transportation, transport, transfer, transferral, conveyance ; glose : the act of moving something from one location to another

### 856. `7d22a8fa`

- mot français : « dinghy » (nom)
- sens proposé :
  - lemmes anglais : dinghy, dory, rowboat
  - glose : a small boat of shallow draft with cross thwarts for seats and rowlocks for oars with which it is propelled
  - hyperonyme : small boat ; glose : a boat that is small

### 857. `8829a0a1`

- mot français : « impératoire » (nom)
- sens proposé :
  - lemmes anglais : astrantia, masterwort
  - glose : any plant of the genus Astrantia
  - hyperonyme : herb, herbaceous plant ; glose : a plant lacking a permanent woody stem; many are flowering garden plants or potherbs; some having medicinal properties; some are pests

### 858. `e4d22f13`

- mot français : « noir » (adjectif)
- sens proposé :
  - lemmes anglais : black
  - glose : (of coffee) without cream or sugar
  - sens voisin (adjectif proche) : undiluted ; glose : not diluted; "undiluted milk"; "an undiluted racial strain"

### 859. `5a32b7a6`

- mot français : « mouchard » (nom)
- sens proposé :
  - lemmes anglais : peephole, spyhole, eyehole
  - glose : a hole (in a door or an oven etc) through which you can peep
  - hyperonyme : hole ; glose : an opening deliberately made in or through something

### 860. `be3eeacd`

- mot français : « verre » (nom)
- sens proposé :
  - lemmes anglais : field glass, glass, spyglass
  - glose : a small refracting telescope
  - hyperonyme : refracting telescope ; glose : optical telescope that has a large convex lens that produces an image that is viewed through the eyepiece

### 861. `f4cbab55`

- mot français : « crochet » (nom)
- sens proposé :
  - lemmes anglais : hook
  - glose : a curved or bent implement for suspending or pulling something
  - hyperonyme : implement ; glose : instrumentation (a piece of equipment or tool) used to effect an end

### 862. `d0409b54`

- mot français : « logiciel » (nom)
- sens proposé :
  - lemmes anglais : software, software program, computer software, software system, software package, package
  - glose : (computer science) written programs or procedures or rules and associated documentation pertaining to the operation of a computer system and that are stored in read/write memory; "the market for software is expected to expand"
  - hyperonyme : code, computer code ; glose : (computer science) the symbolic arrangement of data or instructions in a computer program or the set of such instructions

### 863. `513e3aac`

- mot français : « désir » (nom)
- sens proposé :
  - lemmes anglais : need, want
  - glose : anything that is necessary but lacking; "he had sufficient means to meet his simple needs"; "I tried to supply his wants"
  - hyperonyme : necessity, essential, requirement, requisite, necessary ; glose : anything indispensable; "food and shelter are necessities of life"; "the essentials of the good life"; "allow farmers to buy their requirements under favorable conditions"; "a place where the requisites of water fuel and fodder can be obtained"

### 864. `e978ac73`

- mot français : « générosité » (nom)
- sens proposé :
  - lemmes anglais : generosity, generousness
  - glose : the trait of being willing to give your money or time
  - hyperonyme : kindness ; glose : the quality of being warmhearted and considerate and humane and sympathetic

### 865. `97033e3a`

- mot français : « kebap » (nom)
- sens proposé :
  - lemmes anglais : kabob, kebab, shish kebab
  - glose : cubes of meat marinated and cooked on a skewer usually with vegetables
  - hyperonyme : dish ; glose : a particular item of prepared food; "she prepared a special dish for dinner"

### 866. `101c9249`

- mot français : « henry » (nom)
- sens proposé :
  - lemmes anglais : henry, H
  - glose : a unit of inductance in which an induced electromotive force of one volt is produced when the current is varied at the rate of one ampere per second
  - hyperonyme : inductance unit ; glose : a measure of the property of an electric circuit by which an electromotive force is induced in it

### 867. `a30ee2b3`

- mot français : « juxtaposition » (nom)
- sens proposé :
  - lemmes anglais : juxtaposition
  - glose : a side-by-side position
  - hyperonyme : position, place ; glose : the particular portion of space occupied by something; "he put the lamp back in its place"

### 868. `c231412f`

- mot français : « arche » (nom)
- sens proposé :
  - lemmes anglais : Ark, Ark of the Covenant
  - glose : (Judaism) sacred chest where the ancient Hebrews kept the two tablets containing the Ten Commandments
  - hyperonyme : (aucun)

### 869. `b5d3f9d6`

- mot français : « nuage » (nom)
- sens proposé :
  - lemmes anglais : cloud
  - glose : a visible mass of water or ice particles suspended at a considerable altitude
  - hyperonyme : atmospheric phenomenon ; glose : a physical phenomenon associated with the atmosphere

### 870. `6fcf4cc0`

- mot français : « tépide » (adjectif)
- sens proposé :
  - lemmes anglais : lukewarm, tepid
  - glose : moderately warm; "he hates lukewarm coffee"; "tepid bath water"
  - sens voisin (adjectif proche) : warm ; glose : having or producing a comfortable and agreeable degree of heat or imparting or maintaining heat; "a warm body"; "a warm room"; "a warm climate"; "a warm coat"

### 871. `7ccc7e50`

- mot français : « plat » (nom)
- sens proposé :
  - lemmes anglais : phonograph record, phonograph recording, record, disk, disc, platter
  - glose : sound recording consisting of a disk with a continuous groove; used to reproduce music by rotating while a phonograph needle tracks in the groove
  - hyperonyme : sound recording, audio recording, audio ; glose : a recording of acoustic signals

### 872. `af345222`

- mot français : « continuation » (nom)
- sens proposé :
  - lemmes anglais : continuance, continuation
  - glose : the act of continuing an activity without interruption
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 873. `65d3ba73`

- mot français : « estime » (nom)
- sens proposé :
  - lemmes anglais : standing
  - glose : the act of assuming or maintaining an erect upright position
  - hyperonyme : motion, movement, move, motility ; glose : a change of position that does not entail a change of location; "the reflex motion of his eyebrows revealed his surprise"; "movement is a sign of life"; "an impatient move of his hand"; "gastrointestinal motility"

### 874. `ab697558`

- mot français : « enquête » (nom)
- sens proposé :
  - lemmes anglais : question, inquiry, enquiry, query, interrogation
  - glose : an instance of questioning; "there was a question about my training"; "we made inquiries of all those who were present"
  - hyperonyme : questioning, inquiring ; glose : a request for information

### 875. `7f14b1dc`

- mot français : « endroit » (nom)
- sens proposé :
  - lemmes anglais : airfield, landing field, flying field, field
  - glose : a place where planes take off and land
  - hyperonyme : facility, installation ; glose : a building or place that provides a particular service or is used for a particular industry; "the assembly plant is an enormous facility"

### 876. `ec254e50`

- mot français : « embarras » (nom)
- sens proposé :
  - lemmes anglais : overplus, plethora, superfluity, embarrassment
  - glose : extreme excess; "an embarrassment of riches"
  - hyperonyme : excess, excessiveness, inordinateness ; glose : immoderation as a consequence of going beyond sufficient or permitted limits

### 877. `879325cf`

- mot français : « apothicaire » (nom)
- sens proposé :
  - lemmes anglais : chemist
  - glose : a scientist who specializes in chemistry
  - hyperonyme : scientist ; glose : a person with advanced knowledge of one or more sciences

### 878. `2c451a2f`

- mot français : « député » (nom)
- sens proposé :
  - lemmes anglais : congressman, congresswoman, representative
  - glose : a member of the United States House of Representatives
  - hyperonyme : legislator ; glose : someone who makes or enacts laws

### 879. `71f460e7`

- mot français : « salle » (nom)
- sens proposé :
  - lemmes anglais : Hall, Charles Martin Hall
  - glose : United States chemist who developed an economical method of producing aluminum from bauxite (1863-1914)
  - hyperonyme : (aucun)

### 880. `f3cf70ea`

- mot français : « salle » (nom)
- sens proposé :
  - lemmes anglais : Hall, Radclyffe Hall, Marguerite Radclyffe Hall
  - glose : English writer whose novel about a lesbian relationship was banned in Britain for many years (1883-1943)
  - hyperonyme : (aucun)

### 881. `b325ee51`

- mot français : « être d'accord » (verbe)
- sens proposé :
  - lemmes anglais : agree
  - glose : be agreeable or suitable; "White wine doesn't agree with me"
  - hyperonyme : suit ; glose : be agreeable or acceptable; "This time suits me"

### 882. `e6ac7a16`

- mot français : « eubacterium » (nom)
- sens proposé :
  - lemmes anglais : eubacteria, eubacterium, true bacteria
  - glose : a large group of bacteria having rigid cell walls; motile types have flagella
  - hyperonyme : moneran, moneron ; glose : organisms that typically reproduce by asexual budding or fission and whose nutritional mode is absorption or photosynthesis or chemosynthesis
  - hyperonyme : bacteria, bacterium ; glose : (microbiology) single-celled or noncellular spherical or spiral or rod-shaped organisms lacking chlorophyll that reproduce by fission; important as pathogens and for biochemical properties; taxonomy is difficult; often considered to be plants

### 883. `47fd64c1`

- mot français : « capitaine de vaisseau » (nom)
- sens proposé :
  - lemmes anglais : captain, skipper
  - glose : the naval officer in command of a military ship
  - hyperonyme : commissioned naval officer ; glose : a commissioned officer in the navy

### 884. `dd2d0225`

- mot français : « poil pubien » (nom)
- sens proposé :
  - lemmes anglais : pubes, pubic region, loins
  - glose : the lower part of the abdomen just above the external genital organs
  - hyperonyme : area, region ; glose : a part of an animal that has a special function or is supplied by a given artery or nerve; "in the abdominal region"

### 885. `5b38504b`

- mot français : « devenir » (verbe)
- sens proposé :
  - lemmes anglais : bring, get, convey, fetch
  - glose : go or come after and bring or take back; "Get me those books over there, please"; "Could you bring the wine?"; "The dog fetched the hat"
  - hyperonyme : transmit, transfer, transport, channel, channelize, channelise ; glose : send from one person or place to another; "transmit a message"

### 886. `98ac2993`

- mot français : « passer » (verbe)
- sens proposé :
  - lemmes anglais : cycle
  - glose : recur in repeating sequences
  - hyperonyme : recur, repeat ; glose : happen or occur again; "This is a recurring story"

### 887. `249e21a4`

- mot français : « assertion » (nom)
- sens proposé :
  - lemmes anglais : assertion, averment, asseveration
  - glose : a declaration that is made emphatically (as if no supporting evidence were necessary)
  - hyperonyme : declaration ; glose : a statement that is emphatic and explicit (spoken or written)

### 888. `46917fec`

- mot français : « réseau » (nom)
- sens proposé :
  - lemmes anglais : system
  - glose : a procedure or process for obtaining an objective; "they had to devise a system that did not depend on cooperation"
  - hyperonyme : plan of action ; glose : a plan for actively doing something

### 889. `9ac916e6`

- mot français : « moonshine » (nom)
- sens proposé :
  - lemmes anglais : moonlight, moonshine, Moon
  - glose : the light of the Moon; "moonlight is the smuggler's enemy"; "the Moon was bright enough to read by"
  - hyperonyme : light, visible light, visible radiation ; glose : (physics) electromagnetic radiation that can produce a visual sensation; "the light was filtered through a soft glass window"

### 890. `ec16a255`

- mot français : « exceptionnel » (adjectif)
- sens proposé :
  - lemmes anglais : exceptional
  - glose : deviating widely from a norm of physical or mental ability; used especially of children below normal in intelligence; "special educational provisions for exceptional children"
  - sens voisin (adjectif proche) : abnormal ; glose : departing from the normal in e.g. intelligence and development; "they were heartbroken when they learned their child was abnormal"; "an abnormal personality"

### 891. `713b0a44`

- mot français : « mèche » (nom)
- sens proposé :
  - lemmes anglais : ploy, gambit, stratagem
  - glose : a maneuver in a game or conversation
  - hyperonyme : maneuver, manoeuvre, tactical maneuver, tactical manoeuvre ; glose : a move made to gain a tactical end

### 892. `914c1e1c`

- mot français : « importance » (nom)
- sens proposé :
  - lemmes anglais : importance, grandness
  - glose : a prominent status; "a person of importance"
  - hyperonyme : standing ; glose : social or financial or professional status or reputation; "of equal standing"; "a member in good standing"

### 893. `a637857c`

- mot français : « dehors » (adjectif)
- sens proposé :
  - lemmes anglais : external, extraneous, outside
  - glose : coming from the outside; "extraneous light in the camera spoiled the photograph"; "relying upon an extraneous income"; "disdaining outside pressure groups"
  - sens voisin (adjectif proche) : extrinsic ; glose : not forming an essential part of a thing or arising or originating from the outside; "extrinsic evidence"; "an extrinsic feature of the new building"; "that style is something extrinsic to the subject"; "looking for extrinsic aid"

### 894. `c4963a02`

- mot français : « museau » (nom)
- sens proposé :
  - lemmes anglais : beak, honker, hooter, nozzle, snoot, snout, schnozzle, schnoz
  - glose : informal terms for the nose
  - hyperonyme : nose, olfactory organ ; glose : the organ of smell and entrance to the respiratory tract; the prominent part of the face of man or other mammals; "he has a cold in the nose"

### 895. `9212a3d6`

- mot français : « roche » (nom)
- sens proposé :
  - lemmes anglais : Rock, John Rock
  - glose : United States gynecologist and devout Catholic who conducted the first clinical trials of the oral contraceptive pill (1890-1984)
  - hyperonyme : (aucun)

### 896. `3bada0f9`

- mot français : « colle » (nom)
- sens proposé :
  - lemmes anglais : paste, library paste
  - glose : an adhesive made from water and flour or starch; used on paper and paperboard
  - hyperonyme : adhesive material, adhesive agent, adhesive ; glose : a substance that unites or bonds surfaces together

### 897. `5e804374`

- mot français : « intérêt » (nom)
- sens proposé :
  - lemmes anglais : stake
  - glose : instrument of execution consisting of a vertical post that a victim is tied to for burning
  - hyperonyme : instrument of execution ; glose : an instrument designed and used to take the life of a condemned person

### 898. `4f3f13f4`

- mot français : « croire » (verbe)
- sens proposé :
  - lemmes anglais : intend, mean, think
  - glose : have in mind as a purpose; "I mean no harm"; "I only meant to help you"; "She didn't think to harm me"; "We thought to return early that night"
  - hyperonyme : (aucun)

### 899. `9e81fcaa`

- mot français : « suite » (nom)
- sens proposé :
  - lemmes anglais : string, train
  - glose : a sequentially ordered set of things or events or ideas in which each successive member is related to the preceding; "a string of islands"; "train of mourners"; "a train of thought"
  - hyperonyme : series ; glose : similar things placed in order or happening one after another; "they were investigating a series of bank robberies"

### 900. `af229d0a`

- mot français : « emprisonnement » (nom)
- sens proposé :
  - lemmes anglais : imprisonment, internment
  - glose : the act of confining someone in a prison (or as if in a prison)
  - hyperonyme : confinement ; glose : the act of restraining of a person's liberty by confining them

### 901. `9ac54104`

- mot français : « territoire » (nom)
- sens proposé :
  - lemmes anglais : turf
  - glose : range of jurisdiction or influence; "a bureaucracy...chiefly concerned with turf...and protecting the retirement system"
  - hyperonyme : jurisdiction ; glose : in law; the territory within which power can be exercised

### 902. `abf1e3c7`

- mot français : « échec » (nom)
- sens proposé :
  - lemmes anglais : about-face, volte-face, reversal, policy change
  - glose : a major change in attitude or principle or point of view; "an about-face on foreign policy"
  - hyperonyme : change ; glose : the action of changing something; "the change of government had no impact on the economy"; "his change on abortion cost him the election"

### 903. `47c0fafa`

- mot français : « empirer » (verbe)
- sens proposé :
  - lemmes anglais : worsen, aggravate, exacerbate, exasperate
  - glose : make worse; "This drug aggravates the pain"
  - hyperonyme : change, alter, modify ; glose : cause to change; make different; cause a transformation; "The advent of the automobile may have altered the growth pattern of the city"; "The discussion has changed my thinking about the issue"

### 904. `c9b98ae9`

- mot français : « cime » (nom)
- sens proposé :
  - lemmes anglais : acme, height, elevation, peak, pinnacle, summit, superlative, meridian, tiptop, top
  - glose : the highest level or degree attainable; the highest stage of development; "his landscapes were deemed the acme of beauty"; "the artist's gifts are at their acme"; "at the height of her career"; "the peak of perfection"; "summer was at its peak"; "...catapulted Einstein to the pinnacle of fame"; "the summit of his ambition"; "so many highest superlatives achieved by man"; "at the top of his profession"
  - hyperonyme : degree, level, stage, point ; glose : a specific identifiable position in a continuum or series or especially in a process; "a remarkable degree of frankness"; "at what stage are the social sciences?"

### 905. `afc48a77`

- mot français : « dilapider » (verbe)
- sens proposé :
  - lemmes anglais : dilapidate
  - glose : bring into a condition of decay or partial ruin by neglect or misuse
  - hyperonyme : destroy, destruct ; glose : do away with, cause the destruction or undoing of; "The fire destroyed the house"

### 906. `39031f4f`

- mot français : « Polonais » (nom)
- sens proposé :
  - lemmes anglais : pole
  - glose : one of two antipodal points where the Earth's axis of rotation intersects the Earth's surface
  - hyperonyme : geographic point, geographical point ; glose : a point on the surface of the Earth

### 907. `54d07468`

- mot français : « chose » (nom)
- sens proposé :
  - lemmes anglais : event, case
  - glose : a special set of circumstances; "in that event, the first possibility is excluded"; "it may rain in which case the picnic will be canceled"
  - hyperonyme : circumstance ; glose : a condition that accompanies or influences some event or activity

### 908. `f70d54ce`

- mot français : « maracas » (nom)
- sens proposé :
  - lemmes anglais : bones, castanets, clappers, finger cymbals
  - glose : a percussion instrument consisting of a pair of hollow pieces of wood or bone (usually held between the thumb and fingers) that are made to click together (as by Spanish dancers) in rhythm with the dance
  - hyperonyme : percussion instrument, percussive instrument ; glose : a musical instrument in which the sound is produced by one object striking another

### 909. `ec57eb50`

- mot français : « couvre-lit » (nom)
- sens proposé :
  - lemmes anglais : quilt, comforter, comfort, puff
  - glose : bedding made of two layers of cloth filled with stuffing and stitched together
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 910. `0c453344`

- mot français : « paternel » (adjectif)
- sens proposé :
  - lemmes anglais : paternal
  - glose : belonging to or inherited from one's father; "spent his childhood on the paternal farm"; "paternal traits"
  - hyperonyme : (aucun)

### 911. `263758c6`

- mot français : « scandale » (nom)
- sens proposé :
  - lemmes anglais : stumbling block
  - glose : any obstacle or impediment
  - hyperonyme : obstacle ; glose : an obstruction that stands in the way (and must be removed or surmounted or circumvented)

### 912. `26320132`

- mot français : « opposé » (nom)
- sens proposé :
  - lemmes anglais : reverse, contrary, opposite
  - glose : a relation of direct opposition; "we thought Sue was older than Bill but just the reverse was true"
  - hyperonyme : opposition, oppositeness ; glose : the relation between opposed entities

### 913. `dcce275c`

- mot français : « objectif » (nom)
- sens proposé :
  - lemmes anglais : purpose, intent, intention, aim, design
  - glose : an anticipated outcome that is intended or that guides your planned actions; "his intent was to provide a new translation"; "good intentions are not enough"; "it was created with the conscious aim of answering immediate needs"; "he made no secret of his designs"
  - hyperonyme : goal, end ; glose : the state of affairs that a plan is intended to achieve and that (when achieved) terminates behavior intended to achieve it; "the ends justify the means"

### 914. `93bf8a55`

- mot français : « œuvre » (nom)
- sens proposé :
  - lemmes anglais : Creation
  - glose : (theology) God's act of bringing the universe into existence
  - hyperonyme : (aucun)

### 915. `e58a2b73`

- mot français : « simulation » (nom)
- sens proposé :
  - lemmes anglais : model, simulation
  - glose : representation of something (sometimes on a smaller scale)
  - hyperonyme : representation ; glose : a creation that is a visual or tangible rendering of someone or something
