# Feuille d'annotation lexicale, jugement 2b : le sens visé et le mot traduit

## Question

« Le synset visé correspond-il à un sens du mot français pour lequel le mot anglais est une traduction correcte ? »

## Règles

- oui : le sens décrit (lemmes anglais et glose) est le sens du mot français que traduit le mot anglais.
- non : le synset décrit un autre sens du mot anglais, ou un sens voisin, ou une autre catégorie. Donne un motif.
- indecidable : tu ne peux pas trancher après réflexion.

## Motifs (si non)

- `autre_sens_du_mot_anglais` : le synset décrit un autre sens du mot anglais, pas celui qui traduit le mot français
- `sens_voisin` : le synset est un sens proche (plus général ou plus précis) de celui qui est traduit
- `autre_categorie` : le synset est d'une autre catégorie grammaticale que le mot traduit
- `autre_casse` : le synset est celui d'une forme anglaise à autre casse (nom propre, sigle)
- `autre` : autre (préciser)

## Format de réponse

Réponse attendue : un fichier JSON, une liste d'objets, un par élément de la feuille : {id, reponse, motif (seulement si reponse vaut non), justification}.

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
  "motif": "autre_sens_du_mot_anglais",
  "justification": "..."
 }
]
```

## Éléments (701)

### 1. `f6937277`

- mot français : « tourtereau » (nom)
- mot anglais : « turtledove »
- indication jointe à la traduction : Jeune tourterelle.
- sens visé :
  - lemmes anglais : Australian turtledove, turtledove, Stictopelia cuneata
  - glose : small Australian dove
  - hyperonyme : dove ; glose : any of numerous small pigeons

### 2. `e6ae6e20`

- mot français : « Socinien » (nom)
- mot anglais : « Socinian »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Socinian
  - glose : an adherent of the teachings of Socinus; a Christian who rejects the divinity of Christ and the Trinity and original sin; influenced the development of Unitarian theology
  - hyperonyme : disciple, adherent ; glose : someone who believes and helps to spread the doctrine of another

### 3. `48ecfffc`

- mot français : « rang » (nom)
- mot anglais : « ranking »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : ranking
  - glose : position on a scale in relation to others in a sport
  - hyperonyme : standing ; glose : social or financial or professional status or reputation; "of equal standing"; "a member in good standing"

### 4. `dcb363af`

- mot français : « bal » (nom)
- mot anglais : « ball »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Ball, Lucille Ball
  - glose : United States comedienne best known as the star of a popular television program (1911-1989)
  - hyperonyme : (aucun)

### 5. `c75c4e90`

- mot français : « lieu » (nom)
- mot anglais : « field »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : field
  - glose : all of the horses in a particular horse race
  - hyperonyme : set ; glose : a group of things of the same kind that belong together and are so used; "a set of books"; "a set of golf clubs"; "a set of teeth"

### 6. `799c3d52`

- mot français : « badinage » (nom)
- mot anglais : « wisecrack »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : wisecrack, crack, sally, quip
  - glose : witty remark
  - hyperonyme : remark, comment, input ; glose : a statement that expresses a personal opinion or belief or adds information; "from time to time she contributed a personal comment on his account"

### 7. `b97db7c3`

- mot français : « réservation » (nom)
- mot anglais : « reservation »
- indication jointe à la traduction : Action de réserver une place
- sens visé :
  - lemmes anglais : reservation
  - glose : something reserved in advance (as a hotel accommodation or a seat on a plane etc.)
  - hyperonyme : prearrangement ; glose : something arranged in advance

### 8. `d69d65b4`

- mot français : « enquête » (nom)
- mot anglais : « inquiry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : question, inquiry, enquiry, query, interrogation
  - glose : an instance of questioning; "there was a question about my training"; "we made inquiries of all those who were present"
  - hyperonyme : questioning, inquiring ; glose : a request for information

### 9. `64b031ae`

- mot français : « répertoire » (nom)
- mot anglais : « directory »
- indication jointe à la traduction : (Informatique) Liste des identificateurs
- sens visé :
  - lemmes anglais : directory
  - glose : an alphabetical list of names and addresses
  - hyperonyme : reference book, reference, reference work, book of facts ; glose : a book to which you can refer for authoritative facts; "he contributed articles to the basic reference work on that topic"

### 10. `466c6ac6`

- mot français : « belle-fille » (nom)
- mot anglais : « stepdaughter »
- indication jointe à la traduction : Fille du conjoint
- sens visé :
  - lemmes anglais : stepdaughter
  - glose : a daughter of your spouse by a former marriage
  - hyperonyme : stepchild ; glose : a child of your spouse by a former marriage

### 11. `543f9d6c`

- mot français : « Hongrois / hongrois » (nom)
- mot anglais : « Hungarian »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Hungarian, Magyar
  - glose : the official language of Hungary (also spoken in Rumania); belongs to the Ugric family of languages
  - hyperonyme : Ugric, Ugrian ; glose : one of the two branches of the Finno-Ugric family of languages; spoken in Hungary and northwestern Siberia

### 12. `4883ab3a`

- mot français : « insouciance » (nom)
- mot anglais : « airiness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : airiness, buoyancy
  - glose : the property of something weightless and insubstantial
  - hyperonyme : lightness, weightlessness ; glose : the property of being comparatively small in weight; "the lightness of balsa wood"

### 13. `f0f997fd`

- mot français : « renseignement » (nom)
- mot anglais : « message »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : message, content, subject matter, substance
  - glose : what a communication that is about something is about
  - hyperonyme : communication ; glose : something that is communicated by or to or between people or groups

### 14. `647fd17a`

- mot français : « fer à repasser » (nom)
- mot anglais : « iron »
- indication jointe à la traduction : instrument ménager
- sens visé :
  - lemmes anglais : iron, branding iron
  - glose : implement used to brand live stock
  - hyperonyme : implement ; glose : instrumentation (a piece of equipment or tool) used to effect an end

### 15. `1010bd7a`

- mot français : « flibustier » (nom)
- mot anglais : « freebooter »
- indication jointe à la traduction : Membre d’une association de pirates qui, aux XVIIe et XVIIIe siècles, couraient les mers d’Amérique.
- sens visé :
  - lemmes anglais : plunderer, pillager, looter, spoiler, despoiler, raider, freebooter
  - glose : someone who takes spoils or plunder (as in war)
  - hyperonyme : thief, stealer ; glose : a criminal who takes property belonging to someone else with the intention of keeping it or selling it

### 16. `8bdda583`

- mot français : « enquêteur » (nom)
- mot anglais : « investigator »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : detective, investigator, tec, police detective
  - glose : a police officer who investigates crimes
  - hyperonyme : policeman, police officer, officer ; glose : a member of a police force; "it was an accident, officer"

### 17. `3cac8144`

- mot français : « abîme » (nom)
- mot anglais : « black hole »
- indication jointe à la traduction : Chose qui entraîne à une dépense ruineuse
- sens visé :
  - lemmes anglais : black hole
  - glose : a region of space resulting from the collapse of a star; extremely high gravitational field
  - hyperonyme : region, part ; glose : the extended spatial location of something; "the farming regions of France"; "religions in all parts of the world"; "regions of outer space"

### 18. `e88cc20c`

- mot français : « endroit » (nom)
- mot anglais : « field »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : airfield, landing field, flying field, field
  - glose : a place where planes take off and land
  - hyperonyme : facility, installation ; glose : a building or place that provides a particular service or is used for a particular industry; "the assembly plant is an enormous facility"

### 19. `032e6a59`

- mot français : « houblon » (nom)
- mot anglais : « hop »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : hop, hops
  - glose : twining perennials having cordate leaves and flowers arranged in conelike spikes; the dried flowers of this plant are used in brewing to add the characteristic bitter taste to beer
  - hyperonyme : vine ; glose : a plant with a weak stem that derives support from climbing, twining, or creeping along a surface

### 20. `7d2b9ca9`

- mot français : « saucisse » (nom)
- mot anglais : « banger »
- indication jointe à la traduction : Charcuterie
- sens visé :
  - lemmes anglais : banger
  - glose : (British informal) pork sausage
  - hyperonyme : pork sausage ; glose : sausage containing pork

### 21. `403b1736`

- mot français : « gris » (nom)
- mot anglais : « grey »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Grey, Charles Grey, Second Earl Grey
  - glose : Englishman who as Prime Minister implemented social reforms including the abolition of slavery throughout the British Empire (1764-1845)
  - hyperonyme : (aucun)

### 22. `74d9f840`

- mot français : « mode » (nom)
- mot anglais : « template »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : template, templet, guide
  - glose : a model or standard for making comparisons
  - hyperonyme : model, example ; glose : a representative form or pattern; "I profited from his example"

### 23. `9ca985ac`

- mot français : « bitume » (nom)
- mot anglais : « asphalt »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : asphalt
  - glose : mixed asphalt and crushed gravel or sand; used especially for paving but also for roofing
  - hyperonyme : paving, pavement, paving material ; glose : material used to pave an area

### 24. `156179ef`

- mot français : « mantelet » (nom)
- mot anglais : « mantlet »
- indication jointe à la traduction : machine pour se protéger | vêtement ecclésiastique
- sens visé :
  - lemmes anglais : mantelet, mantlet
  - glose : portable bulletproof shelter
  - hyperonyme : shelter ; glose : a structure that provides privacy and protection from danger

### 25. `dbbf20cf`

- mot français : « affolement » (nom)
- mot anglais : « madness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : folly, foolishness, craziness, madness
  - glose : the quality of being rash and foolish; "trying to drive through a blizzard is the height of folly"; "adjusting to an insane society is total foolishness"
  - hyperonyme : stupidity ; glose : a poor ability to understand or to profit from experience

### 26. `770030d6`

- mot français : « milieu » (nom)
- mot anglais : « ambiance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : atmosphere, ambiance, ambience
  - glose : a particular environment or surrounding influence; "there was an atmosphere of excitement"
  - hyperonyme : condition, status ; glose : a state at a particular time; "a condition (or state) of disrepair"; "the current status of the arms negotiations"

### 27. `aa6484b8`

- mot français : « flotteur » (nom)
- mot anglais : « rafter »
- indication jointe à la traduction : Ouvrier qui fait des trains de bois
- sens visé :
  - lemmes anglais : raftsman, raftman, rafter
  - glose : someone who travels by raft
  - hyperonyme : traveler, traveller ; glose : a person who changes location

### 28. `4839bd49`

- mot français : « combinaison » (nom)
- mot anglais : « overall »
- indication jointe à la traduction : Vêtement d’une seule pièce habillant le corps
- sens visé :
  - lemmes anglais : overall, boilersuit, boilers suit
  - glose : a loose protective coverall or smock worn over ordinary clothing for dirty work
  - hyperonyme : coverall ; glose : a loose-fitting protective garment that is worn over other clothing

### 29. `a9a76ee0`

- mot français : « broche » (nom)
- mot anglais : « spike »
- indication jointe à la traduction : (Usinage) Partie tournante d'une machine-outil.
- sens visé :
  - lemmes anglais : spike
  - glose : a sharp-pointed projection along the top of a fence or wall (or a dinosaur)
  - hyperonyme : projection ; glose : any structure that branches out from a central support

### 30. `e4912c2b`

- mot français : « augure » (nom)
- mot anglais : « augur »
- indication jointe à la traduction : (Antiquité) Prêtre dont la charge était d’observer le vol des oiseaux, afin d’en tirer des présages pour la conduite des affaires publiques.
- sens visé :
  - lemmes anglais : augur, auspex
  - glose : (ancient Rome) a religious official who interpreted omens to guide public policy
  - hyperonyme : prophet, prophesier, oracle, seer, vaticinator ; glose : an authoritative person who divines the future

### 31. `c038606e`

- mot français : « silo » (nom)
- mot anglais : « silo »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : silo
  - glose : military installation consisting of an underground structure where ballistic missiles can be stored and fired
  - hyperonyme : military installation ; glose : any facility servicing military forces

### 32. `b454234d`

- mot français : « aménité » (nom)
- mot anglais : « amenity »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : agreeableness, amenity
  - glose : pleasantness resulting from agreeable conditions; "a well trained staff saw to the agreeableness of our accommodations"; "he discovered the amenities of reading at an early age"
  - hyperonyme : pleasantness, sweetness ; glose : the quality of giving pleasure; "he was charmed by the sweetness of her manner"; "the pleasantness of a cool breeze on a hot summer day"

### 33. `62baa4f8`

- mot français : « transfert » (nom)
- mot anglais : « transfer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : transfer, transferee
  - glose : someone who transfers or is transferred from one position to another; "the best student was a transfer from LSU"
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 34. `c0e63ede`

- mot français : « coup » (nom)
- mot anglais : « gunshot »
- indication jointe à la traduction : Décharge et bruit que font les armes à feu lorsqu’on les tire.
- sens visé :
  - lemmes anglais : gunfire, gunshot
  - glose : the act of shooting a gun; "the gunfire endangered innocent bystanders"; "they retreated in the face of withering enemy fire"
  - hyperonyme : shooting, shot ; glose : the act of firing a projectile; "his shooting was slow but accurate"

### 35. `b7812127`

- mot français : « hipparque » (nom)
- mot anglais : « hipparchus »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Hipparchus
  - glose : Greek astronomer and mathematician who discovered the precession of the equinoxes and made the first known star chart and is said to have invented trigonometry (second century BC)
  - hyperonyme : (aucun)

### 36. `e57f6fad`

- mot français : « solidité » (nom)
- mot anglais : « solidness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : solidity, solidness
  - glose : the quality of being solid and reliable financially or factually or morally; "the solidity of the evidence worked in his favor"; "the solidness of her faith gave her enduring hope"
  - hyperonyme : dependability, dependableness, reliability, reliableness ; glose : the quality of being dependable or reliable

### 37. `dc18bf9d`

- mot français : « enseignement » (nom)
- mot anglais : « education »
- indication jointe à la traduction : Action de transmettre des connaissances à un élève
- sens visé :
  - lemmes anglais : education, instruction, teaching, pedagogy, didactics, educational activity
  - glose : the activities of educating or instructing; activities that impart knowledge or skill; "he received no formal education"; "our instruction was carefully programmed"; "good classroom teaching is seldom rewarded"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 38. `e40e018d`

- mot français : « cime » (nom)
- mot anglais : « peak »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : acme, height, elevation, peak, pinnacle, summit, superlative, meridian, tiptop, top
  - glose : the highest level or degree attainable; the highest stage of development; "his landscapes were deemed the acme of beauty"; "the artist's gifts are at their acme"; "at the height of her career"; "the peak of perfection"; "summer was at its peak"; "...catapulted Einstein to the pinnacle of fame"; "the summit of his ambition"; "so many highest superlatives achieved by man"; "at the top of his profession"
  - hyperonyme : degree, level, stage, point ; glose : a specific identifiable position in a continuum or series or especially in a process; "a remarkable degree of frankness"; "at what stage are the social sciences?"

### 39. `6b26170c`

- mot français : « radiation » (nom)
- mot anglais : « radiation »
- indication jointe à la traduction : Propagation d’énergie.
- sens visé :
  - lemmes anglais : radiation
  - glose : the spread of a group of organisms into new habitats
  - hyperonyme : spread, spreading ; glose : process or result of distributing or extending over a wide expanse of space
  - hyperonyme : natural process, natural action, action, activity ; glose : a process existing in or produced by nature (rather than by the intent of human beings); "the action of natural forces"; "volcanic activity"

### 40. `f8ebae90`

- mot français : « couverture » (nom)
- mot anglais : « cover »
- indication jointe à la traduction : Fausse identité | Moyens militaires servant à se protéger | Partie extérieure d’un livre | Première page d’un ouvrage imprimé
- sens visé :
  - lemmes anglais : blanket, cover
  - glose : bedding that keeps a person warm in bed; "he pulled the covers over his head and went to sleep"
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 41. `07d8c8de`

- mot français : « utilisation » (nom)
- mot anglais : « use »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : manipulation, use
  - glose : exerting shrewd or devious influence especially for one's own advantage; "his manipulation of his friends was scandalous"
  - hyperonyme : influence ; glose : causing something without any direct or apparent effort

### 42. `dcbd075c`

- mot français : « matériel » (nom)
- mot anglais : « material »
- indication jointe à la traduction : Ensemble des objets de toute nature qui sont employés à quelque service public
- sens visé :
  - lemmes anglais : material
  - glose : things needed for doing or making something; "writing materials"; "useful teaching materials"
  - hyperonyme : equipment ; glose : an instrumentality needed for an undertaking or to perform a service

### 43. `f823aaa8`

- mot français : « sénat » (nom)
- mot anglais : « senate »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : senate
  - glose : assembly possessing high legislative powers
  - hyperonyme : legislature, legislative assembly, legislative body, general assembly, law-makers ; glose : persons who make or amend or repeal laws

### 44. `8e4dc509`

- mot français : « marche » (nom)
- mot anglais : « march »
- indication jointe à la traduction : Ensemble de pas | Manifestation | Musique
- sens visé :
  - lemmes anglais : March, Mar
  - glose : the month following February and preceding April
  - hyperonyme : Gregorian calendar month ; glose : a month in the Gregorian calendar

### 45. `e2c87f3d`

- mot français : « agneau » (nom)
- mot anglais : « lamb »
- indication jointe à la traduction : Petit du bélier et de la brebis | Viande de l’agneau
- sens visé :
  - lemmes anglais : lamb
  - glose : the flesh of a young domestic sheep eaten as food
  - hyperonyme : meat ; glose : the flesh of animals (including fishes and birds and snails) used as food

### 46. `0813488a`

- mot français : « chambre noire » (nom)
- mot anglais : « darkroom »
- indication jointe à la traduction : Pièce sombre
- sens visé :
  - lemmes anglais : darkroom
  - glose : a room in which photographs are developed
  - hyperonyme : room ; glose : an area within a building enclosed by walls and floor and ceiling; "the rooms were very small but they had a nice view"

### 47. `00795ebc`

- mot français : « statut » (nom)
- mot anglais : « article »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : article, clause
  - glose : a separate section of a legal document (as a statute or contract or will)
  - hyperonyme : section, subdivision ; glose : a self-contained part of a larger composition (written or musical); "he always turns first to the business section"; "the history of this work is discussed in the next section"

### 48. `56c85c57`

- mot français : « poule » (nom)
- mot anglais : « hen »
- indication jointe à la traduction : (Argot) Femme | Gallinacée
- sens visé :
  - lemmes anglais : hen
  - glose : adult female bird
  - hyperonyme : bird ; glose : warm-blooded egg-laying vertebrates characterized by feathers and forelimbs modified as wings

### 49. `9a3a30a8`

- mot français : « cabane » (nom)
- mot anglais : « shed »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : shed
  - glose : an outbuilding with a single story; used for shelter or storage
  - hyperonyme : outbuilding ; glose : a building that is subordinate to and separate from a main building

### 50. `e76eb24a`

- mot français : « organigramme » (nom)
- mot anglais : « organization chart »
- indication jointe à la traduction : Schéma d’organisation
- sens visé :
  - lemmes anglais : organization chart
  - glose : a chart showing the lines of responsibility between departments of a large organization
  - hyperonyme : chart ; glose : a visual display of information

### 51. `6e426a00`

- mot français : « chapeau melon » (nom)
- mot anglais : « derby »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bowler hat, bowler, derby hat, derby, plug hat
  - glose : a felt hat that is round and hard with a narrow brim
  - hyperonyme : hat, chapeau, lid ; glose : headdress that protects the head from bad weather; has shaped crown and usually a brim

### 52. `bf9855bf`

- mot français : « pride » (nom)
- mot anglais : « Pride »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pride
  - glose : satisfaction with your (or another's) achievements; "he takes pride in his son's success"
  - hyperonyme : satisfaction ; glose : the contentment one feels when one has fulfilled a desire, need, or expectation; "the chef tasted the sauce with great satisfaction"

### 53. `9ff21951`

- mot français : « sobriété » (nom)
- mot anglais : « self-sufficiency »
- indication jointe à la traduction : (Par extension) (Écologie) Fait de vivre modestement, sans consommer plus que nécessaire.
- sens visé :
  - lemmes anglais : autonomy, self-direction, self-reliance, self-sufficiency
  - glose : personal independence
  - hyperonyme : independence, independency ; glose : freedom from control or influence of another or others

### 54. `dbc80956`

- mot français : « outrage » (nom)
- mot anglais : « contempt »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : contempt
  - glose : a willful disobedience to or disrespect for the authority of a court or legislative body
  - hyperonyme : disobedience, noncompliance ; glose : the failure to obey

### 55. `2c1de017`

- mot français : « nuage » (nom)
- mot anglais : « cloud »
- indication jointe à la traduction : En internet | Gouttelettes d’eau maintenues en suspension dans l’atmosphère
- sens visé :
  - lemmes anglais : cloud
  - glose : a visible mass of water or ice particles suspended at a considerable altitude
  - hyperonyme : atmospheric phenomenon ; glose : a physical phenomenon associated with the atmosphere

### 56. `5e841543`

- mot français : « recherche » (nom)
- mot anglais : « quest »
- indication jointe à la traduction : Action de rechercher.
- sens visé :
  - lemmes anglais : pursuit, pursuance, quest
  - glose : a search for an alternative that meets cognitive criteria; "the pursuit of love"; "life is more than the pursuance of fame"; "a quest for wealth"
  - hyperonyme : search ; glose : the examination of alternative hypotheses; "his search for a move that would avoid checkmate was unsuccessful"

### 57. `7a22b807`

- mot français : « jusquiame » (nom)
- mot anglais : « henbane »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : henbane, black henbane, stinking nightshade, Hyoscyamus niger
  - glose : poisonous fetid Old World herb having sticky hairy leaves and yellow-brown flowers; yields hyoscyamine and scopolamine
  - hyperonyme : herb, herbaceous plant ; glose : a plant lacking a permanent woody stem; many are flowering garden plants or potherbs; some having medicinal properties; some are pests

### 58. `adcb0519`

- mot français : « voilement » (nom)
- mot anglais : « buckle »
- indication jointe à la traduction : déformation des plaques
- sens visé :
  - lemmes anglais : warp, buckle
  - glose : a shape distorted by twisting or folding
  - hyperonyme : distorted shape, distortion ; glose : a shape resulting from distortion

### 59. `bdf707a9`

- mot français : « dessus-de-lit » (nom)
- mot anglais : « bedcover »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bedspread, bedcover, bed cover, bed covering, counterpane, spread
  - glose : decorative cover for a bed
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 60. `3a2bb594`

- mot français : « lance » (nom)
- mot anglais : « lance »
- indication jointe à la traduction : Arme à long bois, terminée par un fer pointu et qui était fort grosse vers la poignée | Lance de dragons
- sens visé :
  - lemmes anglais : spear, lance, shaft
  - glose : a long pointed rod used as a tool or weapon
  - hyperonyme : weapon, arm, weapon system ; glose : any instrument or instrumentality used in fighting or hunting; "he was licensed to carry a weapon"

### 61. `d0855b12`

- mot français : « simulation » (nom)
- mot anglais : « simulation »
- indication jointe à la traduction : Action de simuler
- sens visé :
  - lemmes anglais : model, simulation
  - glose : representation of something (sometimes on a smaller scale)
  - hyperonyme : representation ; glose : a creation that is a visual or tangible rendering of someone or something

### 62. `e5e4ebdd`

- mot français : « nom » (nom)
- mot anglais : « name »
- indication jointe à la traduction : Mot ou groupe de mots permettant de nommer un être ou une chose.
- sens visé :
  - lemmes anglais : name
  - glose : a person's reputation; "he wanted to protect his good name"
  - hyperonyme : repute, reputation ; glose : the state of being held in high esteem and honor

### 63. `3212025d`

- mot français : « vitre » (nom)
- mot anglais : « glass »
- indication jointe à la traduction : (Canada) (Indénombrable) Verre, en tant que matière.
- sens visé :
  - lemmes anglais : glass
  - glose : a brittle transparent solid with irregular atomic structure
  - hyperonyme : solid ; glose : matter that is solid at room temperature and pressure

### 64. `6c12b262`

- mot français : « bagarre » (nom)
- mot anglais : « melee »
- indication jointe à la traduction : Tumulte, mêlée bruyante et désordonnée.
- sens visé :
  - lemmes anglais : melee, scrimmage, battle royal
  - glose : a noisy riotous fight
  - hyperonyme : disturbance ; glose : the act of disturbing something or someone; setting something in motion

### 65. `797bea8a`

- mot français : « firme » (nom)
- mot anglais : « firm »
- indication jointe à la traduction : Grosse entreprise commerciale, qui possède des filiales ou des succursales.
- sens visé :
  - lemmes anglais : firm, house, business firm
  - glose : the members of a business organization that owns or operates one or more establishments; "he worked for a brokerage house"
  - hyperonyme : business, concern, business concern, business organization, business organisation ; glose : a commercial or industrial enterprise and the people who constitute it; "he bought his brother's business"; "a small mom-and-pop business"; "a racially integrated business concern"

### 66. `30d97041`

- mot français : « blessure » (nom)
- mot anglais : « injury »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : injury, hurt, harm, trauma
  - glose : any physical damage to the body caused by violence or accident or fracture etc.
  - hyperonyme : ill health, unhealthiness, health problem ; glose : a state in which you are unable to function normally and without pain

### 67. `f4920126`

- mot français : « platine » (nom)
- mot anglais : « platter »
- indication jointe à la traduction : Pièce plate dans divers appareils ou instruments.
- sens visé :
  - lemmes anglais : platter
  - glose : a large shallow dish used for serving food
  - hyperonyme : flatware ; glose : tableware that is relatively flat and fashioned as a single piece

### 68. `995923b5`

- mot français : « nourriture » (nom)
- mot anglais : « nourishment »
- indication jointe à la traduction : (à trier)
- sens visé :
  - lemmes anglais : nourishment
  - glose : the act of nourishing; "her nourishment of the orphans saved many lives"
  - hyperonyme : care, attention, aid, tending ; glose : the work of providing treatment for or attending to someone or something; "no medical care was required"; "the old car needs constant attention"

### 69. `0e962598`

- mot français : « salle » (nom)
- mot anglais : « hall »
- indication jointe à la traduction : Pièce, ou partie d’une pièce, d’une habitation ou d’un bâtiment public réservée à un usage particulier
- sens visé :
  - lemmes anglais : Hall, Radclyffe Hall, Marguerite Radclyffe Hall
  - glose : English writer whose novel about a lesbian relationship was banned in Britain for many years (1883-1943)
  - hyperonyme : (aucun)

### 70. `be96a11a`

- mot français : « prémisse » (nom)
- mot anglais : « premise »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : premise, premiss, assumption
  - glose : a statement that is assumed to be true and from which a conclusion can be drawn; "on the assumption that he has been injured we can infer that he will not to play"
  - hyperonyme : postulate, posit ; glose : (logic) a proposition that is accepted as true in order to provide a basis for logical reasoning

### 71. `becd6939`

- mot français : « mégère » (nom)
- mot anglais : « shrew »
- indication jointe à la traduction : Femme méchante
- sens visé :
  - lemmes anglais : shrew, termagant
  - glose : a scolding nagging bad-tempered woman
  - hyperonyme : unpleasant woman, disagreeable woman ; glose : a woman who is an unpleasant person

### 72. `4b502b38`

- mot français : « ordonnance » (nom)
- mot anglais : « order »
- indication jointe à la traduction : Disposition des choses selon l’ordre, la convenance. | Prescription d’un médecin. | Prescription, règlement fait par une ou plusieurs personnes qui ont droit et pouvoir de le faire.
- sens visé :
  - lemmes anglais : Holy Order, Order
  - glose : (usually plural) the status or rank or office of a Christian clergyman in an ecclesiastical hierarchy; "theologians still disagree over whether `bishop' should or should not be a separate Order"
  - hyperonyme : status, position ; glose : the relative position or standing of things or especially persons in a society; "he had the status of a minor"; "the novel attained the status of a classic"; "atheists do not enjoy a favorable position in American life"

### 73. `868968c3`

- mot français : « boisseau » (nom)
- mot anglais : « bushel »
- indication jointe à la traduction : Ancienne mesure de capacité pour matières sèches | Récipient pour faire cette mesure
- sens visé :
  - lemmes anglais : bushel
  - glose : a British imperial capacity measure (liquid or dry) equal to 4 pecks
  - hyperonyme : British capacity unit, Imperial capacity unit ; glose : a unit of measure for capacity officially adopted in the British Imperial System; British units are both dry and wet

### 74. `790eb448`

- mot français : « papillon » (nom)
- mot anglais : « butterfly valve »
- indication jointe à la traduction : Volet orientable servant de vanne / valve
- sens visé :
  - lemmes anglais : butterfly valve
  - glose : a valve in a carburetor that consists of a disc that turns and acts as a throttle
  - hyperonyme : valve ; glose : control consisting of a mechanical device for controlling the flow of a fluid

### 75. `11f53885`

- mot français : « cantique » (nom)
- mot anglais : « song »
- indication jointe à la traduction : chant religieux
- sens visé :
  - lemmes anglais : Sung, Sung dynasty, Song, Song dynasty
  - glose : the imperial dynasty of China from 960 to 1279; noted for art and literature and philosophy
  - hyperonyme : dynasty ; glose : a sequence of powerful leaders in the same family

### 76. `fbe851d1`

- mot français : « interdiction » (nom)
- mot anglais : « ban »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : prohibition, ban, proscription
  - glose : a decree that prohibits something
  - hyperonyme : decree, edict, fiat, order, rescript ; glose : a legally binding command or decision entered on the court record (as if issued by a court or judge); "a friend in New Mexico said that the order caused no trouble out there"

### 77. `a7f7e484`

- mot français : « estime » (nom)
- mot anglais : « standing »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : standing
  - glose : the act of assuming or maintaining an erect upright position
  - hyperonyme : motion, movement, move, motility ; glose : a change of position that does not entail a change of location; "the reflex motion of his eyebrows revealed his surprise"; "movement is a sign of life"; "an impatient move of his hand"; "gastrointestinal motility"

### 78. `dabec88d`

- mot français : « localité » (nom)
- mot anglais : « abode »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : residence, abode
  - glose : any address at which you dwell more than temporarily; "a person can have several residences"
  - hyperonyme : address ; glose : the place where a person or organization can be found or communicated with

### 79. `5e902e7b`

- mot français : « pavillon » (nom)
- mot anglais : « bell »
- indication jointe à la traduction : Extrémité évasée d’une trompette, d’un cor, d’un porte-voix, d'un phonographe, etc
- sens visé :
  - lemmes anglais : Bell, Vanessa Bell, Vanessa Stephen
  - glose : English painter; sister of Virginia Woolf; prominent member of the Bloomsbury Group (1879-1961)
  - hyperonyme : (aucun)

### 80. `5c5ae2f5`

- mot français : « lance » (nom)
- mot anglais : « spear »
- indication jointe à la traduction : Arme à long bois, terminée par un fer pointu et qui était fort grosse vers la poignée
- sens visé :
  - lemmes anglais : spear, lance, shaft
  - glose : a long pointed rod used as a tool or weapon
  - hyperonyme : weapon, arm, weapon system ; glose : any instrument or instrumentality used in fighting or hunting; "he was licensed to carry a weapon"

### 81. `16b44cd3`

- mot français : « gérance » (nom)
- mot anglais : « management »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : management, direction
  - glose : the act of managing something; "he was given overall management of the program"; "is the direction of the economy a function of government?"
  - hyperonyme : social control ; glose : control exerted (actively or passively) by group action

### 82. `30e63791`

- mot français : « gros bonnet » (nom)
- mot anglais : « big deal »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : big shot, big gun, big wheel, big cheese, big deal, big enchilada, big fish, head honcho
  - glose : an important influential person; "he thinks he's a big shot"; "she's a big deal in local politics"; "the Qaeda commander is a very big fish"
  - hyperonyme : important person, influential person, personage ; glose : a person whose actions and opinions strongly influence the course of events

### 83. `de64b3c3`

- mot français : « shoshone » (nom)
- mot anglais : « Shoshoni »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Shoshone, Shoshoni
  - glose : a member of the North American Indian people (related to the Aztecs) of the southwestern United States
  - hyperonyme : Indian, American Indian, Red Indian ; glose : a member of the race of people living in America when Europeans arrived

### 84. `c6ac2685`

- mot français : « avancement » (nom)
- mot anglais : « advance »
- indication jointe à la traduction : Progrès
- sens visé :
  - lemmes anglais : advance, rise
  - glose : increase in price or value; "the news caused a general advance on the stock market"
  - hyperonyme : increase, step-up ; glose : the act of increasing something; "he gave me an increase in salary"

### 85. `5340be6e`

- mot français : « charrette » (nom)
- mot anglais : « trolley »
- indication jointe à la traduction : (Charronnerie) Voiture à deux roues, avec deux ridelles et deux limons.
- sens visé :
  - lemmes anglais : streetcar, tram, tramcar, trolley, trolley car
  - glose : a wheeled vehicle that runs on rails and is propelled by electricity
  - hyperonyme : self-propelled vehicle ; glose : a wheeled vehicle that carries in itself a means of propulsion

### 86. `0c7db9e3`

- mot français : « support » (nom)
- mot anglais : « prop »
- indication jointe à la traduction : (Sens figuré) (Vieilli) Aide, appui, soutien moral, protection.
- sens visé :
  - lemmes anglais : prop
  - glose : a support placed beneath or against something to keep it from shaking or falling
  - hyperonyme : support ; glose : supporting structure that holds up or provides a foundation; "the statue stood on a marble support"

### 87. `c424e13e`

- mot français : « trajectoire » (nom)
- mot anglais : « trajectory »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : trajectory, flight
  - glose : the path followed by an object moving through space
  - hyperonyme : mechanical phenomenon ; glose : a physical phenomenon associated with the equilibrium or motion of objects

### 88. `238002eb`

- mot français : « tycoon » (nom)
- mot anglais : « tycoon »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : baron, big businessman, business leader, king, magnate, mogul, power, top executive, tycoon
  - glose : a very wealthy or powerful businessman; "an oil baron"
  - hyperonyme : businessman, man of affairs ; glose : a person engaged in commercial or industrial business (especially an owner or executive)

### 89. `bd4a240e`

- mot français : « accommodation » (nom)
- mot anglais : « acclimatization »
- indication jointe à la traduction : Adaptation à un milieu de vie
- sens visé :
  - lemmes anglais : acclimatization, acclimatisation, acclimation
  - glose : adaptation to a new climate (a new temperature or altitude or environment)
  - hyperonyme : adaptation, adaption, adjustment ; glose : the process of adapting to something (such as environmental conditions)

### 90. `16dbe024`

- mot français : « fusée » (nom)
- mot anglais : « rocket »
- indication jointe à la traduction : Fusée feux d’artifice | Fusée spatiale
- sens visé :
  - lemmes anglais : rocket, rocket engine
  - glose : a jet engine containing its own propellant and driven by reaction propulsion
  - hyperonyme : jet engine ; glose : a gas turbine produces a stream of hot gas that propels a jet plane by reaction propulsion

### 91. `da8351f2`

- mot français : « car » (nom)
- mot anglais : « coach »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : coach, manager, handler
  - glose : (sports) someone in charge of training an athlete or a team
  - hyperonyme : trainer ; glose : one who trains other persons or animals

### 92. `f7c3a2cc`

- mot français : « absorption » (nom)
- mot anglais : « taking »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pickings, taking
  - glose : the act of someone who picks up or takes something; "the pickings were easy"; "clothing could be had for the taking"
  - hyperonyme : action ; glose : something done (usually as opposed to something said); "there were stories of murders and other unnatural actions"

### 93. `9441c09f`

- mot français : « clope » (nom)
- mot anglais : « smoke »
- indication jointe à la traduction : (Familier) Cigarette
- sens visé :
  - lemmes anglais : roll of tobacco, smoke
  - glose : tobacco leaves that have been made into a cylinder
  - hyperonyme : tobacco, baccy ; glose : leaves of the tobacco plant dried and prepared for smoking or ingestion

### 94. `45a82c42`

- mot français : « milieu » (nom)
- mot anglais : « centre »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : center, centre, midpoint
  - glose : a point equidistant from the ends of a line or the extremities of a figure
  - hyperonyme : point ; glose : the precise location of something; a spatially limited location; "she walked to a point where she could survey the whole street"

### 95. `c64f6e93`

- mot français : « support » (nom)
- mot anglais : « base »
- indication jointe à la traduction : (Sens figuré) (Vieilli) Aide, appui, soutien moral, protection.
- sens visé :
  - lemmes anglais : basis, base, foundation, fundament, groundwork, cornerstone
  - glose : the fundamental assumptions from which something is begun or developed or calculated or explained; "the whole argument rested on a basis of conjecture"
  - hyperonyme : assumption, supposition, supposal ; glose : a hypothesis that is taken for granted; "any society is built upon certain assumptions"

### 96. `315d1ee4`

- mot français : « tâche » (nom)
- mot anglais : « job »
- indication jointe à la traduction : Mission
- sens visé :
  - lemmes anglais : problem, job
  - glose : a state of difficulty that needs to be resolved; "she and her husband are having problems"; "it is always a job to contact him"; "urban problems such as traffic congestion and smog"
  - hyperonyme : difficulty ; glose : a condition or state of affairs almost beyond one's ability to deal with and requiring great effort to bear or overcome; "grappling with financial difficulties"

### 97. `0e742668`

- mot français : « axe » (nom)
- mot anglais : « axle »
- indication jointe à la traduction : Pièce de fer ou de bois qui passe par le centre d’un corps et qui sert à faire tourner ce corps sur lui-même
- sens visé :
  - lemmes anglais : axle
  - glose : a shaft on which a wheel rotates
  - hyperonyme : shaft ; glose : a long rod or pole (especially the handle of an implement or the body of a weapon like a spear or arrow)

### 98. `80fa2ebb`

- mot français : « générosité » (nom)
- mot anglais : « generosity »
- indication jointe à la traduction : Disposition à donner plus qu’on n’est tenu de donner et à recevoir moins qu’on pourrait réclamer
- sens visé :
  - lemmes anglais : generosity, generousness
  - glose : the trait of being willing to give your money or time
  - hyperonyme : kindness ; glose : the quality of being warmhearted and considerate and humane and sympathetic

### 99. `3e8bb3e6`

- mot français : « agitateur » (nom)
- mot anglais : « stirrer »
- indication jointe à la traduction : Laboratoire
- sens visé :
  - lemmes anglais : scaremonger, stirrer
  - glose : a person who spreads frightening rumors and stirs up trouble
  - hyperonyme : alarmist ; glose : a person who alarms others needlessly

### 100. `1e110af4`

- mot français : « récréation » (nom)
- mot anglais : « diversion »
- indication jointe à la traduction : Occupation, exercice qui fait diversion au travail et qui sert de délassement.
- sens visé :
  - lemmes anglais : diversion, recreation
  - glose : an activity that diverts or amuses or stimulates; "scuba diving is provided as a diversion for tourists"; "for recreation he wrote poetry and solved crossword puzzles"; "drug abuse is often regarded as a form of recreation"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 101. `44cc5bfa`

- mot français : « sorcellerie » (nom)
- mot anglais : « sorcery »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : sorcery, black magic, black art, necromancy
  - glose : the belief in magical spells that harness occult forces or evil spirits to produce unnatural effects in the world
  - hyperonyme : magic, thaumaturgy ; glose : any art that invokes supernatural powers

### 102. `b159411d`

- mot français : « python » (nom)
- mot anglais : « python »
- indication jointe à la traduction : Serpent
- sens visé :
  - lemmes anglais : python
  - glose : large Old World boas
  - hyperonyme : boa ; glose : any of several chiefly tropical constrictors with vestigial hind limbs

### 103. `27271b98`

- mot français : « curry » (nom)
- mot anglais : « curry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : curry
  - glose : (East Indian cookery) a pungent dish of vegetables or meats flavored with curry powder and usually eaten with rice
  - hyperonyme : dish ; glose : a particular item of prepared food; "she prepared a special dish for dinner"

### 104. `ec064a6c`

- mot français : « ab » (nom)
- mot anglais : « ab »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : AB, type AB, group AB
  - glose : the blood group whose red cells carry both the A and B antigens
  - hyperonyme : blood group, blood type ; glose : human blood cells (usually just the red blood cells) that have the same antigens

### 105. `cdf1fe28`

- mot français : « transplant » (nom)
- mot anglais : « transplant »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : transplant, transplantation, organ transplant
  - glose : an operation moving an organ from one organism (the donor) to another (the recipient); "he had a kidney transplant"; "the long-term results of cardiac transplantation are now excellent"; "a child had a multiple organ transplant two months ago"
  - hyperonyme : operation, surgery, surgical operation, surgical procedure, surgical process ; glose : a medical procedure involving an incision with instruments; performed to repair damage or arrest disease in a living body; "they will schedule the operation as soon as an operating room is available"; "he died while undergoing surgery"

### 106. `95c2de1d`

- mot français : « contretemps » (nom)
- mot anglais : « contretemps »
- indication jointe à la traduction : Accident inopiné qui nuit au succès d’une affaire
- sens visé :
  - lemmes anglais : contretemps
  - glose : an awkward clash; "he tried to smooth over his contretemps with the policeman"
  - hyperonyme : brush, clash, encounter, skirmish ; glose : a minor short-term fight

### 107. `832f2ddf`

- mot français : « câble » (nom)
- mot anglais : « cable »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cable, cable length, cable's length
  - glose : a nautical unit of depth
  - hyperonyme : linear unit, linear measure ; glose : a unit of measurement of length

### 108. `eaf5da88`

- mot français : « enseignement » (nom)
- mot anglais : « teaching »
- indication jointe à la traduction : Action de transmettre des connaissances à un élève
- sens visé :
  - lemmes anglais : education, instruction, teaching, pedagogy, didactics, educational activity
  - glose : the activities of educating or instructing; activities that impart knowledge or skill; "he received no formal education"; "our instruction was carefully programmed"; "good classroom teaching is seldom rewarded"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 109. `c9c9eb2c`

- mot français : « assistance » (nom)
- mot anglais : « service »
- indication jointe à la traduction : Aide, secours
- sens visé :
  - lemmes anglais : Service, Robert William Service
  - glose : Canadian writer (born in England) who wrote about life in the Yukon Territory (1874-1958)
  - hyperonyme : (aucun)

### 110. `4aec809a`

- mot français : « attribut » (nom)
- mot anglais : « complement »
- indication jointe à la traduction : Fonction grammaticale qui attribue une qualité ou une propriété au moyen d’un verbe
- sens visé :
  - lemmes anglais : complement
  - glose : one of a series of enzymes in the blood serum that are part of the immune response
  - hyperonyme : enzyme ; glose : any of several complex proteins that are produced by cells and act as catalysts in specific biochemical reactions

### 111. `772ad3ff`

- mot français : « valet » (nom)
- mot anglais : « jack »
- indication jointe à la traduction : Carte
- sens visé :
  - lemmes anglais : jack, knave
  - glose : one of four face cards in a deck bearing a picture of a young prince
  - hyperonyme : face card, picture card, court card ; glose : one of the twelve cards in a deck bearing a picture of a face

### 112. `403504b7`

- mot français : « inhibiteur » (nom)
- mot anglais : « liner »
- indication jointe à la traduction : 1a
- sens visé :
  - lemmes anglais : liner, ocean liner
  - glose : a large commercial ship (especially one that carries passengers on a regular schedule)
  - hyperonyme : passenger ship ; glose : a ship built to carry passengers

### 113. `d8492e1e`

- mot français : « babiole » (nom)
- mot anglais : « bauble »
- indication jointe à la traduction : (Par extension) Chose de peu d’importance ou de peu de valeur, bagatelle, pacotille | (Vieilli) Jouet d’enfants
- sens visé :
  - lemmes anglais : bauble
  - glose : a mock scepter carried by a court jester
  - hyperonyme : scepter, sceptre, verge, wand ; glose : a ceremonial or emblematic staff

### 114. `3b9c18fe`

- mot français : « creux » (nom)
- mot anglais : « pit »
- indication jointe à la traduction : Concavité, trou
- sens visé :
  - lemmes anglais : pit, cavity
  - glose : a sizeable hole (usually in the ground); "they dug a pit to bury the body"
  - hyperonyme : hole, hollow ; glose : a depression hollowed out of solid matter

### 115. `bbc054d5`

- mot français : « voyage » (nom)
- mot anglais : « trip »
- indication jointe à la traduction : Action de se déplacer par un chemin plus ou moins long
- sens visé :
  - lemmes anglais : trip
  - glose : a hallucinatory experience induced by drugs; "an acid trip"
  - hyperonyme : hallucination ; glose : illusory perception; a common symptom of severe mental disorder

### 116. `2a693f8a`

- mot français : « emprisonnement » (nom)
- mot anglais : « imprisonment »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : imprisonment, internment
  - glose : the act of confining someone in a prison (or as if in a prison)
  - hyperonyme : confinement ; glose : the act of restraining of a person's liberty by confining them

### 117. `413c8df6`

- mot français : « gazole » (nom)
- mot anglais : « diesel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Diesel, Rudolf Diesel, Rudolf Christian Karl Diesel
  - glose : German engineer (born in France) who invented the diesel engine (1858-1913)
  - hyperonyme : (aucun)

### 118. `443e1889`

- mot français : « messie » (nom)
- mot anglais : « messiah »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Messiah
  - glose : the awaited king of the Jews; the promised and expected deliverer of the Jewish people
  - hyperonyme : (aucun)

### 119. `3650eeec`

- mot français : « cause » (nom)
- mot anglais : « question »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : question, head
  - glose : the subject matter at issue; "the question of disease merits serious discussion"; "under the head of minor Roman poets"
  - hyperonyme : subject, topic, theme ; glose : the subject matter of a conversation or discussion; "he didn't want to discuss that subject"; "it was a very sensitive topic"; "his letters were always on the theme of love"

### 120. `ca9c4e48`

- mot français : « désir » (nom)
- mot anglais : « want »
- indication jointe à la traduction : Action de désirer
- sens visé :
  - lemmes anglais : need, want
  - glose : anything that is necessary but lacking; "he had sufficient means to meet his simple needs"; "I tried to supply his wants"
  - hyperonyme : necessity, essential, requirement, requisite, necessary ; glose : anything indispensable; "food and shelter are necessities of life"; "the essentials of the good life"; "allow farmers to buy their requirements under favorable conditions"; "a place where the requisites of water fuel and fodder can be obtained"

### 121. `6a0fadf0`

- mot français : « calcédoine » (nom)
- mot anglais : « chalcedony »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : chalcedony, calcedony
  - glose : a milky or greyish translucent to transparent quartz
  - hyperonyme : quartz ; glose : a hard glossy mineral consisting of silicon dioxide in crystal form; present in most rocks (especially sandstone and granite); yellow sand is quartz with iron oxide impurities
  - hyperonyme : transparent gem ; glose : a gemstone having the property of transmitting light without serious diffusion

### 122. `e8c8b938`

- mot français : « gaule » (nom)
- mot anglais : « spar »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : spar
  - glose : any of various nonmetallic minerals (calcite or feldspar) that are light in color and transparent or translucent and cleavable
  - hyperonyme : mineral ; glose : solid homogeneous inorganic substances occurring in nature having a definite chemical composition

### 123. `3a8760c5`

- mot français : « composition » (nom)
- mot anglais : « composition »
- indication jointe à la traduction : (Linguistique) Juxtaposition de deux mots pour en former un nouveau | (Mathématiques) Opération sur les fonctions | Action de composer quelque chose | Action de composer un ouvrage de l’esprit | Action de mélanger certaines substances, et du résultat de cette action | Devoir que fait un écolier | Ensemble des modifications que s’impose un comédien pour interpréter un personnage | Ouvrage d’un écrivain ou d’un artiste | Préparation faite pour imiter certaines choses | Résultat de cette action de composer
- sens visé :
  - lemmes anglais : composition, composing
  - glose : the spatial property resulting from the arrangement of parts in relation to each other and to the whole; "harmonious composition is essential in a serious work of art"
  - hyperonyme : placement, arrangement ; glose : the spatial property of the way in which something is placed; "the arrangement of the furniture"; "the placement of the chairs"

### 124. `27fb811b`

- mot français : « mimétisme » (nom)
- mot anglais : « mimicry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : apery, mimicry
  - glose : the act of mimicking; imitative behavior
  - hyperonyme : impersonation, personation ; glose : imitating the mannerisms of another person

### 125. `590489a2`

- mot français : « manche » (nom)
- mot anglais : « set »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Set, Seth
  - glose : evil Egyptian god with the head of a beast that has high square ears and a long snout; brother and murderer of Osiris
  - hyperonyme : (aucun)

### 126. `2d21aaf3`

- mot français : « territoire » (nom)
- mot anglais : « turf »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : turf
  - glose : range of jurisdiction or influence; "a bureaucracy...chiefly concerned with turf...and protecting the retirement system"
  - hyperonyme : jurisdiction ; glose : in law; the territory within which power can be exercised

### 127. `e37df141`

- mot français : « sceau » (nom)
- mot anglais : « seal »
- indication jointe à la traduction : Cachet officiel gravé en creux | Empreinte de cire
- sens visé :
  - lemmes anglais : seal
  - glose : any of numerous marine mammals that come on shore to breed; chiefly of cold regions
  - hyperonyme : pinniped mammal, pinniped, pinnatiped ; glose : aquatic carnivorous mammal having a streamlined body specialized for swimming with limbs modified as flippers

### 128. `b8034f58`

- mot français : « méthode » (nom)
- mot anglais : « technique »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : proficiency, technique
  - glose : skillfulness in the command of fundamentals deriving from practice and familiarity; "practice greatly improves proficiency"
  - hyperonyme : skillfulness ; glose : the state of being cognitively skillful

### 129. `c763c9a0`

- mot français : « heures supplémentaires » (nom)
- mot anglais : « overtime »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : overtime, extra time
  - glose : playing time beyond regulation, to break a tie
  - hyperonyme : time period, period of time, period ; glose : an amount of time; "a time period of 30 years"; "hastened the period of time of his recovery"; "Picasso's blue period"

### 130. `7f3566d7`

- mot français : « disharmonie » (nom)
- mot anglais : « disharmony »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : disharmony, inharmoniousness
  - glose : a lack of harmony
  - hyperonyme : dissonance ; glose : disagreeable sounds

### 131. `dc2b4261`

- mot français : « tâche » (nom)
- mot anglais : « job »
- indication jointe à la traduction : Mission
- sens visé :
  - lemmes anglais : Job, Book of Job
  - glose : a book in the Old Testament containing Job's pleas to God about his afflictions and God's reply
  - hyperonyme : (aucun)

### 132. `181fff04`

- mot français : « crique » (nom)
- mot anglais : « inlet »
- indication jointe à la traduction : Petite baie, partie du rivage qui forme dans les terres un enfoncement où de petits bateaux peuvent se mettre à l’abri.
- sens visé :
  - lemmes anglais : intake, inlet
  - glose : an opening through which fluid is admitted to a tube or container
  - hyperonyme : opening ; glose : a vacant or unobstructed space that is man-made; "they left a small opening for the cat at the bottom of the door"

### 133. `83343aee`

- mot français : « bassine » (nom)
- mot anglais : « tub »
- indication jointe à la traduction : Ce que contient ce récipient. | Sorte de bassin en métal, large et profond
- sens visé :
  - lemmes anglais : tub, vat
  - glose : a large open vessel for holding or storing liquids
  - hyperonyme : vessel ; glose : an object used as a container (especially for liquids)

### 134. `cf83bad4`

- mot français : « pilier » (nom)
- mot anglais : « column »
- indication jointe à la traduction : (Architecture) (Maçonnerie) Ouvrage de maçonnerie en forme de grosse colonne ronde, carrée, etc.
- sens visé :
  - lemmes anglais : column, pillar
  - glose : (architecture) a tall vertical cylindrical structure standing upright and used to support a structure
  - hyperonyme : upright, vertical ; glose : a vertical structural member as a post or stake; "the ball sailed between the uprights"

### 135. `84816ea5`

- mot français : « dépression » (nom)
- mot anglais : « blue devils »
- indication jointe à la traduction : Affaiblissement de l’énergie physique ou morale
- sens visé :
  - lemmes anglais : blues, blue devils, megrims, vapors, vapours
  - glose : a state of depression; "he had a bad case of the blues"
  - hyperonyme : depression ; glose : a mental state characterized by a pessimistic sense of inadequacy and a despondent lack of activity

### 136. `5800a444`

- mot français : « capteur » (nom)
- mot anglais : « sensor »
- indication jointe à la traduction : Appareil destiné à capter | Capteur électronique | Télédétection spatiale
- sens visé :
  - lemmes anglais : detector, sensor, sensing element
  - glose : any device that receives a signal or stimulus (as heat or pressure or light or motion etc.) and responds to it in a distinctive manner
  - hyperonyme : device ; glose : an instrumentality invented for a particular purpose; "the device is small enough to wear on your wrist"; "a device intended to conserve water"

### 137. `d9883188`

- mot français : « ab » (nom)
- mot anglais : « Ab »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : AB, type AB, group AB
  - glose : the blood group whose red cells carry both the A and B antigens
  - hyperonyme : blood group, blood type ; glose : human blood cells (usually just the red blood cells) that have the same antigens

### 138. `9ad6f665`

- mot français : « pierre » (nom)
- mot anglais : « stone »
- indication jointe à la traduction : roche
- sens visé :
  - lemmes anglais : Stone, Oliver Stone
  - glose : United States filmmaker (born in 1946)
  - hyperonyme : (aucun)

### 139. `3686f2e3`

- mot français : « embarras » (nom)
- mot anglais : « embarrassment »
- indication jointe à la traduction : (Absolument) Manque d’argent, pénurie. | Ce qui embarrasse ou résultat de l’action d’embarrasser. | Gêne, malaise que cause la nécessité d’agir ou de parler, lorsqu’on ne sait que faire ni que dire.
- sens visé :
  - lemmes anglais : overplus, plethora, superfluity, embarrassment
  - glose : extreme excess; "an embarrassment of riches"
  - hyperonyme : excess, excessiveness, inordinateness ; glose : immoderation as a consequence of going beyond sufficient or permitted limits

### 140. `9ac70782`

- mot français : « inspection » (nom)
- mot anglais : « inspection »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : inspection, review
  - glose : a formal or official examination; "the platoon stood ready for review"; "we had to wait for the inspection before we could use the elevator"
  - hyperonyme : examination, scrutiny ; glose : the act of examining something closely (as for mistakes)

### 141. `374362a2`

- mot français : « Nord-Est » (nom)
- mot anglais : « Northeast »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : northeast, nor'-east, northeastward, NE
  - glose : the compass point midway between north and east; at 45 degrees
  - hyperonyme : compass point, point ; glose : any of 32 horizontal directions indicated on the card of a compass; "he checked the point on his compass"

### 142. `bc2182f6`

- mot français : « cuisinière » (nom)
- mot anglais : « cook »
- indication jointe à la traduction : Celle qui cuisine
- sens visé :
  - lemmes anglais : cook
  - glose : someone who cooks food
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills

### 143. `67fc3610`

- mot français : « expat » (nom)
- mot anglais : « expat »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : exile, expatriate, expat
  - glose : a person who is voluntarily absent from home or country; "American expatriates"
  - hyperonyme : absentee ; glose : one that is absent or not in residence

### 144. `06573412`

- mot français : « mécène » (nom)
- mot anglais : « patron »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : patron
  - glose : the proprietor of an inn
  - hyperonyme : owner, proprietor ; glose : (law) someone who owns (is legal possessor of) a business; "he is the owner of a chain of restaurants"

### 145. `145f3f2d`

- mot français : « Lab » (nom)
- mot anglais : « Lab »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : lab, laboratory, research lab, research laboratory, science lab, science laboratory
  - glose : a workplace for the conduct of scientific research
  - hyperonyme : workplace, work ; glose : a place where work is done; "he arrived at work early today"

### 146. `0b9d758c`

- mot français : « chapeau melon » (nom)
- mot anglais : « bowler hat »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bowler hat, bowler, derby hat, derby, plug hat
  - glose : a felt hat that is round and hard with a narrow brim
  - hyperonyme : hat, chapeau, lid ; glose : headdress that protects the head from bad weather; has shaped crown and usually a brim

### 147. `16c83c10`

- mot français : « proportion » (nom)
- mot anglais : « proportion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : symmetry, proportion
  - glose : balance among the parts of something
  - hyperonyme : balance, equilibrium, equipoise, counterbalance ; glose : equality of distribution

### 148. `a2445118`

- mot français : « unité » (nom)
- mot anglais : « unit »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : unit, social unit
  - glose : an organization regarded as part of a larger social group; "the coach said the offensive unit did a good job"; "after the battle the soldier had trouble rejoining his unit"
  - hyperonyme : organization, organisation ; glose : a group of people who work together

### 149. `12c8a684`

- mot français : « épaule » (nom)
- mot anglais : « shoulder »
- indication jointe à la traduction : haut du bras | symbole de la solidité d’un caractère
- sens visé :
  - lemmes anglais : shoulder
  - glose : the part of a garment that covers or fits over the shoulder; "an ornamental gold braid on the shoulder of his uniform"
  - hyperonyme : cloth covering ; glose : a covering made of cloth

### 150. `5f43d9fb`

- mot français : « tentative » (nom)
- mot anglais : « try »
- indication jointe à la traduction : action par laquelle on tente
- sens visé :
  - lemmes anglais : attempt, effort, endeavor, endeavour, try
  - glose : earnest and conscientious activity intended to do or accomplish something; "made an effort to cover all the reading material"; "wished him luck in his endeavor"; "she gave it a good try"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 151. `064fa826`

- mot français : « collège » (nom)
- mot anglais : « middle school »
- indication jointe à la traduction : Établissement d’enseignement secondaire du premier cycle
- sens visé :
  - lemmes anglais : secondary school, lyceum, lycee, Gymnasium, middle school
  - glose : a school for students intermediate between elementary school and college; usually grades 9 to 12
  - hyperonyme : school ; glose : an educational institution; "the school was founded in 1900"

### 152. `33ed0db1`

- mot français : « céramique » (nom)
- mot anglais : « ceramic »
- indication jointe à la traduction : Matériau
- sens visé :
  - lemmes anglais : ceramic
  - glose : an artifact made of hard brittle material produced from nonmetallic minerals by firing at high temperatures
  - hyperonyme : instrumentality, instrumentation ; glose : an artifact (or system of artifacts) that is instrumental in accomplishing some end

### 153. `7418735f`

- mot français : « bosse » (nom)
- mot anglais : « dent »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dent
  - glose : an appreciable consequence (especially a lessening); "it made a dent in my bank account"
  - hyperonyme : consequence, effect, outcome, result, event, issue, upshot ; glose : a phenomenon that follows and is caused by some previous phenomenon; "the magnetic effect was greater when the rod was lengthwise"; "his decision had depressing consequences for business"; "he acted very wise after the event"

### 154. `3d9697bd`

- mot français : « page » (nom)
- mot anglais : « page »
- indication jointe à la traduction : (Informatique) Page de mémoire dans la mémoire paginée. | (Par analogie) (Par ellipse) Page web, élément contenu dans un site internet. | (Par métonymie) (Imprimerie) Impression contenue dans la page même. | (Sens figuré) Moment, haut fait. | Contenu de la page considéré sous le rapport littéraire. | Face d’une feuille de papier, de parchemin, de vélin, servant à l’écriture ou à l’impression. | Écriture.
- sens visé :
  - lemmes anglais : Page, Thomas Nelson Page
  - glose : United States diplomat and writer about the Old South (1853-1922)
  - hyperonyme : (aucun)

### 155. `c620603f`

- mot français : « fils de pute » (nom)
- mot anglais : « motherfucker »
- indication jointe à la traduction : Personne méprisable
- sens visé :
  - lemmes anglais : asshole, bastard, cocksucker, dickhead, shit, mother fucker, motherfucker, prick, whoreson, son of a bitch, SOB
  - glose : insulting terms of address for people who are stupid or irritating or ridiculous
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 156. `9b5cf4a0`

- mot français : « accouchement » (nom)
- mot anglais : « labor »
- indication jointe à la traduction : (Reproduction) Action d’accoucher
- sens visé :
  - lemmes anglais : British Labour Party, Labour Party, Labour, Labor
  - glose : a political party formed in Great Britain in 1900; characterized by the promotion of labor's interests and formerly the socialization of key industries
  - hyperonyme : labor party, labour party ; glose : a left-of-center political party formed to represent the interest of ordinary working people

### 157. `0c309e9d`

- mot français : « osselet » (nom)
- mot anglais : « bonelet »
- indication jointe à la traduction : anatomie
- sens visé :
  - lemmes anglais : ossicle, bonelet, ossiculum
  - glose : a small bone; especially one in the middle ear
  - hyperonyme : bone, os ; glose : rigid connective tissue that makes up the skeleton of vertebrates

### 158. `8ac59eba`

- mot français : « avril » (nom)
- mot anglais : « April »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : April, Apr
  - glose : the month following March and preceding May
  - hyperonyme : Gregorian calendar month ; glose : a month in the Gregorian calendar

### 159. `31d839b0`

- mot français : « charge » (nom)
- mot anglais : « charge »
- indication jointe à la traduction : ce dont on est chargé : magistrature, poste | héraldique | lourde attaque contre un ennemi
- sens visé :
  - lemmes anglais : accusation, charge
  - glose : an assertion that someone is guilty of a fault or offence; "the newspaper published charges that Jones was guilty of drunken driving"
  - hyperonyme : assertion, averment, asseveration ; glose : a declaration that is made emphatically (as if no supporting evidence were necessary)

### 160. `e9a14fdf`

- mot français : « golfe » (nom)
- mot anglais : « gulf »
- indication jointe à la traduction : baie marine, large ou profonde
- sens visé :
  - lemmes anglais : gulf
  - glose : an arm of a sea or ocean partly enclosed by land; larger than a bay
  - hyperonyme : body of water, water ; glose : the part of the earth's surface covered with water (such as a river or lake or ocean); "they invaded our territorial waters"; "they were sitting by the water's edge"

### 161. `d6be0a52`

- mot français : « stand » (nom)
- mot anglais : « stand »
- indication jointe à la traduction : Présentoir, étalage | Tablette ou support
- sens visé :
  - lemmes anglais : bandstand, outdoor stage, stand
  - glose : a platform where a (brass) band can play in the open air
  - hyperonyme : platform ; glose : a raised horizontal surface; "the speaker mounted the platform"

### 162. `f7e3e4dd`

- mot français : « Hongrois » (nom)
- mot anglais : « Magyar »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Hungarian, Magyar
  - glose : the official language of Hungary (also spoken in Rumania); belongs to the Ugric family of languages
  - hyperonyme : Ugric, Ugrian ; glose : one of the two branches of the Finno-Ugric family of languages; spoken in Hungary and northwestern Siberia

### 163. `f795e4c6`

- mot français : « sabbat » (nom)
- mot anglais : « sabbath »
- indication jointe à la traduction : assemblée démoniaque
- sens visé :
  - lemmes anglais : Sabbath
  - glose : a day of rest and worship: Sunday for most Christians; Saturday for the Jews and a few Christians; Friday for Muslims
  - hyperonyme : rest day, day of rest ; glose : a day set aside for rest

### 164. `6acacdb7`

- mot français : « python » (nom)
- mot anglais : « Python »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : python
  - glose : large Old World boas
  - hyperonyme : boa ; glose : any of several chiefly tropical constrictors with vestigial hind limbs

### 165. `85549087`

- mot français : « échantillonnage » (nom)
- mot anglais : « sampling »
- indication jointe à la traduction : Action d’échantillonner
- sens visé :
  - lemmes anglais : sample distribution, sample, sampling
  - glose : items selected at random from a population and used to test hypotheses about the population
  - hyperonyme : distribution, statistical distribution ; glose : (statistics) an arrangement of values of a variable showing their observed or theoretical frequency of occurrence

### 166. `1f079106`

- mot français : « accommodation » (nom)
- mot anglais : « acclimation »
- indication jointe à la traduction : Adaptation à un milieu de vie
- sens visé :
  - lemmes anglais : acclimatization, acclimatisation, acclimation
  - glose : adaptation to a new climate (a new temperature or altitude or environment)
  - hyperonyme : adaptation, adaption, adjustment ; glose : the process of adapting to something (such as environmental conditions)

### 167. `424babb0`

- mot français : « fretin » (nom)
- mot anglais : « small fry »
- indication jointe à la traduction : chose peu importante
- sens visé :
  - lemmes anglais : pip-squeak, squirt, small fry
  - glose : someone who is small and insignificant
  - hyperonyme : cipher, cypher, nobody, nonentity ; glose : a person of no influence

### 168. `2a059cd4`

- mot français : « transmission » (nom)
- mot anglais : « transmission »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : transmission
  - glose : communication by means of transmitted signals
  - hyperonyme : communication, communicating ; glose : the activity of communicating; the activity of conveying information; "they could not act without official communication from Moscow"

### 169. `43c2faf9`

- mot français : « capitaine de vaisseau » (nom)
- mot anglais : « captain »
- indication jointe à la traduction : Grade OF-5 de la marine
- sens visé :
  - lemmes anglais : captain, skipper
  - glose : the naval officer in command of a military ship
  - hyperonyme : commissioned naval officer ; glose : a commissioned officer in the navy

### 170. `5ed78133`

- mot français : « ascétisme » (nom)
- mot anglais : « asceticism »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : asceticism, ascesis
  - glose : rigorous self-denial and active self-restraint
  - hyperonyme : self-denial, self-discipline, self-control ; glose : the act of denying yourself; controlling your impulses

### 171. `2f4aad81`

- mot français : « profusion » (nom)
- mot anglais : « excess »
- indication jointe à la traduction : Excès
- sens visé :
  - lemmes anglais : excess, surplus, surplusage, nimiety
  - glose : a quantity much larger than is needed
  - hyperonyme : overabundance, overmuch, overmuchness, superabundance ; glose : a quantity that is more than what is appropriate; "four-year-olds have an overabundance of energy"; "we received an inundation of email"

### 172. `c4e2ac08`

- mot français : « anneau » (nom)
- mot anglais : « ring »
- indication jointe à la traduction : (Algèbre) Structure algébrique | (Astronomie) Anneau planétaire | (Géométrie) Figure plane délimitée par deux cercles concentriques | Bague | Cercle fait d’une matière dure et qui sert à attacher quelque chose | Quelque chose qui rappelle cette forme
- sens visé :
  - lemmes anglais : ring, halo, annulus, doughnut, anchor ring
  - glose : a toroidal shape; "a ring of ships in the harbor"; "a halo of smoke"
  - hyperonyme : toroid ; glose : the doughnut-shaped object enclosed by a torus

### 173. `f1bdb14f`

- mot français : « révélation » (nom)
- mot anglais : « revelation »
- indication jointe à la traduction : Action de révéler. | Chose révélée par Dieu. | Communications supposées des païens avec leurs dieux. | Enseignement direct ou inspiration par lesquels Dieu a fait connaître ses mystères, sa volonté, sa venue, etc. | Fait inattendu que l’on apprend soudain, ou qui, une fois connu en explique un grand nombre d’autres. | Informations, orales ou écrites, qui expliquent des événements obscurs, ou font connaître des faits nouveaux. | Manifestation directe de la pensée et de la volonté divines. | Manifestation soudaine des qualités, d'un talent qu’on ignorait, chez quelqu'un.
- sens visé :
  - lemmes anglais : disclosure, revelation, revealing
  - glose : the speech act of making something evident
  - hyperonyme : speech act ; glose : the use of language to perform some act

### 174. `c645bfdf`

- mot français : « directeur » (nom)
- mot anglais : « administrator »
- indication jointe à la traduction : Personne qui dirige un établissement, un service
- sens visé :
  - lemmes anglais : administrator, decision maker
  - glose : someone who administers a business
  - hyperonyme : head, chief, top dog ; glose : a person who is in charge; "the head of the whole operation"

### 175. `1a30329f`

- mot français : « récréation » (nom)
- mot anglais : « recreation »
- indication jointe à la traduction : Dans les maisons d’éducation, temps accordé aux élèves, pour se délasser, pour se divertir. | Divers ouvrages où l’on tire de la science des sujets de récréation. | Occupation, exercice qui fait diversion au travail et qui sert de délassement.
- sens visé :
  - lemmes anglais : diversion, recreation
  - glose : an activity that diverts or amuses or stimulates; "scuba diving is provided as a diversion for tourists"; "for recreation he wrote poetry and solved crossword puzzles"; "drug abuse is often regarded as a form of recreation"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 176. `ebd0aa03`

- mot français : « ensorceleur » (nom)
- mot anglais : « enchanter »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : enchanter
  - glose : a sorcerer or magician
  - hyperonyme : sorcerer, magician, wizard, necromancer, thaumaturge, thaumaturgist ; glose : one who practices magic or sorcery

### 177. `d108a432`

- mot français : « wattage » (nom)
- mot anglais : « wattage »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : electrical power, electric power, wattage
  - glose : the product of voltage and current
  - hyperonyme : power ; glose : (physics) the rate of doing work; measured in watts (= joules/second)

### 178. `0cac4868`

- mot français : « coulisse » (nom)
- mot anglais : « groove »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : groove, vallecula
  - glose : (anatomy) any furrow or channel on a bodily structure or part
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 179. `48c1b64e`

- mot français : « défaut » (nom)
- mot anglais : « flaw »
- indication jointe à la traduction : (Arts) Parties faibles ou défectueuses | Imperfection morale | Imperfection physique
- sens visé :
  - lemmes anglais : defect, fault, flaw
  - glose : an imperfection in an object or machine; "a flaw caused the crystal to shatter"; "if there are any defects you should send it back to the manufacturer"
  - hyperonyme : imperfection, imperfectness ; glose : the state or an instance of being imperfect

### 180. `07cd8587`

- mot français : « méfait » (nom)
- mot anglais : « malfeasance »
- indication jointe à la traduction : mauvaise action
- sens visé :
  - lemmes anglais : malfeasance
  - glose : wrongful conduct by a public official
  - hyperonyme : wrongdoing, wrongful conduct, misconduct, actus reus ; glose : activity that transgresses moral or civil law; "he denied any wrongdoing"

### 181. `0bddb056`

- mot français : « bois » (nom)
- mot anglais : « forest »
- indication jointe à la traduction : Ensemble d’arbres assez proches
- sens visé :
  - lemmes anglais : forest, woodland, timberland, timber
  - glose : land that is covered with trees and shrubs
  - hyperonyme : biome ; glose : a major biotic community characterized by the dominant forms of plant life and the prevailing climate
  - hyperonyme : land, dry land, earth, ground, solid ground, terra firma ; glose : the solid part of the earth's surface; "the plane turned away from the sea and moved back over land"; "the earth shook for several minutes"; "he dropped the logs on the ground"

### 182. `6f812629`

- mot français : « couverture » (nom)
- mot anglais : « blanket »
- indication jointe à la traduction : Grande pièce d’étoffe épaisse
- sens visé :
  - lemmes anglais : blanket, cover
  - glose : bedding that keeps a person warm in bed; "he pulled the covers over his head and went to sleep"
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 183. `c9734156`

- mot français : « camarade » (nom)
- mot anglais : « fellow »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : mate, fellow
  - glose : one of a pair; "he lost the mate to his shoe"; "one eye was blue but its fellow was brown"
  - hyperonyme : singleton ; glose : a single object (as distinguished from a pair)

### 184. `db7dcb0b`

- mot français : « juxtaposition » (nom)
- mot anglais : « juxtaposition »
- indication jointe à la traduction : 1 et 2
- sens visé :
  - lemmes anglais : juxtaposition
  - glose : a side-by-side position
  - hyperonyme : position, place ; glose : the particular portion of space occupied by something; "he put the lamp back in its place"

### 185. `4debf94e`

- mot français : « timon » (nom)
- mot anglais : « pole »
- indication jointe à la traduction : Pièce d’attelage
- sens visé :
  - lemmes anglais : Pole
  - glose : a native or inhabitant of Poland
  - hyperonyme : European ; glose : a native or inhabitant of Europe

### 186. `d573dfae`

- mot français : « arête » (nom)
- mot anglais : « ridge »
- indication jointe à la traduction : Ligne formée par la réunion de deux surfaces inclinées l’une sur l’autre.
- sens visé :
  - lemmes anglais : ridge
  - glose : a long narrow natural elevation on the floor of the ocean
  - hyperonyme : geological formation, formation ; glose : (geology) the geological features of the earth

### 187. `2e1b6685`

- mot français : « stratification » (nom)
- mot anglais : « stratification »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : stratification
  - glose : a layered configuration
  - hyperonyme : shape, form, configuration, contour, conformation ; glose : any spatial attributes (especially as defined by outline); "he could barely make out their shapes"

### 188. `a53ada3f`

- mot français : « remarque » (nom)
- mot anglais : « comment »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : comment, commentary
  - glose : a written explanation or criticism or illustration that is added to a book or other textual material; "he wrote an extended comment on the proposal"
  - hyperonyme : statement ; glose : a message that is stated or declared; a communication (oral or written) setting forth particulars or facts etc; "according to his statement he was in London on that day"

### 189. `f721dc6e`

- mot français : « défaillance » (nom)
- mot anglais : « faint »
- indication jointe à la traduction : Perte momentanée des forces physiques accompagnée souvent d’une perte de connaissance.
- sens visé :
  - lemmes anglais : faint, swoon, syncope, deliquium
  - glose : a spontaneous loss of consciousness caused by insufficient blood to the brain
  - hyperonyme : loss of consciousness ; glose : the occurrence of a loss of the ability to perceive and respond

### 190. `347767f2`

- mot français : « convoi » (nom)
- mot anglais : « convoy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : convoy
  - glose : a procession of land vehicles traveling together
  - hyperonyme : procession ; glose : the group action of a collection of people or animals or vehicles moving ahead in more or less regular formation; "processions were forbidden"

### 191. `a7b671ec`

- mot français : « noyau » (nom)
- mot anglais : « core »
- indication jointe à la traduction : (Mathématiques) Algèbre linéaire
- sens visé :
  - lemmes anglais : core
  - glose : the chamber of a nuclear reactor containing the fissile material where the reaction takes place
  - hyperonyme : chamber ; glose : a natural or artificial enclosed space

### 192. `7e644a25`

- mot français : « bois » (nom)
- mot anglais : « timber »
- indication jointe à la traduction : Substance dure et fibreuse des arbres
- sens visé :
  - lemmes anglais : timber
  - glose : a beam made of wood
  - hyperonyme : beam ; glose : long thick piece of wood or metal or concrete, etc., used in construction

### 193. `d24efb8c`

- mot français : « bunker » (nom)
- mot anglais : « bunker »
- indication jointe à la traduction : (Golf) Fosse de sable artificielle | (Militaire) casemate
- sens visé :
  - lemmes anglais : bunker, dugout
  - glose : a fortification of earth; mostly or entirely below ground
  - hyperonyme : fortification, munition ; glose : defensive structure consisting of walls or mounds built around a stronghold to strengthen it

### 194. `b485edc6`

- mot français : « romani » (nom)
- mot anglais : « Romany »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Gypsy, Gipsy, Romany, Rommany, Romani, Roma, Bohemian
  - glose : a member of a people with dark skin and hair who speak Romany and who traditionally live by seasonal work and fortunetelling; they are believed to have originated in northern India but now are living on all continents (but mostly in Europe, North Africa, and North America)
  - hyperonyme : Indian ; glose : a native or inhabitant of India

### 195. `60240d31`

- mot français : « épiscopal » (nom)
- mot anglais : « episcopalian »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Episcopalian
  - glose : a member of the Episcopal church
  - hyperonyme : Protestant ; glose : an adherent of Protestantism

### 196. `c76c60a3`

- mot français : « floraison » (nom)
- mot anglais : « flowering »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : blossoming, flowering, florescence, inflorescence, anthesis, efflorescence
  - glose : the time and process of budding and unfolding of blossoms
  - hyperonyme : growth, growing, maturation, development, ontogeny, ontogenesis ; glose : (biology) the process of an individual organism growing organically; a purely biological unfolding of events involved in an organism changing gradually from a simple to a more complex level; "he proposed an indicator of osseous development in children"

### 197. `d98c3381`

- mot français : « notation » (nom)
- mot anglais : « credit rating »
- indication jointe à la traduction : Notation qualitative d'une société ou d’un titre émis par une société.
- sens visé :
  - lemmes anglais : credit rating, credit
  - glose : an estimate, based on previous dealings, of a person's or an organization's ability to fulfill their financial commitments
  - hyperonyme : estimate, estimation, approximation, idea ; glose : an approximate calculation of quantity or degree or worth; "an estimate of what it would cost"; "a rough idea how long it would take"

### 198. `c092e57e`

- mot français : « éclat » (nom)
- mot anglais : « splinter »
- indication jointe à la traduction : Partie détachée brusquement d’un corps qui éclate
- sens visé :
  - lemmes anglais : splinter, sliver
  - glose : a small thin sharp bit or wood or glass or metal; "he got a splinter in his finger"; "it broke into slivers"
  - hyperonyme : bit, chip, flake, fleck, scrap ; glose : a small fragment of something broken off from the whole; "a bit of rock caught him in the eye"

### 199. `23291845`

- mot français : « épistolier » (nom)
- mot anglais : « letter writer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : correspondent, letter writer
  - glose : someone who communicates by means of letters
  - hyperonyme : communicator ; glose : a person who communicates with others

### 200. `a6b0e477`

- mot français : « effort » (nom)
- mot anglais : « load »
- indication jointe à la traduction : Pression exercée par un corps
- sens visé :
  - lemmes anglais : load
  - glose : the power output of a generator or power plant
  - hyperonyme : electrical power, electric power, wattage ; glose : the product of voltage and current

### 201. `17395d41`

- mot français : « Géant » (nom)
- mot anglais : « Giant »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : giant, goliath, behemoth, monster, colossus
  - glose : someone or something that is abnormally large and powerful
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 202. `037e08be`

- mot français : « camarilla » (nom)
- mot anglais : « camarilla »
- indication jointe à la traduction : coterie, clique
- sens visé :
  - lemmes anglais : cabal, faction, junto, camarilla
  - glose : a clique (often secret) that seeks power usually through intrigue
  - hyperonyme : clique, coterie, ingroup, inner circle, pack, camp ; glose : an exclusive circle of people with a common purpose

### 203. `946e2f8f`

- mot français : « amphisbène » (nom)
- mot anglais : « amphisbaena »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Amphisbaena, genus Amphisbaena, Amphisbaenia, genus Amphisbaenia
  - glose : type genus of the Amphisbaenidae
  - hyperonyme : reptile genus ; glose : a genus of reptiles

### 204. `ff1138db`

- mot français : « rachat » (nom)
- mot anglais : « repurchase »
- indication jointe à la traduction : Action de racheter
- sens visé :
  - lemmes anglais : redemption, repurchase, buyback
  - glose : the act of purchasing back something previously sold
  - hyperonyme : purchase ; glose : the acquisition of something for payment; "they closed the purchase with a handshake"

### 205. `89557774`

- mot français : « vaccin » (nom)
- mot anglais : « jab »
- indication jointe à la traduction : (Par métonymie) L’inoculation elle-même, la vaccination.
- sens visé :
  - lemmes anglais : jab, jabbing, poke, poking, thrust, thrusting
  - glose : a sharp hand gesture (resembling a blow); "he warned me with a jab with his finger"; "he made a thrusting motion with his fist"
  - hyperonyme : gesture ; glose : motion of hands or body to emphasize or help to express a thought or feeling

### 206. `3de61b4f`

- mot français : « calicot » (nom)
- mot anglais : « caulk »
- indication jointe à la traduction : Toile de coton
- sens visé :
  - lemmes anglais : caulk, caulking
  - glose : a waterproof filler and sealant that is used in building and repair to make watertight
  - hyperonyme : sealant, sealer ; glose : a kind of sealing material that is used to form a hard coating on a porous surface (as a coat of paint or varnish used to size a surface)

### 207. `8f87b0a2`

- mot français : « infection » (nom)
- mot anglais : « infection »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : contagion, infection
  - glose : the communication of an attitude or emotional state among a number of people; "a contagion of mirth"; "the infection of his enthusiasm for poetry"
  - hyperonyme : communication ; glose : something that is communicated by or to or between people or groups

### 208. `7d5c47a1`

- mot français : « fossé » (nom)
- mot anglais : « chasm »
- indication jointe à la traduction : séparation
- sens visé :
  - lemmes anglais : chasm
  - glose : a deep opening in the earth's surface
  - hyperonyme : opening, gap ; glose : an open or empty space in or between things; "there was a small opening between the trees"; "the explosion made a gap in the wall"

### 209. `c59501f5`

- mot français : « député » (nom)
- mot anglais : « congressman »
- indication jointe à la traduction : (France) (Canada)Selon les régimes, personne élue comme représentant d’une nation pour faire partie de la chambre basse ou unique du parlement.
- sens visé :
  - lemmes anglais : congressman, congresswoman, representative
  - glose : a member of the United States House of Representatives
  - hyperonyme : legislator ; glose : someone who makes or enacts laws

### 210. `fc35e6f9`

- mot français : « mars » (nom)
- mot anglais : « March »
- indication jointe à la traduction : Troisième mois
- sens visé :
  - lemmes anglais : march
  - glose : a steady advance; "the march of science"; "the march of time"
  - hyperonyme : progress, progression, procession, advance, advancement, forward motion, onward motion ; glose : the act of moving forward (as toward a goal)

### 211. `921269e2`

- mot français : « avènement » (nom)
- mot anglais : « coming »
- indication jointe à la traduction : Venue de Jésus-Christ sur terre.
- sens visé :
  - lemmes anglais : approach, approaching, coming
  - glose : the temporal property of becoming nearer in time; "the approach of winter"
  - hyperonyme : timing ; glose : the time when something happens

### 212. `bc39cab6`

- mot français : « bourgeon » (nom)
- mot anglais : « acne »
- indication jointe à la traduction : Bouton d’acnée
- sens visé :
  - lemmes anglais : acne
  - glose : an inflammatory disease involving the sebaceous glands of the skin; characterized by papules or pustules or comedones
  - hyperonyme : inflammatory disease ; glose : a disease characterized by inflammation
  - hyperonyme : skin disease, disease of the skin, skin disorder ; glose : a disease affecting the skin

### 213. `d3f0f296`

- mot français : « émission » (nom)
- mot anglais : « show »
- indication jointe à la traduction : Présentation par la radio ou par la télévision
- sens visé :
  - lemmes anglais : display, show
  - glose : something intended to communicate a particular impression; "made a display of strength"; "a show of impatience"; "a good show of looking interested"
  - hyperonyme : demonstration, demo ; glose : a visual presentation showing how something works; "the lecture was accompanied by dramatic demonstrations"; "the lecturer shot off a pistol as a demonstration of the startle response"

### 214. `4c62b6d5`

- mot français : « héroïne » (nom)
- mot anglais : « hero »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Hero
  - glose : (Greek mythology) priestess of Aphrodite who killed herself when her lover Leander drowned while trying to swim the Hellespont to see her
  - hyperonyme : (aucun)

### 215. `328cea19`

- mot français : « croisé » (nom)
- mot anglais : « crusader »
- indication jointe à la traduction : Un de ceux qui s’engageaient par un vœu solennel dans une croisade
- sens visé :
  - lemmes anglais : Crusader
  - glose : a warrior who engages in a holy war; "the Crusaders tried to recapture the Holy Land from the Muslims"
  - hyperonyme : warrior ; glose : someone engaged in or experienced in warfare

### 216. `fc163d35`

- mot français : « fax » (nom)
- mot anglais : « fax »
- indication jointe à la traduction : appareil | document numérisé
- sens visé :
  - lemmes anglais : facsimile, facsimile machine, fax
  - glose : duplicator that transmits the copy by wire or radio
  - hyperonyme : duplicator, copier ; glose : apparatus that makes copies of typed, written or drawn material

### 217. `de3b31d3`

- mot français : « adorateur » (nom)
- mot anglais : « worshipper »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : worshiper, worshipper
  - glose : someone who admires too much to recognize faults
  - hyperonyme : admirer, adorer ; glose : someone who admires a young woman; "she had many admirers"

### 218. `67d5ad3c`

- mot français : « dixième » (nom)
- mot anglais : « tenth »
- indication jointe à la traduction : Fraction | Ordinal
- sens visé :
  - lemmes anglais : one-tenth, tenth, tenth part, ten percent
  - glose : a tenth part; one part in ten equal parts
  - hyperonyme : common fraction, simple fraction ; glose : the quotient of two integers

### 219. `0d2cd715`

- mot français : « dinde » (nom)
- mot anglais : « turkey »
- indication jointe à la traduction : Femelle du dindon | Viande
- sens visé :
  - lemmes anglais : joker, turkey
  - glose : a person who does something thoughtless or annoying; "some joker is blocking the driveway"
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 220. `b31a3ba3`

- mot français : « pompe » (nom)
- mot anglais : « press-up »
- indication jointe à la traduction : En musculation
- sens visé :
  - lemmes anglais : pushup, press-up
  - glose : an arm exercise performed lying face to the floor and pushing the body up and down with the arms
  - hyperonyme : arm exercise ; glose : exercise designed to strengthen the arm muscles

### 221. `f1677953`

- mot français : « bienveillance » (nom)
- mot anglais : « kindheartedness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : kindheartedness, kind-heartedness
  - glose : sympathy arising from a kind heart
  - hyperonyme : sympathy, fellow feeling ; glose : sharing the feelings of others (especially feelings of sorrow or anguish)

### 222. `1c523895`

- mot français : « pouls » (nom)
- mot anglais : « beat »
- indication jointe à la traduction : Battement des artères...
- sens visé :
  - lemmes anglais : pulse, pulsation, heartbeat, beat
  - glose : the rhythmic contraction and expansion of the arteries with each beat of the heart; "he could feel the beat of her heart"
  - hyperonyme : periodic event, recurrent event ; glose : an event that recurs at intervals

### 223. `32c08bb2`

- mot français : « tasse » (nom)
- mot anglais : « cup »
- indication jointe à la traduction : Récipient
- sens visé :
  - lemmes anglais : cup
  - glose : a punch served in a pitcher instead of a punch bowl
  - hyperonyme : punch ; glose : an iced mixed drink usually containing alcohol and prepared for multiple servings; normally served in a punch bowl

### 224. `6284d32d`

- mot français : « moustache » (nom)
- mot anglais : « whiskers »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : beard, face fungus, whiskers
  - glose : the hair growing on the lower part of a man's face
  - hyperonyme : facial hair ; glose : hair on the face (especially on the face of a man)

### 225. `a711b7b2`

- mot français : « barre » (nom)
- mot anglais : « wheel »
- indication jointe à la traduction : Commande du gouvernail d’un navire
- sens visé :
  - lemmes anglais : wheel
  - glose : a simple machine consisting of a circular frame with spokes (or a solid disc) that can rotate on a shaft or axle (as in vehicles or other machines)
  - hyperonyme : machine, simple machine ; glose : a device for overcoming resistance at one point by applying force at some other point

### 226. `27dbaa1f`

- mot français : « collaborateur » (nom)
- mot anglais : « collaborator »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : collaborator, cooperator, partner, pardner
  - glose : an associate in an activity or endeavor or sphere of common interest; "the musician and the librettist were collaborators"; "sexual partners"
  - hyperonyme : associate ; glose : a person who joins with others in some activity or endeavor; "he had to consult his associate before continuing"

### 227. `4e564a84`

- mot français : « plume » (nom)
- mot anglais : « plume »
- indication jointe à la traduction : Plume d’oiseau
- sens visé :
  - lemmes anglais : plume
  - glose : a feather or cluster of feathers worn as an ornament
  - hyperonyme : adornment ; glose : a decoration of color or interest that is added to relieve plainness

### 228. `cb94b41a`

- mot français : « interdiction » (nom)
- mot anglais : « prohibition »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : prohibition, ban, proscription
  - glose : a decree that prohibits something
  - hyperonyme : decree, edict, fiat, order, rescript ; glose : a legally binding command or decision entered on the court record (as if issued by a court or judge); "a friend in New Mexico said that the order caused no trouble out there"

### 229. `8cebfe43`

- mot français : « incertitude » (nom)
- mot anglais : « uncertainty »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : uncertainty, uncertainness, precariousness
  - glose : being unsettled or in doubt or dependent on chance; "the uncertainty of the outcome"; "the precariousness of his income"
  - hyperonyme : quality ; glose : an essential and distinguishing attribute of something or someone; "the quality of mercy is not strained"--Shakespeare

### 230. `0f15c3b7`

- mot français : « intimidation » (nom)
- mot anglais : « intimidation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : intimidation
  - glose : the feeling of discouragement in the face of someone's superior fame or wealth or status etc.
  - hyperonyme : discouragement, disheartenment, dismay ; glose : the feeling of despair in the face of obstacles

### 231. `1379c403`

- mot français : « pilotage » (nom)
- mot anglais : « piloting »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : navigation, pilotage, piloting
  - glose : the guidance of ships or airplanes from place to place
  - hyperonyme : steering, guidance, direction ; glose : the act of setting and holding a course; "a new council was installed under the direction of the king"

### 232. `938ca29a`

- mot français : « intention » (nom)
- mot anglais : « plan »
- indication jointe à la traduction : Volonté
- sens visé :
  - lemmes anglais : design, plan
  - glose : an arrangement scheme; "the awkward design of the keyboard made operation difficult"; "it was an excellent design for living"; "a plan for seating guests"
  - hyperonyme : arrangement, organization, organisation, system ; glose : an organized structure for arranging or classifying; "he changed the arrangement of the topics"; "the facts were familiar but it was in the organization of them that he was original"; "he tried to understand their system of classification"

### 233. `30ff166a`

- mot français : « sommation » (nom)
- mot anglais : « warning »
- indication jointe à la traduction : Action de sommer, de mettre en demeure.
- sens visé :
  - lemmes anglais : admonition, monition, warning, word of advice
  - glose : cautionary advice about something imminent (especially imminent danger or other unpleasantness); "a letter of admonition about the dangers of immorality"; "the warning was to beware of surprises"; "his final word of advice was not to play with matches"
  - hyperonyme : advice ; glose : a proposal for an appropriate course of action

### 234. `20233da0`

- mot français : « Polonais » (nom)
- mot anglais : « Pole »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pole
  - glose : one of two antipodal points where the Earth's axis of rotation intersects the Earth's surface
  - hyperonyme : geographic point, geographical point ; glose : a point on the surface of the Earth

### 235. `f1ca76e2`

- mot français : « rachat » (nom)
- mot anglais : « redemption »
- indication jointe à la traduction : Rédemption
- sens visé :
  - lemmes anglais : redemption, repurchase, buyback
  - glose : the act of purchasing back something previously sold
  - hyperonyme : purchase ; glose : the acquisition of something for payment; "they closed the purchase with a handshake"

### 236. `fb603528`

- mot français : « salle » (nom)
- mot anglais : « hall »
- indication jointe à la traduction : Pièce, ou partie d’une pièce, d’une habitation ou d’un bâtiment public réservée à un usage particulier
- sens visé :
  - lemmes anglais : Hall, Charles Martin Hall
  - glose : United States chemist who developed an economical method of producing aluminum from bauxite (1863-1914)
  - hyperonyme : (aucun)

### 237. `5e826d9d`

- mot français : « trou » (nom)
- mot anglais : « hole »
- indication jointe à la traduction : (Argot) (Langage des prisons) Cachot où sont détenus les prisonniers punis d'infractions aux règles. | (Golf) Cavité où il faut introduire la balle. | (Physique) (Électronique) Particule fictive à charge positive représentant l'absence d'un électron. | (Sens figuré) Lacune, manque, vide | Ouverture au travers d’un corps
- sens visé :
  - lemmes anglais : fix, hole, jam, mess, muddle, pickle, kettle of fish
  - glose : informal terms for a difficult situation; "he got into a terrible fix"; "he made a muddle of his marriage"
  - hyperonyme : difficulty ; glose : a condition or state of affairs almost beyond one's ability to deal with and requiring great effort to bear or overcome; "grappling with financial difficulties"

### 238. `50e22b06`

- mot français : « abc » (nom)
- mot anglais : « basics »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : basics, rudiments
  - glose : a statement of fundamental facts or principles
  - hyperonyme : fact ; glose : a statement or assertion of verified information about something that is the case or has happened; "he supported his argument with an impressive array of facts"

### 239. `49e4f3db`

- mot français : « T » (nom)
- mot anglais : « T »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : metric ton, MT, tonne, t
  - glose : a unit of weight equivalent to 1000 kilograms
  - hyperonyme : metric weight unit, weight unit ; glose : a decimal unit of weight based on the gram

### 240. `a3bae19c`

- mot français : « leurre » (nom)
- mot anglais : « decoy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : decoy, steerer
  - glose : a beguiler who leads someone into danger (usually as part of a plot)
  - hyperonyme : accomplice, confederate ; glose : a person who joins with another in carrying out some plan (especially an unethical or illegal plan)
  - hyperonyme : deceiver, cheat, cheater, trickster, beguiler, slicker ; glose : someone who leads you to believe something that is not true

### 241. `4e02fa88`

- mot français : « dialecte » (nom)
- mot anglais : « dialect »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dialect, idiom, accent
  - glose : the usage or vocabulary that is characteristic of a specific group of people; "the immigrants spoke an odd dialect of English"; "he has a strong German accent"; "it has been said that a language is a dialect with an army and navy"
  - hyperonyme : non-standard speech ; glose : speech that differs from the usual accepted, easily recognizable speech of native adult members of a speech community

### 242. `69b2ec33`

- mot français : « étudiant » (nom)
- mot anglais : « student »
- indication jointe à la traduction : Personne étudiant à l’université
- sens visé :
  - lemmes anglais : student, pupil, educatee
  - glose : a learner who is enrolled in an educational institution
  - hyperonyme : enrollee ; glose : a person who enrolls in (or is enrolled in) a class or course of study

### 243. `e58a5d31`

- mot français : « discussion » (nom)
- mot anglais : « account »
- indication jointe à la traduction : action de discuter, conversation
- sens visé :
  - lemmes anglais : account
  - glose : the quality of taking advantage; "she turned her writing skills to good account"
  - hyperonyme : profit, gain ; glose : the advantageous quality of being beneficial

### 244. `868652cb`

- mot français : « altération » (nom)
- mot anglais : « conversion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : conversion
  - glose : interchange of subject and predicate of a proposition
  - hyperonyme : rhetorical device ; glose : a use of language that creates a literary effect (but often without regard for literal significance)

### 245. `f1cb8903`

- mot français : « processus » (nom)
- mot anglais : « process »
- indication jointe à la traduction : Suite d’actions conduisant à un but défini.
- sens visé :
  - lemmes anglais : process, cognitive process, mental process, operation, cognitive operation
  - glose : (psychology) the performance of some composite cognitive activity; an operation that affects mental contents; "the process of thinking"; "the cognitive operation of remembering"
  - hyperonyme : cognition, knowledge, noesis ; glose : the psychological result of perception and learning and reasoning

### 246. `9c008bae`

- mot français : « dauphin » (nom)
- mot anglais : « crown prince »
- indication jointe à la traduction : prince héritier
- sens visé :
  - lemmes anglais : crown prince
  - glose : a male heir apparent to a throne
  - hyperonyme : prince ; glose : a male member of a royal family other than the sovereign (especially the son of a sovereign)

### 247. `a162815e`

- mot français : « mouchard » (nom)
- mot anglais : « peephole »
- indication jointe à la traduction : Espion, indicateur pour la police
- sens visé :
  - lemmes anglais : peephole, spyhole, eyehole
  - glose : a hole (in a door or an oven etc) through which you can peep
  - hyperonyme : hole ; glose : an opening deliberately made in or through something

### 248. `14bb0485`

- mot français : « objurgation » (nom)
- mot anglais : « objurgation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : chiding, scolding, objurgation, tongue-lashing
  - glose : rebuking a person harshly
  - hyperonyme : rebuke, reproof, reproval, reprehension, reprimand ; glose : an act or expression of criticism and censure; "he had to take the rebuke with a smile on his face"

### 249. `0949cde3`

- mot français : « sens » (nom)
- mot anglais : « smell »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : smell, smelling
  - glose : the act of perceiving the odor of something
  - hyperonyme : sensing, perception ; glose : becoming aware of something via the senses

### 250. `08e7a5f1`

- mot français : « courge » (nom)
- mot anglais : « squash »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : squash, squash vine
  - glose : any of numerous annual trailing plants of the genus Cucurbita grown for their fleshy edible fruits
  - hyperonyme : vine ; glose : a plant with a weak stem that derives support from climbing, twining, or creeping along a surface

### 251. `fe0d6061`

- mot français : « intérêt » (nom)
- mot anglais : « weight »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : weight
  - glose : the vertical force exerted by a mass as a result of gravity
  - hyperonyme : physical property ; glose : any property used to characterize matter and energy and their interactions

### 252. `fde2fb65`

- mot français : « éclat » (nom)
- mot anglais : « sliver »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : splinter, sliver
  - glose : a small thin sharp bit or wood or glass or metal; "he got a splinter in his finger"; "it broke into slivers"
  - hyperonyme : bit, chip, flake, fleck, scrap ; glose : a small fragment of something broken off from the whole; "a bit of rock caught him in the eye"

### 253. `fb39c2c7`

- mot français : « importance » (nom)
- mot anglais : « importance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : importance, grandness
  - glose : a prominent status; "a person of importance"
  - hyperonyme : standing ; glose : social or financial or professional status or reputation; "of equal standing"; "a member in good standing"

### 254. `033c3d28`

- mot français : « fléau » (nom)
- mot anglais : « plague »
- indication jointe à la traduction : (Figuré) Toute grande calamité | (Par extension) Être ou chose nuisible, redoutable ; calamité
- sens visé :
  - lemmes anglais : plague
  - glose : any large scale calamity (especially when thought to be sent by God)
  - hyperonyme : calamity, catastrophe, disaster, tragedy, cataclysm ; glose : an event resulting in great loss and misfortune; "the whole city was affected by the irremediable calamity"; "the earthquake was a disaster"

### 255. `29735e1a`

- mot français : « office » (nom)
- mot anglais : « job »
- indication jointe à la traduction : Fonction, emploi
- sens visé :
  - lemmes anglais : job
  - glose : the responsibility to do something; "it is their job to print the truth"
  - hyperonyme : duty, responsibility, obligation ; glose : the social force that binds you to the courses of action demanded by that force; "we must instill a sense of duty in our children"; "every right implies a responsibility; every opportunity, an obligation; every possession, a duty"- John D.Rockefeller Jr

### 256. `53d4c038`

- mot français : « Anglais » (nom)
- mot anglais : « Englishwoman »
- indication jointe à la traduction : Habitant de l’Angleterre
- sens visé :
  - lemmes anglais : Englishwoman
  - glose : a woman who is a native or inhabitant of England
  - hyperonyme : English person ; glose : a native or inhabitant of England

### 257. `8299894d`

- mot français : « nouvelle lune » (nom)
- mot anglais : « new moon »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : new moon, new phase of the moon
  - glose : the time at which the Moon appears as a narrow waxing crescent
  - hyperonyme : phase of the moon ; glose : a time when the Moon presents a particular recurring appearance

### 258. `a69a90dd`

- mot français : « atmosphère » (nom)
- mot anglais : « air »
- indication jointe à la traduction : Ambiance
- sens visé :
  - lemmes anglais : air, airwave
  - glose : medium for radio and television broadcasting; "the program was on the air from 9 til midnight"; "the president used the airwaves to take his message to the people"
  - hyperonyme : medium ; glose : an intervening substance through which signals can travel as a means for communication

### 259. `6966ef77`

- mot français : « cime » (nom)
- mot anglais : « top »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : acme, height, elevation, peak, pinnacle, summit, superlative, meridian, tiptop, top
  - glose : the highest level or degree attainable; the highest stage of development; "his landscapes were deemed the acme of beauty"; "the artist's gifts are at their acme"; "at the height of her career"; "the peak of perfection"; "summer was at its peak"; "...catapulted Einstein to the pinnacle of fame"; "the summit of his ambition"; "so many highest superlatives achieved by man"; "at the top of his profession"
  - hyperonyme : degree, level, stage, point ; glose : a specific identifiable position in a continuum or series or especially in a process; "a remarkable degree of frankness"; "at what stage are the social sciences?"

### 260. `fca8fc92`

- mot français : « pride » (nom)
- mot anglais : « Pride »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pride, pridefulness
  - glose : a feeling of self-respect and personal worth
  - hyperonyme : feeling ; glose : the experiencing of affective and emotional states; "she had a feeling of euphoria"; "he had terrible feelings of guilt"; "I disliked him and the feeling was mutual"

### 261. `6dbd8253`

- mot français : « intérêt » (nom)
- mot anglais : « stake »
- indication jointe à la traduction : Participation
- sens visé :
  - lemmes anglais : stake
  - glose : instrument of execution consisting of a vertical post that a victim is tied to for burning
  - hyperonyme : instrument of execution ; glose : an instrument designed and used to take the life of a condemned person

### 262. `60f8cff1`

- mot français : « charge » (nom)
- mot anglais : « accusation »
- indication jointe à la traduction : ce qui est retenu contre un accusé
- sens visé :
  - lemmes anglais : accusation, charge
  - glose : an assertion that someone is guilty of a fault or offence; "the newspaper published charges that Jones was guilty of drunken driving"
  - hyperonyme : assertion, averment, asseveration ; glose : a declaration that is made emphatically (as if no supporting evidence were necessary)

### 263. `452f43b5`

- mot français : « rock » (nom)
- mot anglais : « rock »
- indication jointe à la traduction : Style de musique
- sens visé :
  - lemmes anglais : Rock, John Rock
  - glose : United States gynecologist and devout Catholic who conducted the first clinical trials of the oral contraceptive pill (1890-1984)
  - hyperonyme : (aucun)

### 264. `ce7ea105`

- mot français : « astérie » (nom)
- mot anglais : « asteroid »
- indication jointe à la traduction : Terme zoologique désignant une étoile de mer, échinoderme de la classe des Asteroidea
- sens visé :
  - lemmes anglais : asteroid
  - glose : any of numerous small celestial bodies composed of rock and metal that move around the sun (mainly between the orbits of Mars and Jupiter)
  - hyperonyme : minor planet, planetoid ; glose : any of numerous small celestial bodies that move around the sun

### 265. `39b97cfa`

- mot français : « mégère » (nom)
- mot anglais : « termagant »
- indication jointe à la traduction : Femme méchante
- sens visé :
  - lemmes anglais : shrew, termagant
  - glose : a scolding nagging bad-tempered woman
  - hyperonyme : unpleasant woman, disagreeable woman ; glose : a woman who is an unpleasant person

### 266. `9aadd51c`

- mot français : « monsieur » (nom)
- mot anglais : « master »
- indication jointe à la traduction : Maître de maison
- sens visé :
  - lemmes anglais : maestro, master
  - glose : an artist of consummate skill; "a master of the violin"; "one of the old masters"
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 267. `23b5f112`

- mot français : « enseignement » (nom)
- mot anglais : « instruction »
- indication jointe à la traduction : Action de transmettre des connaissances à un élève
- sens visé :
  - lemmes anglais : education, instruction, teaching, pedagogy, didactics, educational activity
  - glose : the activities of educating or instructing; activities that impart knowledge or skill; "he received no formal education"; "our instruction was carefully programmed"; "good classroom teaching is seldom rewarded"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 268. `8e33af7e`

- mot français : « histoire » (nom)
- mot anglais : « story »
- indication jointe à la traduction : Récit, aventure, conte
- sens visé :
  - lemmes anglais : report, news report, story, account, write up
  - glose : a short account of the news; "the report of his speech"; "the story was on the 11 o'clock news"; "the account of his speech that was given on the evening news made the governor furious"
  - hyperonyme : news ; glose : information reported in a newspaper or news magazine; "the news of my death was greatly exaggerated"

### 269. `56f5ba39`

- mot français : « agrément » (nom)
- mot anglais : « acclaim »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : acclaim, acclamation, plaudits, plaudit, eclat
  - glose : enthusiastic approval; "the book met with modest acclaim"; "he acknowledged the plaudits of the crowd"; "they gave him more eclat than he really deserved"
  - hyperonyme : approval, commendation ; glose : a message expressing a favorable opinion; "words of approval seldom passed his lips"

### 270. `e8c9f679`

- mot français : « abime » (nom)
- mot anglais : « gulf »
- indication jointe à la traduction : Gouffre très profond
- sens visé :
  - lemmes anglais : gulf, disconnect, disconnection
  - glose : an unbridgeable disparity (as from a failure of understanding); "he felt a gulf between himself and his former friends"; "there is a vast disconnect between public opinion and federal policy"
  - hyperonyme : disparity ; glose : inequality or difference in some respect

### 271. `74f70c7c`

- mot français : « boléro » (nom)
- mot anglais : « bolero »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bolero
  - glose : music written in the rhythm of the bolero dance
  - hyperonyme : dance music ; glose : music to dance to

### 272. `84b76d19`

- mot français : « exploration » (nom)
- mot anglais : « exploration »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : exploration, geographic expedition
  - glose : to travel for the purpose of discovery
  - hyperonyme : expedition ; glose : a journey organized for a particular purpose

### 273. `af03b232`

- mot français : « chaos » (nom)
- mot anglais : « disarray »
- indication jointe à la traduction : Confusion totale
- sens visé :
  - lemmes anglais : disarray, disorderliness
  - glose : untidiness (especially of clothing and appearance)
  - hyperonyme : untidiness, messiness ; glose : the trait of being untidy and messy

### 274. `2a190399`

- mot français : « mise » (nom)
- mot anglais : « ante »
- indication jointe à la traduction : Ce qu’on met au jeu ou dans une affaire
- sens visé :
  - lemmes anglais : ante
  - glose : (poker) the initial contribution that each player makes to the pot
  - hyperonyme : stake, stakes, bet, wager ; glose : the money risked on a gamble

### 275. `1b718779`

- mot français : « dédicace » (nom)
- mot anglais : « dedication »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : commitment, dedication
  - glose : a message that makes a pledge
  - hyperonyme : message, content, subject matter, substance ; glose : what a communication that is about something is about

### 276. `d194e8bd`

- mot français : « objectif » (nom)
- mot anglais : « aim »
- indication jointe à la traduction : But que l’on cherche à atteindre
- sens visé :
  - lemmes anglais : purpose, intent, intention, aim, design
  - glose : an anticipated outcome that is intended or that guides your planned actions; "his intent was to provide a new translation"; "good intentions are not enough"; "it was created with the conscious aim of answering immediate needs"; "he made no secret of his designs"
  - hyperonyme : goal, end ; glose : the state of affairs that a plan is intended to achieve and that (when achieved) terminates behavior intended to achieve it; "the ends justify the means"

### 277. `09f492e4`

- mot français : « girafe » (nom)
- mot anglais : « giraffe »
- indication jointe à la traduction : Animal
- sens visé :
  - lemmes anglais : giraffe, camelopard, Giraffa camelopardalis
  - glose : tallest living quadruped; having a spotted coat and small horns and very long neck and legs; of savannahs of tropical Africa
  - hyperonyme : ruminant ; glose : any of various cud-chewing hoofed mammals having a stomach divided into four (occasionally three) compartments

### 278. `a2627bea`

- mot français : « sauvetage » (nom)
- mot anglais : « save »
- indication jointe à la traduction : Baseball
- sens visé :
  - lemmes anglais : save
  - glose : (sports) the act of preventing the opposition from scoring; "the goalie made a brilliant save"; "the relief pitcher got credit for a save"
  - hyperonyme : prevention, bar ; glose : the act of preventing; "there was no bar against leaving"; "money was allocated to study the cause and prevention of influenza"

### 279. `3617ed67`

- mot français : « indulgence » (nom)
- mot anglais : « clemency »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : clemency, mercifulness, mercy
  - glose : leniency and compassion shown toward offenders by a person or agency charged with administering justice; "he threw himself on the mercy of the court"
  - hyperonyme : lenience, leniency ; glose : lightening a penalty or excusing from a chore by judges or parents or teachers

### 280. `e8e69519`

- mot français : « taux » (nom)
- mot anglais : « rate »
- indication jointe à la traduction : loyer de l’argent | somme à laquelle une personne est taxée | taux d’intérêt déterminé par le marché
- sens visé :
  - lemmes anglais : pace, rate
  - glose : the relative speed of progress or change; "he lived at a fast pace"; "he works at a great rate"; "the pace of events accelerated"
  - hyperonyme : temporal property ; glose : a property relating to time

### 281. `799ec95f`

- mot français : « ogre » (nom)
- mot anglais : « ogre »
- indication jointe à la traduction : Monstre, géant qui passe pour se nourrir de chair humaine
- sens visé :
  - lemmes anglais : monster, fiend, devil, demon, ogre
  - glose : a cruel wicked and inhuman person
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 282. `84c879ea`

- mot français : « commerçant » (nom)
- mot anglais : « tradesman »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : shopkeeper, tradesman, storekeeper, market keeper
  - glose : a merchant who owns or manages a shop
  - hyperonyme : merchant, merchandiser ; glose : a businessperson engaged in retail trade

### 283. `f7eedd78`

- mot français : « déficience » (nom)
- mot anglais : « impairment »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : disability, disablement, handicap, impairment
  - glose : the condition of being unable to perform as a consequence of physical or mental unfitness; "reading disability"; "hearing impairment"
  - hyperonyme : unfitness, softness ; glose : poor physical condition; being out of shape or out of condition (as from a life of ease and luxury)

### 284. `ef6b4451`

- mot français : « forme » (nom)
- mot anglais : « form »
- indication jointe à la traduction : Figure extérieure d’un corps, configuration d’une chose | Manière dont une chose est ou peut être faite, présentée, traitée | linguistique, morphologie | linguistique, sémantique
- sens visé :
  - lemmes anglais : form, variant, strain, var.
  - glose : (biology) a group of organisms within a species that differ in trivial ways from similar groups; "a new strain of microorganisms"
  - hyperonyme : taxonomic group, taxonomic category, taxon ; glose : animal or plant group having natural relations

### 285. `b736984d`

- mot français : « emplette » (nom)
- mot anglais : « buy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bargain, buy, steal
  - glose : an advantageous purchase; "she got a bargain at the auction"; "the stock was a real buy at that price"
  - hyperonyme : purchase ; glose : something acquired by purchase

### 286. `2bc889f4`

- mot français : « labeur » (nom)
- mot anglais : « labour »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : British Labour Party, Labour Party, Labour, Labor
  - glose : a political party formed in Great Britain in 1900; characterized by the promotion of labor's interests and formerly the socialization of key industries
  - hyperonyme : labor party, labour party ; glose : a left-of-center political party formed to represent the interest of ordinary working people

### 287. `50407644`

- mot français : « piste » (nom)
- mot anglais : « lead »
- indication jointe à la traduction : Ce qui aide à découvrir
- sens visé :
  - lemmes anglais : lead, lead-in, lede
  - glose : the introductory section of a story; "it was an amusing lead-in to a very serious matter"
  - hyperonyme : section, subdivision ; glose : a self-contained part of a larger composition (written or musical); "he always turns first to the business section"; "the history of this work is discussed in the next section"

### 288. `fd10288a`

- mot français : « turcie » (nom)
- mot anglais : « levee »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : levee
  - glose : a formal reception of visitors or guests (as at a royal court)
  - hyperonyme : reception ; glose : a formal party of people; as after a wedding

### 289. `7d24a030`

- mot français : « bassine » (nom)
- mot anglais : « dishpan »
- indication jointe à la traduction : Récipient en métal ou plus communément en plastique utilisé en général pour y mettre de l’eau
- sens visé :
  - lemmes anglais : dishpan
  - glose : large pan for washing dishes
  - hyperonyme : pan ; glose : shallow container made of metal

### 290. `a99c107c`

- mot français : « ascenseur » (nom)
- mot anglais : « lift »
- indication jointe à la traduction : Appareil mécanique (1) et
- sens visé :
  - lemmes anglais : aerodynamic lift, lift
  - glose : the component of the aerodynamic forces acting on an airfoil that opposes gravity
  - hyperonyme : aerodynamic force ; glose : forces acting on airfoils in motion relative to the air (or other gaseous fluids)

### 291. `0020ca9e`

- mot français : « arcane » (nom)
- mot anglais : « arcanum »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : secret, arcanum
  - glose : information known only to a special group; "the secret of Cajun cooking"
  - hyperonyme : information, info ; glose : a message received and understood

### 292. `267141d5`

- mot français : « rutabaga » (nom)
- mot anglais : « rutabaga »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : rutabaga, turnip cabbage, swede, Swedish turnip, rutabaga plant, Brassica napus napobrassica
  - glose : a cruciferous plant with a thick bulbous edible yellow root
  - hyperonyme : turnip plant ; glose : any of several widely cultivated plants having edible roots

### 293. `02ca7df0`

- mot français : « EDGE » (nom)
- mot anglais : « EDGE »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : edge
  - glose : a sharp side formed by the intersection of two surfaces of an object; "he rounded the edges of the box"
  - hyperonyme : side ; glose : an extended outer surface of an object; "he turned the box over to examine the bottom side"; "they painted all four sides of the house"

### 294. `f00ed407`

- mot français : « coup de vent » (nom)
- mot anglais : « gale »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gale
  - glose : a strong wind moving 45-90 knots; force 7 to 10 on Beaufort scale
  - hyperonyme : wind, air current, current of air ; glose : air moving (sometimes with considerable force) from an area of high pressure to an area of low pressure; "trees bent under the fierce winds"; "when there is no wind, row"; "the radioactivity was being swept upwards by the air current and out into the atmosphere"

### 295. `82c05629`

- mot français : « conférence » (nom)
- mot anglais : « speech »
- indication jointe à la traduction : Leçons données dans certaines écoles ; causeries débitées devant un public.
- sens visé :
  - lemmes anglais : manner of speaking, speech, delivery
  - glose : your characteristic style or manner of expressing yourself orally; "his manner of speaking was quite abrupt"; "her speech was barren of southernisms"; "I detected a slight accent in his speech"
  - hyperonyme : expressive style, style ; glose : a way of expressing something (in language or art or music etc.) that is characteristic of a particular person or group of people or period; "all the reporters were expected to adopt the style of the newspaper"

### 296. `fabd889b`

- mot français : « argument » (nom)
- mot anglais : « inverse »
- indication jointe à la traduction : (Mathématiques) Inverse d'une fonction hyperbolique.
- sens visé :
  - lemmes anglais : inverse, opposite
  - glose : something inverted in sequence or character or effect; "when the direct approach failed he tried the inverse"
  - hyperonyme : opposition, oppositeness ; glose : the relation between opposed entities

### 297. `f75027cd`

- mot français : « antécédent » (nom)
- mot anglais : « antecedent »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : antecedent, forerunner
  - glose : anything that precedes something similar in time; "phrenology was an antecedent of modern neuroscience"
  - hyperonyme : temporal relation ; glose : a relation involving time

### 298. `8b623dfd`

- mot français : « poil pubien » (nom)
- mot anglais : « pubes »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pubes, pubic region, loins
  - glose : the lower part of the abdomen just above the external genital organs
  - hyperonyme : area, region ; glose : a part of an animal that has a special function or is supplied by a given artery or nerve; "in the abdominal region"

### 299. `2322a2df`

- mot français : « koudou » (nom)
- mot anglais : « kudu »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : kudu, koodoo, koudou
  - glose : either of two spiral-horned antelopes of the African bush
  - hyperonyme : antelope ; glose : graceful Old World ruminant with long legs and horns directed upward and backward; includes gazelles; springboks; impalas; addax; gerenuks; blackbucks; dik-diks

### 300. `d6faeee0`

- mot français : « socket » (nom)
- mot anglais : « socket »
- indication jointe à la traduction : Extrémité logicielle d’un canal de communication | Prise de courant femelle | Réceptacle
- sens visé :
  - lemmes anglais : socket
  - glose : a bony hollow into which a structure fits
  - hyperonyme : cavity, bodily cavity, cavum ; glose : (anatomy) a natural hollow or sinus within the body

### 301. `9222776e`

- mot français : « henry » (nom)
- mot anglais : « henry »
- indication jointe à la traduction : Unité de mesure d’inductance
- sens visé :
  - lemmes anglais : Henry, Patrick Henry
  - glose : a leader of the American Revolution and a famous orator who spoke out against British rule of the American colonies (1736-1799)
  - hyperonyme : (aucun)

### 302. `b2ef63af`

- mot français : « bâton » (nom)
- mot anglais : « stick »
- indication jointe à la traduction : Morceau de bois assez long
- sens visé :
  - lemmes anglais : stick
  - glose : a small thin branch of a tree
  - hyperonyme : limb, tree branch ; glose : any of the main branches arising from the trunk or a bough of a tree

### 303. `c32ed97a`

- mot français : « tour de contrôle » (nom)
- mot anglais : « control tower »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : control tower
  - glose : a tower with an elevated workspace enclosed in glass for the visual observation of aircraft around an airport
  - hyperonyme : tower ; glose : a structure taller than its diameter; can stand alone or be attached to a larger building

### 304. `cc20bbe8`

- mot français : « casse-pied » (nom)
- mot anglais : « gadfly »
- indication jointe à la traduction : Personne qui ennuie autrui
- sens visé :
  - lemmes anglais : gadfly
  - glose : any of various large flies that annoy livestock
  - hyperonyme : fly ; glose : two-winged insects characterized by active flight

### 305. `32f0b33f`

- mot français : « fuite » (nom)
- mot anglais : « run »
- indication jointe à la traduction : Action de fuir
- sens visé :
  - lemmes anglais : run, tally
  - glose : a score in baseball made by a runner touching all four bases safely; "the Yankees scored 3 runs in the bottom of the 9th"; "their first tally came in the 3rd inning"
  - hyperonyme : score ; glose : the act of scoring in a game or sport; "the winning score came with less than a minute left to play"

### 306. `faf8fb7d`

- mot français : « greffier » (nom)
- mot anglais : « registrar »
- indication jointe à la traduction : Officier public
- sens visé :
  - lemmes anglais : registrar, record-keeper, recorder
  - glose : someone responsible for keeping records
  - hyperonyme : official, functionary ; glose : a worker who holds or is invested with an office

### 307. `3622b32f`

- mot français : « twin » (nom)
- mot anglais : « twin »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Gemini, Twin
  - glose : (astrology) a person who is born while the sun is in Gemini
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 308. `1558c199`

- mot français : « commerçant » (nom)
- mot anglais : « shopkeeper »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : shopkeeper, tradesman, storekeeper, market keeper
  - glose : a merchant who owns or manages a shop
  - hyperonyme : merchant, merchandiser ; glose : a businessperson engaged in retail trade

### 309. `bef660a9`

- mot français : « commissariat » (nom)
- mot anglais : « police station »
- indication jointe à la traduction : Commissariat de police
- sens visé :
  - lemmes anglais : police station, police headquarters, station house
  - glose : a station that serves as headquarters for police in a particular district; serves as a place from which policemen are dispatched and to which arrested persons are brought
  - hyperonyme : station ; glose : a facility equipped with special equipment and personnel for a particular purpose; "he started looking for a gas station"; "the train pulled into the station"

### 310. `ddeec03f`

- mot français : « ordre » (nom)
- mot anglais : « order »
- indication jointe à la traduction : (Biologie) Taxon | Demande impérative | Nombre de sommets d'un graphe | Relation entre des éléments d’un ensemble | Tranquillité, discipline, subordination aux règles établies
- sens visé :
  - lemmes anglais : Holy Order, Order
  - glose : (usually plural) the status or rank or office of a Christian clergyman in an ecclesiastical hierarchy; "theologians still disagree over whether `bishop' should or should not be a separate Order"
  - hyperonyme : status, position ; glose : the relative position or standing of things or especially persons in a society; "he had the status of a minor"; "the novel attained the status of a classic"; "atheists do not enjoy a favorable position in American life"

### 311. `b8c533e4`

- mot français : « gaule » (nom)
- mot anglais : « stave »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : stave, lag
  - glose : one of several thin slats of wood forming the sides of a barrel or bucket
  - hyperonyme : slat, spline ; glose : a thin strip (wood or metal)

### 312. `125d4f60`

- mot français : « ficelle » (nom)
- mot anglais : « strand »
- indication jointe à la traduction : Petite corde dont on se sert ordinairement pour lier des paquets
- sens visé :
  - lemmes anglais : Strand
  - glose : a street in west central London famous for its theaters and hotels
  - hyperonyme : (aucun)

### 313. `4f0f89ec`

- mot français : « mise en page » (nom)
- mot anglais : « layout »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : layout
  - glose : a plan or design of something that is laid out
  - hyperonyme : design, plan ; glose : an arrangement scheme; "the awkward design of the keyboard made operation difficult"; "it was an excellent design for living"; "a plan for seating guests"

### 314. `648810b1`

- mot français : « fissure » (nom)
- mot anglais : « fissure »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : fissure
  - glose : (anatomy) a long narrow slit or groove that divides an organ into lobes
  - hyperonyme : groove, vallecula ; glose : (anatomy) any furrow or channel on a bodily structure or part

### 315. `c32643b9`

- mot français : « artiste » (nom)
- mot anglais : « entertainer »
- indication jointe à la traduction : Personne qui crée de l’art
- sens visé :
  - lemmes anglais : entertainer
  - glose : a person who tries to please or amuse
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 316. `f247c6af`

- mot français : « sol » (nom)
- mot anglais : « sol »
- indication jointe à la traduction : Note de musique
- sens visé :
  - lemmes anglais : sol, colloidal solution, colloidal suspension
  - glose : a colloid that has a continuous liquid phase in which a solid is suspended in a liquid
  - hyperonyme : colloid ; glose : a mixture with properties between those of a solution and fine suspension

### 317. `9515fca9`

- mot français : « impression » (nom)
- mot anglais : « impression »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : impression
  - glose : the act of pressing one thing on or into the surface of another; "he watched the impression of the seal on the hot wax"
  - hyperonyme : press, pressure, pressing ; glose : the act of pressing; the exertion of pressure; "he gave the button a press"; "he used pressure to stop the bleeding"; "at the pressing of a button"

### 318. `c5531484`

- mot français : « trépied » (nom)
- mot anglais : « tripod »
- indication jointe à la traduction : Dans l’Antiquité | Tout support à trois pieds
- sens visé :
  - lemmes anglais : tripod
  - glose : a three-legged rack used for support
  - hyperonyme : rack, stand ; glose : a support for displaying various articles; "the newspapers were arranged on a rack"

### 319. `7bb7333e`

- mot français : « jaguar » (nom)
- mot anglais : « jaguar »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : jaguar, panther, Panthera onca, Felis onca
  - glose : a large spotted feline of tropical America similar to the leopard; in some classifications considered a member of the genus Felis
  - hyperonyme : big cat, cat ; glose : any of several large cats typically able to roar and living in the wild

### 320. `75203f93`

- mot français : « grincheux » (nom)
- mot anglais : « grouch »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : grouch, grump, crank, churl, crosspatch
  - glose : a bad-tempered person
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 321. `dded7069`

- mot français : « gare » (nom)
- mot anglais : « station »
- indication jointe à la traduction : Gare de chemin de fer
- sens visé :
  - lemmes anglais : station
  - glose : a facility equipped with special equipment and personnel for a particular purpose; "he started looking for a gas station"; "the train pulled into the station"
  - hyperonyme : facility, installation ; glose : a building or place that provides a particular service or is used for a particular industry; "the assembly plant is an enormous facility"

### 322. `0f869ce9`

- mot français : « décharge » (nom)
- mot anglais : « unloading »
- indication jointe à la traduction : Action de décharger | Moment, endroit où se fait un déchargement
- sens visé :
  - lemmes anglais : unloading
  - glose : the labor of taking a load of something off of or out of a vehicle or ship or container etc.
  - hyperonyme : handling ; glose : manual (or mechanical) carrying or moving or delivering or working with something

### 323. `376111b4`

- mot français : « spire » (nom)
- mot anglais : « turn »
- indication jointe à la traduction : Un seul tour d'un circuit
- sens visé :
  - lemmes anglais : turn
  - glose : taking a short walk out and back; "we took a turn in the park"
  - hyperonyme : walk ; glose : the act of walking somewhere; "he took a walk after lunch"

### 324. `7ea64ee5`

- mot français : « face » (nom)
- mot anglais : « face »
- indication jointe à la traduction : Visage, voir visage
- sens visé :
  - lemmes anglais : face
  - glose : a vertical surface of a building or cliff
  - hyperonyme : vertical surface ; glose : a surface that is vertical

### 325. `a8851d24`

- mot français : « piège » (nom)
- mot anglais : « trap »
- indication jointe à la traduction : (Figuré) Embûche : artifice pour tromper quelqu’un ou via lequel l’on peut se tromper | Dispositif dissimulé ou d’aspect inoffensif destiné à prendre par surprise | Instrument, machine dissimulée dont on se sert pour prendre des animaux | Technique, sciences : dispositif pour retenir une substance ou des particules
- sens visé :
  - lemmes anglais : bunker, sand trap, trap
  - glose : a hazard on a golf course
  - hyperonyme : hazard ; glose : an obstacle on a golf course

### 326. `a5779848`

- mot français : « mante religieuse » (nom)
- mot anglais : « praying mantis »
- indication jointe à la traduction : Insecte
- sens visé :
  - lemmes anglais : praying mantis, praying mantid, Mantis religioso
  - glose : the common mantis
  - hyperonyme : mantis, mantid ; glose : predacious long-bodied large-eyed insect of warm regions; rests with forelimbs raised as in prayer

### 327. `7fb5f4c1`

- mot français : « quotient » (nom)
- mot anglais : « quotient »
- indication jointe à la traduction : Arithmétique | Sens général : ratio, coefficient
- sens visé :
  - lemmes anglais : quotient
  - glose : the ratio of two quantities to be divided
  - hyperonyme : ratio ; glose : the relative magnitudes of two quantities (usually expressed as a quotient)

### 328. `d61a656f`

- mot français : « Tchécoslovaque / tchécoslovaque » (nom)
- mot anglais : « Czechoslovak »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Czechoslovakian, Czechoslovak, Czech
  - glose : a native or inhabitant of the former republic of Czechoslovakia
  - hyperonyme : European ; glose : a native or inhabitant of Europe

### 329. `7470305b`

- mot français : « Romain / romain » (nom)
- mot anglais : « Roman »
- indication jointe à la traduction : Citoyen de l’Empire romain | Habitant de Rome | typographie
- sens visé :
  - lemmes anglais : roman, roman type, roman letters, roman print
  - glose : a typeface used in ancient Roman inscriptions
  - hyperonyme : proportional font ; glose : any font whose different characters have different widths

### 330. `0ab9c30b`

- mot français : « roche » (nom)
- mot anglais : « rock »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Rock, John Rock
  - glose : United States gynecologist and devout Catholic who conducted the first clinical trials of the oral contraceptive pill (1890-1984)
  - hyperonyme : (aucun)

### 331. `2f76c89c`

- mot français : « crasse » (nom)
- mot anglais : « grime »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dirt, filth, grime, soil, stain, grease, grunge
  - glose : the state of being covered with unclean things
  - hyperonyme : dirtiness, uncleanness ; glose : the state of being unsanitary

### 332. `5586a9a0`

- mot français : « apothicaire » (nom)
- mot anglais : « chemist »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : chemist
  - glose : a scientist who specializes in chemistry
  - hyperonyme : scientist ; glose : a person with advanced knowledge of one or more sciences

### 333. `67e32724`

- mot français : « intromission » (nom)
- mot anglais : « intromission »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : insertion, introduction, intromission
  - glose : the act of putting one thing into another
  - hyperonyme : movement ; glose : the act of changing the location of something; "the movement of cargo onto the vessel"

### 334. `71d527bc`

- mot français : « nourriture » (nom)
- mot anglais : « nosh »
- indication jointe à la traduction : (à trier)
- sens visé :
  - lemmes anglais : nosh
  - glose : (Yiddish) a snack or light meal
  - hyperonyme : bite, collation, snack ; glose : a light informal meal

### 335. `7c576722`

- mot français : « maisonnette » (nom)
- mot anglais : « maisonette »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : maisonette, maisonnette
  - glose : a small house
  - hyperonyme : house ; glose : a dwelling that serves as living quarters for one or more families; "he has a house on Cape Cod"; "she felt she had to get out of the house"

### 336. `e5fbf8db`

- mot français : « lutin » (nom)
- mot anglais : « fairy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : fagot, faggot, fag, fairy, nance, pansy, queen, queer, poof, poove, pouf
  - glose : offensive term for an openly homosexual man
  - hyperonyme : gay man, shirtlifter ; glose : a homosexual man

### 337. `995ca1e8`

- mot français : « robert » (nom)
- mot anglais : « tit »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : titmouse, tit
  - glose : small insectivorous birds
  - hyperonyme : oscine, oscine bird ; glose : passerine bird having specialized vocal apparatus

### 338. `a6b0e413`

- mot français : « pyramide » (nom)
- mot anglais : « pyramid »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pyramid
  - glose : (stock market) a series of transactions in which the speculator increases his holdings by using the rising market value of those holdings as margin for further purchases
  - hyperonyme : speculation, venture ; glose : an investment that is very risky but could yield great profits; "he knew the stock was a speculation when he bought it"

### 339. `b84d851c`

- mot français : « bois » (nom)
- mot anglais : « timberland »
- indication jointe à la traduction : Ensemble d’arbres assez proches
- sens visé :
  - lemmes anglais : forest, woodland, timberland, timber
  - glose : land that is covered with trees and shrubs
  - hyperonyme : biome ; glose : a major biotic community characterized by the dominant forms of plant life and the prevailing climate
  - hyperonyme : land, dry land, earth, ground, solid ground, terra firma ; glose : the solid part of the earth's surface; "the plane turned away from the sea and moved back over land"; "the earth shook for several minutes"; "he dropped the logs on the ground"

### 340. `c21e13d4`

- mot français : « abat-jour » (nom)
- mot anglais : « shade »
- indication jointe à la traduction : Cadre ou réflecteur atténuant la lumière d’un éclairage artificiel
- sens visé :
  - lemmes anglais : nuance, nicety, shade, subtlety, refinement
  - glose : a subtle difference in meaning or opinion or attitude; "without understanding the finer nuances you can't enjoy the humor"; "don't argue about shades of meaning"
  - hyperonyme : meaning, significance, signification, import ; glose : the message that is intended or expressed or signified; "what is the meaning of this sentence"; "the significance of a red traffic light"; "the signification of Chinese characters"; "the import of his announcement was ambiguous"

### 341. `ed0a0e41`

- mot français : « combustible fossile » (nom)
- mot anglais : « fossil fuel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : fossil fuel
  - glose : fuel consisting of the remains of organisms preserved in rocks in the earth's crust with high carbon and hydrogen content
  - hyperonyme : fuel ; glose : a substance that can be consumed to produce energy; "more fuel is needed during the winter months"; "they developed alternative fuels for aircraft"

### 342. `ddb6e587`

- mot français : « dominion » (nom)
- mot anglais : « dominion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Dominion
  - glose : one of the self-governing nations in the British Commonwealth
  - hyperonyme : state, nation, country, land, commonwealth, res publica, body politic ; glose : a politically organized body of people under a single government; "the state has elected a new president"; "African nations"; "students who had come to the nation's capitol"; "the country's largest manufacturer"; "an industrialized land"

### 343. `a5b73c7e`

- mot français : « dessus-de-lit » (nom)
- mot anglais : « bedspread »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bedspread, bedcover, bed cover, bed covering, counterpane, spread
  - glose : decorative cover for a bed
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 344. `18e594ea`

- mot français : « menora » (nom)
- mot anglais : « menorah »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : menorah
  - glose : (Judaism) a candelabrum with nine branches; used during the Hanukkah festival
  - hyperonyme : candelabrum, candelabra ; glose : branched candlestick; ornamental; has several lights

### 345. `5bb16bb8`

- mot français : « romani » (nom)
- mot anglais : « Romani »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Gypsy, Gipsy, Romany, Rommany, Romani, Roma, Bohemian
  - glose : a member of a people with dark skin and hair who speak Romany and who traditionally live by seasonal work and fortunetelling; they are believed to have originated in northern India but now are living on all continents (but mostly in Europe, North Africa, and North America)
  - hyperonyme : Indian ; glose : a native or inhabitant of India

### 346. `baea9141`

- mot français : « utilité » (nom)
- mot anglais : « instrumentality »
- indication jointe à la traduction : Caractére de ce qui est utile
- sens visé :
  - lemmes anglais : instrumentality, instrumentation
  - glose : an artifact (or system of artifacts) that is instrumental in accomplishing some end
  - hyperonyme : artifact, artefact ; glose : a man-made object taken as a whole

### 347. `ee69642b`

- mot français : « balançoire à bascule » (nom)
- mot anglais : « teeterboard »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : seesaw, teeter, teeter-totter, teetertotter, teeterboard, tilting board, dandle board
  - glose : a plaything consisting of a board balanced on a fulcrum; the board is ridden up and down by children at either end
  - hyperonyme : plaything, toy ; glose : an artifact designed to be played with

### 348. `f6da4aad`

- mot français : « tout » (nom)
- mot anglais : « whole »
- indication jointe à la traduction : Le tout
- sens visé :
  - lemmes anglais : whole, unit
  - glose : an assemblage of parts that is regarded as a single entity; "how big is that part compared to the whole?"; "the team is a unit"
  - hyperonyme : object, physical object ; glose : a tangible and visible entity; an entity that can cast a shadow; "it was full of rackets, balls and other objects"

### 349. `a09693c9`

- mot français : « territoire » (nom)
- mot anglais : « territory »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : territory, soil
  - glose : the geographical area under the jurisdiction of a sovereign state; "American troops were stationed on Japanese soil"
  - hyperonyme : geographical area, geographic area, geographical region, geographic region ; glose : a demarcated area of the Earth

### 350. `208c4487`

- mot français : « frontière » (nom)
- mot anglais : « end »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : end
  - glose : the part you are expected to play; "he held up his end"
  - hyperonyme : contribution, part, share ; glose : the part played by a person in bringing about a result; "I am proud of my contribution in advancing the project"; "they all did their share of the work"

### 351. `ebc78013`

- mot français : « collège » (nom)
- mot anglais : « secondary school »
- indication jointe à la traduction : Établissement d’enseignement secondaire du premier cycle
- sens visé :
  - lemmes anglais : secondary school, lyceum, lycee, Gymnasium, middle school
  - glose : a school for students intermediate between elementary school and college; usually grades 9 to 12
  - hyperonyme : school ; glose : an educational institution; "the school was founded in 1900"

### 352. `0d5ad922`

- mot français : « automate » (nom)
- mot anglais : « automaton »
- indication jointe à la traduction : Dispositif électronique destiné à la commande de processus industriel | Machine qui a les ressorts de son mouvement | Personne qui agit comme un robot, comme une machine. | Robot, machine de forme humaine.
- sens visé :
  - lemmes anglais : automaton, zombi, zombie
  - glose : someone who acts or responds in a mechanical or apathetic way; "only an automaton wouldn't have noticed"
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 353. `0a1fc656`

- mot français : « magnificence » (nom)
- mot anglais : « magnificence »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : magnificence, brilliance, splendor, splendour, grandeur, grandness
  - glose : the quality of being magnificent or splendid or grand; "for magnificence and personal service there is the Queen's hotel"; "his `Hamlet' lacks the brilliance that one expects"; "it is the university that gives the scene its stately splendor"; "an imaginative mix of old-fashioned grandeur and colorful art"; "advertisers capitalize on the grandness and elegance it brings to their products"
  - hyperonyme : elegance ; glose : a refined quality of gracefulness and good taste; "she conveys an aura of elegance and gentility"

### 354. `8893daf7`

- mot français : « bel » (nom)
- mot anglais : « bel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Bel
  - glose : Babylonian god of the earth; one of the supreme triad including Anu and Ea; earlier identified with En-lil
  - hyperonyme : (aucun)

### 355. `84c3a94d`

- mot français : « sacristie » (nom)
- mot anglais : « sacristy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : vestry, sacristy
  - glose : a room in a church where sacred vessels and vestments are kept or meetings are held
  - hyperonyme : room ; glose : an area within a building enclosed by walls and floor and ceiling; "the rooms were very small but they had a nice view"

### 356. `b0450248`

- mot français : « attitude » (nom)
- mot anglais : « position »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : position, stance, posture
  - glose : a rationalized mental attitude
  - hyperonyme : attitude, mental attitude ; glose : a complex mental state involving beliefs and feelings and values and dispositions to act in certain ways; "he had the attitude that work was fun"

### 357. `cdae3acb`

- mot français : « exil » (nom)
- mot anglais : « exile »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : exile, expatriate, expat
  - glose : a person who is voluntarily absent from home or country; "American expatriates"
  - hyperonyme : absentee ; glose : one that is absent or not in residence

### 358. `e0f9bc8a`

- mot français : « gouffre » (nom)
- mot anglais : « pit »
- indication jointe à la traduction : (Sens figuré) Chose qui cause des grandes pertes
- sens visé :
  - lemmes anglais : pit, cavity
  - glose : a sizeable hole (usually in the ground); "they dug a pit to bury the body"
  - hyperonyme : hole, hollow ; glose : a depression hollowed out of solid matter

### 359. `5036259f`

- mot français : « abrogation » (nom)
- mot anglais : « cancellation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cancellation
  - glose : the speech act of revoking or annulling or making void
  - hyperonyme : negation ; glose : the speech act of negating

### 360. `819339bb`

- mot français : « arrestation » (nom)
- mot anglais : « arrest »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : arrest, check, halt, hitch, stay, stop, stoppage
  - glose : the state of inactivity following an interruption; "the negotiations were in arrest"; "held them in check"; "during the halt he got some lunch"; "the momentary stay enabled him to escape the blow"; "he spent the entire stop in his seat"
  - hyperonyme : inaction, inactivity, inactiveness ; glose : the state of being inactive

### 361. `d00ba344`

- mot français : « accouchement » (nom)
- mot anglais : « labour »
- indication jointe à la traduction : (Reproduction) Action d’accoucher
- sens visé :
  - lemmes anglais : British Labour Party, Labour Party, Labour, Labor
  - glose : a political party formed in Great Britain in 1900; characterized by the promotion of labor's interests and formerly the socialization of key industries
  - hyperonyme : labor party, labour party ; glose : a left-of-center political party formed to represent the interest of ordinary working people

### 362. `a3993d2f`

- mot français : « contusion » (nom)
- mot anglais : « bruise »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bruise, contusion
  - glose : an injury that doesn't break the skin but results in some discoloration
  - hyperonyme : injury, hurt, harm, trauma ; glose : any physical damage to the body caused by violence or accident or fracture etc.

### 363. `5633bae1`

- mot français : « surréaliste » (nom)
- mot anglais : « surrealist »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : surrealist
  - glose : an artist who is a member of the movement called surrealism
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 364. `9c12ddb9`

- mot français : « député » (nom)
- mot anglais : « representative »
- indication jointe à la traduction : (France) (Canada)Selon les régimes, personne élue comme représentant d’une nation pour faire partie de la chambre basse ou unique du parlement. | Envoyé, délégué par une nation… pour faire partie d’une assemblée.
- sens visé :
  - lemmes anglais : congressman, congresswoman, representative
  - glose : a member of the United States House of Representatives
  - hyperonyme : legislator ; glose : someone who makes or enacts laws

### 365. `20feaaa6`

- mot français : « déficience » (nom)
- mot anglais : « disability »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : disability, disablement, handicap, impairment
  - glose : the condition of being unable to perform as a consequence of physical or mental unfitness; "reading disability"; "hearing impairment"
  - hyperonyme : unfitness, softness ; glose : poor physical condition; being out of shape or out of condition (as from a life of ease and luxury)

### 366. `c39b9596`

- mot français : « ardeur » (nom)
- mot anglais : « passion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : love, passion
  - glose : any object of warm affection or devotion; "the theater was her first love"; "he has a passion for cock fighting";
  - hyperonyme : object ; glose : the focus of cognitions or feelings; "objects of thought"; "the object of my affection"

### 367. `01e4bf50`

- mot français : « illustrateur » (nom)
- mot anglais : « illustrator »
- indication jointe à la traduction : dessinateur d’illustrations
- sens visé :
  - lemmes anglais : illustrator
  - glose : an artist who makes illustrations (for books or magazines or advertisements etc.)
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 368. `1371aac1`

- mot français : « rouge » (nom)
- mot anglais : « red »
- indication jointe à la traduction : couleur | feu tricolore
- sens visé :
  - lemmes anglais : Red, Red River
  - glose : a tributary of the Mississippi River that flows eastward from Texas along the southern boundary of Oklahoma and through Louisiana
  - hyperonyme : (aucun)

### 369. `4ef10a3d`

- mot français : « concordance » (nom)
- mot anglais : « concord »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Concord
  - glose : town in eastern Massachusetts near Boston where the first battle of the American Revolution was fought
  - hyperonyme : (aucun)

### 370. `581617dc`

- mot français : « pétrin » (nom)
- mot anglais : « trouble »
- indication jointe à la traduction : Embarras
- sens visé :
  - lemmes anglais : trouble
  - glose : an event causing distress or pain; "what is the trouble?"; "heart trouble"
  - hyperonyme : happening, occurrence, occurrent, natural event ; glose : an event that happens

### 371. `852796f7`

- mot français : « bureaucrate » (nom)
- mot anglais : « bureaucrat »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bureaucrat, administrative official
  - glose : an official of a bureaucracy
  - hyperonyme : official, functionary ; glose : a worker who holds or is invested with an office

### 372. `0b5ca3d3`

- mot français : « vitellus » (nom)
- mot anglais : « yolk »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : egg yolk, yolk
  - glose : the yellow spherical part of an egg that is surrounded by the albumen
  - hyperonyme : ingredient, fixings ; glose : food that is a component of a mixture in cooking; "the recipe lists all the fixings for a salad"

### 373. `d575abb5`

- mot français : « paire » (nom)
- mot anglais : « couple »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : couple, mates, match
  - glose : a pair of people who live together; "a married couple from Chicago"
  - hyperonyme : family, family unit ; glose : primary social group; parents and children; "he wanted to have a good job before starting a family"

### 374. `498088eb`

- mot français : « renaissance » (nom)
- mot anglais : « renaissance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Renaissance, Renascence
  - glose : the period of European history at the close of the Middle Ages and the rise of the modern world; a cultural rebirth from the 14th through the middle of the 17th centuries
  - hyperonyme : (aucun)

### 375. `f412df7d`

- mot français : « divergence » (nom)
- mot anglais : « separation »
- indication jointe à la traduction : (Sens figuré) Différence, désaccord. | Le fait de diverger.
- sens visé :
  - lemmes anglais : separation
  - glose : the space where a division or parting occurs; "he hid in the separation between walls"
  - hyperonyme : space ; glose : an area reserved for some particular purpose; "the laboratory's floor space"

### 376. `98dc909b`

- mot français : « batterie de cuisine » (nom)
- mot anglais : « cookware »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cooking utensil, cookware
  - glose : a kitchen utensil made of material that does not melt easily; used for cooking
  - hyperonyme : kitchen utensil ; glose : a utensil used in preparing food

### 377. `fb00bf31`

- mot français : « pouls » (nom)
- mot anglais : « pulsation »
- indication jointe à la traduction : Battement des artères...
- sens visé :
  - lemmes anglais : pulse, pulsation, heartbeat, beat
  - glose : the rhythmic contraction and expansion of the arteries with each beat of the heart; "he could feel the beat of her heart"
  - hyperonyme : periodic event, recurrent event ; glose : an event that recurs at intervals

### 378. `9394417d`

- mot français : « sous-vêtement » (nom)
- mot anglais : « pants »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bloomers, pants, drawers, knickers
  - glose : underpants worn by women; "she was afraid that her bloomers might have been showing"
  - hyperonyme : underpants ; glose : an undergarment that covers the body from the waist no further than to the thighs; usually worn next to the skin

### 379. `f6ec5d13`

- mot français : « carré » (nom)
- mot anglais : « square »
- indication jointe à la traduction : (Algèbre) Nombre résultant de la multiplication d’un nombre par lui-même | (Géométrie) Figure géométrique plane | (Mathématiques) (Par extension) Objet mathématique résultant de la multiplication d’un objet mathématique par lui-même.
- sens visé :
  - lemmes anglais : square
  - glose : any artifact having a shape similar to a plane geometric figure with four equal sides and four right angles; "a checkerboard has 64 squares"
  - hyperonyme : artifact, artefact ; glose : a man-made object taken as a whole

### 380. `79ab21fd`

- mot français : « feuillage » (nom)
- mot anglais : « foliage »
- indication jointe à la traduction : L’ensemble des feuilles d’un ou de plusieurs arbres. | Représentation plus ou moins fidèles de feuillage, soit en sculpture, soit en ouvrage de tapisserie, etc.
- sens visé :
  - lemmes anglais : leaf, leafage, foliage
  - glose : the main organ of photosynthesis and transpiration in higher plants
  - hyperonyme : plant organ ; glose : a functional and structural unit of a plant or fungus

### 381. `251cfe02`

- mot français : « chambranle » (nom)
- mot anglais : « frame »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : skeleton, skeletal frame, frame, underframe
  - glose : the internal supporting structure that gives an artifact its shape; "the building has a steel skeleton"
  - hyperonyme : supporting structure ; glose : a structure that serves to support something

### 382. `afa2c263`

- mot français : « ré » (nom)
- mot anglais : « re »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : re, ray
  - glose : the syllable naming the second (supertonic) note of any major scale in solmization
  - hyperonyme : solfa syllable ; glose : one of the names for notes of a musical scale in solmization

### 383. `8fbe890d`

- mot français : « terme » (nom)
- mot anglais : « expression »
- indication jointe à la traduction : mathématiques : ensemble de symboles
- sens visé :
  - lemmes anglais : formula, expression
  - glose : a group of symbols that make a mathematical statement
  - hyperonyme : mathematical statement ; glose : a statement of a mathematical relation

### 384. `6d2ebf88`

- mot français : « fonction » (nom)
- mot anglais : « capacity »
- indication jointe à la traduction : Activité qui tend à un but précis
- sens visé :
  - lemmes anglais : capability, capacity
  - glose : the susceptibility of something to a particular treatment; "the capability of a metal to be fused"
  - hyperonyme : susceptibility, susceptibleness ; glose : the state of being susceptible; easily affected

### 385. `7e3bd169`

- mot français : « attitude » (nom)
- mot anglais : « stance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : position, stance, posture
  - glose : a rationalized mental attitude
  - hyperonyme : attitude, mental attitude ; glose : a complex mental state involving beliefs and feelings and values and dispositions to act in certain ways; "he had the attitude that work was fun"

### 386. `598eb7ad`

- mot français : « colle » (nom)
- mot anglais : « paste »
- indication jointe à la traduction : Matière adhérente qui permet de faire tenir l’un contre l’autre deux objets.
- sens visé :
  - lemmes anglais : paste, library paste
  - glose : an adhesive made from water and flour or starch; used on paper and paperboard
  - hyperonyme : adhesive material, adhesive agent, adhesive ; glose : a substance that unites or bonds surfaces together

### 387. `a9dd6a30`

- mot français : « chose » (nom)
- mot anglais : « case »
- indication jointe à la traduction : mot, idée, évènement ou énumération dont on parle
- sens visé :
  - lemmes anglais : event, case
  - glose : a special set of circumstances; "in that event, the first possibility is excluded"; "it may rain in which case the picnic will be canceled"
  - hyperonyme : circumstance ; glose : a condition that accompanies or influences some event or activity

### 388. `777d4dcc`

- mot français : « irritation » (nom)
- mot anglais : « irritation »
- indication jointe à la traduction : Colère | Inflammation douloureuse | État d’une personne irritée
- sens visé :
  - lemmes anglais : aggravation, irritation, provocation
  - glose : unfriendly behavior that causes anger or resentment
  - hyperonyme : aggression ; glose : deliberately unfriendly behavior

### 389. `f3f53eb3`

- mot français : « ratiocination » (nom)
- mot anglais : « ratiocination »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : conclusion, ratiocination
  - glose : the proposition arrived at by logical reasoning (such as the proposition that must follow from the major and minor premises of a syllogism)
  - hyperonyme : proposition ; glose : (logic) a statement that affirms or denies something and is either true or false

### 390. `41217601`

- mot français : « Chien / chien » (nom)
- mot anglais : « dog »
- indication jointe à la traduction : Mammifère carnivore
- sens visé :
  - lemmes anglais : dog
  - glose : informal term for a man; "you lucky dog"
  - hyperonyme : chap, fellow, feller, fella, lad, gent, blighter, cuss, bloke ; glose : a boy or man; "that chap is your host"; "there's a fellow at the door"; "he's a likable cuss"; "he's a good bloke"

### 391. `496b77e3`

- mot français : « enculé » (nom)
- mot anglais : « bugger »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : sodomite, sodomist, sod, bugger
  - glose : someone who engages in anal copulation (especially a male who engages in anal copulation with another male)
  - hyperonyme : pervert, deviant, deviate, degenerate ; glose : a person whose behavior deviates from what is acceptable especially in sexual behavior

### 392. `fe9b3aa8`

- mot français : « plinthe » (nom)
- mot anglais : « plinth »
- indication jointe à la traduction : (Antiquité) Pierre plate et carrée qui se trouve sous la colonne ou au-dessus du chapiteau. | (Architecture) Tablette carrée formant un socle.
- sens visé :
  - lemmes anglais : pedestal, plinth, footstall
  - glose : an architectural support or base (as for a column or statue)
  - hyperonyme : support ; glose : supporting structure that holds up or provides a foundation; "the statue stood on a marble support"

### 393. `812ce9fb`

- mot français : « navet » (nom)
- mot anglais : « turkey »
- indication jointe à la traduction : Mauvais film.
- sens visé :
  - lemmes anglais : joker, turkey
  - glose : a person who does something thoughtless or annoying; "some joker is blocking the driveway"
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 394. `4aab031b`

- mot français : « cercle » (nom)
- mot anglais : « round »
- indication jointe à la traduction : (Géométrie) Dans un plan euclidien, lieu de tous les points équidistants d’un point donné.
- sens visé :
  - lemmes anglais : round
  - glose : an outburst of applause; "there was a round of applause"
  - hyperonyme : applause, hand clapping, clapping ; glose : a demonstration of approval by clapping the hands together

### 395. `a3f35673`

- mot français : « fouet » (nom)
- mot anglais : « whisk »
- indication jointe à la traduction : Ustensile de cuisine
- sens visé :
  - lemmes anglais : whisk, whisk broom
  - glose : a small short-handled broom used to brush clothes
  - hyperonyme : broom ; glose : a cleaning implement for sweeping; bundle of straws or twigs attached to a long handle

### 396. `0fdccc9e`

- mot français : « module » (nom)
- mot anglais : « modulus »
- indication jointe à la traduction : Longueur d'un vecteur | Valeur absolue d'un nombre complexe
- sens visé :
  - lemmes anglais : modulus
  - glose : the absolute value of a complex number
  - hyperonyme : absolute value, numerical value ; glose : a real number regardless of its sign

### 397. `fd64ecad`

- mot français : « reproduction » (nom)
- mot anglais : « reproduction »
- indication jointe à la traduction : action perpétuant l’espèce
- sens visé :
  - lemmes anglais : reproduction
  - glose : the process of generating offspring
  - hyperonyme : organic process, biological process ; glose : a process occurring in living organisms

### 398. `8ab7c9fe`

- mot français : « histoire » (nom)
- mot anglais : « account »
- indication jointe à la traduction : Récit, aventure, conte
- sens visé :
  - lemmes anglais : report, news report, story, account, write up
  - glose : a short account of the news; "the report of his speech"; "the story was on the 11 o'clock news"; "the account of his speech that was given on the evening news made the governor furious"
  - hyperonyme : news ; glose : information reported in a newspaper or news magazine; "the news of my death was greatly exaggerated"

### 399. `d81c08bf`

- mot français : « cane » (nom)
- mot anglais : « duck »
- indication jointe à la traduction : Femelle du canard
- sens visé :
  - lemmes anglais : duck
  - glose : a heavy cotton fabric of plain weave; used for clothing and tents
  - hyperonyme : fabric, cloth, material, textile ; glose : artifact made by weaving or felting or knitting or crocheting natural or synthetic fibers; "the fabric in the curtains was light and semitransparent"; "woven cloth originated in Mesopotamia around 5000 BC"; "she measured off enough material for a dress"

### 400. `6777e6be`

- mot français : « patriarcat » (nom)
- mot anglais : « patriarchy »
- indication jointe à la traduction : (Sociologie) Type d’organisation sociale fondé sur la détention de l’autorité par les hommes chefs de famille.
- sens visé :
  - lemmes anglais : patriarchy, patriarchate
  - glose : a form of social organization in which a male is the family head and title is traced through the male line
  - hyperonyme : social organization, social organisation, social structure, social system, structure ; glose : the people in a society considered as a system organized by a characteristic pattern of relationships; "the social organization of England and America is very different"; "sociologists have studied the changing structure of the family"

### 401. `20bf16e5`

- mot français : « pétard » (nom)
- mot anglais : « torpedo »
- indication jointe à la traduction : (Chemin de fer) Petite boîte détonante que l’on place sur un rail comme signal
- sens visé :
  - lemmes anglais : gunman, gunslinger, hired gun, gun, gun for hire, triggerman, hit man, hitman, torpedo, shooter
  - glose : a professional killer who uses a gun
  - hyperonyme : murderer, liquidator, manslayer ; glose : a criminal who commits homicide (who performs the unlawful premeditated killing of another human being)

### 402. `580e6c92`

- mot français : « maintenance » (nom)
- mot anglais : « maintenance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : sustenance, sustentation, sustainment, maintenance, upkeep
  - glose : the act of sustaining life by food or providing a means of subsistence; "they were in want of sustenance"; "fishing was their main sustainment"
  - hyperonyme : support ; glose : the activity of providing for or maintaining by supplying with money or necessities; "his support kept the family together"; "they gave him emotional support during difficult times"

### 403. `eac9792d`

- mot français : « œuvre » (nom)
- mot anglais : « creation »
- indication jointe à la traduction : Production littéraire, artistique ou intellectuelle
- sens visé :
  - lemmes anglais : Creation
  - glose : (theology) God's act of bringing the universe into existence
  - hyperonyme : (aucun)

### 404. `e36d08d8`

- mot français : « opprobre » (nom)
- mot anglais : « shame »
- indication jointe à la traduction : Très grande honte publique, déshonneur.
- sens visé :
  - lemmes anglais : shame
  - glose : a painful emotion resulting from an awareness of inadequacy or guilt
  - hyperonyme : feeling ; glose : the experiencing of affective and emotional states; "she had a feeling of euphoria"; "he had terrible feelings of guilt"; "I disliked him and the feeling was mutual"

### 405. `ec447100`

- mot français : « militaire » (nom)
- mot anglais : « military »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : military, armed forces, armed services, military machine, war machine
  - glose : the military forces of a nation; "their military is the largest in the region"; "the military machine is the same one we faced in 1991 but now it is weaker"
  - hyperonyme : force, personnel ; glose : group of people willing to obey orders; "a public force is necessary to give security to the rights of citizens"

### 406. `4158a3bc`

- mot français : « alambic » (nom)
- mot anglais : « still »
- indication jointe à la traduction : Appareil qui sert à distiller.
- sens visé :
  - lemmes anglais : hush, stillness, still
  - glose : (poetic) tranquil silence; "the still of the night"
  - hyperonyme : silence, quiet ; glose : the absence of sound; "he needed silence in order to sleep"; "the street was quiet"

### 407. `08a3c16c`

- mot français : « choix » (nom)
- mot anglais : « call »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : call
  - glose : a request; "many calls for Christmas stories"; "not many calls for buggywhips"
  - hyperonyme : request, asking ; glose : the verbal act of requesting

### 408. `d0811e6a`

- mot français : « fléau » (nom)
- mot anglais : « scourge »
- indication jointe à la traduction : (Figuré) Toute grande calamité | (Par extension) Être ou chose nuisible, redoutable ; calamité
- sens visé :
  - lemmes anglais : scourge, flagellum
  - glose : a whip used to inflict punishment (often used for pedantic humor)
  - hyperonyme : whip ; glose : an instrument with a handle and a flexible lash that is used for whipping

### 409. `3baff1b3`

- mot français : « aérostat » (nom)
- mot anglais : « lighter-than-air craft »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : lighter-than-air craft
  - glose : aircraft supported by its own buoyancy
  - hyperonyme : aircraft ; glose : a vehicle that can fly

### 410. `bb6bb9ad`

- mot français : « fils de pute » (nom)
- mot anglais : « son of a bitch »
- indication jointe à la traduction : Enfant de prostituée | Personne méprisable
- sens visé :
  - lemmes anglais : asshole, bastard, cocksucker, dickhead, shit, mother fucker, motherfucker, prick, whoreson, son of a bitch, SOB
  - glose : insulting terms of address for people who are stupid or irritating or ridiculous
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 411. `d04b78c0`

- mot français : « importance » (nom)
- mot anglais : « importance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : importance
  - glose : the quality of being important and worthy of note; "the importance of a well-balanced diet"
  - hyperonyme : value ; glose : the quality (positive or negative) that renders something desirable or valuable; "the Shakespearean Shylock is of dubious value in the modern world"

### 412. `2084e559`

- mot français : « brebis » (nom)
- mot anglais : « flock »
- indication jointe à la traduction : (Religion) Chrétien, en tant qu’il est sous la conduite de son pasteur.
- sens visé :
  - lemmes anglais : troop, flock
  - glose : an orderly crowd; "a troop of children"
  - hyperonyme : crowd ; glose : a large number of things or people considered together; "a crowd of insects assembled around the flowers"

### 413. `4c039d05`

- mot français : « racine » (nom)
- mot anglais : « root »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : root
  - glose : a number that, when multiplied by itself some number of times, equals a given number
  - hyperonyme : number ; glose : a concept of quantity involving zero and units; "every number has a unique position in the sequence"

### 414. `f5579b37`

- mot français : « déification » (nom)
- mot anglais : « deification »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : deification, exaltation, apotheosis
  - glose : the elevation of a person (as to the status of a god)
  - hyperonyme : worship ; glose : the activity of worshipping

### 415. `6b545011`

- mot français : « museau » (nom)
- mot anglais : « snout »
- indication jointe à la traduction : Partie de la tête de certains animaux, qui comprend la gueule et le nez
- sens visé :
  - lemmes anglais : beak, honker, hooter, nozzle, snoot, snout, schnozzle, schnoz
  - glose : informal terms for the nose
  - hyperonyme : nose, olfactory organ ; glose : the organ of smell and entrance to the respiratory tract; the prominent part of the face of man or other mammals; "he has a cold in the nose"

### 416. `d7607c5b`

- mot français : « football américain » (nom)
- mot anglais : « American football »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : American football, American football game
  - glose : a game played by two teams of 11 players on a rectangular field 100 yards long; teams try to get possession of the ball and advance it across the opponents goal line in a series of (running or passing) plays
  - hyperonyme : football, football game ; glose : any of various games played with a ball (round or oval) in which two teams try to kick or carry or propel the ball into each other's goal

### 417. `ec68d29a`

- mot français : « accord » (nom)
- mot anglais : « agreement »
- indication jointe à la traduction : Convention que l’on fait pour terminer un différend | Rapport des mots entre eux | union, entente, unisson, harmonie
- sens visé :
  - lemmes anglais : agreement
  - glose : the verbal act of agreeing
  - hyperonyme : speech act ; glose : the use of language to perform some act

### 418. `a178f11e`

- mot français : « constipation » (nom)
- mot anglais : « constipation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : constipation, irregularity
  - glose : irregular and infrequent or difficult evacuation of the bowels; can be a symptom of intestinal obstruction or diverticulitis
  - hyperonyme : symptom ; glose : (medicine) any sensation or change in bodily function that is experienced by a patient and is associated with a particular disease

### 419. `49aec1bd`

- mot français : « lurcher » (nom)
- mot anglais : « lurcher »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : lurker, skulker, lurcher
  - glose : someone waiting in concealment
  - hyperonyme : waiter ; glose : a person who waits or awaits

### 420. `5112fbb4`

- mot français : « pique » (nom)
- mot anglais : « pike »
- indication jointe à la traduction : (Militaire) Sorte d’arme formée d’un long bois dont le bout est garni d’un fer plat et pointu.
- sens visé :
  - lemmes anglais : pike
  - glose : medieval weapon consisting of a spearhead attached to a long pole or pikestaff; superseded by the bayonet
  - hyperonyme : weapon, arm, weapon system ; glose : any instrument or instrumentality used in fighting or hunting; "he was licensed to carry a weapon"

### 421. `acb2c5d8`

- mot français : « stupéfaction » (nom)
- mot anglais : « awe »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : fear, reverence, awe, veneration
  - glose : a feeling of profound respect for someone or something; "the fear of God"; "the Chinese reverence for the dead"; "the French treat food with gentle reverence"; "his respect for the law bordered on veneration"
  - hyperonyme : emotion ; glose : any strong feeling

### 422. `da6545f2`

- mot français : « indulgence » (nom)
- mot anglais : « mercy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : clemency, mercifulness, mercy
  - glose : leniency and compassion shown toward offenders by a person or agency charged with administering justice; "he threw himself on the mercy of the court"
  - hyperonyme : lenience, leniency ; glose : lightening a penalty or excusing from a chore by judges or parents or teachers

### 423. `1d4e065e`

- mot français : « éventail » (nom)
- mot anglais : « fan »
- indication jointe à la traduction : Instrument pour s’éventer
- sens visé :
  - lemmes anglais : fan
  - glose : a device for creating a current of air by movement of a surface or surfaces
  - hyperonyme : device ; glose : an instrumentality invented for a particular purpose; "the device is small enough to wear on your wrist"; "a device intended to conserve water"

### 424. `d920c919`

- mot français : « drapeau » (nom)
- mot anglais : « flag »
- indication jointe à la traduction : Pièce d’étoffe qu’on attache à une espèce de lance
- sens visé :
  - lemmes anglais : iris, flag, fleur-de-lis, sword lily
  - glose : plants with sword-shaped leaves and erect stalks bearing bright-colored flowers composed of three petals and three drooping sepals
  - hyperonyme : iridaceous plant ; glose : any bulbous plant of the family Iridaceae

### 425. `fb75db62`

- mot français : « local » (nom)
- mot anglais : « premises »
- indication jointe à la traduction : Ensemble regroupant une propriété ou une surface cadastrale. | Lieu, bâtiment à destination de commerce ou d’industrie.
- sens visé :
  - lemmes anglais : premises
  - glose : land and the buildings on it; "bread is baked on the premises"; "the were evicted from the premises"
  - hyperonyme : site, land site ; glose : the piece of land on which something is located (or is to be located); "a good site for the school"

### 426. `59285ebd`

- mot français : « flotteur » (nom)
- mot anglais : « raftsman »
- indication jointe à la traduction : Ouvrier qui fait des trains de bois
- sens visé :
  - lemmes anglais : raftsman, raftman, rafter
  - glose : someone who travels by raft
  - hyperonyme : traveler, traveller ; glose : a person who changes location

### 427. `fa29298d`

- mot français : « bleuet » (nom)
- mot anglais : « blueberry »
- indication jointe à la traduction : Fruit
- sens visé :
  - lemmes anglais : blueberry, blueberry bush
  - glose : any of numerous shrubs of the genus Vaccinium bearing blueberries
  - hyperonyme : shrub, bush ; glose : a low woody perennial plant usually having several major stems

### 428. `f3406fed`

- mot français : « hyperpigmentation » (nom)
- mot anglais : « hyperpigmentation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : hyperpigmentation
  - glose : unusual darkening of the skin
  - hyperonyme : physical condition, physiological state, physiological condition ; glose : the condition or state of the body or bodily functions

### 429. `b4bab4ae`

- mot français : « Mr. » (nom)
- mot anglais : « Mr. »
- indication jointe à la traduction : Titre d’un anglophone
- sens visé :
  - lemmes anglais : Mister, Mr, Mr.
  - glose : a form of address for a man
  - hyperonyme : title, title of respect, form of address ; glose : an identifying appellation signifying status or function: e.g. `Mr.' or `General'; "the professor didn't like his friends to use his formal title"

### 430. `0a72039f`

- mot français : « assaut » (nom)
- mot anglais : « assault »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Assault
  - glose : thoroughbred that won the triple crown in 1946
  - hyperonyme : (aucun)

### 431. `a0da61d5`

- mot français : « homicide » (nom)
- mot anglais : « murderer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : murderer, liquidator, manslayer
  - glose : a criminal who commits homicide (who performs the unlawful premeditated killing of another human being)
  - hyperonyme : criminal, felon, crook, outlaw, malefactor ; glose : someone who has committed a crime or has been legally convicted of a crime
  - hyperonyme : killer, slayer ; glose : someone who causes the death of a person or animal

### 432. `8ce55d1c`

- mot français : « vengeance » (nom)
- mot anglais : « vengeance »
- indication jointe à la traduction : Peine causée à l’offenseur pour la satisfaction personnelle de l’offensé
- sens visé :
  - lemmes anglais : vengeance, retribution, payback
  - glose : the act of taking revenge (harming someone in retaliation for something harmful that they have done) especially in the next life; "Vengeance is mine; I will repay, saith the Lord"--Romans 12:19; "For vengeance I would do nothing. This nation is too great to look for mere revenge"--James Garfield; "he swore vengeance on the man who betrayed him"; "the swiftness of divine retribution"
  - hyperonyme : retaliation, revenge ; glose : action taken in return for an injury or offense

### 433. `6bfbf174`

- mot français : « opposé » (nom)
- mot anglais : « opposite »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : reverse, contrary, opposite
  - glose : a relation of direct opposition; "we thought Sue was older than Bill but just the reverse was true"
  - hyperonyme : opposition, oppositeness ; glose : the relation between opposed entities

### 434. `c766ad77`

- mot français : « rade » (nom)
- mot anglais : « dive »
- indication jointe à la traduction : voir bar
- sens visé :
  - lemmes anglais : honkytonk, dive
  - glose : a cheap disreputable nightclub or dance hall
  - hyperonyme : cabaret, nightclub, night club, club, nightspot ; glose : a spot that is open late at night and that provides entertainment (as singers or dancers) as well as dancing and food and drink; "don't expect a good meal at a cabaret"; "the gossip columnist got his information by visiting nightclubs every night"; "he played the drums at a jazz club"

### 435. `e3f310de`

- mot français : « sexe » (nom)
- mot anglais : « sex »
- indication jointe à la traduction : Genre biologique | Rapport sexuel
- sens visé :
  - lemmes anglais : sexual activity, sexual practice, sex, sex activity
  - glose : activities associated with sexual intercourse; "they had sex in the back seat"
  - hyperonyme : bodily process, body process, bodily function, activity ; glose : an organic process that takes place in the body; "respiratory activity"

### 436. `12ee9d83`

- mot français : « malchance » (nom)
- mot anglais : « adversity »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : adversity, hardship, hard knocks
  - glose : a state of misfortune or affliction; "debt-ridden farmers struggling with adversity"; "a life of hardship"
  - hyperonyme : misfortune, bad luck, tough luck, ill luck ; glose : an unfortunate state resulting from unfavorable outcomes

### 437. `0d2e8f01`

- mot français : « vice » (nom)
- mot anglais : « vice »
- indication jointe à la traduction : (Absolument) Disposition habituelle au mal, chez l’humain. En ce sens, il est opposé à la vertu. | (En particulier) Goût du plaisir, libertinage, débauche, recherche du plaisir sexuel. | Disposition à faire un certain mal particulier. | Goût dépravé, pratique contre nature. Goût considéré (cela dépend des lieux et des époques) comme de la perversité.
- sens visé :
  - lemmes anglais : frailty, vice
  - glose : moral weakness
  - hyperonyme : evil, evilness ; glose : the quality of being morally wrong in principle or practice; "attempts to explain the origin of evil in the world"

### 438. `f2797b07`

- mot français : « Angle » (nom)
- mot anglais : « Angle »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : slant, angle
  - glose : a biased way of looking at or presenting something
  - hyperonyme : point of view, viewpoint, stand, standpoint ; glose : a mental position from which things are viewed; "we should consider this problem from the viewpoint of the Russians"; "teaching history gave him a special point of view toward current events"

### 439. `68f99192`

- mot français : « tubercule » (nom)
- mot anglais : « tubercle »
- indication jointe à la traduction : excroissance
- sens visé :
  - lemmes anglais : tubercle
  - glose : a swelling that is the characteristic lesion of tuberculosis
  - hyperonyme : lesion ; glose : any localized abnormal structural change in a bodily part

### 440. `a831b1b6`

- mot français : « mallette » (nom)
- mot anglais : « briefcase »
- indication jointe à la traduction : Petite malle.
- sens visé :
  - lemmes anglais : briefcase
  - glose : a case with a handle; for carrying papers or files or books
  - hyperonyme : case ; glose : a portable container for carrying several objects; "the musicians left their instrument cases backstage"

### 441. `5e43761e`

- mot français : « mouchard » (nom)
- mot anglais : « bug »
- indication jointe à la traduction : Espion, indicateur pour la police
- sens visé :
  - lemmes anglais : microbe, bug, germ
  - glose : a minute life form (especially a disease-causing bacterium); the term is not in technical use
  - hyperonyme : microorganism, micro-organism ; glose : any organism of microscopic size

### 442. `6b362f05`

- mot français : « quintette » (nom)
- mot anglais : « quintet »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : quintet, quintette, quintuplet, quintuple
  - glose : a set of five similar things considered as a unit
  - hyperonyme : set ; glose : a group of things of the same kind that belong together and are so used; "a set of books"; "a set of golf clubs"; "a set of teeth"

### 443. `5d132a7e`

- mot français : « colophane » (nom)
- mot anglais : « rosin »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : resin, rosin
  - glose : any of a class of solid or semisolid viscous substances obtained either as exudations from certain plants or prepared by polymerization of simple molecules
  - hyperonyme : organic compound ; glose : any compound of carbon and another element or a radical

### 444. `e68394d2`

- mot français : « pile » (nom)
- mot anglais : « tails »
- indication jointe à la traduction : Côté d’une pièce de monnaie opposée au côté face
- sens visé :
  - lemmes anglais : dress suit, full dress, tailcoat, tail coat, tails, white tie, white tie and tails
  - glose : formalwear consisting of full evening dress for men
  - hyperonyme : formalwear, eveningwear, evening dress, evening clothes ; glose : attire to wear on formal occasions in the evening

### 445. `d9c68ad7`

- mot français : « nuitée » (nom)
- mot anglais : « night »
- indication jointe à la traduction : Espace d’une nuit, notamment pour le sommeil.
- sens visé :
  - lemmes anglais : Nox, Night
  - glose : Roman goddess of night; daughter of Erebus; counterpart of Greek Nyx
  - hyperonyme : (aucun)

### 446. `d08f766e`

- mot français : « heel » (nom)
- mot anglais : « heel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : heel
  - glose : the bottom of a shoe or boot; the back part of a shoe or boot that touches the ground and provides elevation
  - hyperonyme : bottom, underside, undersurface ; glose : the lower side of anything

### 447. `18d5267e`

- mot français : « pièce » (nom)
- mot anglais : « ward »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Ward, Montgomery Ward, Aaron Montgomery Ward
  - glose : United States businessman who in 1872 established a successful mail-order business (1843-1913)
  - hyperonyme : (aucun)

### 448. `00e6669b`

- mot français : « teinte » (nom)
- mot anglais : « shade »
- indication jointe à la traduction : (Peinture) Nuance de couleur.
- sens visé :
  - lemmes anglais : tad, shade
  - glose : a slight amount or degree of difference; "a tad too expensive"; "not a tad of difference"; "the new model is a shade better than the old one"
  - hyperonyme : small indefinite quantity, small indefinite amount ; glose : an indefinite quantity that is below average size or magnitude

### 449. `edd0c992`

- mot français : « ensorceleur » (nom)
- mot anglais : « sorceress »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : sorceress
  - glose : a woman sorcerer
  - hyperonyme : sorcerer, magician, wizard, necromancer, thaumaturge, thaumaturgist ; glose : one who practices magic or sorcery

### 450. `62247687`

- mot français : « limier » (nom)
- mot anglais : « bloodhound »
- indication jointe à la traduction : Chien de chasse
- sens visé :
  - lemmes anglais : bloodhound, sleuthhound
  - glose : a breed of large powerful hound of European origin having very acute smell and used in tracking
  - hyperonyme : hound, hound dog ; glose : any of several breeds of dog used for hunting typically having large drooping ears

### 451. `d01d5d31`

- mot français : « éclairement » (nom)
- mot anglais : « illuminance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : illuminance, illumination
  - glose : the luminous flux incident on a unit area
  - hyperonyme : luminosity, brightness, brightness level, luminance, luminousness, light ; glose : the quality of being luminous; emitting or reflecting light; "its luminosity is measured relative to that of our sun"

### 452. `08736d94`

- mot français : « dysharmonie » (nom)
- mot anglais : « disharmony »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : disharmony, inharmoniousness
  - glose : a lack of harmony
  - hyperonyme : dissonance ; glose : disagreeable sounds

### 453. `dd2c59a9`

- mot français : « pêche » (nom)
- mot anglais : « Fish »
- indication jointe à la traduction : Jeu de cartes
- sens visé :
  - lemmes anglais : fish
  - glose : the flesh of fish used as food; "in Japan most fish is eaten raw"; "after the scare about foot-and-mouth disease a lot of people started eating fish instead of meat"; "they have a chef who specializes in fish"
  - hyperonyme : food, solid food ; glose : any solid substance (as opposed to liquid) that is used as a source of nourishment; "food and drink"

### 454. `b524cc87`

- mot français : « envoi » (nom)
- mot anglais : « package »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : package, bundle, packet, parcel
  - glose : a collection of things wrapped or boxed together
  - hyperonyme : collection, aggregation, accumulation, assemblage ; glose : several things grouped together or considered as a whole

### 455. `69b3aecb`

- mot français : « biche » (nom)
- mot anglais : « doe »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Department of Energy, Energy Department, Energy, DOE
  - glose : the federal department responsible for maintaining a national energy policy of the United States; created in 1977
  - hyperonyme : executive department ; glose : a federal department in the executive branch of the government of the United States

### 456. `92885e35`

- mot français : « junior » (nom)
- mot anglais : « junior »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Junior, Jr, Jnr
  - glose : a son who has the same first name as his father
  - hyperonyme : son, boy ; glose : a male human offspring; "their son became a famous judge"; "his boy is taller than he is"

### 457. `ed2ac11b`

- mot français : « bécasseau maubèche » (nom)
- mot anglais : « knot »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : knot
  - glose : a hard cross-grained round piece of wood in a board where a branch emerged; "the saw buckled when it hit a knot"
  - hyperonyme : wood ; glose : the hard fibrous lignified substance under the bark of trees

### 458. `b842696f`

- mot français : « cercueil » (nom)
- mot anglais : « casket »
- indication jointe à la traduction : Caisse destinée à un défunt
- sens visé :
  - lemmes anglais : casket, jewel casket
  - glose : small and often ornate box for holding jewels or other valuables
  - hyperonyme : box ; glose : a (usually rectangular) container; may have a lid; "he rummaged through a box of spare parts"

### 459. `f01b952e`

- mot français : « crasse » (nom)
- mot anglais : « filth »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dirt, filth, grime, soil, stain, grease, grunge
  - glose : the state of being covered with unclean things
  - hyperonyme : dirtiness, uncleanness ; glose : the state of being unsanitary

### 460. `61df883c`

- mot français : « artifice » (nom)
- mot anglais : « trickery »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : trickery, chicanery, chicane, guile, wile, shenanigan
  - glose : the use of tricks to deceive someone (usually to extract money from them)
  - hyperonyme : deception, deceit, dissembling, dissimulation ; glose : the act of deceiving

### 461. `0a66e2ea`

- mot français : « abord » (nom)
- mot anglais : « connection »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : connection, connexion
  - glose : shifting from one form of transportation to another; "the plane was late and he missed his connection in Atlanta"
  - hyperonyme : transportation, transport, transfer, transferral, conveyance ; glose : the act of moving something from one location to another

### 462. `2f51acf0`

- mot français : « arrondi » (nom)
- mot anglais : « roundness »
- indication jointe à la traduction : partie arrondie
- sens visé :
  - lemmes anglais : roundness, rotundity
  - glose : the fullness of a tone of voice; "there is a musky roundness to his wordiness"
  - hyperonyme : tone, tone of voice ; glose : the quality of a person's voice; "he began in a conversational tone"; "he spoke in a nervous tone of voice"

### 463. `d92fc4a7`

- mot français : « échec » (nom)
- mot anglais : « reversal »
- indication jointe à la traduction : Revers dans une entreprise.
- sens visé :
  - lemmes anglais : about-face, volte-face, reversal, policy change
  - glose : a major change in attitude or principle or point of view; "an about-face on foreign policy"
  - hyperonyme : change ; glose : the action of changing something; "the change of government had no impact on the economy"; "his change on abortion cost him the election"

### 464. `08e15867`

- mot français : « navet » (nom)
- mot anglais : « turkey »
- indication jointe à la traduction : Mauvais film.
- sens visé :
  - lemmes anglais : turkey, Meleagris gallopavo
  - glose : large gallinaceous bird with fan-shaped tail; widely domesticated for food
  - hyperonyme : domestic fowl, fowl, poultry ; glose : a domesticated gallinaceous bird thought to be descended from the red jungle fowl

### 465. `29db51e6`

- mot français : « pie » (nom)
- mot anglais : « loudmouth »
- indication jointe à la traduction : Personne bavarde
- sens visé :
  - lemmes anglais : loudmouth, blusterer
  - glose : a person who causes trouble by speaking indiscreetly
  - hyperonyme : troublemaker, trouble maker, troubler, mischief-maker, bad hat ; glose : someone who deliberately stirs up trouble

### 466. `63df0fb6`

- mot français : « affliction » (nom)
- mot anglais : « sadness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gloominess, lugubriousness, sadness
  - glose : the quality of excessive mournfulness and uncheerfulness
  - hyperonyme : uncheerfulness ; glose : not conducive to cheer or good spirits

### 467. `a18c0a9f`

- mot français : « judo » (nom)
- mot anglais : « judo »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : judo
  - glose : a sport adapted from jujitsu (using principles of not resisting) and similar to wrestling; developed in Japan
  - hyperonyme : sport, athletics ; glose : an active diversion requiring physical exertion and competition
  - hyperonyme : martial art ; glose : any of several Oriental arts of weaponless self-defense; usually practiced as a sport; "he had a black belt in the martial arts"

### 468. `2606192e`

- mot français : « gala » (nom)
- mot anglais : « gala »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gala, gala affair, jamboree, blowout
  - glose : a gay festivity
  - hyperonyme : celebration, festivity ; glose : any joyous diversion

### 469. `cce86fd7`

- mot français : « grâce » (nom)
- mot anglais : « grace »
- indication jointe à la traduction : Aide que Dieu donne aux hommes pour leur salut | Ce qui plait dans les attitudes | Prière que l’on fait après le repas
- sens visé :
  - lemmes anglais : Grace
  - glose : (Greek mythology) one of three sisters who were the givers of beauty and charm; a favorite subject for sculptors
  - hyperonyme : Greek deity ; glose : a deity worshipped by the ancient Greeks

### 470. `dbca8ec6`

- mot français : « Mat » (nom)
- mot anglais : « AB »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : abdominal, abdominal muscle, ab
  - glose : the muscles of the abdomen
  - hyperonyme : skeletal muscle, striated muscle ; glose : a muscle that is connected at either or both ends to a bone and so move parts of the skeleton; a muscle that is characterized by transverse stripes

### 471. `9dc21006`

- mot français : « terre » (nom)
- mot anglais : « ground »
- indication jointe à la traduction : Matériau meuble où poussent les végétaux
- sens visé :
  - lemmes anglais : reason, ground
  - glose : a rational motive for a belief or action; "the reason that war was declared"; "the grounds for their declaration"
  - hyperonyme : rational motive ; glose : a motive that can be defended by reasoning or logical argument

### 472. `10c98985`

- mot français : « frère » (nom)
- mot anglais : « brother »
- indication jointe à la traduction : Fils proche | Terme religieux marquant l’appartenance à un ordre
- sens visé :
  - lemmes anglais : Brother
  - glose : (Roman Catholic Church) a title given to a monk and used as form of address; "a Benedictine Brother"
  - hyperonyme : monk, monastic ; glose : a male religious living in a cloister and devoting himself to contemplation and prayer and work

### 473. `c574a6a2`

- mot français : « furcula » (nom)
- mot anglais : « wishbone »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : wishbone, wishing bone
  - glose : the furcula of a domestic fowl
  - hyperonyme : furcula ; glose : a forked bone formed by the fusion of the clavicles of most birds

### 474. `d8b1791c`

- mot français : « objectif » (nom)
- mot anglais : « goal »
- indication jointe à la traduction : But que l’on cherche à atteindre
- sens visé :
  - lemmes anglais : goal, end
  - glose : the state of affairs that a plan is intended to achieve and that (when achieved) terminates behavior intended to achieve it; "the ends justify the means"
  - hyperonyme : content, cognitive content, mental object ; glose : the sum or range of what has been perceived, discovered, or learned

### 475. `1fb3117e`

- mot français : « sol » (nom)
- mot anglais : « G »
- indication jointe à la traduction : Note de musique
- sens visé :
  - lemmes anglais : gram, gramme, gm, g
  - glose : a metric unit of weight equal to one thousandth of a kilogram
  - hyperonyme : metric weight unit, weight unit ; glose : a decimal unit of weight based on the gram

### 476. `daf8a33a`

- mot français : « cybernétique » (nom)
- mot anglais : « cybernetics »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cybernetics
  - glose : (biology) the field of science concerned with processes of communication and control (especially the comparison of these processes in biological and artificial systems)
  - hyperonyme : information science, informatics, information processing, IP ; glose : the sciences concerned with gathering, manipulating, storing, retrieving, and classifying recorded information

### 477. `177438fe`

- mot français : « cow-boy » (nom)
- mot anglais : « buckaroo »
- indication jointe à la traduction : Gardien de troupeau de vaches, ce mot étant associé au western
- sens visé :
  - lemmes anglais : vaquero, buckaroo, buckeroo
  - glose : local names for a cowboy (`vaquero' is used especially in southwestern and central Texas and `buckaroo' is used especially in California)
  - hyperonyme : cowboy, cowpuncher, puncher, cowman, cattleman, cowpoke, cowhand, cowherd ; glose : a hired hand who tends cattle and performs other duties on horseback

### 478. `afb512db`

- mot français : « œuf » (nom)
- mot anglais : « ovum »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : ovum, egg cell
  - glose : the female reproductive cell; the female gamete
  - hyperonyme : gamete ; glose : a mature sexual reproductive cell having a single set of unpaired chromosomes

### 479. `18b7f835`

- mot français : « merde » (nom)
- mot anglais : « garbage »
- indication jointe à la traduction : Chose sans valeur, objet de mauvaise qualité
- sens visé :
  - lemmes anglais : drivel, garbage
  - glose : a worthless message
  - hyperonyme : message, content, subject matter, substance ; glose : what a communication that is about something is about

### 480. `ce6863b8`

- mot français : « moonshine » (nom)
- mot anglais : « moonshine »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : moonlight, moonshine, Moon
  - glose : the light of the Moon; "moonlight is the smuggler's enemy"; "the Moon was bright enough to read by"
  - hyperonyme : light, visible light, visible radiation ; glose : (physics) electromagnetic radiation that can produce a visual sensation; "the light was filtered through a soft glass window"

### 481. `206eb737`

- mot français : « bois » (nom)
- mot anglais : « wood »
- indication jointe à la traduction : Club de golf | Substance dure et fibreuse des arbres
- sens visé :
  - lemmes anglais : Wood, Natalie Wood
  - glose : United States film actress (1938-1981)
  - hyperonyme : (aucun)

### 482. `787d246c`

- mot français : « suite » (nom)
- mot anglais : « sequence »
- indication jointe à la traduction : (Mathématiques) Succession d’éléments indexés par des entiers | Certain nombre de personnes qui ont succédé les unes aux autres.
- sens visé :
  - lemmes anglais : sequence
  - glose : several repetitions of a melodic phrase in different keys
  - hyperonyme : repeat, repetition ; glose : an event that repeats; "the events today were a repeat of yesterday's"

### 483. `8d5568a7`

- mot français : « Polonais » (nom)
- mot anglais : « Pole »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pole
  - glose : one of two divergent or mutually exclusive opinions; "they are at opposite poles"; "they are poles apart"
  - hyperonyme : opinion, sentiment, persuasion, view, thought ; glose : a personal belief or judgment that is not founded on proof or certainty; "my opinion differs from yours"; "I am not of your persuasion"; "what are your thoughts on Haiti?"

### 484. `56700dc1`

- mot français : « scandale » (nom)
- mot anglais : « stumbling block »
- indication jointe à la traduction : Ce qui est occasion de tomber dans l’erreur, occasion de chute.
- sens visé :
  - lemmes anglais : stumbling block
  - glose : any obstacle or impediment
  - hyperonyme : obstacle ; glose : an obstruction that stands in the way (and must be removed or surmounted or circumvented)

### 485. `1a0c37db`

- mot français : « marin » (nom)
- mot anglais : « sailor »
- indication jointe à la traduction : Celui qui est habile dans l’art de la navigation sur mer
- sens visé :
  - lemmes anglais : sailor, crewman
  - glose : any member of a ship's crew
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills

### 486. `538af398`

- mot français : « camarade » (nom)
- mot anglais : « comrade »
- indication jointe à la traduction : (Politique) Appellation que se donnent entre eux les partisans de certains partis socialistes et communistes.
- sens visé :
  - lemmes anglais : brother, comrade
  - glose : used as a term of address for those male persons engaged in the same movement; "Greetings, comrade!"
  - hyperonyme : friend ; glose : a person you know well and regard with affection and trust; "he was my best friend at the university"

### 487. `3ad0beae`

- mot français : « dérive » (nom)
- mot anglais : « diversion »
- indication jointe à la traduction : (Figuré) Mauvaise direction, mauvaise pente.
- sens visé :
  - lemmes anglais : diversion, recreation
  - glose : an activity that diverts or amuses or stimulates; "scuba diving is provided as a diversion for tourists"; "for recreation he wrote poetry and solved crossword puzzles"; "drug abuse is often regarded as a form of recreation"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 488. `c0c4a0d5`

- mot français : « écart » (nom)
- mot anglais : « departure »
- indication jointe à la traduction : Action de s’éloigner.
- sens visé :
  - lemmes anglais : passing, loss, departure, exit, expiration, going, release
  - glose : euphemistic expressions for death; "thousands mourned his passing"
  - hyperonyme : death, decease, expiry ; glose : the event of dying or departure from life; "her death came as a terrible shock"; "upon your decease the capital will pass to your grandchildren"

### 489. `16b42516`

- mot français : « main » (nom)
- mot anglais : « hand »
- indication jointe à la traduction : Partie du corps humain située au bout du bras
- sens visé :
  - lemmes anglais : hand
  - glose : a position given by its location to the side of an object; "objections were voiced on every hand"
  - hyperonyme : side ; glose : a place within a region identified relative to a center or reference location; "they always sat on the right side of the church"; "he never left my side"

### 490. `ca5a390c`

- mot français : « déchéance » (nom)
- mot anglais : « deprivation »
- indication jointe à la traduction : (Droit) Perte d’un droit
- sens visé :
  - lemmes anglais : privation, deprivation
  - glose : act of depriving someone of food or money or rights; "nutritional privation"; "deprivation of civil rights"
  - hyperonyme : social control ; glose : control exerted (actively or passively) by group action

### 491. `632cdf30`

- mot français : « patriarcat » (nom)
- mot anglais : « patriarchate »
- indication jointe à la traduction : Dignité de patriarche
- sens visé :
  - lemmes anglais : patriarchy, patriarchate
  - glose : a form of social organization in which a male is the family head and title is traced through the male line
  - hyperonyme : social organization, social organisation, social structure, social system, structure ; glose : the people in a society considered as a system organized by a characteristic pattern of relationships; "the social organization of England and America is very different"; "sociologists have studied the changing structure of the family"

### 492. `a3715da2`

- mot français : « aurige » (nom)
- mot anglais : « charioteer »
- indication jointe à la traduction : (Antiquité) Conducteur de char
- sens visé :
  - lemmes anglais : Auriga, Charioteer
  - glose : a conspicuous constellation in the northern hemisphere; between Great Bear and Orion at edge of Milky Way
  - hyperonyme : (aucun)

### 493. `9ef4bbdf`

- mot français : « jeu » (nom)
- mot anglais : « looseness »
- indication jointe à la traduction : (Mécanique) Espace entre deux pièces provoquant un mouvement non désiré
- sens visé :
  - lemmes anglais : looseness
  - glose : a lack of strict accuracy; laxity of practice; "misunderstandings can often be traced to a looseness of expression"
  - hyperonyme : inaccuracy ; glose : the quality of being inaccurate and having errors

### 494. `bcdfaca7`

- mot français : « nature » (nom)
- mot anglais : « character »
- indication jointe à la traduction : Essence d’un être ou d’une chose avec les attributs physiques ou moraux qui lui sont propres.
- sens visé :
  - lemmes anglais : character, reference, character reference
  - glose : a formal recommendation by a former employer to a potential future employer describing the person's qualifications and dependability; "requests for character references are all too often answered evasively"
  - hyperonyme : recommendation, testimonial, good word ; glose : something that recommends (or expresses commendation of) a person or thing as worthy or desirable

### 495. `3fc6c527`

- mot français : « interdiction » (nom)
- mot anglais : « ban »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Bachelor of Arts in Nursing, BAN
  - glose : a bachelor's degree in nursing
  - hyperonyme : bachelor's degree, baccalaureate ; glose : an academic degree conferred on someone who has successfully completed undergraduate studies

### 496. `0daf9afe`

- mot français : « dentition » (nom)
- mot anglais : « teething »
- indication jointe à la traduction : formation des dents
- sens visé :
  - lemmes anglais : teething, dentition, odontiasis
  - glose : the eruption through the gums of baby teeth
  - hyperonyme : growth, growing, maturation, development, ontogeny, ontogenesis ; glose : (biology) the process of an individual organism growing organically; a purely biological unfolding of events involved in an organism changing gradually from a simple to a more complex level; "he proposed an indicator of osseous development in children"

### 497. `43f5fda0`

- mot français : « maison » (nom)
- mot anglais : « home »
- indication jointe à la traduction : Foyer
- sens visé :
  - lemmes anglais : home, nursing home, rest home
  - glose : an institution where people are cared for; "a home for the elderly"
  - hyperonyme : institution ; glose : an establishment consisting of a building or complex of buildings where an organization for the promotion of some cause is situated

### 498. `aa2cdca1`

- mot français : « quarantaine » (nom)
- mot anglais : « quarantine »
- indication jointe à la traduction : Isolement durant une certaine période
- sens visé :
  - lemmes anglais : quarantine
  - glose : enforced isolation of patients suffering from a contagious disease in order to prevent the spread of disease
  - hyperonyme : isolation ; glose : a state of separation between persons or groups

### 499. `27dc0a67`

- mot français : « montagne » (nom)
- mot anglais : « highlands »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Highlands, Highlands of Scotland
  - glose : a mountainous region of northern Scotland famous for its rugged beauty; known for the style of dress (the kilt and tartan) and the clan system (now in disuse)
  - hyperonyme : (aucun)

### 500. `bdb2e70c`

- mot français : « culte » (nom)
- mot anglais : « cult »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cult
  - glose : followers of an exclusive system of religious beliefs and practices
  - hyperonyme : religion, faith, organized religion ; glose : an institution to express belief in a divine power; "he was raised in the Baptist religion"; "a member of his own faith contradicted him"

### 501. `eb034bd1`

- mot français : « langue » (nom)
- mot anglais : « tongue »
- indication jointe à la traduction : (Anatomie) Organe musculaire charnu et mobile, situé à l’intérieur de la bouche | (Linguistique) Système d’expression orale ou écrite | (Par analogie) Chose qui a une forme longue, étroite et peu épaisse
- sens visé :
  - lemmes anglais : tongue
  - glose : a manner of speaking; "he spoke with a thick tongue"; "she has a glib tongue"
  - hyperonyme : manner of speaking, speech, delivery ; glose : your characteristic style or manner of expressing yourself orally; "his manner of speaking was quite abrupt"; "her speech was barren of southernisms"; "I detected a slight accent in his speech"

### 502. `08c3db54`

- mot français : « rutabaga » (nom)
- mot anglais : « swede »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : rutabaga, turnip cabbage, swede, Swedish turnip, rutabaga plant, Brassica napus napobrassica
  - glose : a cruciferous plant with a thick bulbous edible yellow root
  - hyperonyme : turnip plant ; glose : any of several widely cultivated plants having edible roots

### 503. `3e8a2fb7`

- mot français : « zéphyr » (nom)
- mot anglais : « zephyr »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Zephyr
  - glose : (Greek mythology) the Greek god of the west wind
  - hyperonyme : (aucun)

### 504. `7b974a96`

- mot français : « cuneus » (nom)
- mot anglais : « cuneus »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : wedge, wedge shape, cuneus
  - glose : any shape that is triangular in cross section
  - hyperonyme : triangle, trigon, trilateral ; glose : a three-sided polygon

### 505. `439ee54a`

- mot français : « praxis » (nom)
- mot anglais : « praxis »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : practice, praxis
  - glose : translating an idea into action; "a hard theory to put into practice"; "differences between theory and praxis of communism"
  - hyperonyme : implementation, effectuation ; glose : the act of implementing (providing a practical means for accomplishing something); carrying into effect

### 506. `67efb763`

- mot français : « exemple » (nom)
- mot anglais : « sample »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : sample
  - glose : all or part of a natural object that is collected and preserved as an example of its class
  - hyperonyme : natural object ; glose : an object occurring naturally; not made by man

### 507. `0abc3784`

- mot français : « prestation » (nom)
- mot anglais : « service »
- indication jointe à la traduction : (En particulier) Service fourni. | Action de prêter, de fournir.
- sens visé :
  - lemmes anglais : Service, Robert William Service
  - glose : Canadian writer (born in England) who wrote about life in the Yukon Territory (1874-1958)
  - hyperonyme : (aucun)

### 508. `e49315bd`

- mot français : « henry » (nom)
- mot anglais : « henry »
- indication jointe à la traduction : Unité de mesure d’inductance
- sens visé :
  - lemmes anglais : henry, H
  - glose : a unit of inductance in which an induced electromotive force of one volt is produced when the current is varied at the rate of one ampere per second
  - hyperonyme : inductance unit ; glose : a measure of the property of an electric circuit by which an electromotive force is induced in it

### 509. `68b38cb4`

- mot français : « castor » (nom)
- mot anglais : « beaver »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : beaver, beaver fur
  - glose : the soft brown fur of the beaver
  - hyperonyme : fur, pelt ; glose : the dressed hairy coat of a mammal

### 510. `bc8c34b3`

- mot français : « potager » (nom)
- mot anglais : « garden »
- indication jointe à la traduction : Jardin destiné à la culture des légumes
- sens visé :
  - lemmes anglais : garden
  - glose : a yard or lawn adjoining a house
  - hyperonyme : yard, grounds, curtilage ; glose : the enclosed land around a house or other building; "it was a small house with almost no yard"

### 511. `be43e8b8`

- mot français : « blanc » (nom)
- mot anglais : « space »
- indication jointe à la traduction : Espace vide, sur une feuille de papier
- sens visé :
  - lemmes anglais : space, blank space, place
  - glose : a blank area; "write your name in the space provided"
  - hyperonyme : area, expanse, surface area ; glose : the extent of a 2-dimensional surface enclosed within a boundary; "the area of a rectangle"; "it was about 500 square feet in area"

### 512. `486a52e1`

- mot français : « règlement » (nom)
- mot anglais : « payment »
- indication jointe à la traduction : Action de payer, de régler une facture
- sens visé :
  - lemmes anglais : payment, defrayal, defrayment
  - glose : the act of paying money
  - hyperonyme : commerce, commercialism, mercantilism ; glose : transactions (sales and purchases) having the objective of supplying commodities (goods and services)

### 513. `eb8c83a1`

- mot français : « faucon » (nom)
- mot anglais : « falcon »
- indication jointe à la traduction : Oiseau du genre Falco
- sens visé :
  - lemmes anglais : falcon
  - glose : diurnal birds of prey having long pointed powerful wings adapted for swift flight
  - hyperonyme : hawk ; glose : diurnal bird of prey typically having short rounded wings and a long tail

### 514. `7e59a3ee`

- mot français : « solive » (nom)
- mot anglais : « beam »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : beam, beam of light, light beam, ray, ray of light, shaft, shaft of light, irradiation
  - glose : a column of light (as from a beacon)
  - hyperonyme : light, visible light, visible radiation ; glose : (physics) electromagnetic radiation that can produce a visual sensation; "the light was filtered through a soft glass window"

### 515. `ef209086`

- mot français : « amorçage » (nom)
- mot anglais : « boot »
- indication jointe à la traduction : En informatique
- sens visé :
  - lemmes anglais : boot
  - glose : British term for the luggage compartment in a car
  - hyperonyme : luggage compartment, automobile trunk, trunk ; glose : compartment in an automobile that carries luggage or shopping or tools; "he put his golf bag in the trunk"

### 516. `3d7b6bde`

- mot français : « radiofréquence » (nom)
- mot anglais : « radio frequency »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : radio frequency
  - glose : an electromagnetic wave frequency between audio and infrared
  - hyperonyme : frequency, frequence, oftenness ; glose : the number of occurrences within a given time period; "the frequency of modulation was 40 cycles per second"; "the frequency of his seizures increased as he grew older"

### 517. `d64098ac`

- mot français : « nid » (nom)
- mot anglais : « nest »
- indication jointe à la traduction : abri d’autre animal | abri d’oiseau | abri, cachette | endroit confortable
- sens visé :
  - lemmes anglais : nest
  - glose : furniture pieces made to fit close together
  - hyperonyme : furniture, piece of furniture, article of furniture ; glose : furnishings that make a room or other area ready for occupancy; "they had too much furniture for the small apartment"; "there was only one piece of furniture in the room"

### 518. `91b658f3`

- mot français : « matériel » (nom)
- mot anglais : « hardware »
- indication jointe à la traduction : Ensemble des éléments physiques employés pour le traitement des données, par opposition au logiciel
- sens visé :
  - lemmes anglais : hardware, computer hardware
  - glose : (computer science) the mechanical, magnetic, electronic, and electrical components making up a computer system
  - hyperonyme : component, constituent, element ; glose : an artifact that is one of the individual parts of which a composite entity is made up; especially a part that can be separated from or attached to a system; "spare components for cars"; "a component or constituent element of a system"

### 519. `78500de7`

- mot français : « donnée » (nom)
- mot anglais : « premise »
- indication jointe à la traduction : Point sur lequel on fonde un raisonnement
- sens visé :
  - lemmes anglais : premise, premiss, assumption
  - glose : a statement that is assumed to be true and from which a conclusion can be drawn; "on the assumption that he has been injured we can infer that he will not to play"
  - hyperonyme : postulate, posit ; glose : (logic) a proposition that is accepted as true in order to provide a basis for logical reasoning

### 520. `5e30f305`

- mot français : « arche » (nom)
- mot anglais : « ark »
- indication jointe à la traduction : (Navigation) Nef, bateau biblique | Coffre-armoire où se range la Torah. | mollusque bivalve
- sens visé :
  - lemmes anglais : Ark, Ark of the Covenant
  - glose : (Judaism) sacred chest where the ancient Hebrews kept the two tablets containing the Ten Commandments
  - hyperonyme : (aucun)

### 521. `27293d37`

- mot français : « vitre » (nom)
- mot anglais : « glass »
- indication jointe à la traduction : (Canada) (Indénombrable) Verre, en tant que matière.
- sens visé :
  - lemmes anglais : glass
  - glose : glassware collectively; "She collected old glass"
  - hyperonyme : glassware, glasswork ; glose : an article of tableware made of glass

### 522. `0db693c7`

- mot français : « gemme » (nom)
- mot anglais : « gem »
- indication jointe à la traduction : pierre fine et précieuse
- sens visé :
  - lemmes anglais : jewel, gem, precious stone
  - glose : a precious or semiprecious stone incorporated into a piece of jewelry
  - hyperonyme : jewelry, jewellery ; glose : an adornment (as a bracelet or ring or necklace) made of precious metals and set with gems (or imitation gems)

### 523. `386bd51a`

- mot français : « étrille » (nom)
- mot anglais : « currycomb »
- indication jointe à la traduction : brosse
- sens visé :
  - lemmes anglais : currycomb
  - glose : a square comb with rows of small teeth; used to curry horses
  - hyperonyme : comb ; glose : a flat device with narrow pointed teeth on one edge; disentangles or arranges hair

### 524. `75aaafbf`

- mot français : « découpe » (nom)
- mot anglais : « cutting »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cut, cutting
  - glose : the division of a deck of cards before dealing; "he insisted that we give him the last cut before every deal"; "the cutting of the cards soon became a ritual"
  - hyperonyme : division ; glose : the act or process of dividing

### 525. `eda6efe9`

- mot français : « combinaison » (nom)
- mot anglais : « petticoat »
- indication jointe à la traduction : Sous-vêtement féminin, des épaules aux genoux
- sens visé :
  - lemmes anglais : petticoat, half-slip, underskirt
  - glose : undergarment worn under a skirt
  - hyperonyme : undergarment, unmentionable ; glose : a garment worn under other garments

### 526. `ba2a767e`

- mot français : « carré » (nom)
- mot anglais : « rack »
- indication jointe à la traduction : (Boucherie) Morceau de viande d’agneau ou de porc rassemblant l’ensemble des côtes découvertes, secondes et premières.
- sens visé :
  - lemmes anglais : rack
  - glose : rib section of a forequarter of veal or pork or especially lamb or mutton
  - hyperonyme : cut, cut of meat ; glose : a piece of meat that has been cut from an animal carcass

### 527. `7c47bb72`

- mot français : « sinus » (nom)
- mot anglais : « sine »
- indication jointe à la traduction : Fonction mathématique
- sens visé :
  - lemmes anglais : sine, sin
  - glose : ratio of the length of the side opposite the given angle to the length of the hypotenuse of a right-angled triangle
  - hyperonyme : trigonometric function, circular function ; glose : function of an angle expressed as a ratio of the length of the sides of right-angled triangle containing the angle

### 528. `99403c09`

- mot français : « PAT » (nom)
- mot anglais : « PAT »
- indication jointe à la traduction : protocole
- sens visé :
  - lemmes anglais : pat, rap, tap
  - glose : the sound made by a gentle blow
  - hyperonyme : sound ; glose : the sudden occurrence of an audible event; "the sound awakened them"

### 529. `7fc1515f`

- mot français : « variance » (nom)
- mot anglais : « variance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : variation, variance
  - glose : an activity that varies from a norm or standard; "any variation in his routine was immediately reported"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 530. `feeda006`

- mot français : « tape » (nom)
- mot anglais : « flop »
- indication jointe à la traduction : Échec
- sens visé :
  - lemmes anglais : flop, bust, fizzle
  - glose : a complete failure; "the play was a dismal flop"
  - hyperonyme : failure ; glose : an event that does not accomplish its intended purpose; "the surprise party was a complete failure"

### 531. `fcfc4418`

- mot français : « galilée » (nom)
- mot anglais : « galilee »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Galilee
  - glose : an area of northern Israel; formerly the northern part of Palestine and the ancient kingdom of Israel; the scene of Jesus's ministry
  - hyperonyme : (aucun)

### 532. `56daff7c`

- mot français : « coutume » (nom)
- mot anglais : « mores »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : mores
  - glose : (sociology) the conventions that embody the fundamental values of a group
  - hyperonyme : convention, normal, pattern, rule, formula ; glose : something regarded as a normative example; "the convention of not naming the main character"; "violence is the rule not the exception"; "his formula for impressing visitors"

### 533. `89b76d17`

- mot français : « dixieland » (nom)
- mot anglais : « dixieland »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Confederacy, Confederate States, Confederate States of America, South, Dixie, Dixieland
  - glose : the southern states that seceded from the United States in 1861
  - hyperonyme : (aucun)

### 534. `b3ad17f2`

- mot français : « schiste » (nom)
- mot anglais : « slate »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : slate
  - glose : (formerly) a writing tablet made of slate
  - hyperonyme : tablet ; glose : a slab of stone or wood suitable for bearing an inscription

### 535. `4921fa9f`

- mot français : « fond » (nom)
- mot anglais : « head »
- indication jointe à la traduction : (Chaudronnerie) Extrémité d'un réservoir sous pression
- sens visé :
  - lemmes anglais : fountainhead, headspring, head
  - glose : the source of water from which a stream arises; "they tracked him back toward the head of the stream"
  - hyperonyme : beginning, origin, root, rootage, source ; glose : the place where something begins, where it springs into being; "the Italian beginning of the Renaissance"; "Jupiter was the origin of the radiation"; "Pittsburgh is the source of the Ohio River"; "communism's Russian root"

### 536. `32a65da1`

- mot français : « sursaut » (nom)
- mot anglais : « spike »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : spike
  - glose : a transient variation in voltage or current
  - hyperonyme : electrical discharge ; glose : a discharge of electricity

### 537. `67dc2ceb`

- mot français : « balançoire à bascule » (nom)
- mot anglais : « seesaw »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : seesaw, teeter, teeter-totter, teetertotter, teeterboard, tilting board, dandle board
  - glose : a plaything consisting of a board balanced on a fulcrum; the board is ridden up and down by children at either end
  - hyperonyme : plaything, toy ; glose : an artifact designed to be played with

### 538. `50093ee6`

- mot français : « géant » (nom)
- mot anglais : « giant »
- indication jointe à la traduction : Créature mythologique | Personne qui excède de beaucoup la stature ordinaire.
- sens visé :
  - lemmes anglais : giant, goliath, behemoth, monster, colossus
  - glose : someone or something that is abnormally large and powerful
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 539. `09e4ee58`

- mot français : « pognon » (nom)
- mot anglais : « dough »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dough
  - glose : a flour mixture stiff enough to knead or roll
  - hyperonyme : concoction, mixture, intermixture ; glose : any foodstuff made by combining different ingredients; "he volunteered to taste her latest concoction"; "he drank a mixture of beer and lemonade"

### 540. `d1a34524`

- mot français : « collège » (nom)
- mot anglais : « gymnasium »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : secondary school, lyceum, lycee, Gymnasium, middle school
  - glose : a school for students intermediate between elementary school and college; usually grades 9 to 12
  - hyperonyme : school ; glose : an educational institution; "the school was founded in 1900"

### 541. `04936885`

- mot français : « entrailles » (nom)
- mot anglais : « womb »
- indication jointe à la traduction : Partie du corps dans laquelle la femme porte l’enfant qu’elle a conçu
- sens visé :
  - lemmes anglais : uterus, womb
  - glose : a hollow muscular organ in the pelvic cavity of females; contains the developing fetus
  - hyperonyme : female internal reproductive organ ; glose : the reproductive organs of a woman

### 542. `70fc82f5`

- mot français : « shoshone » (nom)
- mot anglais : « Shoshone »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Shoshone, Shoshoni
  - glose : a member of the North American Indian people (related to the Aztecs) of the southwestern United States
  - hyperonyme : Indian, American Indian, Red Indian ; glose : a member of the race of people living in America when Europeans arrived

### 543. `d1aeb0df`

- mot français : « logiciel » (nom)
- mot anglais : « software »
- indication jointe à la traduction : (Au singulier) Secteur d’activité concernant la réalisation de programmes informatiques, de logiciels | (Informatique) Ensemble de programmes, procédés et règles d’un système de traitement informatique des données. | (Informatique) Programme informatique.
- sens visé :
  - lemmes anglais : software, software program, computer software, software system, software package, package
  - glose : (computer science) written programs or procedures or rules and associated documentation pertaining to the operation of a computer system and that are stored in read/write memory; "the market for software is expected to expand"
  - hyperonyme : code, computer code ; glose : (computer science) the symbolic arrangement of data or instructions in a computer program or the set of such instructions

### 544. `813c8ac7`

- mot français : « affolement » (nom)
- mot anglais : « craziness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : folly, foolishness, craziness, madness
  - glose : the quality of being rash and foolish; "trying to drive through a blizzard is the height of folly"; "adjusting to an insane society is total foolishness"
  - hyperonyme : stupidity ; glose : a poor ability to understand or to profit from experience

### 545. `3991970c`

- mot français : « jaune citron » (nom)
- mot anglais : « lemon yellow »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gamboge, lemon, lemon yellow, maize
  - glose : a strong yellow color
  - hyperonyme : yellow, yellowness ; glose : yellow color or pigment; the chromatic color resembling the hue of sunflowers or ripe lemons

### 546. `0b8266ce`

- mot français : « barre » (nom)
- mot anglais : « stave »
- indication jointe à la traduction : Tige de bois ou de métal
- sens visé :
  - lemmes anglais : stave, lag
  - glose : one of several thin slats of wood forming the sides of a barrel or bucket
  - hyperonyme : slat, spline ; glose : a thin strip (wood or metal)

### 547. `35e46f04`

- mot français : « boudoir » (nom)
- mot anglais : « ladyfinger »
- indication jointe à la traduction : Biscuit sec
- sens visé :
  - lemmes anglais : ladyfinger
  - glose : small finger-shaped sponge cake
  - hyperonyme : cookie, cooky, biscuit ; glose : any of various small flat sweet cakes (`biscuit' is the British term)

### 548. `c50517ae`

- mot français : « cri » (nom)
- mot anglais : « scream »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : belly laugh, sidesplitter, howler, thigh-slapper, scream, wow, riot
  - glose : a joke that seems extremely funny
  - hyperonyme : joke, gag, laugh, jest, jape ; glose : a humorous anecdote or remark intended to provoke laughter; "he told a very funny joke"; "he knows a million gags"; "thanks for the laugh"; "he laughed unpleasantly at his own jest"; "even a schoolboy's jape is supposed to have some ascertainable point"

### 549. `3e613099`

- mot français : « basse » (nom)
- mot anglais : « bass »
- indication jointe à la traduction : Guitare basse | Voix propre à chanter la partie de basse
- sens visé :
  - lemmes anglais : bass
  - glose : the member with the lowest range of a family of musical instruments
  - hyperonyme : musical instrument, instrument ; glose : any of various devices or contrivances that can be used to produce musical tones or sounds

### 550. `bc02b868`

- mot français : « enquête » (nom)
- mot anglais : « enquiry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : question, inquiry, enquiry, query, interrogation
  - glose : an instance of questioning; "there was a question about my training"; "we made inquiries of all those who were present"
  - hyperonyme : questioning, inquiring ; glose : a request for information

### 551. `d81c7524`

- mot français : « parcelle » (nom)
- mot anglais : « lot »
- indication jointe à la traduction : portion de terre
- sens visé :
  - lemmes anglais : lot
  - glose : a parcel of land having fixed boundaries; "he bought a lot on the lake"
  - hyperonyme : tract, piece of land, piece of ground, parcel of land, parcel ; glose : an extended area of land

### 552. `f6fedeeb`

- mot français : « astronome » (nom)
- mot anglais : « astronomer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : astronomer, uranologist, stargazer
  - glose : a physicist who studies astronomy
  - hyperonyme : physicist ; glose : a scientist trained in physics

### 553. `6cac5b48`

- mot français : « won » (nom)
- mot anglais : « won »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : North Korean won, won
  - glose : the basic unit of money in North Korea
  - hyperonyme : North Korean monetary unit ; glose : monetary unit in North Korea

### 554. `403ae6a1`

- mot français : « panorama » (nom)
- mot anglais : « panorama »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : view, aspect, prospect, scene, vista, panorama
  - glose : the visual percept of a region; "the most desirable feature of the park are the beautiful views"
  - hyperonyme : visual percept, visual image ; glose : a percept that arises from the eyes; an image in the visual system

### 555. `43f06160`

- mot français : « coquille » (nom)
- mot anglais : « shell »
- indication jointe à la traduction : Enveloppe dure et calcaire
- sens visé :
  - lemmes anglais : shell
  - glose : the material that forms the hard outer covering of many animals
  - hyperonyme : animal material ; glose : material derived from animals

### 556. `0b620175`

- mot français : « octogone » (nom)
- mot anglais : « octagon »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : octagon
  - glose : an eight-sided polygon
  - hyperonyme : polygon, polygonal shape ; glose : a closed plane figure bounded by straight sides

### 557. `ea525fce`

- mot français : « coureur » (nom)
- mot anglais : « runner »
- indication jointe à la traduction : personne qui court
- sens visé :
  - lemmes anglais : runner
  - glose : a long narrow carpet
  - hyperonyme : rug, carpet, carpeting ; glose : floor covering consisting of a piece of thick heavy fabric (usually with nap or pile)

### 558. `90943c8c`

- mot français : « glacière » (nom)
- mot anglais : « cooler »
- indication jointe à la traduction : Récipient portatif
- sens visé :
  - lemmes anglais : cooler, ice chest
  - glose : a refrigerator for cooling liquids
  - hyperonyme : refrigerator, icebox ; glose : white goods in which food can be stored at low temperatures

### 559. `173e6515`

- mot français : « squash » (nom)
- mot anglais : « squash »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : squash, squash racquets, squash rackets
  - glose : a game played in an enclosed court by two or four players who strike the ball with long-handled rackets
  - hyperonyme : court game ; glose : an athletic game played on a court

### 560. `dce9342d`

- mot français : « structure » (nom)
- mot anglais : « structure »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : structure, anatomical structure, complex body part, bodily structure, body structure
  - glose : a particular complex anatomical part of a living thing; "he has good bone structure"
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 561. `92b5f5c9`

- mot français : « colle » (nom)
- mot anglais : « detention »
- indication jointe à la traduction : (Argot scolaire) (Éducation) (Familier) Retenue, punition au collège ou en lycée qui consiste à retenir l'élève après la fin des horaires de cours normaux
- sens visé :
  - lemmes anglais : detention
  - glose : a punishment in which a student must stay at school after others have gone home; "the detention of tardy pupils"
  - hyperonyme : punishment, penalty, penalization, penalisation ; glose : the act of punishing

### 562. `2c1a34ce`

- mot français : « teneur » (nom)
- mot anglais : « tenor »
- indication jointe à la traduction : (Musique) Note sur laquelle on chante un psaume. Voix en valeurs longues considérée comme partie principale au Moyen-Age. | Ce qui est contenu mot à mot dans un écrit, son texte littéral.
- sens visé :
  - lemmes anglais : tenor
  - glose : an adult male with a tenor voice
  - hyperonyme : singer, vocalist, vocalizer, vocaliser ; glose : a person who sings

### 563. `4fe82edd`

- mot français : « tronçon » (nom)
- mot anglais : « stump »
- indication jointe à la traduction : section d'un objet allongé
- sens visé :
  - lemmes anglais : dais, podium, pulpit, rostrum, ambo, stump, soapbox
  - glose : a platform raised above the surrounding level to give prominence to the person on it
  - hyperonyme : platform ; glose : a raised horizontal surface; "the speaker mounted the platform"

### 564. `0c07b7c1`

- mot français : « clé de voûte » (nom)
- mot anglais : « keystone »
- indication jointe à la traduction : Claveau situé au milieu d’une voûte | Point central d’une affaire
- sens visé :
  - lemmes anglais : keystone, key, headstone
  - glose : the central building block at the top of an arch or vault
  - hyperonyme : building block ; glose : a block of material used in construction work

### 565. `75b18b92`

- mot français : « argus » (nom)
- mot anglais : « argus »
- indication jointe à la traduction : genre de phasianidé
- sens visé :
  - lemmes anglais : Argus
  - glose : (Greek mythology) a giant with 100 eyes; was guardian of the heifer Io and was slain by Hermes
  - hyperonyme : giant ; glose : an imaginary figure of superhuman size and strength; appears in folklore and fairy tales

### 566. `ed4a5b51`

- mot français : « osselet » (nom)
- mot anglais : « ossicle »
- indication jointe à la traduction : anatomie
- sens visé :
  - lemmes anglais : ossicle, bonelet, ossiculum
  - glose : a small bone; especially one in the middle ear
  - hyperonyme : bone, os ; glose : rigid connective tissue that makes up the skeleton of vertebrates

### 567. `230c707e`

- mot français : « dentition » (nom)
- mot anglais : « dentition »
- indication jointe à la traduction : formation des dents
- sens visé :
  - lemmes anglais : teething, dentition, odontiasis
  - glose : the eruption through the gums of baby teeth
  - hyperonyme : growth, growing, maturation, development, ontogeny, ontogenesis ; glose : (biology) the process of an individual organism growing organically; a purely biological unfolding of events involved in an organism changing gradually from a simple to a more complex level; "he proposed an indicator of osseous development in children"

### 568. `ca257820`

- mot français : « provocateur » (nom)
- mot anglais : « provocateur »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : agent provocateur, provocateur
  - glose : a secret agent who incites suspected persons to commit illegal acts
  - hyperonyme : secret agent, intelligence officer, intelligence agent, operative ; glose : a person secretly employed in espionage for a government

### 569. `17b4c72c`

- mot français : « distribution » (nom)
- mot anglais : « cast »
- indication jointe à la traduction : troupe d’acteurs
- sens visé :
  - lemmes anglais : cast, cast of characters, dramatis personae
  - glose : the actors in a play
  - hyperonyme : gathering, assemblage ; glose : a group of persons together in one place

### 570. `d33ea7a4`

- mot français : « acharnement » (nom)
- mot anglais : « determination »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : determination
  - glose : deciding or controlling something's outcome or nature; "the determination of grammatical inflections"
  - hyperonyme : decision making, deciding ; glose : the cognitive process of reaching a decision; "a good executive must be good at decision making"

### 571. `bb4f674e`

- mot français : « puissance » (nom)
- mot anglais : « force »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : force
  - glose : (physics) the influence that produces a change in a physical quantity; "force equals mass times acceleration"
  - hyperonyme : physical phenomenon ; glose : a natural phenomenon involving the physical properties of matter and energy

### 572. `4fb79d3d`

- mot français : « physique » (nom)
- mot anglais : « physique »
- indication jointe à la traduction : aspect
- sens visé :
  - lemmes anglais : human body, physical body, material body, soma, build, figure, physique, anatomy, shape, bod, chassis, frame, form, flesh
  - glose : alternative names for the body of a human being; "Leonardo studied the human body"; "he has a strong physique"; "the spirit is willing but the flesh is weak"
  - hyperonyme : body, organic structure, physical structure ; glose : the entire structure of an organism (an animal, plant, or human being); "he felt as if his whole body were on fire"

### 573. `58ec85cb`

- mot français : « phoque » (nom)
- mot anglais : « seal »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : seal
  - glose : a stamp affixed to a document (as to attest to its authenticity or to seal it); "the warrant bore the sheriff's seal"
  - hyperonyme : stamp, impression ; glose : a symbol that is the result of printing or engraving; "he put his stamp on the envelope"

### 574. `31da1329`

- mot français : « semi-voyelle » (nom)
- mot anglais : « semivowel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : semivowel, glide
  - glose : a vowellike sound that serves as a consonant
  - hyperonyme : phone, speech sound, sound ; glose : (phonetics) an individual sound unit of speech without concern as to whether or not it is a phoneme of some language

### 575. `89c6a2c2`

- mot français : « voilement » (nom)
- mot anglais : « warp »
- indication jointe à la traduction : déformation des plaques
- sens visé :
  - lemmes anglais : warp, buckle
  - glose : a shape distorted by twisting or folding
  - hyperonyme : distorted shape, distortion ; glose : a shape resulting from distortion

### 576. `f0c4165b`

- mot français : « sonorisation » (nom)
- mot anglais : « PA »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : protactinium, protoactinium, Pa, atomic number 91
  - glose : a short-lived radioactive metallic element formed from uranium and disintegrating into actinium and then into lead
  - hyperonyme : metallic element, metal ; glose : any of several chemical elements that are usually shiny solids that conduct heat or electricity and can be formed into sheets etc.

### 577. `0f7a47c7`

- mot français : « évidence » (nom)
- mot anglais : « obviousness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : obviousness, noticeability, noticeableness, patency
  - glose : the property of being easy to see and understand
  - hyperonyme : conspicuousness ; glose : high visibility

### 578. `bbb931b4`

- mot français : « friche » (nom)
- mot anglais : « vacant lot »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : vacant lot, building site
  - glose : a lot on which there are no permanent buildings
  - hyperonyme : lot ; glose : a parcel of land having fixed boundaries; "he bought a lot on the lake"

### 579. `7f35731b`

- mot français : « Allemande » (nom)
- mot anglais : « German »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : German
  - glose : a person of German nationality
  - hyperonyme : European ; glose : a native or inhabitant of Europe

### 580. `e025b77f`

- mot français : « balançoire à bascule » (nom)
- mot anglais : « teeter-totter »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : seesaw, teeter, teeter-totter, teetertotter, teeterboard, tilting board, dandle board
  - glose : a plaything consisting of a board balanced on a fulcrum; the board is ridden up and down by children at either end
  - hyperonyme : plaything, toy ; glose : an artifact designed to be played with

### 581. `5734bd92`

- mot français : « rond » (nom)
- mot anglais : « round »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : round of golf, round
  - glose : the activity of playing 18 holes of golf; "a round of golf takes about 4 hours"
  - hyperonyme : golf, golf game ; glose : a game played on a large open course with 9 or 18 holes; the object is use as few strokes as possible in playing all the holes

### 582. `da936ba7`

- mot français : « subversive » (nom)
- mot anglais : « subversive »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : revolutionist, revolutionary, subversive, subverter
  - glose : a radical supporter of political or social revolution
  - hyperonyme : radical ; glose : a person who has radical ideas or opinions

### 583. `f96cb3cf`

- mot français : « ecclésiastique » (nom)
- mot anglais : « ecclesiastic »
- indication jointe à la traduction : Membre du clergé
- sens visé :
  - lemmes anglais : cleric, churchman, divine, ecclesiastic
  - glose : a clergyman or other person in religious orders
  - hyperonyme : clergyman, reverend, man of the cloth ; glose : a member of the clergy and a spiritual leader of the Christian Church

### 584. `faca2237`

- mot français : « squall » (nom)
- mot anglais : « squall »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : squall
  - glose : sudden violent winds; often accompanied by precipitation
  - hyperonyme : wind, air current, current of air ; glose : air moving (sometimes with considerable force) from an area of high pressure to an area of low pressure; "trees bent under the fierce winds"; "when there is no wind, row"; "the radioactivity was being swept upwards by the air current and out into the atmosphere"

### 585. `04c04e47`

- mot français : « ladino » (nom)
- mot anglais : « Ladino »
- indication jointe à la traduction : Langue
- sens visé :
  - lemmes anglais : mestizo, ladino
  - glose : a person of mixed racial ancestry (especially mixed European and Native American ancestry)
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 586. `6c6f1034`

- mot français : « mèche » (nom)
- mot anglais : « ploy »
- indication jointe à la traduction : (Sens figuré) Chose secrète, dissimulée
- sens visé :
  - lemmes anglais : ploy, gambit, stratagem
  - glose : a maneuver in a game or conversation
  - hyperonyme : maneuver, manoeuvre, tactical maneuver, tactical manoeuvre ; glose : a move made to gain a tactical end

### 587. `ef3b1d4a`

- mot français : « plantation » (nom)
- mot anglais : « plantation »
- indication jointe à la traduction : Établissement agricole
- sens visé :
  - lemmes anglais : Plantation
  - glose : a newly established colony (especially in the colonization of North America); "the practice of sending convicted criminals to serve on the Plantations was common in the 17th century"
  - hyperonyme : colony, settlement ; glose : a body of people who settle far from home but maintain ties with their homeland; inhabitants remain nationals of their home state but are not literally under the home state's system of government; "the American colony in Paris"

### 588. `5f354649`

- mot français : « suçon » (nom)
- mot anglais : « hickey »
- indication jointe à la traduction : marque sur la peau
- sens visé :
  - lemmes anglais : hickey, love bite
  - glose : a temporary red mark on a person's skin resulting from kissing or sucking by their lover
  - hyperonyme : erythema ; glose : abnormal redness of the skin resulting from dilation of blood vessels (as in sunburn or inflammation)

### 589. `ab366711`

- mot français : « glissade » (nom)
- mot anglais : « slip »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : slip, slip of paper
  - glose : a small sheet of paper; "a receipt slip"
  - hyperonyme : sheet, piece of paper, sheet of paper ; glose : paper used for writing or printing

### 590. `af9129ed`

- mot français : « gorge » (nom)
- mot anglais : « gorge »
- indication jointe à la traduction : Passage étroit entre deux montagnes
- sens visé :
  - lemmes anglais : esophagus, oesophagus, gorge, gullet
  - glose : the passage between the pharynx and the stomach
  - hyperonyme : passage, passageway ; glose : a path or channel or duct through or along which something may pass; "the nasal passages"
  - hyperonyme : muscular structure, musculature, muscle system ; glose : the muscular system of an organism

### 591. `12f134f3`

- mot français : « lutte » (nom)
- mot anglais : « struggle »
- indication jointe à la traduction : (Sens figuré) Guerre ; dispute ; controverse ; conflit.
- sens visé :
  - lemmes anglais : conflict, struggle, battle
  - glose : an open clash between two opposing groups (or individuals); "the harder the conflict the more glorious the triumph"--Thomas Paine; "police tried to control the battle between the pro- and anti-abortion mobs"
  - hyperonyme : group action ; glose : action taken by a group of people

### 592. `1d8f6a60`

- mot français : « suçon » (nom)
- mot anglais : « love bite »
- indication jointe à la traduction : marque sur la peau
- sens visé :
  - lemmes anglais : hickey, love bite
  - glose : a temporary red mark on a person's skin resulting from kissing or sucking by their lover
  - hyperonyme : erythema ; glose : abnormal redness of the skin resulting from dilation of blood vessels (as in sunburn or inflammation)

### 593. `387f234a`

- mot français : « gestalt » (nom)
- mot anglais : « gestalt »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gestalt
  - glose : a configuration or pattern of elements so unified as a whole that it cannot be described merely as a sum of its parts
  - hyperonyme : form, shape, pattern ; glose : a perceptual structure; "the composition presents problems for students of musical form"; "a visual pattern must include not only objects but the spaces between them"

### 594. `e3e4995e`

- mot français : « météo » (nom)
- mot anglais : « meteorology »
- indication jointe à la traduction : Conditions météorologiques
- sens visé :
  - lemmes anglais : meteorology
  - glose : the earth science dealing with phenomena of the atmosphere (especially weather)
  - hyperonyme : earth science ; glose : any of the sciences that deal with the earth or its parts

### 595. `55f50ccd`

- mot français : « tapage » (nom)
- mot anglais : « uproar »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : tumult, tumultuousness, uproar, garboil
  - glose : a state of commotion and noise and confusion
  - hyperonyme : disturbance, disruption, commotion, flutter, hurly burly, to-do, hoo-ha, hoo-hah, kerfuffle ; glose : a disorderly outburst or tumult; "they were amazed by the furious disturbance they had caused"

### 596. `045ae037`

- mot français : « défaut » (nom)
- mot anglais : « fault »
- indication jointe à la traduction : (En particulier) Ce qui n’est pas conforme aux règles de l’art | Imperfection morale
- sens visé :
  - lemmes anglais : defect, fault, flaw
  - glose : an imperfection in an object or machine; "a flaw caused the crystal to shatter"; "if there are any defects you should send it back to the manufacturer"
  - hyperonyme : imperfection, imperfectness ; glose : the state or an instance of being imperfect

### 597. `80b316f7`

- mot français : « consolation » (nom)
- mot anglais : « consolation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : consolation, comfort, solace
  - glose : the act of consoling; giving relief in affliction; "his presence was a consolation to her"
  - hyperonyme : relief, succor, succour, ministration ; glose : assistance in time of difficulty; "the contributions provided some relief for the victims"

### 598. `735e5bda`

- mot français : « contusion » (nom)
- mot anglais : « contusion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bruise, contusion
  - glose : an injury that doesn't break the skin but results in some discoloration
  - hyperonyme : injury, hurt, harm, trauma ; glose : any physical damage to the body caused by violence or accident or fracture etc.

### 599. `bbf41acf`

- mot français : « assertion » (nom)
- mot anglais : « assertion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : assertion, averment, asseveration
  - glose : a declaration that is made emphatically (as if no supporting evidence were necessary)
  - hyperonyme : declaration ; glose : a statement that is emphatic and explicit (spoken or written)

### 600. `160fe571`

- mot français : « puits » (nom)
- mot anglais : « well »
- indication jointe à la traduction : Trou dans le sol pour tirer un fluide
- sens visé :
  - lemmes anglais : well
  - glose : a cavity or vessel used to contain liquid
  - hyperonyme : vessel ; glose : an object used as a container (especially for liquids)

### 601. `8f4fcba3`

- mot français : « actualité » (nom)
- mot anglais : « news »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : news program, news show, news
  - glose : a program devoted to current events, often using interviews and commentary; "we watch the 7 o'clock news every night"
  - hyperonyme : broadcast, program, programme ; glose : a radio or television show; "did you see his program last night?"

### 602. `dbce2736`

- mot français : « coupe » (nom)
- mot anglais : « cut »
- indication jointe à la traduction : Action de couper
- sens visé :
  - lemmes anglais : baseball swing, swing, cut
  - glose : in baseball; a batter's attempt to hit a pitched ball; "he took a vicious cut at the ball"
  - hyperonyme : stroke, shot ; glose : (sports) the act of swinging or striking at a ball with a club or racket or bat or cue or hand; "it took two strokes to get out of the bunker"; "a good shot requires good balance and tempo"; "he left me an almost impossible shot"

### 603. `5b616c41`

- mot français : « retenue » (nom)
- mot anglais : « carry »
- indication jointe à la traduction : (Arithmétique) Chiffre, nombre que l’on retient.
- sens visé :
  - lemmes anglais : carry
  - glose : the act of carrying something
  - hyperonyme : transportation, transport, transfer, transferral, conveyance ; glose : the act of moving something from one location to another

### 604. `1cc418c2`

- mot français : « canon » (nom)
- mot anglais : « round »
- indication jointe à la traduction : polyphonie d’un thème se superposant à lui-même tout en étant décalé dans le temps
- sens visé :
  - lemmes anglais : round
  - glose : (often plural) a series of professional calls (usually in a set order); "the doctor goes on his rounds first thing every morning"; "the postman's rounds"; "we enjoyed our round of the local bars"
  - hyperonyme : call ; glose : a visit in an official or professional capacity; "the pastor's calls on his parishioners"; "the salesman's call on a customer"

### 605. `f9bedbaa`

- mot français : « congrès » (nom)
- mot anglais : « convention »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : convention, normal, pattern, rule, formula
  - glose : something regarded as a normative example; "the convention of not naming the main character"; "violence is the rule not the exception"; "his formula for impressing visitors"
  - hyperonyme : practice ; glose : knowledge of how something is usually done; "it is not the local practice to wear shorts to dinner"

### 606. `a62e9d05`

- mot français : « miche » (nom)
- mot anglais : « buns »
- indication jointe à la traduction : Fesse
- sens visé :
  - lemmes anglais : buttocks, nates, arse, butt, backside, bum, buns, can, fundament, hindquarters, hind end, keister, posterior, prat, rear, rear end, rump, stern, seat, tail, tail end, tooshie, tush, bottom, behind, derriere, fanny, ass
  - glose : the fleshy part of the human body that you sit on; "he deserves a good kick in the butt"; "are you going to sit on your fanny and do nothing?"
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 607. `4f0c7983`

- mot français : « conspirateur » (nom)
- mot anglais : « conspirator »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : conspirator, coconspirator, plotter, machinator
  - glose : a member of a conspiracy
  - hyperonyme : criminal, felon, crook, outlaw, malefactor ; glose : someone who has committed a crime or has been legally convicted of a crime

### 608. `5c0405ce`

- mot français : « équivalent » (nom)
- mot anglais : « equivalent »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : equivalent
  - glose : a person or thing equal to another in value or measure or force or effect or significance etc; "send two dollars or the equivalent in stamps"
  - hyperonyme : cognition, knowledge, noesis ; glose : the psychological result of perception and learning and reasoning

### 609. `5d737de3`

- mot français : « doric » (nom)
- mot anglais : « Doric »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Doric, Doric dialect
  - glose : the dialect of Ancient Greek spoken in Doris
  - hyperonyme : Ancient Greek ; glose : the Greek language prior to the Roman Empire

### 610. `495b46bf`

- mot français : « dinghy » (nom)
- mot anglais : « dinghy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dinghy, dory, rowboat
  - glose : a small boat of shallow draft with cross thwarts for seats and rowlocks for oars with which it is propelled
  - hyperonyme : small boat ; glose : a boat that is small

### 611. `f465ec4d`

- mot français : « collège » (nom)
- mot anglais : « high school »
- indication jointe à la traduction : Établissement d’enseignement secondaire du premier cycle
- sens visé :
  - lemmes anglais : senior high school, senior high, high, highschool, high school
  - glose : a public secondary school usually including grades 9 through 12; "he goes to the neighborhood highschool"
  - hyperonyme : secondary school, lyceum, lycee, Gymnasium, middle school ; glose : a school for students intermediate between elementary school and college; usually grades 9 to 12

### 612. `b7778213`

- mot français : « locating » (nom)
- mot anglais : « pin »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : personal identification number, PIN, PIN number
  - glose : a number you choose and use to gain access to various accounts
  - hyperonyme : number, identification number ; glose : a numeral or string of numerals that is used for identification; "she refused to give them her Social Security number"

### 613. `7513a85b`

- mot français : « allumeuse » (nom)
- mot anglais : « flirt »
- indication jointe à la traduction : Femme qui cherche à exciter le désir
- sens visé :
  - lemmes anglais : flirt, flirting, flirtation, coquetry, dalliance, toying
  - glose : playful behavior intended to arouse sexual interest
  - hyperonyme : play, frolic, romp, gambol, caper ; glose : gay or light-hearted recreational activity for diversion or amusement; "it was all done in play"; "their frolic in the surf threatened to become ugly"

### 614. `6905dc69`

- mot français : « verge » (nom)
- mot anglais : « birch rod »
- indication jointe à la traduction : brins liés ensemble avec lesquels on fouette ou fustige
- sens visé :
  - lemmes anglais : birch, birch rod
  - glose : a switch consisting of a twig or a bundle of twigs from a birch tree; used to hit people as punishment; "my father never spared the birch"
  - hyperonyme : switch ; glose : a flexible implement used as an instrument of punishment

### 615. `849b639c`

- mot français : « cinéma » (nom)
- mot anglais : « cinema »
- indication jointe à la traduction : Images animées | Lieu de projection
- sens visé :
  - lemmes anglais : film, cinema, celluloid
  - glose : a medium that disseminates moving pictures; "theater pieces transferred to celluloid"; "this story would be good cinema"; "film coverage of sporting events"
  - hyperonyme : medium ; glose : a means or instrumentality for storing or communicating information

### 616. `115c7ec2`

- mot français : « pilier » (nom)
- mot anglais : « pillar »
- indication jointe à la traduction : (Architecture) (Maçonnerie) Ouvrage de maçonnerie en forme de grosse colonne ronde, carrée, etc. | (Sens figuré) Soutien
- sens visé :
  - lemmes anglais : column, pillar
  - glose : (architecture) a tall vertical cylindrical structure standing upright and used to support a structure
  - hyperonyme : upright, vertical ; glose : a vertical structural member as a post or stake; "the ball sailed between the uprights"

### 617. `b5fdb38a`

- mot français : « Épiphanie » (nom)
- mot anglais : « Epiphany »
- indication jointe à la traduction : Fête religieuse
- sens visé :
  - lemmes anglais : epiphany
  - glose : a divine manifestation
  - hyperonyme : manifestation ; glose : a clear appearance; "a manifestation of great emotion"

### 618. `435533fe`

- mot français : « curate » (nom)
- mot anglais : « curate »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : curate, minister of religion, minister, parson, pastor, rector
  - glose : a person authorized to conduct religious worship; "clergymen are usually called ministers in Protestant churches"
  - hyperonyme : clergyman, reverend, man of the cloth ; glose : a member of the clergy and a spiritual leader of the Christian Church

### 619. `07c251fe`

- mot français : « calotte » (nom)
- mot anglais : « cap »
- indication jointe à la traduction : chose qui a quelque rapport de forme ou de destination avec une calotte.
- sens visé :
  - lemmes anglais : cap, pileus
  - glose : a fruiting structure resembling an umbrella or a cone that forms the top of a stalked fleshy fungus such as a mushroom
  - hyperonyme : plant part, plant structure ; glose : any part of a plant or fungus

### 620. `6a2cdb41`

- mot français : « sexe » (nom)
- mot anglais : « sex »
- indication jointe à la traduction : Genre biologique | Rapport sexuel
- sens visé :
  - lemmes anglais : sex
  - glose : either of the two categories (male or female) into which most organisms are divided; "the war between the sexes"
  - hyperonyme : class, category, family ; glose : a collection of things sharing a common attribute; "there are two classes of detergents"

### 621. `1b3aca59`

- mot français : « faisceau » (nom)
- mot anglais : « bundle »
- indication jointe à la traduction : Anatomie : groupe de muscles, de nerfs… | Assemblage | Magnétisme, assemblage d’aimants | Mathématiques | Télécommunications, câble ou fibre multiple
- sens visé :
  - lemmes anglais : package, bundle, packet, parcel
  - glose : a collection of things wrapped or boxed together
  - hyperonyme : collection, aggregation, accumulation, assemblage ; glose : several things grouped together or considered as a whole

### 622. `eee29b44`

- mot français : « hémisphère est » (nom)
- mot anglais : « Eastern Hemisphere »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : eastern hemisphere, orient
  - glose : the hemisphere that includes Eurasia and Africa and Australia
  - hyperonyme : hemisphere ; glose : half of the terrestrial globe

### 623. `30eaad9f`

- mot français : « artifice » (nom)
- mot anglais : « wile »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : trickery, chicanery, chicane, guile, wile, shenanigan
  - glose : the use of tricks to deceive someone (usually to extract money from them)
  - hyperonyme : deception, deceit, dissembling, dissimulation ; glose : the act of deceiving

### 624. `4f6142d4`

- mot français : « geste » (nom)
- mot anglais : « deed »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : deed, deed of conveyance, title
  - glose : a legal document signed and sealed and delivered to effect a transfer of property and to show the legal right to possess it; "he signed the deed"; "he kept the title to his car in the glove compartment"
  - hyperonyme : legal document, legal instrument, official document, instrument ; glose : (law) a document that states some contractual relationship or grants some right

### 625. `966766a2`

- mot français : « épiphanie » (nom)
- mot anglais : « epiphany »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : epiphany
  - glose : a divine manifestation
  - hyperonyme : manifestation ; glose : a clear appearance; "a manifestation of great emotion"

### 626. `7f298492`

- mot français : « chinois » (nom)
- mot anglais : « strainer »
- indication jointe à la traduction : Passoire
- sens visé :
  - lemmes anglais : strainer
  - glose : a filter to retain larger pieces while smaller pieces and liquids pass through
  - hyperonyme : filter ; glose : device that removes something from whatever passes through it

### 627. `9c86bd2f`

- mot français : « tentative » (nom)
- mot anglais : « attempt »
- indication jointe à la traduction : action par laquelle on tente
- sens visé :
  - lemmes anglais : attempt, effort, endeavor, endeavour, try
  - glose : earnest and conscientious activity intended to do or accomplish something; "made an effort to cover all the reading material"; "wished him luck in his endeavor"; "she gave it a good try"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 628. `462fcbb1`

- mot français : « épistolier » (nom)
- mot anglais : « correspondent »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : correspondent, letter writer
  - glose : someone who communicates by means of letters
  - hyperonyme : communicator ; glose : a person who communicates with others

### 629. `6a80b297`

- mot français : « délit » (nom)
- mot anglais : « misdemeanor »
- indication jointe à la traduction : Infraction pénale moyenne.
- sens visé :
  - lemmes anglais : misdemeanor, misdemeanour, infraction, violation, infringement
  - glose : a crime less serious than a felony
  - hyperonyme : crime, offense, criminal offense, criminal offence, offence, law-breaking ; glose : (criminal law) an act punishable by law; usually considered an evil act; "a long record of crimes"

### 630. `867608a7`

- mot français : « axe » (nom)
- mot anglais : « axis »
- indication jointe à la traduction : Pièce de fer ou de bois qui passe par le centre d’un corps et qui sert à faire tourner ce corps sur lui-même
- sens visé :
  - lemmes anglais : axis
  - glose : a straight line through a body or figure that satisfies certain conditions
  - hyperonyme : line ; glose : a spatial location defined by a real or imaginary unidimensional extent

### 631. `021e7c1d`

- mot français : « feinte » (nom)
- mot anglais : « feint »
- indication jointe à la traduction : Action de feindre | Terme de sport
- sens visé :
  - lemmes anglais : feint
  - glose : any distracting or deceptive maneuver (as a mock attack)
  - hyperonyme : maneuver, manoeuvre, tactical maneuver, tactical manoeuvre ; glose : a move made to gain a tactical end

### 632. `30e538ad`

- mot français : « motif » (nom)
- mot anglais : « reason »
- indication jointe à la traduction : Justification d’un acte
- sens visé :
  - lemmes anglais : cause, reason, grounds
  - glose : a justification for something existing or happening; "he had no cause to complain"; "they had good reason to rejoice"
  - hyperonyme : justification ; glose : a statement in explanation of some action or belief

### 633. `e2a1b9db`

- mot français : « cuvelage » (nom)
- mot anglais : « casing »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : casing
  - glose : the outermost covering of a pneumatic tire
  - hyperonyme : covering ; glose : an artifact that covers something else (usually to protect or shelter or conceal it)

### 634. `9774531e`

- mot français : « malaise » (nom)
- mot anglais : « malaise »
- indication jointe à la traduction : (Figuré) Sorte d’inquiétude ou de gêne résultant de causes obscures. | Trouble plus ou moins léger de la santé, qui ne peut guère se localiser avec précision.
- sens visé :
  - lemmes anglais : malaise, unease, uneasiness
  - glose : physical discomfort (as mild sickness or depression)
  - hyperonyme : discomfort, uncomfortableness ; glose : the state of being tense and feeling pain

### 635. `da5b494d`

- mot français : « impératoire » (nom)
- mot anglais : « masterwort »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : astrantia, masterwort
  - glose : any plant of the genus Astrantia
  - hyperonyme : herb, herbaceous plant ; glose : a plant lacking a permanent woody stem; many are flowering garden plants or potherbs; some having medicinal properties; some are pests

### 636. `7aea5b73`

- mot français : « semestre » (nom)
- mot anglais : « term »
- indication jointe à la traduction : (Université) Partie de l’année universitaire
- sens visé :
  - lemmes anglais : term
  - glose : a limited period of time; "a prison term"; "he left school before the end of term"
  - hyperonyme : time period, period of time, period ; glose : an amount of time; "a time period of 30 years"; "hastened the period of time of his recovery"; "Picasso's blue period"

### 637. `bdbc75c7`

- mot français : « réverbère » (nom)
- mot anglais : « streetlight »
- indication jointe à la traduction : Lanterne contenant une lampe munie d’un ou de plusieurs réflecteurs
- sens visé :
  - lemmes anglais : streetlight, street lamp
  - glose : a lamp supported on a lamppost; for illuminating a street
  - hyperonyme : lamp ; glose : an artificial source of visible illumination

### 638. `05662c51`

- mot français : « tribut » (nom)
- mot anglais : « cost »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cost
  - glose : the total spent for goods or services including money and time and labor
  - hyperonyme : outgo, spending, expenditure, outlay ; glose : money paid out; an amount spent

### 639. `3ae60b9a`

- mot français : « femme au foyer » (nom)
- mot anglais : « housewife »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : housewife, homemaker, lady of the house, woman of the house
  - glose : a wife who manages a household while her husband earns the family income
  - hyperonyme : wife, married woman ; glose : a married woman; a man's partner in marriage

### 640. `ccd8bd2c`

- mot français : « slick » (nom)
- mot anglais : « slick »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : slickness, slick, slipperiness, slip
  - glose : a slippery smoothness; "he could feel the slickness of the tiller"
  - hyperonyme : smoothness ; glose : a texture without roughness; smooth to the touch; "admiring the slim smoothness of her thighs"; "some artists prefer the smoothness of a board"

### 641. `e546585b`

- mot français : « Alsacien / alsacien » (nom)
- mot anglais : « Alsatian »
- indication jointe à la traduction : Gentilé d’Alsace | Langue régionale, dialecte d’Alsace
- sens visé :
  - lemmes anglais : German shepherd, German shepherd dog, German police dog, alsatian
  - glose : breed of large shepherd dogs used in police work and as a guide for the blind
  - hyperonyme : shepherd dog, sheepdog, sheep dog ; glose : any of various usually long-haired breeds of dog reared to herd and guard sheep

### 642. `8581f12a`

- mot français : « av » (nom)
- mot anglais : « Ab »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : abdominal, abdominal muscle, ab
  - glose : the muscles of the abdomen
  - hyperonyme : skeletal muscle, striated muscle ; glose : a muscle that is connected at either or both ends to a bone and so move parts of the skeleton; a muscle that is characterized by transverse stripes

### 643. `15a41fb2`

- mot français : « crawl » (nom)
- mot anglais : « front crawl »
- indication jointe à la traduction : (Natation)
- sens visé :
  - lemmes anglais : crawl, front crawl, Australian crawl
  - glose : a swimming stroke; arms are moved alternately overhead accompanied by a flutter kick
  - hyperonyme : swimming stroke ; glose : a method of moving the arms and legs to push against the water and propel the swimmer forward

### 644. `eae4ced5`

- mot français : « vulcain » (nom)
- mot anglais : « red admiral »
- indication jointe à la traduction : Papillon
- sens visé :
  - lemmes anglais : red admiral, Vanessa atalanta
  - glose : of temperate Europe and Asia; having black wings with red and white markings
  - hyperonyme : nymphalid, nymphalid butterfly, brush-footed butterfly, four-footed butterfly ; glose : medium to large butterflies found worldwide typically having brightly colored wings and much-reduced nonfunctional forelegs carried folded on the breast

### 645. `feef8675`

- mot français : « nomenclature » (nom)
- mot anglais : « nomenclature »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : terminology, nomenclature, language
  - glose : a system of words used to name things in a particular discipline; "legal terminology"; "biological nomenclature"; "the language of sociology"
  - hyperonyme : word ; glose : a unit of language that native speakers can identify; "words are the blocks from which sentences are made"; "he hardly said ten words all morning"

### 646. `fb37c957`

- mot français : « mariage mixte » (nom)
- mot anglais : « mixed marriage »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : mixed marriage
  - glose : marriage of two people from different races or different religions or different cultures; "the families of both partners in a mixed marriage often disapprove"
  - hyperonyme : marriage, married couple, man and wife ; glose : two people who are married to each other; "his second marriage was happier than the first"; "a married couple without love"

### 647. `54e873c5`

- mot français : « défaut » (nom)
- mot anglais : « flaw »
- indication jointe à la traduction : (Arts) Parties faibles ou défectueuses | Imperfection morale | Imperfection physique
- sens visé :
  - lemmes anglais : flaw
  - glose : defect or weakness in a person's character; "he had his flaws, but he was great nonetheless"
  - hyperonyme : failing, weakness ; glose : a flaw or weak point; "he was quick to point out his wife's failings"

### 648. `594db8c6`

- mot français : « gros bonnet » (nom)
- mot anglais : « big cheese »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : big shot, big gun, big wheel, big cheese, big deal, big enchilada, big fish, head honcho
  - glose : an important influential person; "he thinks he's a big shot"; "she's a big deal in local politics"; "the Qaeda commander is a very big fish"
  - hyperonyme : important person, influential person, personage ; glose : a person whose actions and opinions strongly influence the course of events

### 649. `fb476b49`

- mot français : « valet » (nom)
- mot anglais : « knave »
- indication jointe à la traduction : Carte
- sens visé :
  - lemmes anglais : jack, knave
  - glose : one of four face cards in a deck bearing a picture of a young prince
  - hyperonyme : face card, picture card, court card ; glose : one of the twelve cards in a deck bearing a picture of a face

### 650. `86c8aa19`

- mot français : « houille » (nom)
- mot anglais : « hard coal »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : anthracite, anthracite coal, hard coal
  - glose : a hard natural coal that burns slowly and gives intense heat
  - hyperonyme : coal ; glose : fossil fuel consisting of carbonized vegetable matter deposited in the Carboniferous period

### 651. `e998bbc3`

- mot français : « rutabaga » (nom)
- mot anglais : « Swedish turnip »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : rutabaga, turnip cabbage, swede, Swedish turnip, rutabaga plant, Brassica napus napobrassica
  - glose : a cruciferous plant with a thick bulbous edible yellow root
  - hyperonyme : turnip plant ; glose : any of several widely cultivated plants having edible roots

### 652. `30c6ec92`

- mot français : « bide » (nom)
- mot anglais : « belly »
- indication jointe à la traduction : Gros ventre : voyez bedaine
- sens visé :
  - lemmes anglais : belly
  - glose : the underpart of the body of certain vertebrates such as snakes or fish
  - hyperonyme : underpart ; glose : a part lying on the lower side or underneath an animal's body; "the warbler has a white throat and underparts"; "a woodland mouse with white underparts"

### 653. `c65e2670`

- mot français : « Polonais » (nom)
- mot anglais : « Pole »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : perch, rod, pole
  - glose : a linear measure of 16.5 feet
  - hyperonyme : linear unit, linear measure ; glose : a unit of measurement of length

### 654. `fb8f5f22`

- mot français : « céréale » (nom)
- mot anglais : « cereal »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : grain, food grain, cereal
  - glose : foodstuff prepared from the starchy grains of cereal grasses
  - hyperonyme : foodstuff, food product ; glose : a substance that can be used or prepared for use as food

### 655. `54d21178`

- mot français : « égout » (nom)
- mot anglais : « sewer »
- indication jointe à la traduction : Conduit par où s’écoulent les eaux et les immondices d’une ville.
- sens visé :
  - lemmes anglais : sewer
  - glose : someone who sews; "a sewer of fine gowns"
  - hyperonyme : needleworker ; glose : someone who does work (as sewing or embroidery) with a needle

### 656. `04a81c98`

- mot français : « verre » (nom)
- mot anglais : « glass »
- indication jointe à la traduction : Matière | Récipient pour boisson
- sens visé :
  - lemmes anglais : field glass, glass, spyglass
  - glose : a small refracting telescope
  - hyperonyme : refracting telescope ; glose : optical telescope that has a large convex lens that produces an image that is viewed through the eyepiece

### 657. `beb1a7eb`

- mot français : « plat » (nom)
- mot anglais : « platter »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : phonograph record, phonograph recording, record, disk, disc, platter
  - glose : sound recording consisting of a disk with a continuous groove; used to reproduce music by rotating while a phonograph needle tracks in the groove
  - hyperonyme : sound recording, audio recording, audio ; glose : a recording of acoustic signals

### 658. `34ad3717`

- mot français : « vague » (nom)
- mot anglais : « wave »
- indication jointe à la traduction : Masse d’eau agitée
- sens visé :
  - lemmes anglais : Wave
  - glose : a member of the women's reserve of the United States Navy; originally organized during World War II but now no longer a separate branch
  - hyperonyme : reservist ; glose : a member of a military reserve
  - hyperonyme : woman, adult female ; glose : an adult female person (as opposed to a man); "the woman kept house while the man hunted"

### 659. `ecfeaeb1`

- mot français : « crochet » (nom)
- mot anglais : « hook »
- indication jointe à la traduction : Coup en boxe | Morceau de métal recourbé
- sens visé :
  - lemmes anglais : hook
  - glose : a curved or bent implement for suspending or pulling something
  - hyperonyme : implement ; glose : instrumentation (a piece of equipment or tool) used to effect an end

### 660. `efb99319`

- mot français : « menuisier » (nom)
- mot anglais : « cabinetmaker »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cabinetmaker, furniture maker
  - glose : a woodworker who specializes in making furniture
  - hyperonyme : woodworker, woodsman, woodman ; glose : makes things out of wood

### 661. `2c8a80f4`

- mot français : « pêche » (nom)
- mot anglais : « Fish »
- indication jointe à la traduction : Jeu de cartes
- sens visé :
  - lemmes anglais : fish
  - glose : any of various mostly cold-blooded aquatic vertebrates usually having scales and breathing through gills; "the shark is a large fish"; "in the living room there was a tank of colorful fish"
  - hyperonyme : aquatic vertebrate ; glose : animal living wholly or chiefly in or on water

### 662. `06760e2f`

- mot français : « conclave » (nom)
- mot anglais : « conclave »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : conclave
  - glose : a confidential or secret meeting
  - hyperonyme : meeting, group meeting ; glose : a formally arranged gathering; "next year the meeting will be in Chicago"; "the meeting elected a chairperson"

### 663. `485317e8`

- mot français : « inimitié » (nom)
- mot anglais : « feud »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : feud
  - glose : a bitter quarrel between two parties
  - hyperonyme : conflict, struggle, battle ; glose : an open clash between two opposing groups (or individuals); "the harder the conflict the more glorious the triumph"--Thomas Paine; "police tried to control the battle between the pro- and anti-abortion mobs"

### 664. `6f67626b`

- mot français : « affrontement » (nom)
- mot anglais : « clash »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : clang, clangor, clangour, clangoring, clank, clash, crash
  - glose : a loud resonant repeating noise; "he could hear the clang of distant bells"
  - hyperonyme : noise ; glose : sound of any kind (especially unintelligible or dissonant sound); "he enjoyed the street noises"; "they heard indistinct noises of people talking"; "during the firework display that ended the gala the noise reached 98 decibels"

### 665. `fdb80fe0`

- mot français : « chercheuse » (nom)
- mot anglais : « searcher »
- indication jointe à la traduction : Femme qui cherche
- sens visé :
  - lemmes anglais : seeker, searcher, quester
  - glose : someone making a search or inquiry; "they are seekers after truth"
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 666. `2fb5d1a2`

- mot français : « chimie » (nom)
- mot anglais : « chemistry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : chemistry, chemical science
  - glose : the science of matter; the branch of the natural sciences dealing with the composition of substances and their properties and reactions
  - hyperonyme : natural science ; glose : the sciences involved in the study of the physical world and its phenomena

### 667. `af70b6c2`

- mot français : « cap » (nom)
- mot anglais : « cap »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : detonator, detonating device, cap
  - glose : a mechanical or electrical explosive device or a small amount of explosive; can be used to initiate the reaction of a disrupting explosive
  - hyperonyme : explosive device ; glose : device that bursts with sudden violence from internal energy

### 668. `5fe03ff1`

- mot français : « bois » (nom)
- mot anglais : « timber »
- indication jointe à la traduction : Substance dure et fibreuse des arbres
- sens visé :
  - lemmes anglais : forest, woodland, timberland, timber
  - glose : land that is covered with trees and shrubs
  - hyperonyme : biome ; glose : a major biotic community characterized by the dominant forms of plant life and the prevailing climate
  - hyperonyme : land, dry land, earth, ground, solid ground, terra firma ; glose : the solid part of the earth's surface; "the plane turned away from the sea and moved back over land"; "the earth shook for several minutes"; "he dropped the logs on the ground"

### 669. `76fa78ea`

- mot français : « tare » (nom)
- mot anglais : « flaw »
- indication jointe à la traduction : Vice, défaut ou imperfection qui diminue la valeur d’un objet.
- sens visé :
  - lemmes anglais : flaw
  - glose : defect or weakness in a person's character; "he had his flaws, but he was great nonetheless"
  - hyperonyme : failing, weakness ; glose : a flaw or weak point; "he was quick to point out his wife's failings"

### 670. `e57e3ca3`

- mot français : « épisode » (nom)
- mot anglais : « episode »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : episode, installment, instalment
  - glose : a part of a broadcast serial
  - hyperonyme : broadcast, program, programme ; glose : a radio or television show; "did you see his program last night?"

### 671. `9806c3d5`

- mot français : « plongée » (nom)
- mot anglais : « plunge »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dip, plunge
  - glose : a brief swim in water
  - hyperonyme : swimming, swim ; glose : the act of swimming; "it was the swimming they enjoyed most": "they took a short swim in the pool"

### 672. `77faae50`

- mot français : « fervent » (nom)
- mot anglais : « admirer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : admirer, adorer
  - glose : someone who admires a young woman; "she had many admirers"
  - hyperonyme : lover ; glose : a person who loves someone or is loved by someone

### 673. `565ea6cd`

- mot français : « château » (nom)
- mot anglais : « castle »
- indication jointe à la traduction : Forteresse entourée de tours et de bastions
- sens visé :
  - lemmes anglais : castle, castling
  - glose : interchanging the positions of the king and a rook
  - hyperonyme : chess move ; glose : the act of moving a chess piece

### 674. `340a587b`

- mot français : « épicéa » (nom)
- mot anglais : « spruce »
- indication jointe à la traduction : Genre de conifères
- sens visé :
  - lemmes anglais : spruce
  - glose : any coniferous tree of the genus Picea
  - hyperonyme : conifer, coniferous tree ; glose : any gymnospermous tree or shrub bearing cones

### 675. `3985dc61`

- mot français : « armature » (nom)
- mot anglais : « framework »
- indication jointe à la traduction : Composants qui maintiennent un ouvrage
- sens visé :
  - lemmes anglais : model, theoretical account, framework
  - glose : a hypothetical description of a complex entity or process; "the computer program was based on a model of the circulatory and respiratory systems"
  - hyperonyme : hypothesis, possibility, theory ; glose : a tentative insight into the natural world; a concept that is not yet verified but that if true would explain certain facts or phenomena; "a scientific hypothesis that survives experimental testing becomes a scientific theory"; "he proposed a fresh theory of alkalis that later was accepted in chemical practices"

### 676. `4ded770c`

- mot français : « patron » (nom)
- mot anglais : « owner »
- indication jointe à la traduction : Celui qui dirige une petite entreprise artisanale ou commerciale
- sens visé :
  - lemmes anglais : owner, proprietor
  - glose : (law) someone who owns (is legal possessor of) a business; "he is the owner of a chain of restaurants"
  - hyperonyme : businessman, man of affairs ; glose : a person engaged in commercial or industrial business (especially an owner or executive)

### 677. `da35d0b3`

- mot français : « tonalité » (nom)
- mot anglais : « tone »
- indication jointe à la traduction : Caractère d’un ton
- sens visé :
  - lemmes anglais : tone, whole tone, step, whole step
  - glose : a musical interval of two semitones
  - hyperonyme : interval, musical interval ; glose : the difference in pitch between two notes

### 678. `09fa614d`

- mot français : « tricherie » (nom)
- mot anglais : « deceit »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : deception, deceit, dissembling, dissimulation
  - glose : the act of deceiving
  - hyperonyme : falsification, misrepresentation ; glose : a willful perversion of facts

### 679. `df17087a`

- mot français : « creux » (nom)
- mot anglais : « cavity »
- indication jointe à la traduction : Concavité, trou
- sens visé :
  - lemmes anglais : pit, cavity
  - glose : a sizeable hole (usually in the ground); "they dug a pit to bury the body"
  - hyperonyme : hole, hollow ; glose : a depression hollowed out of solid matter

### 680. `05246df6`

- mot français : « crosse » (nom)
- mot anglais : « trail »
- indication jointe à la traduction : Partie d’une arme de poing
- sens visé :
  - lemmes anglais : lead, track, trail
  - glose : evidence pointing to a possible solution; "the police are following a promising lead"; "the trail led straight to the perpetrator"
  - hyperonyme : evidence, grounds ; glose : your basis for belief or disbelief; knowledge on which to base belief; "the evidence that smoking causes lung cancer is very compelling"

### 681. `f9395213`

- mot français : « angle » (nom)
- mot anglais : « angle »
- indication jointe à la traduction : (Géométrie) Espace entre deux lignes ou deux plans qui se croisent
- sens visé :
  - lemmes anglais : slant, angle
  - glose : a biased way of looking at or presenting something
  - hyperonyme : point of view, viewpoint, stand, standpoint ; glose : a mental position from which things are viewed; "we should consider this problem from the viewpoint of the Russians"; "teaching history gave him a special point of view toward current events"

### 682. `b7a0ad5e`

- mot français : « pouls » (nom)
- mot anglais : « pulse »
- indication jointe à la traduction : Battement des artères...
- sens visé :
  - lemmes anglais : pulse, pulsation, heartbeat, beat
  - glose : the rhythmic contraction and expansion of the arteries with each beat of the heart; "he could feel the beat of her heart"
  - hyperonyme : periodic event, recurrent event ; glose : an event that recurs at intervals

### 683. `dd912e4b`

- mot français : « solidité » (nom)
- mot anglais : « solidity »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : solidity, solidness
  - glose : the quality of being solid and reliable financially or factually or morally; "the solidity of the evidence worked in his favor"; "the solidness of her faith gave her enduring hope"
  - hyperonyme : dependability, dependableness, reliability, reliableness ; glose : the quality of being dependable or reliable

### 684. `3673be53`

- mot français : « consommation » (nom)
- mot anglais : « drink »
- indication jointe à la traduction : Ce que l’on a bu
- sens visé :
  - lemmes anglais : drink, drinking, boozing, drunkenness, crapulence
  - glose : the act of drinking alcoholic beverages to excess; "drink was his downfall"
  - hyperonyme : intemperance, intemperateness ; glose : consumption of alcoholic drinks

### 685. `ec848752`

- mot français : « fils de pute » (nom)
- mot anglais : « bastard »
- indication jointe à la traduction : Personne méprisable
- sens visé :
  - lemmes anglais : asshole, bastard, cocksucker, dickhead, shit, mother fucker, motherfucker, prick, whoreson, son of a bitch, SOB
  - glose : insulting terms of address for people who are stupid or irritating or ridiculous
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 686. `642bf403`

- mot français : « continuation » (nom)
- mot anglais : « continuation »
- indication jointe à la traduction : Action de continuer | Le fait d’être continué, de se continuer | résultat de cette action | suite d’instructions qui reste à executer
- sens visé :
  - lemmes anglais : continuance, continuation
  - glose : the act of continuing an activity without interruption
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 687. `5020ab8a`

- mot français : « confrère » (nom)
- mot anglais : « brother »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Brother
  - glose : (Roman Catholic Church) a title given to a monk and used as form of address; "a Benedictine Brother"
  - hyperonyme : monk, monastic ; glose : a male religious living in a cloister and devoting himself to contemplation and prayer and work

### 688. `85122b37`

- mot français : « révélation » (nom)
- mot anglais : « disclosure »
- indication jointe à la traduction : Action de révéler.
- sens visé :
  - lemmes anglais : disclosure, revelation, revealing
  - glose : the speech act of making something evident
  - hyperonyme : speech act ; glose : the use of language to perform some act

### 689. `dd94a43c`

- mot français : « permis » (nom)
- mot anglais : « dispensation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dispensation
  - glose : a share that has been dispensed or distributed
  - hyperonyme : share, portion, part, percentage ; glose : assets belonging to or due to or contributed by an individual person or group; "he wanted his share in cash"

### 690. `05b69c77`

- mot français : « couvre-lit » (nom)
- mot anglais : « quilt »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : quilt, comforter, comfort, puff
  - glose : bedding made of two layers of cloth filled with stuffing and stitched together
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 691. `fc74fdcb`

- mot français : « nord-est » (nom)
- mot anglais : « northeast »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : northeast, nor'-east, northeastward, NE
  - glose : the compass point midway between north and east; at 45 degrees
  - hyperonyme : compass point, point ; glose : any of 32 horizontal directions indicated on the card of a compass; "he checked the point on his compass"

### 692. `5307fe73`

- mot français : « défaut » (nom)
- mot anglais : « defect »
- indication jointe à la traduction : (Arts) Parties faibles ou défectueuses | Imperfection morale | Imperfection physique
- sens visé :
  - lemmes anglais : defect, fault, flaw
  - glose : an imperfection in an object or machine; "a flaw caused the crystal to shatter"; "if there are any defects you should send it back to the manufacturer"
  - hyperonyme : imperfection, imperfectness ; glose : the state or an instance of being imperfect

### 693. `69ee9e3b`

- mot français : « cas » (nom)
- mot anglais : « case »
- indication jointe à la traduction : Grammaire | Jurisprudence | Occasion
- sens visé :
  - lemmes anglais : case, pillowcase, slip, pillow slip
  - glose : bed linen consisting of a cover for a pillow; "the burglar carried his loot in a pillowcase"
  - hyperonyme : bed linen ; glose : linen or cotton articles for a bed (as sheets and pillowcases)

### 694. `8c73531a`

- mot français : « bombe » (nom)
- mot anglais : « babe »
- indication jointe à la traduction : Très belle personne
- sens visé :
  - lemmes anglais : baby, babe, sister
  - glose : (slang) sometimes used as a term of address for attractive young women
  - hyperonyme : girl, miss, missy, young lady, young woman, fille ; glose : a young woman; "a young lady of 18"

### 695. `5632256c`

- mot français : « origine » (nom)
- mot anglais : « origin »
- indication jointe à la traduction : (Mathématiques) En géométrie, singularité d’un espace repéré correspondant à l’intersection des axes. | Commencement. | Milieu de naissance ; lieu ou condition de création. | Point de départ ; première cause.
- sens visé :
  - lemmes anglais : origin, origination, inception
  - glose : an event that is a beginning; a first part or stage of subsequent events
  - hyperonyme : beginning ; glose : the event consisting of the start of something; "the beginning of the war"

### 696. `c782198b`

- mot français : « bogue » (nom)
- mot anglais : « bug »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bug
  - glose : a small hidden microphone; for listening secretly
  - hyperonyme : microphone, mike ; glose : device for converting sound waves into electrical energy

### 697. `012bcc42`

- mot français : « interdiction » (nom)
- mot anglais : « proscription »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : prohibition, ban, proscription
  - glose : a decree that prohibits something
  - hyperonyme : decree, edict, fiat, order, rescript ; glose : a legally binding command or decision entered on the court record (as if issued by a court or judge); "a friend in New Mexico said that the order caused no trouble out there"

### 698. `61ece6a5`

- mot français : « caraïbe » (nom)
- mot anglais : « Caribbean »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Caribbean, Caribbean Sea
  - glose : an arm of the Atlantic Ocean between North and South America; the origin of the Gulf stream
  - hyperonyme : (aucun)

### 699. `6aeca89e`

- mot français : « ennui » (nom)
- mot anglais : « lassitude »
- indication jointe à la traduction : Lassitude, langueur temporaire
- sens visé :
  - lemmes anglais : lethargy, lassitude, sluggishness
  - glose : a state of comatose torpor (as found in sleeping sickness)
  - hyperonyme : torpor, torpidity ; glose : a state of motor and mental inactivity with a partial suspension of sensibility; "he fell into a deep torpor"

### 700. `c790873d`

- mot français : « cime » (nom)
- mot anglais : « summit »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : acme, height, elevation, peak, pinnacle, summit, superlative, meridian, tiptop, top
  - glose : the highest level or degree attainable; the highest stage of development; "his landscapes were deemed the acme of beauty"; "the artist's gifts are at their acme"; "at the height of her career"; "the peak of perfection"; "summer was at its peak"; "...catapulted Einstein to the pinnacle of fame"; "the summit of his ambition"; "so many highest superlatives achieved by man"; "at the top of his profession"
  - hyperonyme : degree, level, stage, point ; glose : a specific identifiable position in a continuum or series or especially in a process; "a remarkable degree of frankness"; "at what stage are the social sciences?"

### 701. `4759b201`

- mot français : « rédacteur en chef » (nom)
- mot anglais : « editor in chief »
- indication jointe à la traduction : Responsable de la rédaction
- sens visé :
  - lemmes anglais : editor, editor in chief
  - glose : a person responsible for the editorial aspects of publication; the person who determines the final content of a text (especially of a newspaper or magazine)
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills
