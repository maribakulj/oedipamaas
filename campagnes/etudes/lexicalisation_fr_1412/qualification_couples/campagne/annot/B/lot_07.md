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

### 688. `5c5cf9d8`

- mot français : « trust » (nom)
- sens proposé :
  - lemmes anglais : confidence, trust
  - glose : a trustful relationship; "he took me into his confidence"; "he betrayed their trust"
  - hyperonyme : friendship, friendly relationship ; glose : the state of being friends (or friendly)

### 689. `e0286731`

- mot français : « squall » (nom)
- sens proposé :
  - lemmes anglais : squall
  - glose : sudden violent winds; often accompanied by precipitation
  - hyperonyme : wind, air current, current of air ; glose : air moving (sometimes with considerable force) from an area of high pressure to an area of low pressure; "trees bent under the fierce winds"; "when there is no wind, row"; "the radioactivity was being swept upwards by the air current and out into the atmosphere"

### 690. `4d121adf`

- mot français : « basse » (nom)
- sens proposé :
  - lemmes anglais : bass
  - glose : the member with the lowest range of a family of musical instruments
  - hyperonyme : musical instrument, instrument ; glose : any of various devices or contrivances that can be used to produce musical tones or sounds

### 691. `cb72a8ad`

- mot français : « nom » (nom)
- sens proposé :
  - lemmes anglais : name
  - glose : a person's reputation; "he wanted to protect his good name"
  - hyperonyme : repute, reputation ; glose : the state of being held in high esteem and honor

### 692. `bec0435f`

- mot français : « navet » (nom)
- sens proposé :
  - lemmes anglais : turkey, Meleagris gallopavo
  - glose : large gallinaceous bird with fan-shaped tail; widely domesticated for food
  - hyperonyme : domestic fowl, fowl, poultry ; glose : a domesticated gallinaceous bird thought to be descended from the red jungle fowl

### 693. `502c13e8`

- mot français : « huile » (nom)
- sens proposé :
  - lemmes anglais : stuffed shirt
  - glose : a bore who is extremely formal, pompous, and old-fashioned
  - hyperonyme : bore, dullard ; glose : a person who evokes boredom

### 694. `11cd50b9`

- mot français : « fier-à-bras » (nom)
- sens proposé :
  - lemmes anglais : daredevil, madcap, hothead, swashbuckler, lunatic, harum-scarum
  - glose : a reckless impetuous irresponsible person
  - hyperonyme : adventurer, venturer ; glose : a person who enjoys taking risks

### 695. `180d00ca`

- mot français : « asphyxier » (verbe)
- sens proposé :
  - lemmes anglais : suffocate, stifle, asphyxiate
  - glose : be asphyxiated; die from lack of oxygen; "The child suffocated under the pillow"
  - hyperonyme : die, decease, perish, go, exit, pass away, expire, pass, kick the bucket, cash in one's chips, buy the farm, conk, give-up the ghost, drop dead, pop off, choke, croak, snuff it ; glose : pass from physical life and lose all bodily attributes and functions necessary to sustain life; "She died from cancer"; "The children perished in the fire"; "The patient went peacefully"; "The old guy kicked the bucket at the age of 102"

### 696. `a5ef6b8d`

- mot français : « terrestre » (adjectif)
- sens proposé :
  - lemmes anglais : terrestrial
  - glose : operating or living or growing on land
  - sens voisin (adjectif proche) : onshore ; glose : on the edge of the land; "an onshore lighthouse"

### 697. `bb624d86`

- mot français : « lieu » (nom)
- sens proposé :
  - lemmes anglais : field
  - glose : all of the horses in a particular horse race
  - hyperonyme : set ; glose : a group of things of the same kind that belong together and are so used; "a set of books"; "a set of golf clubs"; "a set of teeth"

### 698. `8a955520`

- mot français : « variance » (nom)
- sens proposé :
  - lemmes anglais : variation, variance
  - glose : an activity that varies from a norm or standard; "any variation in his routine was immediately reported"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 699. `d39f354b`

- mot français : « estamper » (verbe)
- sens proposé :
  - lemmes anglais : wangle, finagle, manage
  - glose : achieve something by means of trickery or devious methods
  - hyperonyme : achieve, accomplish, attain, reach ; glose : to gain with effort; "she achieved her goal despite setbacks"

### 700. `47d68550`

- mot français : « intelligent » (adjectif)
- sens proposé :
  - lemmes anglais : healthy, intelligent, levelheaded, level-headed, sound
  - glose : exercising or showing good judgment; "healthy scepticism"; "a healthy fear of rattlesnakes"; "the healthy attitude of French laws"; "healthy relations between labor and management"; "an intelligent solution"; "a sound approach to the problem"; "sound advice"; "no sound explanation for his decision"
  - sens voisin (adjectif proche) : reasonable, sensible ; glose : showing reason or sound judgment; "a sensible choice"; "a sensible person"

### 701. `99be252d`

- mot français : « tout » (nom)
- sens proposé :
  - lemmes anglais : none
  - glose : a canonical hour that is the ninth hour of the day counting from sunrise
  - hyperonyme : hour, time of day ; glose : clock time; "the hour is getting late"

### 702. `8d576f5e`

- mot français : « miche » (nom)
- sens proposé :
  - lemmes anglais : buttocks, nates, arse, butt, backside, bum, buns, can, fundament, hindquarters, hind end, keister, posterior, prat, rear, rear end, rump, stern, seat, tail, tail end, tooshie, tush, bottom, behind, derriere, fanny, ass
  - glose : the fleshy part of the human body that you sit on; "he deserves a good kick in the butt"; "are you going to sit on your fanny and do nothing?"
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 703. `97152fba`

- mot français : « papillon » (nom)
- sens proposé :
  - lemmes anglais : butterfly valve
  - glose : a valve in a carburetor that consists of a disc that turns and acts as a throttle
  - hyperonyme : valve ; glose : control consisting of a mechanical device for controlling the flow of a fluid

### 704. `77bd85f9`

- mot français : « tonnerre » (verbe)
- sens proposé :
  - lemmes anglais : thunder, boom
  - glose : be the case that thunder is being heard; "Whenever it thunders, my dog crawls under the bed"
  - hyperonyme : (aucun)

### 705. `5f8a69c6`

- mot français : « feinte » (nom)
- sens proposé :
  - lemmes anglais : ruse, artifice
  - glose : a deceptive maneuver (especially to avoid capture)
  - hyperonyme : maneuver, manoeuvre, tactical maneuver, tactical manoeuvre ; glose : a move made to gain a tactical end

### 706. `1085f0e5`

- mot français : « gemme » (nom)
- sens proposé :
  - lemmes anglais : jewel, gem, precious stone
  - glose : a precious or semiprecious stone incorporated into a piece of jewelry
  - hyperonyme : jewelry, jewellery ; glose : an adornment (as a bracelet or ring or necklace) made of precious metals and set with gems (or imitation gems)

### 707. `2d9fccf7`

- mot français : « exploration » (nom)
- sens proposé :
  - lemmes anglais : exploration, geographic expedition
  - glose : to travel for the purpose of discovery
  - hyperonyme : expedition ; glose : a journey organized for a particular purpose

### 708. `480fc111`

- mot français : « loup de mer » (nom)
- sens proposé :
  - lemmes anglais : Strategic Arms Limitation Talks, SALT
  - glose : negotiations between the United States and the Union of Soviet Socialist Republics opened in 1969 in Helsinki designed to limit both countries' stock of nuclear weapons
  - hyperonyme : (aucun)

### 709. `fabe19cd`

- mot français : « dessiner » (verbe)
- sens proposé :
  - lemmes anglais : withdraw, draw, take out, draw off
  - glose : remove (a commodity) from (a supply source); "She drew $2,000 from the account"; "The doctors drew medical supplies from the hospital's emergency bank"
  - hyperonyme : remove, take, take away, withdraw ; glose : remove something concrete, as by lifting, pushing, or taking off, or remove something abstract; "remove a threat"; "remove a wrapper"; "Remove the dirty dishes from the table"; "take the gun from your pocket"; "This machine withdraws heat from the environment"

### 710. `ecfca6bd`

- mot français : « lutin » (nom)
- sens proposé :
  - lemmes anglais : fagot, faggot, fag, fairy, nance, pansy, queen, queer, poof, poove, pouf
  - glose : offensive term for an openly homosexual man
  - hyperonyme : gay man, shirtlifter ; glose : a homosexual man

### 711. `3ee31fd4`

- mot français : « prémisse » (nom)
- sens proposé :
  - lemmes anglais : premise, premiss, assumption
  - glose : a statement that is assumed to be true and from which a conclusion can be drawn; "on the assumption that he has been injured we can infer that he will not to play"
  - hyperonyme : postulate, posit ; glose : (logic) a proposition that is accepted as true in order to provide a basis for logical reasoning

### 712. `40cfc7a5`

- mot français : « engager » (verbe)
- sens proposé :
  - lemmes anglais : pledge
  - glose : give as a guarantee; "I pledge my honor"
  - hyperonyme : consign, charge ; glose : give over to another for care or safekeeping; "consign your baggage"

### 713. `9471ba38`

- mot français : « approfondir » (verbe)
- sens proposé :
  - lemmes anglais : detail
  - glose : provide details for
  - hyperonyme : elaborate, lucubrate, expatiate, exposit, enlarge, flesh out, expand, expound, dilate ; glose : add details, as to an account or idea; clarify the meaning of and discourse in a learned way, usually in writing; "She elaborated on the main ideas in her dissertation"

### 714. `e9277bb8`

- mot français : « accepter » (verbe)
- sens proposé :
  - lemmes anglais : bear, take over, accept, assume
  - glose : take on as one's own the expenses or debts of another person; "I'll accept the charges"; "She agreed to bear the responsibility"
  - hyperonyme : take ; glose : take into one's possession; "We are taking an orphan from Romania"; "I'll take three salmon steaks"

### 715. `361d0819`

- mot français : « puits » (nom)
- sens proposé :
  - lemmes anglais : well
  - glose : a cavity or vessel used to contain liquid
  - hyperonyme : vessel ; glose : an object used as a container (especially for liquids)

### 716. `49a35b74`

- mot français : « payer chacun sa part » (verbe)
- sens proposé :
  - lemmes anglais : go Dutch
  - glose : share expenses equally and split the cost of something; "My boyfriend and I always go Dutch"
  - hyperonyme : pay ; glose : give money, usually in exchange for goods or services; "I paid four dollars for this sandwich"; "Pay the waitress, please"

### 717. `0ef45e8c`

- mot français : « tentative » (nom)
- sens proposé :
  - lemmes anglais : attempt, effort, endeavor, endeavour, try
  - glose : earnest and conscientious activity intended to do or accomplish something; "made an effort to cover all the reading material"; "wished him luck in his endeavor"; "she gave it a good try"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 718. `968bf692`

- mot français : « rédacteur en chef » (nom)
- sens proposé :
  - lemmes anglais : editor, editor in chief
  - glose : a person responsible for the editorial aspects of publication; the person who determines the final content of a text (especially of a newspaper or magazine)
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills

### 719. `c8eeec8a`

- mot français : « structure » (nom)
- sens proposé :
  - lemmes anglais : structure, anatomical structure, complex body part, bodily structure, body structure
  - glose : a particular complex anatomical part of a living thing; "he has good bone structure"
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 720. `d0dfdcc0`

- mot français : « combinaison » (nom)
- sens proposé :
  - lemmes anglais : overall, boilersuit, boilers suit
  - glose : a loose protective coverall or smock worn over ordinary clothing for dirty work
  - hyperonyme : coverall ; glose : a loose-fitting protective garment that is worn over other clothing

### 721. `3d8391d2`

- mot français : « effort » (nom)
- sens proposé :
  - lemmes anglais : load
  - glose : the power output of a generator or power plant
  - hyperonyme : electrical power, electric power, wattage ; glose : the product of voltage and current

### 722. `c8015ffd`

- mot français : « bois » (nom)
- sens proposé :
  - lemmes anglais : forest, woodland, timberland, timber
  - glose : land that is covered with trees and shrubs
  - hyperonyme : biome ; glose : a major biotic community characterized by the dominant forms of plant life and the prevailing climate
  - hyperonyme : land, dry land, earth, ground, solid ground, terra firma ; glose : the solid part of the earth's surface; "the plane turned away from the sea and moved back over land"; "the earth shook for several minutes"; "he dropped the logs on the ground"

### 723. `dc562dd2`

- mot français : « fissure » (nom)
- sens proposé :
  - lemmes anglais : fissure
  - glose : (anatomy) a long narrow slit or groove that divides an organ into lobes
  - hyperonyme : groove, vallecula ; glose : (anatomy) any furrow or channel on a bodily structure or part

### 724. `7230db9c`

- mot français : « osselet » (nom)
- sens proposé :
  - lemmes anglais : ossicle, bonelet, ossiculum
  - glose : a small bone; especially one in the middle ear
  - hyperonyme : bone, os ; glose : rigid connective tissue that makes up the skeleton of vertebrates

### 725. `2502d706`

- mot français : « vitre » (nom)
- sens proposé :
  - lemmes anglais : glass
  - glose : a brittle transparent solid with irregular atomic structure
  - hyperonyme : solid ; glose : matter that is solid at room temperature and pressure

### 726. `38a137fe`

- mot français : « camarade » (nom)
- sens proposé :
  - lemmes anglais : brother, comrade
  - glose : used as a term of address for those male persons engaged in the same movement; "Greetings, comrade!"
  - hyperonyme : friend ; glose : a person you know well and regard with affection and trust; "he was my best friend at the university"

### 727. `74f40290`

- mot français : « mise » (nom)
- sens proposé :
  - lemmes anglais : ante
  - glose : (poker) the initial contribution that each player makes to the pot
  - hyperonyme : stake, stakes, bet, wager ; glose : the money risked on a gamble

### 728. `f96a9b90`

- mot français : « dire » (verbe)
- sens proposé :
  - lemmes anglais : say
  - glose : recite or repeat a fixed text; "Say grace"; "She said her `Hail Mary'"
  - hyperonyme : recite ; glose : repeat aloud from memory; "she recited a poem"; "The pupil recited his lesson for the day"

### 729. `a4fd65c7`

- mot français : « Angle / angle » (nom)
- sens proposé :
  - lemmes anglais : slant, angle
  - glose : a biased way of looking at or presenting something
  - hyperonyme : point of view, viewpoint, stand, standpoint ; glose : a mental position from which things are viewed; "we should consider this problem from the viewpoint of the Russians"; "teaching history gave him a special point of view toward current events"

### 730. `38eb193a`

- mot français : « jeune » (adjectif)
- sens proposé :
  - lemmes anglais : junior
  - glose : including or intended for youthful persons; "a junior sports league"; "junior fashions"
  - sens voisin (adjectif proche) : young, immature ; glose : (used of living things especially persons) in an early period of life or development or growth; "young people"

### 731. `f8c682d0`

- mot français : « accusatif » (adjectif)
- sens proposé :
  - lemmes anglais : accusative, accusatory, accusing, accusive
  - glose : containing or expressing accusation; "an accusitive forefinger"; "black accusatory looks"; "accusive shoes and telltale trousers"- O.Henry; "his accusing glare"
  - sens voisin (adjectif proche) : inculpatory, inculpative ; glose : causing blame to be imputed to

### 732. `74ef82ce`

- mot français : « suite » (nom)
- sens proposé :
  - lemmes anglais : sequence
  - glose : several repetitions of a melodic phrase in different keys
  - hyperonyme : repeat, repetition ; glose : an event that repeats; "the events today were a repeat of yesterday's"

### 733. `5f1df0b4`

- mot français : « av » (nom)
- sens proposé :
  - lemmes anglais : abdominal, abdominal muscle, ab
  - glose : the muscles of the abdomen
  - hyperonyme : skeletal muscle, striated muscle ; glose : a muscle that is connected at either or both ends to a bone and so move parts of the skeleton; a muscle that is characterized by transverse stripes

### 734. `1d1fd3f3`

- mot français : « périodique » (adjectif)
- sens proposé :
  - lemmes anglais : perennial, recurrent, repeated
  - glose : recurring again and again; "perennial efforts to stipulate the requirements"
  - sens voisin (adjectif proche) : continual ; glose : occurring without interruption; chiefly restricted to what recurs regularly or frequently in a prolonged and closely spaced series; "the continual banging of the shutters"

### 735. `eb0cabe6`

- mot français : « charbon » (verbe)
- sens proposé :
  - lemmes anglais : coal
  - glose : take in coal; "The big ship coaled"
  - hyperonyme : take in, gather in ; glose : fold up; "take in the sails"

### 736. `81e8ddb5`

- mot français : « mourir » (verbe)
- sens proposé :
  - lemmes anglais : kill
  - glose : be the source of great pain for; "These new shoes are killing me!"
  - hyperonyme : hurt, ache, suffer ; glose : feel physical pain; "Were you hurting after the accident?"

### 737. `8f39c839`

- mot français : « faire » (verbe)
- sens proposé :
  - lemmes anglais : pause, intermit, break
  - glose : cease an action temporarily; "We pause for station identification"; "let's break for lunch"
  - hyperonyme : interrupt, disrupt, break up, cut off ; glose : make a break in; "We interrupt the program for the following messages"

### 738. `ced23a4d`

- mot français : « Grâce / grâce » (nom)
- sens proposé :
  - lemmes anglais : Grace
  - glose : (Greek mythology) one of three sisters who were the givers of beauty and charm; a favorite subject for sculptors
  - hyperonyme : Greek deity ; glose : a deity worshipped by the ancient Greeks

### 739. `593e1c6d`

- mot français : « python » (nom)
- sens proposé :
  - lemmes anglais : python
  - glose : large Old World boas
  - hyperonyme : boa ; glose : any of several chiefly tropical constrictors with vestigial hind limbs

### 740. `1253c70c`

- mot français : « épicéa » (nom)
- sens proposé :
  - lemmes anglais : spruce
  - glose : any coniferous tree of the genus Picea
  - hyperonyme : conifer, coniferous tree ; glose : any gymnospermous tree or shrub bearing cones

### 741. `418d29b4`

- mot français : « ladino » (nom)
- sens proposé :
  - lemmes anglais : mestizo, ladino
  - glose : a person of mixed racial ancestry (especially mixed European and Native American ancestry)
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 742. `1a65489a`

- mot français : « mallette » (nom)
- sens proposé :
  - lemmes anglais : briefcase
  - glose : a case with a handle; for carrying papers or files or books
  - hyperonyme : case ; glose : a portable container for carrying several objects; "the musicians left their instrument cases backstage"

### 743. `5cd6ed5d`

- mot français : « teinte » (nom)
- sens proposé :
  - lemmes anglais : tad, shade
  - glose : a slight amount or degree of difference; "a tad too expensive"; "not a tad of difference"; "the new model is a shade better than the old one"
  - hyperonyme : small indefinite quantity, small indefinite amount ; glose : an indefinite quantity that is below average size or magnitude

### 744. `140e2448`

- mot français : « Nabuchodonosor II » (nom)
- sens proposé :
  - lemmes anglais : Nebuchadnezzar, Nebuchadnezzar II, Nebuchadrezzar, Nebuchadrezzar II
  - glose : (Old Testament) king of Chaldea who captured and destroyed Jerusalem and exiled the Israelites to Babylonia (630?-562 BC)
  - hyperonyme : (aucun)

### 745. `bda3aadf`

- mot français : « flibustier » (nom)
- sens proposé :
  - lemmes anglais : plunderer, pillager, looter, spoiler, despoiler, raider, freebooter
  - glose : someone who takes spoils or plunder (as in war)
  - hyperonyme : thief, stealer ; glose : a criminal who takes property belonging to someone else with the intention of keeping it or selling it

### 746. `ce4e8d76`

- mot français : « sombre » (adjectif)
- sens proposé :
  - lemmes anglais : drab, dreary
  - glose : lacking in liveliness or charm or surprise; "her drab personality"; "life was drab compared with the more exciting life style overseas"; "a series of dreary dinner parties"
  - sens voisin (adjectif proche) : dull ; glose : lacking in liveliness or animation; "he was so dull at parties"; "a dull political campaign"; "a large dull impassive man"; "dull days with nothing to do"; "how dull and dreary the world is"; "fell back into one of her dull moods"

### 747. `d20bc511`

- mot français : « évidence » (nom)
- sens proposé :
  - lemmes anglais : obviousness, noticeability, noticeableness, patency
  - glose : the property of being easy to see and understand
  - hyperonyme : conspicuousness ; glose : high visibility

### 748. `1c2b5811`

- mot français : « irritation » (nom)
- sens proposé :
  - lemmes anglais : aggravation, irritation, provocation
  - glose : unfriendly behavior that causes anger or resentment
  - hyperonyme : aggression ; glose : deliberately unfriendly behavior

### 749. `1b6ba2b1`

- mot français : « pride » (nom)
- sens proposé :
  - lemmes anglais : pride, pridefulness
  - glose : a feeling of self-respect and personal worth
  - hyperonyme : feeling ; glose : the experiencing of affective and emotional states; "she had a feeling of euphoria"; "he had terrible feelings of guilt"; "I disliked him and the feeling was mutual"

### 750. `0d56b2dc`

- mot français : « déification » (nom)
- sens proposé :
  - lemmes anglais : deification, exaltation, apotheosis
  - glose : the elevation of a person (as to the status of a god)
  - hyperonyme : worship ; glose : the activity of worshipping

### 751. `08d7b7ef`

- mot français : « transfert » (nom)
- sens proposé :
  - lemmes anglais : transfer, transferee
  - glose : someone who transfers or is transferred from one position to another; "the best student was a transfer from LSU"
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 752. `9aa92989`

- mot français : « calcédoine » (nom)
- sens proposé :
  - lemmes anglais : chalcedony, calcedony
  - glose : a milky or greyish translucent to transparent quartz
  - hyperonyme : quartz ; glose : a hard glossy mineral consisting of silicon dioxide in crystal form; present in most rocks (especially sandstone and granite); yellow sand is quartz with iron oxide impurities
  - hyperonyme : transparent gem ; glose : a gemstone having the property of transmitting light without serious diffusion

### 753. `abcce179`

- mot français : « redoutable » (adjectif)
- sens proposé :
  - lemmes anglais : insecure, unsafe
  - glose : lacking in security or safety; "his fortune was increasingly insecure"; "an insecure future"
  - sens voisin (adjectif proche) : precarious, shaky ; glose : not secure; beset with difficulties; "a shaky marriage"

### 754. `aa692053`

- mot français : « augure » (nom)
- sens proposé :
  - lemmes anglais : augur, auspex
  - glose : (ancient Rome) a religious official who interpreted omens to guide public policy
  - hyperonyme : prophet, prophesier, oracle, seer, vaticinator ; glose : an authoritative person who divines the future

### 755. `df2953bd`

- mot français : « pierre » (nom)
- sens proposé :
  - lemmes anglais : Stone, Oliver Stone
  - glose : United States filmmaker (born in 1946)
  - hyperonyme : (aucun)

### 756. `c6dba3f1`

- mot français : « poilu » (adjectif)
- sens proposé :
  - lemmes anglais : furred, furry
  - glose : covered with a dense coat of fine silky hairs; "furred animals"; "a furry teddy bear"
  - sens voisin (adjectif proche) : hairy, haired, hirsute ; glose : having or covered with hair; "Jacob was a hairy man"; "a hairy caterpillar"

### 757. `c2ff45f6`

- mot français : « monsieur » (nom)
- sens proposé :
  - lemmes anglais : maestro, master
  - glose : an artist of consummate skill; "a master of the violin"; "one of the old masters"
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 758. `adfd10b8`

- mot français : « forme » (nom)
- sens proposé :
  - lemmes anglais : form, variant, strain, var.
  - glose : (biology) a group of organisms within a species that differ in trivial ways from similar groups; "a new strain of microorganisms"
  - hyperonyme : taxonomic group, taxonomic category, taxon ; glose : animal or plant group having natural relations

### 759. `ae096770`

- mot français : « trépied » (nom)
- sens proposé :
  - lemmes anglais : tripod
  - glose : a three-legged rack used for support
  - hyperonyme : rack, stand ; glose : a support for displaying various articles; "the newspapers were arranged on a rack"

### 760. `b55b49d5`

- mot français : « terre » (nom)
- sens proposé :
  - lemmes anglais : reason, ground
  - glose : a rational motive for a belief or action; "the reason that war was declared"; "the grounds for their declaration"
  - hyperonyme : rational motive ; glose : a motive that can be defended by reasoning or logical argument

### 761. `b1750fc7`

- mot français : « pilotage » (nom)
- sens proposé :
  - lemmes anglais : navigation, pilotage, piloting
  - glose : the guidance of ships or airplanes from place to place
  - hyperonyme : steering, guidance, direction ; glose : the act of setting and holding a course; "a new council was installed under the direction of the king"

### 762. `e1779391`

- mot français : « origine » (nom)
- sens proposé :
  - lemmes anglais : origin, origination, inception
  - glose : an event that is a beginning; a first part or stage of subsequent events
  - hyperonyme : beginning ; glose : the event consisting of the start of something; "the beginning of the war"

### 763. `1b82d6f4`

- mot français : « froid » (adjectif)
- sens proposé :
  - lemmes anglais : cold
  - glose : feeling or showing no enthusiasm; "a cold audience"; "a cold response to the new play"
  - sens voisin (adjectif proche) : unenthusiastic ; glose : not enthusiastic; lacking excitement or ardor; "an unenthusiastic performance by the orchestra"; "unenthusiastic applause"

### 764. `86a5c605`

- mot français : « sauvetage » (nom)
- sens proposé :
  - lemmes anglais : save
  - glose : (sports) the act of preventing the opposition from scoring; "the goalie made a brilliant save"; "the relief pitcher got credit for a save"
  - hyperonyme : prevention, bar ; glose : the act of preventing; "there was no bar against leaving"; "money was allocated to study the cause and prevention of influenza"

### 765. `688e9f00`

- mot français : « ascenseur » (nom)
- sens proposé :
  - lemmes anglais : aerodynamic lift, lift
  - glose : the component of the aerodynamic forces acting on an airfoil that opposes gravity
  - hyperonyme : aerodynamic force ; glose : forces acting on airfoils in motion relative to the air (or other gaseous fluids)

### 766. `4b613182`

- mot français : « ogre » (nom)
- sens proposé :
  - lemmes anglais : monster, fiend, devil, demon, ogre
  - glose : a cruel wicked and inhuman person
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 767. `efd58db9`

- mot français : « fléau » (nom)
- sens proposé :
  - lemmes anglais : plague
  - glose : any large scale calamity (especially when thought to be sent by God)
  - hyperonyme : calamity, catastrophe, disaster, tragedy, cataclysm ; glose : an event resulting in great loss and misfortune; "the whole city was affected by the irremediable calamity"; "the earthquake was a disaster"

### 768. `1130702b`

- mot français : « pêche » (nom)
- sens proposé :
  - lemmes anglais : fish
  - glose : the flesh of fish used as food; "in Japan most fish is eaten raw"; "after the scare about foot-and-mouth disease a lot of people started eating fish instead of meat"; "they have a chef who specializes in fish"
  - hyperonyme : food, solid food ; glose : any solid substance (as opposed to liquid) that is used as a source of nourishment; "food and drink"

### 769. `11889b5b`

- mot français : « denté » (adjectif)
- sens proposé :
  - lemmes anglais : dentate
  - glose : having toothlike projections in the margin
  - sens voisin (adjectif proche) : rough ; glose : of the margin of a leaf shape; having the edge cut or fringed or scalloped

### 770. `21fd74e4`

- mot français : « chaos » (nom)
- sens proposé :
  - lemmes anglais : disarray, disorderliness
  - glose : untidiness (especially of clothing and appearance)
  - hyperonyme : untidiness, messiness ; glose : the trait of being untidy and messy

### 771. `d0f227bc`

- mot français : « donnée » (nom)
- sens proposé :
  - lemmes anglais : premise, premiss, assumption
  - glose : a statement that is assumed to be true and from which a conclusion can be drawn; "on the assumption that he has been injured we can infer that he will not to play"
  - hyperonyme : postulate, posit ; glose : (logic) a proposition that is accepted as true in order to provide a basis for logical reasoning

### 772. `a061b9bb`

- mot français : « bassine » (nom)
- sens proposé :
  - lemmes anglais : dishpan
  - glose : large pan for washing dishes
  - hyperonyme : pan ; glose : shallow container made of metal

### 773. `0ac3a209`

- mot français : « avoir » (verbe)
- sens proposé :
  - lemmes anglais : flim-flam, play a joke on, play tricks, trick, fob, fox, pull a fast one on, play a trick on
  - glose : deceive somebody; "We tricked the teacher into thinking that class would be cancelled next week"
  - hyperonyme : deceive, lead on, delude, cozen ; glose : be false to; be dishonest with

### 774. `88d6b106`

- mot français : « assaut » (nom)
- sens proposé :
  - lemmes anglais : Assault
  - glose : thoroughbred that won the triple crown in 1946
  - hyperonyme : (aucun)

### 775. `52eb16d2`

- mot français : « nouvelle lune » (nom)
- sens proposé :
  - lemmes anglais : new moon, new phase of the moon
  - glose : the time at which the Moon appears as a narrow waxing crescent
  - hyperonyme : phase of the moon ; glose : a time when the Moon presents a particular recurring appearance

### 776. `97b5f2ab`

- mot français : « gros » (adjectif)
- sens proposé :
  - lemmes anglais : bulky
  - glose : of large size for its weight
  - sens voisin (adjectif proche) : large, big ; glose : above average in size or number or quantity or magnitude or extent; "a large city"; "set out for the big city"; "a large sum"; "a big (or large) barn"; "a large family"; "big businesses"; "a big expenditure"; "a large number of newspapers"; "a big group of scientists"; "large areas of the world"

### 777. `ba8e4015`

- mot français : « avènement » (nom)
- sens proposé :
  - lemmes anglais : approach, approaching, coming
  - glose : the temporal property of becoming nearer in time; "the approach of winter"
  - hyperonyme : timing ; glose : the time when something happens

### 778. `6aafed36`

- mot français : « pique » (nom)
- sens proposé :
  - lemmes anglais : pike
  - glose : medieval weapon consisting of a spearhead attached to a long pole or pikestaff; superseded by the bayonet
  - hyperonyme : weapon, arm, weapon system ; glose : any instrument or instrumentality used in fighting or hunting; "he was licensed to carry a weapon"

### 779. `4663b585`

- mot français : « tendre » (verbe)
- sens proposé :
  - lemmes anglais : drive, get, aim
  - glose : move into a desired direction of discourse; "What are you driving at?"
  - hyperonyme : mean, intend ; glose : mean or intend to express or convey; "You never understand what I mean!"; "what do his words intend?"

### 780. `13e3fbe0`

- mot français : « dysharmonie » (nom)
- sens proposé :
  - lemmes anglais : disharmony, inharmoniousness
  - glose : a lack of harmony
  - hyperonyme : dissonance ; glose : disagreeable sounds

### 781. `bb1de58a`

- mot français : « voyage » (nom)
- sens proposé :
  - lemmes anglais : trip
  - glose : a hallucinatory experience induced by drugs; "an acid trip"
  - hyperonyme : hallucination ; glose : illusory perception; a common symptom of severe mental disorder

### 782. `dc79fab2`

- mot français : « tour de contrôle » (nom)
- sens proposé :
  - lemmes anglais : control tower
  - glose : a tower with an elevated workspace enclosed in glass for the visual observation of aircraft around an airport
  - hyperonyme : tower ; glose : a structure taller than its diameter; can stand alone or be attached to a larger building

### 783. `7d8cb830`

- mot français : « contusion » (nom)
- sens proposé :
  - lemmes anglais : bruise, contusion
  - glose : an injury that doesn't break the skin but results in some discoloration
  - hyperonyme : injury, hurt, harm, trauma ; glose : any physical damage to the body caused by violence or accident or fracture etc.

### 784. `75f7a2e4`

- mot français : « visite » (nom)
- sens proposé :
  - lemmes anglais : Call
  - glose : a special disposition (as if from a divine source) to pursue a particular course; "he was disappointed that he had not heard the Call"
  - hyperonyme : inclination, disposition, tendency ; glose : an attitude of mind especially one that favors one alternative over others; "he had an inclination to give up too easily"; "a tendency to be too strict"

### 785. `97e89caa`

- mot français : « ab » (nom)
- sens proposé :
  - lemmes anglais : AB, type AB, group AB
  - glose : the blood group whose red cells carry both the A and B antigens
  - hyperonyme : blood group, blood type ; glose : human blood cells (usually just the red blood cells) that have the same antigens

### 786. `fa147fae`

- mot français : « Mat / mat » (nom)
- sens proposé :
  - lemmes anglais : abdominal, abdominal muscle, ab
  - glose : the muscles of the abdomen
  - hyperonyme : skeletal muscle, striated muscle ; glose : a muscle that is connected at either or both ends to a bone and so move parts of the skeleton; a muscle that is characterized by transverse stripes

### 787. `ef8d8b7e`

- mot français : « couverture » (nom)
- sens proposé :
  - lemmes anglais : blanket, cover
  - glose : bedding that keeps a person warm in bed; "he pulled the covers over his head and went to sleep"
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 788. `5d349353`

- mot français : « congrès » (nom)
- sens proposé :
  - lemmes anglais : convention, normal, pattern, rule, formula
  - glose : something regarded as a normative example; "the convention of not naming the main character"; "violence is the rule not the exception"; "his formula for impressing visitors"
  - hyperonyme : practice ; glose : knowledge of how something is usually done; "it is not the local practice to wear shorts to dinner"

### 789. `ada779a1`

- mot français : « carré » (nom)
- sens proposé :
  - lemmes anglais : rack
  - glose : rib section of a forequarter of veal or pork or especially lamb or mutton
  - hyperonyme : cut, cut of meat ; glose : a piece of meat that has been cut from an animal carcass

### 790. `e1e7f21e`

- mot français : « oiseaux jardiniers » (nom)
- sens proposé :
  - lemmes anglais : bowerbird, catbird
  - glose : any of various birds of the Australian region whose males build ornamented structures resembling bowers in order to attract females
  - hyperonyme : oscine, oscine bird ; glose : passerine bird having specialized vocal apparatus

### 791. `941451b9`

- mot français : « analogue » (adjectif)
- sens proposé :
  - lemmes anglais : analogous, correspondent
  - glose : similar or equivalent in some respects though otherwise dissimilar; "brains and computers are often considered analogous"; "salmon roe is marketed as analogous to caviar"
  - sens voisin (adjectif proche) : similar ; glose : marked by correspondence or resemblance; "similar food at similar prices"; "problems similar to mine"; "they wore similar coats"

### 792. `5cca2d64`

- mot français : « romani » (nom)
- sens proposé :
  - lemmes anglais : Gypsy, Gipsy, Romany, Rommany, Romani, Roma, Bohemian
  - glose : a member of a people with dark skin and hair who speak Romany and who traditionally live by seasonal work and fortunetelling; they are believed to have originated in northern India but now are living on all continents (but mostly in Europe, North Africa, and North America)
  - hyperonyme : Indian ; glose : a native or inhabitant of India

### 793. `e4158b9a`

- mot français : « 3e » (adjectif)
- sens proposé :
  - lemmes anglais : third, 3rd, tertiary
  - glose : coming next after the second and just before the fourth in position
  - sens voisin (adjectif proche) : ordinal ; glose : being or denoting a numerical order in a series; "ordinal numbers"; "held an ordinal rank of seventh"

### 794. `efdf9388`

- mot français : « marche » (nom)
- sens proposé :
  - lemmes anglais : March, Mar
  - glose : the month following February and preceding April
  - hyperonyme : Gregorian calendar month ; glose : a month in the Gregorian calendar

### 795. `50cdece7`

- mot français : « carré » (nom)
- sens proposé :
  - lemmes anglais : square
  - glose : any artifact having a shape similar to a plane geometric figure with four equal sides and four right angles; "a checkerboard has 64 squares"
  - hyperonyme : artifact, artefact ; glose : a man-made object taken as a whole

### 796. `1c7d74ee`

- mot français : « axe » (nom)
- sens proposé :
  - lemmes anglais : axis
  - glose : a straight line through a body or figure that satisfies certain conditions
  - hyperonyme : line ; glose : a spatial location defined by a real or imaginary unidimensional extent

### 797. `9e9c0870`

- mot français : « solidité » (nom)
- sens proposé :
  - lemmes anglais : solidity, solidness
  - glose : the quality of being solid and reliable financially or factually or morally; "the solidity of the evidence worked in his favor"; "the solidness of her faith gave her enduring hope"
  - hyperonyme : dependability, dependableness, reliability, reliableness ; glose : the quality of being dependable or reliable

### 798. `e297bd1f`

- mot français : « paire » (nom)
- sens proposé :
  - lemmes anglais : couple, mates, match
  - glose : a pair of people who live together; "a married couple from Chicago"
  - hyperonyme : family, family unit ; glose : primary social group; parents and children; "he wanted to have a good job before starting a family"

### 799. `f52aded9`

- mot français : « équilibre » (nom)
- sens proposé :
  - lemmes anglais : proportion, proportionality, balance
  - glose : harmonious arrangement or relation of parts or elements within a whole (as in a design); "in all perfectly beautiful objects there is found the opposition of one part to another and a reciprocal balance"- John Ruskin
  - hyperonyme : placement, arrangement ; glose : the spatial property of the way in which something is placed; "the arrangement of the furniture"; "the placement of the chairs"

### 800. `2184e2e1`

- mot français : « pavillon » (nom)
- sens proposé :
  - lemmes anglais : Bell, Vanessa Bell, Vanessa Stephen
  - glose : English painter; sister of Virginia Woolf; prominent member of the Bloomsbury Group (1879-1961)
  - hyperonyme : (aucun)

### 801. `1644c48f`

- mot français : « déficience » (nom)
- sens proposé :
  - lemmes anglais : disability, disablement, handicap, impairment
  - glose : the condition of being unable to perform as a consequence of physical or mental unfitness; "reading disability"; "hearing impairment"
  - hyperonyme : unfitness, softness ; glose : poor physical condition; being out of shape or out of condition (as from a life of ease and luxury)

