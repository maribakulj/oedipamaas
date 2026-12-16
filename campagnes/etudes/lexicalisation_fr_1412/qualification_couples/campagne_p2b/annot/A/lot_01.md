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
  "motif": "autre_sens_du_mot_anglais",
  "justification": "..."
 }
]
```

## Lot 1 sur 5

Éléments 1 à 123 de la feuille (123 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_01.json`, écrit dans le même dossier que ce lot (JSON : une liste d’objets, un par élément ; recopie les identifiants).

## Éléments (123)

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

### 5. `b97db7c3`

- mot français : « réservation » (nom)
- mot anglais : « reservation »
- indication jointe à la traduction : Action de réserver une place
- sens visé :
  - lemmes anglais : reservation
  - glose : something reserved in advance (as a hotel accommodation or a seat on a plane etc.)
  - hyperonyme : prearrangement ; glose : something arranged in advance

### 6. `d69d65b4`

- mot français : « enquête » (nom)
- mot anglais : « inquiry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : question, inquiry, enquiry, query, interrogation
  - glose : an instance of questioning; "there was a question about my training"; "we made inquiries of all those who were present"
  - hyperonyme : questioning, inquiring ; glose : a request for information

### 7. `64b031ae`

- mot français : « répertoire » (nom)
- mot anglais : « directory »
- indication jointe à la traduction : (Informatique) Liste des identificateurs
- sens visé :
  - lemmes anglais : directory
  - glose : an alphabetical list of names and addresses
  - hyperonyme : reference book, reference, reference work, book of facts ; glose : a book to which you can refer for authoritative facts; "he contributed articles to the basic reference work on that topic"

### 8. `466c6ac6`

- mot français : « belle-fille » (nom)
- mot anglais : « stepdaughter »
- indication jointe à la traduction : Fille du conjoint
- sens visé :
  - lemmes anglais : stepdaughter
  - glose : a daughter of your spouse by a former marriage
  - hyperonyme : stepchild ; glose : a child of your spouse by a former marriage

### 9. `543f9d6c`

- mot français : « Hongrois / hongrois » (nom)
- mot anglais : « Hungarian »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Hungarian, Magyar
  - glose : the official language of Hungary (also spoken in Rumania); belongs to the Ugric family of languages
  - hyperonyme : Ugric, Ugrian ; glose : one of the two branches of the Finno-Ugric family of languages; spoken in Hungary and northwestern Siberia

### 10. `647fd17a`

- mot français : « fer à repasser » (nom)
- mot anglais : « iron »
- indication jointe à la traduction : instrument ménager
- sens visé :
  - lemmes anglais : iron, branding iron
  - glose : implement used to brand live stock
  - hyperonyme : implement ; glose : instrumentation (a piece of equipment or tool) used to effect an end

### 11. `1010bd7a`

- mot français : « flibustier » (nom)
- mot anglais : « freebooter »
- indication jointe à la traduction : Membre d’une association de pirates qui, aux XVIIe et XVIIIe siècles, couraient les mers d’Amérique.
- sens visé :
  - lemmes anglais : plunderer, pillager, looter, spoiler, despoiler, raider, freebooter
  - glose : someone who takes spoils or plunder (as in war)
  - hyperonyme : thief, stealer ; glose : a criminal who takes property belonging to someone else with the intention of keeping it or selling it

### 12. `8bdda583`

- mot français : « enquêteur » (nom)
- mot anglais : « investigator »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : detective, investigator, tec, police detective
  - glose : a police officer who investigates crimes
  - hyperonyme : policeman, police officer, officer ; glose : a member of a police force; "it was an accident, officer"

### 13. `032e6a59`

- mot français : « houblon » (nom)
- mot anglais : « hop »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : hop, hops
  - glose : twining perennials having cordate leaves and flowers arranged in conelike spikes; the dried flowers of this plant are used in brewing to add the characteristic bitter taste to beer
  - hyperonyme : vine ; glose : a plant with a weak stem that derives support from climbing, twining, or creeping along a surface

### 14. `7d2b9ca9`

- mot français : « saucisse » (nom)
- mot anglais : « banger »
- indication jointe à la traduction : Charcuterie
- sens visé :
  - lemmes anglais : banger
  - glose : (British informal) pork sausage
  - hyperonyme : pork sausage ; glose : sausage containing pork

### 15. `403b1736`

- mot français : « gris » (nom)
- mot anglais : « grey »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Grey, Charles Grey, Second Earl Grey
  - glose : Englishman who as Prime Minister implemented social reforms including the abolition of slavery throughout the British Empire (1764-1845)
  - hyperonyme : (aucun)

### 16. `9ca985ac`

- mot français : « bitume » (nom)
- mot anglais : « asphalt »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : asphalt
  - glose : mixed asphalt and crushed gravel or sand; used especially for paving but also for roofing
  - hyperonyme : paving, pavement, paving material ; glose : material used to pave an area

### 17. `156179ef`

- mot français : « mantelet » (nom)
- mot anglais : « mantlet »
- indication jointe à la traduction : machine pour se protéger | vêtement ecclésiastique
- sens visé :
  - lemmes anglais : mantelet, mantlet
  - glose : portable bulletproof shelter
  - hyperonyme : shelter ; glose : a structure that provides privacy and protection from danger

### 18. `aa6484b8`

- mot français : « flotteur » (nom)
- mot anglais : « rafter »
- indication jointe à la traduction : Ouvrier qui fait des trains de bois
- sens visé :
  - lemmes anglais : raftsman, raftman, rafter
  - glose : someone who travels by raft
  - hyperonyme : traveler, traveller ; glose : a person who changes location

### 19. `4839bd49`

- mot français : « combinaison » (nom)
- mot anglais : « overall »
- indication jointe à la traduction : Vêtement d’une seule pièce habillant le corps
- sens visé :
  - lemmes anglais : overall, boilersuit, boilers suit
  - glose : a loose protective coverall or smock worn over ordinary clothing for dirty work
  - hyperonyme : coverall ; glose : a loose-fitting protective garment that is worn over other clothing

### 20. `e4912c2b`

- mot français : « augure » (nom)
- mot anglais : « augur »
- indication jointe à la traduction : (Antiquité) Prêtre dont la charge était d’observer le vol des oiseaux, afin d’en tirer des présages pour la conduite des affaires publiques.
- sens visé :
  - lemmes anglais : augur, auspex
  - glose : (ancient Rome) a religious official who interpreted omens to guide public policy
  - hyperonyme : prophet, prophesier, oracle, seer, vaticinator ; glose : an authoritative person who divines the future

### 21. `c038606e`

- mot français : « silo » (nom)
- mot anglais : « silo »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : silo
  - glose : military installation consisting of an underground structure where ballistic missiles can be stored and fired
  - hyperonyme : military installation ; glose : any facility servicing military forces

### 22. `b454234d`

- mot français : « aménité » (nom)
- mot anglais : « amenity »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : agreeableness, amenity
  - glose : pleasantness resulting from agreeable conditions; "a well trained staff saw to the agreeableness of our accommodations"; "he discovered the amenities of reading at an early age"
  - hyperonyme : pleasantness, sweetness ; glose : the quality of giving pleasure; "he was charmed by the sweetness of her manner"; "the pleasantness of a cool breeze on a hot summer day"

### 23. `62baa4f8`

- mot français : « transfert » (nom)
- mot anglais : « transfer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : transfer, transferee
  - glose : someone who transfers or is transferred from one position to another; "the best student was a transfer from LSU"
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 24. `c0e63ede`

- mot français : « coup » (nom)
- mot anglais : « gunshot »
- indication jointe à la traduction : Décharge et bruit que font les armes à feu lorsqu’on les tire.
- sens visé :
  - lemmes anglais : gunfire, gunshot
  - glose : the act of shooting a gun; "the gunfire endangered innocent bystanders"; "they retreated in the face of withering enemy fire"
  - hyperonyme : shooting, shot ; glose : the act of firing a projectile; "his shooting was slow but accurate"

### 25. `e57f6fad`

- mot français : « solidité » (nom)
- mot anglais : « solidness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : solidity, solidness
  - glose : the quality of being solid and reliable financially or factually or morally; "the solidity of the evidence worked in his favor"; "the solidness of her faith gave her enduring hope"
  - hyperonyme : dependability, dependableness, reliability, reliableness ; glose : the quality of being dependable or reliable

### 26. `dc18bf9d`

- mot français : « enseignement » (nom)
- mot anglais : « education »
- indication jointe à la traduction : Action de transmettre des connaissances à un élève
- sens visé :
  - lemmes anglais : education, instruction, teaching, pedagogy, didactics, educational activity
  - glose : the activities of educating or instructing; activities that impart knowledge or skill; "he received no formal education"; "our instruction was carefully programmed"; "good classroom teaching is seldom rewarded"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 27. `e40e018d`

- mot français : « cime » (nom)
- mot anglais : « peak »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : acme, height, elevation, peak, pinnacle, summit, superlative, meridian, tiptop, top
  - glose : the highest level or degree attainable; the highest stage of development; "his landscapes were deemed the acme of beauty"; "the artist's gifts are at their acme"; "at the height of her career"; "the peak of perfection"; "summer was at its peak"; "...catapulted Einstein to the pinnacle of fame"; "the summit of his ambition"; "so many highest superlatives achieved by man"; "at the top of his profession"
  - hyperonyme : degree, level, stage, point ; glose : a specific identifiable position in a continuum or series or especially in a process; "a remarkable degree of frankness"; "at what stage are the social sciences?"

### 28. `6b26170c`

- mot français : « radiation » (nom)
- mot anglais : « radiation »
- indication jointe à la traduction : Propagation d’énergie.
- sens visé :
  - lemmes anglais : radiation
  - glose : the spread of a group of organisms into new habitats
  - hyperonyme : spread, spreading ; glose : process or result of distributing or extending over a wide expanse of space
  - hyperonyme : natural process, natural action, action, activity ; glose : a process existing in or produced by nature (rather than by the intent of human beings); "the action of natural forces"; "volcanic activity"

### 29. `f8ebae90`

- mot français : « couverture » (nom)
- mot anglais : « cover »
- indication jointe à la traduction : Fausse identité | Moyens militaires servant à se protéger | Partie extérieure d’un livre | Première page d’un ouvrage imprimé
- sens visé :
  - lemmes anglais : blanket, cover
  - glose : bedding that keeps a person warm in bed; "he pulled the covers over his head and went to sleep"
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 30. `07d8c8de`

- mot français : « utilisation » (nom)
- mot anglais : « use »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : manipulation, use
  - glose : exerting shrewd or devious influence especially for one's own advantage; "his manipulation of his friends was scandalous"
  - hyperonyme : influence ; glose : causing something without any direct or apparent effort

### 31. `dcbd075c`

- mot français : « matériel » (nom)
- mot anglais : « material »
- indication jointe à la traduction : Ensemble des objets de toute nature qui sont employés à quelque service public
- sens visé :
  - lemmes anglais : material
  - glose : things needed for doing or making something; "writing materials"; "useful teaching materials"
  - hyperonyme : equipment ; glose : an instrumentality needed for an undertaking or to perform a service

### 32. `f823aaa8`

- mot français : « sénat » (nom)
- mot anglais : « senate »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : senate
  - glose : assembly possessing high legislative powers
  - hyperonyme : legislature, legislative assembly, legislative body, general assembly, law-makers ; glose : persons who make or amend or repeal laws

### 33. `8e4dc509`

- mot français : « marche » (nom)
- mot anglais : « march »
- indication jointe à la traduction : Ensemble de pas | Manifestation | Musique
- sens visé :
  - lemmes anglais : March, Mar
  - glose : the month following February and preceding April
  - hyperonyme : Gregorian calendar month ; glose : a month in the Gregorian calendar

### 34. `e2c87f3d`

- mot français : « agneau » (nom)
- mot anglais : « lamb »
- indication jointe à la traduction : Petit du bélier et de la brebis | Viande de l’agneau
- sens visé :
  - lemmes anglais : lamb
  - glose : the flesh of a young domestic sheep eaten as food
  - hyperonyme : meat ; glose : the flesh of animals (including fishes and birds and snails) used as food

### 35. `0813488a`

- mot français : « chambre noire » (nom)
- mot anglais : « darkroom »
- indication jointe à la traduction : Pièce sombre
- sens visé :
  - lemmes anglais : darkroom
  - glose : a room in which photographs are developed
  - hyperonyme : room ; glose : an area within a building enclosed by walls and floor and ceiling; "the rooms were very small but they had a nice view"

### 36. `56c85c57`

- mot français : « poule » (nom)
- mot anglais : « hen »
- indication jointe à la traduction : (Argot) Femme | Gallinacée
- sens visé :
  - lemmes anglais : hen
  - glose : adult female bird
  - hyperonyme : bird ; glose : warm-blooded egg-laying vertebrates characterized by feathers and forelimbs modified as wings

### 37. `9a3a30a8`

- mot français : « cabane » (nom)
- mot anglais : « shed »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : shed
  - glose : an outbuilding with a single story; used for shelter or storage
  - hyperonyme : outbuilding ; glose : a building that is subordinate to and separate from a main building

### 38. `e76eb24a`

- mot français : « organigramme » (nom)
- mot anglais : « organization chart »
- indication jointe à la traduction : Schéma d’organisation
- sens visé :
  - lemmes anglais : organization chart
  - glose : a chart showing the lines of responsibility between departments of a large organization
  - hyperonyme : chart ; glose : a visual display of information

### 39. `6e426a00`

- mot français : « chapeau melon » (nom)
- mot anglais : « derby »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bowler hat, bowler, derby hat, derby, plug hat
  - glose : a felt hat that is round and hard with a narrow brim
  - hyperonyme : hat, chapeau, lid ; glose : headdress that protects the head from bad weather; has shaped crown and usually a brim

### 40. `bf9855bf`

- mot français : « pride » (nom)
- mot anglais : « Pride »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pride
  - glose : satisfaction with your (or another's) achievements; "he takes pride in his son's success"
  - hyperonyme : satisfaction ; glose : the contentment one feels when one has fulfilled a desire, need, or expectation; "the chef tasted the sauce with great satisfaction"

### 41. `2c1de017`

- mot français : « nuage » (nom)
- mot anglais : « cloud »
- indication jointe à la traduction : En internet | Gouttelettes d’eau maintenues en suspension dans l’atmosphère
- sens visé :
  - lemmes anglais : cloud
  - glose : a visible mass of water or ice particles suspended at a considerable altitude
  - hyperonyme : atmospheric phenomenon ; glose : a physical phenomenon associated with the atmosphere

### 42. `5e841543`

- mot français : « recherche » (nom)
- mot anglais : « quest »
- indication jointe à la traduction : Action de rechercher.
- sens visé :
  - lemmes anglais : pursuit, pursuance, quest
  - glose : a search for an alternative that meets cognitive criteria; "the pursuit of love"; "life is more than the pursuance of fame"; "a quest for wealth"
  - hyperonyme : search ; glose : the examination of alternative hypotheses; "his search for a move that would avoid checkmate was unsuccessful"

### 43. `7a22b807`

- mot français : « jusquiame » (nom)
- mot anglais : « henbane »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : henbane, black henbane, stinking nightshade, Hyoscyamus niger
  - glose : poisonous fetid Old World herb having sticky hairy leaves and yellow-brown flowers; yields hyoscyamine and scopolamine
  - hyperonyme : herb, herbaceous plant ; glose : a plant lacking a permanent woody stem; many are flowering garden plants or potherbs; some having medicinal properties; some are pests

### 44. `adcb0519`

- mot français : « voilement » (nom)
- mot anglais : « buckle »
- indication jointe à la traduction : déformation des plaques
- sens visé :
  - lemmes anglais : warp, buckle
  - glose : a shape distorted by twisting or folding
  - hyperonyme : distorted shape, distortion ; glose : a shape resulting from distortion

### 45. `bdf707a9`

- mot français : « dessus-de-lit » (nom)
- mot anglais : « bedcover »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bedspread, bedcover, bed cover, bed covering, counterpane, spread
  - glose : decorative cover for a bed
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 46. `3a2bb594`

- mot français : « lance » (nom)
- mot anglais : « lance »
- indication jointe à la traduction : Arme à long bois, terminée par un fer pointu et qui était fort grosse vers la poignée | Lance de dragons
- sens visé :
  - lemmes anglais : spear, lance, shaft
  - glose : a long pointed rod used as a tool or weapon
  - hyperonyme : weapon, arm, weapon system ; glose : any instrument or instrumentality used in fighting or hunting; "he was licensed to carry a weapon"

### 47. `d0855b12`

- mot français : « simulation » (nom)
- mot anglais : « simulation »
- indication jointe à la traduction : Action de simuler
- sens visé :
  - lemmes anglais : model, simulation
  - glose : representation of something (sometimes on a smaller scale)
  - hyperonyme : representation ; glose : a creation that is a visual or tangible rendering of someone or something

### 48. `e5e4ebdd`

- mot français : « nom » (nom)
- mot anglais : « name »
- indication jointe à la traduction : Mot ou groupe de mots permettant de nommer un être ou une chose.
- sens visé :
  - lemmes anglais : name
  - glose : a person's reputation; "he wanted to protect his good name"
  - hyperonyme : repute, reputation ; glose : the state of being held in high esteem and honor

### 49. `3212025d`

- mot français : « vitre » (nom)
- mot anglais : « glass »
- indication jointe à la traduction : (Canada) (Indénombrable) Verre, en tant que matière.
- sens visé :
  - lemmes anglais : glass
  - glose : a brittle transparent solid with irregular atomic structure
  - hyperonyme : solid ; glose : matter that is solid at room temperature and pressure

### 50. `6c12b262`

- mot français : « bagarre » (nom)
- mot anglais : « melee »
- indication jointe à la traduction : Tumulte, mêlée bruyante et désordonnée.
- sens visé :
  - lemmes anglais : melee, scrimmage, battle royal
  - glose : a noisy riotous fight
  - hyperonyme : disturbance ; glose : the act of disturbing something or someone; setting something in motion

### 51. `797bea8a`

- mot français : « firme » (nom)
- mot anglais : « firm »
- indication jointe à la traduction : Grosse entreprise commerciale, qui possède des filiales ou des succursales.
- sens visé :
  - lemmes anglais : firm, house, business firm
  - glose : the members of a business organization that owns or operates one or more establishments; "he worked for a brokerage house"
  - hyperonyme : business, concern, business concern, business organization, business organisation ; glose : a commercial or industrial enterprise and the people who constitute it; "he bought his brother's business"; "a small mom-and-pop business"; "a racially integrated business concern"

### 52. `30d97041`

- mot français : « blessure » (nom)
- mot anglais : « injury »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : injury, hurt, harm, trauma
  - glose : any physical damage to the body caused by violence or accident or fracture etc.
  - hyperonyme : ill health, unhealthiness, health problem ; glose : a state in which you are unable to function normally and without pain

### 53. `995923b5`

- mot français : « nourriture » (nom)
- mot anglais : « nourishment »
- indication jointe à la traduction : (à trier)
- sens visé :
  - lemmes anglais : nourishment
  - glose : the act of nourishing; "her nourishment of the orphans saved many lives"
  - hyperonyme : care, attention, aid, tending ; glose : the work of providing treatment for or attending to someone or something; "no medical care was required"; "the old car needs constant attention"

### 54. `0e962598`

- mot français : « salle » (nom)
- mot anglais : « hall »
- indication jointe à la traduction : Pièce, ou partie d’une pièce, d’une habitation ou d’un bâtiment public réservée à un usage particulier
- sens visé :
  - lemmes anglais : Hall, Radclyffe Hall, Marguerite Radclyffe Hall
  - glose : English writer whose novel about a lesbian relationship was banned in Britain for many years (1883-1943)
  - hyperonyme : (aucun)

### 55. `be96a11a`

- mot français : « prémisse » (nom)
- mot anglais : « premise »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : premise, premiss, assumption
  - glose : a statement that is assumed to be true and from which a conclusion can be drawn; "on the assumption that he has been injured we can infer that he will not to play"
  - hyperonyme : postulate, posit ; glose : (logic) a proposition that is accepted as true in order to provide a basis for logical reasoning

### 56. `becd6939`

- mot français : « mégère » (nom)
- mot anglais : « shrew »
- indication jointe à la traduction : Femme méchante
- sens visé :
  - lemmes anglais : shrew, termagant
  - glose : a scolding nagging bad-tempered woman
  - hyperonyme : unpleasant woman, disagreeable woman ; glose : a woman who is an unpleasant person

### 57. `4b502b38`

- mot français : « ordonnance » (nom)
- mot anglais : « order »
- indication jointe à la traduction : Disposition des choses selon l’ordre, la convenance. | Prescription d’un médecin. | Prescription, règlement fait par une ou plusieurs personnes qui ont droit et pouvoir de le faire.
- sens visé :
  - lemmes anglais : Holy Order, Order
  - glose : (usually plural) the status or rank or office of a Christian clergyman in an ecclesiastical hierarchy; "theologians still disagree over whether `bishop' should or should not be a separate Order"
  - hyperonyme : status, position ; glose : the relative position or standing of things or especially persons in a society; "he had the status of a minor"; "the novel attained the status of a classic"; "atheists do not enjoy a favorable position in American life"

### 58. `868968c3`

- mot français : « boisseau » (nom)
- mot anglais : « bushel »
- indication jointe à la traduction : Ancienne mesure de capacité pour matières sèches | Récipient pour faire cette mesure
- sens visé :
  - lemmes anglais : bushel
  - glose : a British imperial capacity measure (liquid or dry) equal to 4 pecks
  - hyperonyme : British capacity unit, Imperial capacity unit ; glose : a unit of measure for capacity officially adopted in the British Imperial System; British units are both dry and wet

### 59. `790eb448`

- mot français : « papillon » (nom)
- mot anglais : « butterfly valve »
- indication jointe à la traduction : Volet orientable servant de vanne / valve
- sens visé :
  - lemmes anglais : butterfly valve
  - glose : a valve in a carburetor that consists of a disc that turns and acts as a throttle
  - hyperonyme : valve ; glose : control consisting of a mechanical device for controlling the flow of a fluid

### 60. `fbe851d1`

- mot français : « interdiction » (nom)
- mot anglais : « ban »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : prohibition, ban, proscription
  - glose : a decree that prohibits something
  - hyperonyme : decree, edict, fiat, order, rescript ; glose : a legally binding command or decision entered on the court record (as if issued by a court or judge); "a friend in New Mexico said that the order caused no trouble out there"

### 61. `5e902e7b`

- mot français : « pavillon » (nom)
- mot anglais : « bell »
- indication jointe à la traduction : Extrémité évasée d’une trompette, d’un cor, d’un porte-voix, d'un phonographe, etc
- sens visé :
  - lemmes anglais : Bell, Vanessa Bell, Vanessa Stephen
  - glose : English painter; sister of Virginia Woolf; prominent member of the Bloomsbury Group (1879-1961)
  - hyperonyme : (aucun)

### 62. `5c5ae2f5`

- mot français : « lance » (nom)
- mot anglais : « spear »
- indication jointe à la traduction : Arme à long bois, terminée par un fer pointu et qui était fort grosse vers la poignée
- sens visé :
  - lemmes anglais : spear, lance, shaft
  - glose : a long pointed rod used as a tool or weapon
  - hyperonyme : weapon, arm, weapon system ; glose : any instrument or instrumentality used in fighting or hunting; "he was licensed to carry a weapon"

### 63. `16b44cd3`

- mot français : « gérance » (nom)
- mot anglais : « management »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : management, direction
  - glose : the act of managing something; "he was given overall management of the program"; "is the direction of the economy a function of government?"
  - hyperonyme : social control ; glose : control exerted (actively or passively) by group action

### 64. `30e63791`

- mot français : « gros bonnet » (nom)
- mot anglais : « big deal »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : big shot, big gun, big wheel, big cheese, big deal, big enchilada, big fish, head honcho
  - glose : an important influential person; "he thinks he's a big shot"; "she's a big deal in local politics"; "the Qaeda commander is a very big fish"
  - hyperonyme : important person, influential person, personage ; glose : a person whose actions and opinions strongly influence the course of events

### 65. `de64b3c3`

- mot français : « shoshone » (nom)
- mot anglais : « Shoshoni »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Shoshone, Shoshoni
  - glose : a member of the North American Indian people (related to the Aztecs) of the southwestern United States
  - hyperonyme : Indian, American Indian, Red Indian ; glose : a member of the race of people living in America when Europeans arrived

### 66. `c6ac2685`

- mot français : « avancement » (nom)
- mot anglais : « advance »
- indication jointe à la traduction : Progrès
- sens visé :
  - lemmes anglais : advance, rise
  - glose : increase in price or value; "the news caused a general advance on the stock market"
  - hyperonyme : increase, step-up ; glose : the act of increasing something; "he gave me an increase in salary"

### 67. `0c7db9e3`

- mot français : « support » (nom)
- mot anglais : « prop »
- indication jointe à la traduction : (Sens figuré) (Vieilli) Aide, appui, soutien moral, protection.
- sens visé :
  - lemmes anglais : prop
  - glose : a support placed beneath or against something to keep it from shaking or falling
  - hyperonyme : support ; glose : supporting structure that holds up or provides a foundation; "the statue stood on a marble support"

### 68. `c424e13e`

- mot français : « trajectoire » (nom)
- mot anglais : « trajectory »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : trajectory, flight
  - glose : the path followed by an object moving through space
  - hyperonyme : mechanical phenomenon ; glose : a physical phenomenon associated with the equilibrium or motion of objects

### 69. `238002eb`

- mot français : « tycoon » (nom)
- mot anglais : « tycoon »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : baron, big businessman, business leader, king, magnate, mogul, power, top executive, tycoon
  - glose : a very wealthy or powerful businessman; "an oil baron"
  - hyperonyme : businessman, man of affairs ; glose : a person engaged in commercial or industrial business (especially an owner or executive)

### 70. `16dbe024`

- mot français : « fusée » (nom)
- mot anglais : « rocket »
- indication jointe à la traduction : Fusée feux d’artifice | Fusée spatiale
- sens visé :
  - lemmes anglais : rocket, rocket engine
  - glose : a jet engine containing its own propellant and driven by reaction propulsion
  - hyperonyme : jet engine ; glose : a gas turbine produces a stream of hot gas that propels a jet plane by reaction propulsion

### 71. `da8351f2`

- mot français : « car » (nom)
- mot anglais : « coach »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : coach, manager, handler
  - glose : (sports) someone in charge of training an athlete or a team
  - hyperonyme : trainer ; glose : one who trains other persons or animals

### 72. `9441c09f`

- mot français : « clope » (nom)
- mot anglais : « smoke »
- indication jointe à la traduction : (Familier) Cigarette
- sens visé :
  - lemmes anglais : roll of tobacco, smoke
  - glose : tobacco leaves that have been made into a cylinder
  - hyperonyme : tobacco, baccy ; glose : leaves of the tobacco plant dried and prepared for smoking or ingestion

### 73. `45a82c42`

- mot français : « milieu » (nom)
- mot anglais : « centre »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : center, centre, midpoint
  - glose : a point equidistant from the ends of a line or the extremities of a figure
  - hyperonyme : point ; glose : the precise location of something; a spatially limited location; "she walked to a point where she could survey the whole street"

### 74. `c64f6e93`

- mot français : « support » (nom)
- mot anglais : « base »
- indication jointe à la traduction : (Sens figuré) (Vieilli) Aide, appui, soutien moral, protection.
- sens visé :
  - lemmes anglais : basis, base, foundation, fundament, groundwork, cornerstone
  - glose : the fundamental assumptions from which something is begun or developed or calculated or explained; "the whole argument rested on a basis of conjecture"
  - hyperonyme : assumption, supposition, supposal ; glose : a hypothesis that is taken for granted; "any society is built upon certain assumptions"

### 75. `315d1ee4`

- mot français : « tâche » (nom)
- mot anglais : « job »
- indication jointe à la traduction : Mission
- sens visé :
  - lemmes anglais : problem, job
  - glose : a state of difficulty that needs to be resolved; "she and her husband are having problems"; "it is always a job to contact him"; "urban problems such as traffic congestion and smog"
  - hyperonyme : difficulty ; glose : a condition or state of affairs almost beyond one's ability to deal with and requiring great effort to bear or overcome; "grappling with financial difficulties"

### 76. `0e742668`

- mot français : « axe » (nom)
- mot anglais : « axle »
- indication jointe à la traduction : Pièce de fer ou de bois qui passe par le centre d’un corps et qui sert à faire tourner ce corps sur lui-même
- sens visé :
  - lemmes anglais : axle
  - glose : a shaft on which a wheel rotates
  - hyperonyme : shaft ; glose : a long rod or pole (especially the handle of an implement or the body of a weapon like a spear or arrow)

### 77. `80fa2ebb`

- mot français : « générosité » (nom)
- mot anglais : « generosity »
- indication jointe à la traduction : Disposition à donner plus qu’on n’est tenu de donner et à recevoir moins qu’on pourrait réclamer
- sens visé :
  - lemmes anglais : generosity, generousness
  - glose : the trait of being willing to give your money or time
  - hyperonyme : kindness ; glose : the quality of being warmhearted and considerate and humane and sympathetic

### 78. `3e8bb3e6`

- mot français : « agitateur » (nom)
- mot anglais : « stirrer »
- indication jointe à la traduction : Laboratoire
- sens visé :
  - lemmes anglais : scaremonger, stirrer
  - glose : a person who spreads frightening rumors and stirs up trouble
  - hyperonyme : alarmist ; glose : a person who alarms others needlessly

### 79. `1e110af4`

- mot français : « récréation » (nom)
- mot anglais : « diversion »
- indication jointe à la traduction : Occupation, exercice qui fait diversion au travail et qui sert de délassement.
- sens visé :
  - lemmes anglais : diversion, recreation
  - glose : an activity that diverts or amuses or stimulates; "scuba diving is provided as a diversion for tourists"; "for recreation he wrote poetry and solved crossword puzzles"; "drug abuse is often regarded as a form of recreation"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 80. `44cc5bfa`

- mot français : « sorcellerie » (nom)
- mot anglais : « sorcery »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : sorcery, black magic, black art, necromancy
  - glose : the belief in magical spells that harness occult forces or evil spirits to produce unnatural effects in the world
  - hyperonyme : magic, thaumaturgy ; glose : any art that invokes supernatural powers

### 81. `b159411d`

- mot français : « python » (nom)
- mot anglais : « python »
- indication jointe à la traduction : Serpent
- sens visé :
  - lemmes anglais : python
  - glose : large Old World boas
  - hyperonyme : boa ; glose : any of several chiefly tropical constrictors with vestigial hind limbs

### 82. `27271b98`

- mot français : « curry » (nom)
- mot anglais : « curry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : curry
  - glose : (East Indian cookery) a pungent dish of vegetables or meats flavored with curry powder and usually eaten with rice
  - hyperonyme : dish ; glose : a particular item of prepared food; "she prepared a special dish for dinner"

### 83. `cdf1fe28`

- mot français : « transplant » (nom)
- mot anglais : « transplant »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : transplant, transplantation, organ transplant
  - glose : an operation moving an organ from one organism (the donor) to another (the recipient); "he had a kidney transplant"; "the long-term results of cardiac transplantation are now excellent"; "a child had a multiple organ transplant two months ago"
  - hyperonyme : operation, surgery, surgical operation, surgical procedure, surgical process ; glose : a medical procedure involving an incision with instruments; performed to repair damage or arrest disease in a living body; "they will schedule the operation as soon as an operating room is available"; "he died while undergoing surgery"

### 84. `95c2de1d`

- mot français : « contretemps » (nom)
- mot anglais : « contretemps »
- indication jointe à la traduction : Accident inopiné qui nuit au succès d’une affaire
- sens visé :
  - lemmes anglais : contretemps
  - glose : an awkward clash; "he tried to smooth over his contretemps with the policeman"
  - hyperonyme : brush, clash, encounter, skirmish ; glose : a minor short-term fight

### 85. `832f2ddf`

- mot français : « câble » (nom)
- mot anglais : « cable »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cable, cable length, cable's length
  - glose : a nautical unit of depth
  - hyperonyme : linear unit, linear measure ; glose : a unit of measurement of length

### 86. `eaf5da88`

- mot français : « enseignement » (nom)
- mot anglais : « teaching »
- indication jointe à la traduction : Action de transmettre des connaissances à un élève
- sens visé :
  - lemmes anglais : education, instruction, teaching, pedagogy, didactics, educational activity
  - glose : the activities of educating or instructing; activities that impart knowledge or skill; "he received no formal education"; "our instruction was carefully programmed"; "good classroom teaching is seldom rewarded"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 87. `4aec809a`

- mot français : « attribut » (nom)
- mot anglais : « complement »
- indication jointe à la traduction : Fonction grammaticale qui attribue une qualité ou une propriété au moyen d’un verbe
- sens visé :
  - lemmes anglais : complement
  - glose : one of a series of enzymes in the blood serum that are part of the immune response
  - hyperonyme : enzyme ; glose : any of several complex proteins that are produced by cells and act as catalysts in specific biochemical reactions

### 88. `772ad3ff`

- mot français : « valet » (nom)
- mot anglais : « jack »
- indication jointe à la traduction : Carte
- sens visé :
  - lemmes anglais : jack, knave
  - glose : one of four face cards in a deck bearing a picture of a young prince
  - hyperonyme : face card, picture card, court card ; glose : one of the twelve cards in a deck bearing a picture of a face

### 89. `d8492e1e`

- mot français : « babiole » (nom)
- mot anglais : « bauble »
- indication jointe à la traduction : (Par extension) Chose de peu d’importance ou de peu de valeur, bagatelle, pacotille | (Vieilli) Jouet d’enfants
- sens visé :
  - lemmes anglais : bauble
  - glose : a mock scepter carried by a court jester
  - hyperonyme : scepter, sceptre, verge, wand ; glose : a ceremonial or emblematic staff

### 90. `3b9c18fe`

- mot français : « creux » (nom)
- mot anglais : « pit »
- indication jointe à la traduction : Concavité, trou
- sens visé :
  - lemmes anglais : pit, cavity
  - glose : a sizeable hole (usually in the ground); "they dug a pit to bury the body"
  - hyperonyme : hole, hollow ; glose : a depression hollowed out of solid matter

### 91. `bbc054d5`

- mot français : « voyage » (nom)
- mot anglais : « trip »
- indication jointe à la traduction : Action de se déplacer par un chemin plus ou moins long
- sens visé :
  - lemmes anglais : trip
  - glose : a hallucinatory experience induced by drugs; "an acid trip"
  - hyperonyme : hallucination ; glose : illusory perception; a common symptom of severe mental disorder

### 92. `2a693f8a`

- mot français : « emprisonnement » (nom)
- mot anglais : « imprisonment »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : imprisonment, internment
  - glose : the act of confining someone in a prison (or as if in a prison)
  - hyperonyme : confinement ; glose : the act of restraining of a person's liberty by confining them

### 93. `413c8df6`

- mot français : « gazole » (nom)
- mot anglais : « diesel »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Diesel, Rudolf Diesel, Rudolf Christian Karl Diesel
  - glose : German engineer (born in France) who invented the diesel engine (1858-1913)
  - hyperonyme : (aucun)

### 94. `443e1889`

- mot français : « messie » (nom)
- mot anglais : « messiah »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Messiah
  - glose : the awaited king of the Jews; the promised and expected deliverer of the Jewish people
  - hyperonyme : (aucun)

### 95. `6a0fadf0`

- mot français : « calcédoine » (nom)
- mot anglais : « chalcedony »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : chalcedony, calcedony
  - glose : a milky or greyish translucent to transparent quartz
  - hyperonyme : quartz ; glose : a hard glossy mineral consisting of silicon dioxide in crystal form; present in most rocks (especially sandstone and granite); yellow sand is quartz with iron oxide impurities
  - hyperonyme : transparent gem ; glose : a gemstone having the property of transmitting light without serious diffusion

### 96. `3a8760c5`

- mot français : « composition » (nom)
- mot anglais : « composition »
- indication jointe à la traduction : (Linguistique) Juxtaposition de deux mots pour en former un nouveau | (Mathématiques) Opération sur les fonctions | Action de composer quelque chose | Action de composer un ouvrage de l’esprit | Action de mélanger certaines substances, et du résultat de cette action | Devoir que fait un écolier | Ensemble des modifications que s’impose un comédien pour interpréter un personnage | Ouvrage d’un écrivain ou d’un artiste | Préparation faite pour imiter certaines choses | Résultat de cette action de composer
- sens visé :
  - lemmes anglais : composition, composing
  - glose : the spatial property resulting from the arrangement of parts in relation to each other and to the whole; "harmonious composition is essential in a serious work of art"
  - hyperonyme : placement, arrangement ; glose : the spatial property of the way in which something is placed; "the arrangement of the furniture"; "the placement of the chairs"

### 97. `27fb811b`

- mot français : « mimétisme » (nom)
- mot anglais : « mimicry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : apery, mimicry
  - glose : the act of mimicking; imitative behavior
  - hyperonyme : impersonation, personation ; glose : imitating the mannerisms of another person

### 98. `590489a2`

- mot français : « manche » (nom)
- mot anglais : « set »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Set, Seth
  - glose : evil Egyptian god with the head of a beast that has high square ears and a long snout; brother and murderer of Osiris
  - hyperonyme : (aucun)

### 99. `2d21aaf3`

- mot français : « territoire » (nom)
- mot anglais : « turf »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : turf
  - glose : range of jurisdiction or influence; "a bureaucracy...chiefly concerned with turf...and protecting the retirement system"
  - hyperonyme : jurisdiction ; glose : in law; the territory within which power can be exercised

### 100. `e37df141`

- mot français : « sceau » (nom)
- mot anglais : « seal »
- indication jointe à la traduction : Cachet officiel gravé en creux | Empreinte de cire
- sens visé :
  - lemmes anglais : seal
  - glose : any of numerous marine mammals that come on shore to breed; chiefly of cold regions
  - hyperonyme : pinniped mammal, pinniped, pinnatiped ; glose : aquatic carnivorous mammal having a streamlined body specialized for swimming with limbs modified as flippers

### 101. `b8034f58`

- mot français : « méthode » (nom)
- mot anglais : « technique »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : proficiency, technique
  - glose : skillfulness in the command of fundamentals deriving from practice and familiarity; "practice greatly improves proficiency"
  - hyperonyme : skillfulness ; glose : the state of being cognitively skillful

### 102. `c763c9a0`

- mot français : « heures supplémentaires » (nom)
- mot anglais : « overtime »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : overtime, extra time
  - glose : playing time beyond regulation, to break a tie
  - hyperonyme : time period, period of time, period ; glose : an amount of time; "a time period of 30 years"; "hastened the period of time of his recovery"; "Picasso's blue period"

### 103. `7f3566d7`

- mot français : « disharmonie » (nom)
- mot anglais : « disharmony »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : disharmony, inharmoniousness
  - glose : a lack of harmony
  - hyperonyme : dissonance ; glose : disagreeable sounds

### 104. `dc2b4261`

- mot français : « tâche » (nom)
- mot anglais : « job »
- indication jointe à la traduction : Mission
- sens visé :
  - lemmes anglais : Job, Book of Job
  - glose : a book in the Old Testament containing Job's pleas to God about his afflictions and God's reply
  - hyperonyme : (aucun)

### 105. `181fff04`

- mot français : « crique » (nom)
- mot anglais : « inlet »
- indication jointe à la traduction : Petite baie, partie du rivage qui forme dans les terres un enfoncement où de petits bateaux peuvent se mettre à l’abri.
- sens visé :
  - lemmes anglais : intake, inlet
  - glose : an opening through which fluid is admitted to a tube or container
  - hyperonyme : opening ; glose : a vacant or unobstructed space that is man-made; "they left a small opening for the cat at the bottom of the door"

### 106. `83343aee`

- mot français : « bassine » (nom)
- mot anglais : « tub »
- indication jointe à la traduction : Ce que contient ce récipient. | Sorte de bassin en métal, large et profond
- sens visé :
  - lemmes anglais : tub, vat
  - glose : a large open vessel for holding or storing liquids
  - hyperonyme : vessel ; glose : an object used as a container (especially for liquids)

### 107. `cf83bad4`

- mot français : « pilier » (nom)
- mot anglais : « column »
- indication jointe à la traduction : (Architecture) (Maçonnerie) Ouvrage de maçonnerie en forme de grosse colonne ronde, carrée, etc.
- sens visé :
  - lemmes anglais : column, pillar
  - glose : (architecture) a tall vertical cylindrical structure standing upright and used to support a structure
  - hyperonyme : upright, vertical ; glose : a vertical structural member as a post or stake; "the ball sailed between the uprights"

### 108. `84816ea5`

- mot français : « dépression » (nom)
- mot anglais : « blue devils »
- indication jointe à la traduction : Affaiblissement de l’énergie physique ou morale
- sens visé :
  - lemmes anglais : blues, blue devils, megrims, vapors, vapours
  - glose : a state of depression; "he had a bad case of the blues"
  - hyperonyme : depression ; glose : a mental state characterized by a pessimistic sense of inadequacy and a despondent lack of activity

### 109. `5800a444`

- mot français : « capteur » (nom)
- mot anglais : « sensor »
- indication jointe à la traduction : Appareil destiné à capter | Capteur électronique | Télédétection spatiale
- sens visé :
  - lemmes anglais : detector, sensor, sensing element
  - glose : any device that receives a signal or stimulus (as heat or pressure or light or motion etc.) and responds to it in a distinctive manner
  - hyperonyme : device ; glose : an instrumentality invented for a particular purpose; "the device is small enough to wear on your wrist"; "a device intended to conserve water"

### 110. `9ad6f665`

- mot français : « pierre » (nom)
- mot anglais : « stone »
- indication jointe à la traduction : roche
- sens visé :
  - lemmes anglais : Stone, Oliver Stone
  - glose : United States filmmaker (born in 1946)
  - hyperonyme : (aucun)

### 111. `3686f2e3`

- mot français : « embarras » (nom)
- mot anglais : « embarrassment »
- indication jointe à la traduction : (Absolument) Manque d’argent, pénurie. | Ce qui embarrasse ou résultat de l’action d’embarrasser. | Gêne, malaise que cause la nécessité d’agir ou de parler, lorsqu’on ne sait que faire ni que dire.
- sens visé :
  - lemmes anglais : overplus, plethora, superfluity, embarrassment
  - glose : extreme excess; "an embarrassment of riches"
  - hyperonyme : excess, excessiveness, inordinateness ; glose : immoderation as a consequence of going beyond sufficient or permitted limits

### 112. `9ac70782`

- mot français : « inspection » (nom)
- mot anglais : « inspection »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : inspection, review
  - glose : a formal or official examination; "the platoon stood ready for review"; "we had to wait for the inspection before we could use the elevator"
  - hyperonyme : examination, scrutiny ; glose : the act of examining something closely (as for mistakes)

### 113. `374362a2`

- mot français : « Nord-Est » (nom)
- mot anglais : « Northeast »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : northeast, nor'-east, northeastward, NE
  - glose : the compass point midway between north and east; at 45 degrees
  - hyperonyme : compass point, point ; glose : any of 32 horizontal directions indicated on the card of a compass; "he checked the point on his compass"

### 114. `bc2182f6`

- mot français : « cuisinière » (nom)
- mot anglais : « cook »
- indication jointe à la traduction : Celle qui cuisine
- sens visé :
  - lemmes anglais : cook
  - glose : someone who cooks food
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills

### 115. `67fc3610`

- mot français : « expat » (nom)
- mot anglais : « expat »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : exile, expatriate, expat
  - glose : a person who is voluntarily absent from home or country; "American expatriates"
  - hyperonyme : absentee ; glose : one that is absent or not in residence

### 116. `06573412`

- mot français : « mécène » (nom)
- mot anglais : « patron »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : patron
  - glose : the proprietor of an inn
  - hyperonyme : owner, proprietor ; glose : (law) someone who owns (is legal possessor of) a business; "he is the owner of a chain of restaurants"

### 117. `0b9d758c`

- mot français : « chapeau melon » (nom)
- mot anglais : « bowler hat »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bowler hat, bowler, derby hat, derby, plug hat
  - glose : a felt hat that is round and hard with a narrow brim
  - hyperonyme : hat, chapeau, lid ; glose : headdress that protects the head from bad weather; has shaped crown and usually a brim

### 118. `16c83c10`

- mot français : « proportion » (nom)
- mot anglais : « proportion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : symmetry, proportion
  - glose : balance among the parts of something
  - hyperonyme : balance, equilibrium, equipoise, counterbalance ; glose : equality of distribution

### 119. `a2445118`

- mot français : « unité » (nom)
- mot anglais : « unit »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : unit, social unit
  - glose : an organization regarded as part of a larger social group; "the coach said the offensive unit did a good job"; "after the battle the soldier had trouble rejoining his unit"
  - hyperonyme : organization, organisation ; glose : a group of people who work together

### 120. `12c8a684`

- mot français : « épaule » (nom)
- mot anglais : « shoulder »
- indication jointe à la traduction : haut du bras | symbole de la solidité d’un caractère
- sens visé :
  - lemmes anglais : shoulder
  - glose : the part of a garment that covers or fits over the shoulder; "an ornamental gold braid on the shoulder of his uniform"
  - hyperonyme : cloth covering ; glose : a covering made of cloth

### 121. `5f43d9fb`

- mot français : « tentative » (nom)
- mot anglais : « try »
- indication jointe à la traduction : action par laquelle on tente
- sens visé :
  - lemmes anglais : attempt, effort, endeavor, endeavour, try
  - glose : earnest and conscientious activity intended to do or accomplish something; "made an effort to cover all the reading material"; "wished him luck in his endeavor"; "she gave it a good try"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 122. `064fa826`

- mot français : « collège » (nom)
- mot anglais : « middle school »
- indication jointe à la traduction : Établissement d’enseignement secondaire du premier cycle
- sens visé :
  - lemmes anglais : secondary school, lyceum, lycee, Gymnasium, middle school
  - glose : a school for students intermediate between elementary school and college; usually grades 9 to 12
  - hyperonyme : school ; glose : an educational institution; "the school was founded in 1900"

### 123. `33ed0db1`

- mot français : « céramique » (nom)
- mot anglais : « ceramic »
- indication jointe à la traduction : Matériau
- sens visé :
  - lemmes anglais : ceramic
  - glose : an artifact made of hard brittle material produced from nonmetallic minerals by firing at high temperatures
  - hyperonyme : instrumentality, instrumentation ; glose : an artifact (or system of artifacts) that is instrumental in accomplishing some end

