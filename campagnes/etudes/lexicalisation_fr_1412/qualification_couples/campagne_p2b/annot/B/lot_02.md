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

## Lot 2 sur 5

Éléments 124 à 246 de la feuille (123 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_02.json`, écrit dans le même dossier que ce lot (JSON : une liste d’objets, un par élément ; recopie les identifiants).

## Éléments (123)

### 124. `3fc6c527`

- mot français : « interdiction » (nom)
- mot anglais : « ban »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Bachelor of Arts in Nursing, BAN
  - glose : a bachelor's degree in nursing
  - hyperonyme : bachelor's degree, baccalaureate ; glose : an academic degree conferred on someone who has successfully completed undergraduate studies

### 125. `e8e69519`

- mot français : « taux » (nom)
- mot anglais : « rate »
- indication jointe à la traduction : loyer de l’argent | somme à laquelle une personne est taxée | taux d’intérêt déterminé par le marché
- sens visé :
  - lemmes anglais : pace, rate
  - glose : the relative speed of progress or change; "he lived at a fast pace"; "he works at a great rate"; "the pace of events accelerated"
  - hyperonyme : temporal property ; glose : a property relating to time

### 126. `0c07b7c1`

- mot français : « clé de voûte » (nom)
- mot anglais : « keystone »
- indication jointe à la traduction : Claveau situé au milieu d’une voûte | Point central d’une affaire
- sens visé :
  - lemmes anglais : keystone, key, headstone
  - glose : the central building block at the top of an arch or vault
  - hyperonyme : building block ; glose : a block of material used in construction work

### 127. `56daff7c`

- mot français : « coutume » (nom)
- mot anglais : « mores »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : mores
  - glose : (sociology) the conventions that embody the fundamental values of a group
  - hyperonyme : convention, normal, pattern, rule, formula ; glose : something regarded as a normative example; "the convention of not naming the main character"; "violence is the rule not the exception"; "his formula for impressing visitors"

### 128. `565ea6cd`

- mot français : « château » (nom)
- mot anglais : « castle »
- indication jointe à la traduction : Forteresse entourée de tours et de bastions
- sens visé :
  - lemmes anglais : castle, castling
  - glose : interchanging the positions of the king and a rook
  - hyperonyme : chess move ; glose : the act of moving a chess piece

### 129. `f6ec5d13`

- mot français : « carré » (nom)
- mot anglais : « square »
- indication jointe à la traduction : (Algèbre) Nombre résultant de la multiplication d’un nombre par lui-même | (Géométrie) Figure géométrique plane | (Mathématiques) (Par extension) Objet mathématique résultant de la multiplication d’un objet mathématique par lui-même.
- sens visé :
  - lemmes anglais : square
  - glose : any artifact having a shape similar to a plane geometric figure with four equal sides and four right angles; "a checkerboard has 64 squares"
  - hyperonyme : artifact, artefact ; glose : a man-made object taken as a whole

### 130. `bc2182f6`

- mot français : « cuisinière » (nom)
- mot anglais : « cook »
- indication jointe à la traduction : Celle qui cuisine
- sens visé :
  - lemmes anglais : cook
  - glose : someone who cooks food
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills

### 131. `d573dfae`

- mot français : « arête » (nom)
- mot anglais : « ridge »
- indication jointe à la traduction : Ligne formée par la réunion de deux surfaces inclinées l’une sur l’autre.
- sens visé :
  - lemmes anglais : ridge
  - glose : a long narrow natural elevation on the floor of the ocean
  - hyperonyme : geological formation, formation ; glose : (geology) the geological features of the earth

### 132. `d00ba344`

- mot français : « accouchement » (nom)
- mot anglais : « labour »
- indication jointe à la traduction : (Reproduction) Action d’accoucher
- sens visé :
  - lemmes anglais : British Labour Party, Labour Party, Labour, Labor
  - glose : a political party formed in Great Britain in 1900; characterized by the promotion of labor's interests and formerly the socialization of key industries
  - hyperonyme : labor party, labour party ; glose : a left-of-center political party formed to represent the interest of ordinary working people

### 133. `30c6ec92`

- mot français : « bide » (nom)
- mot anglais : « belly »
- indication jointe à la traduction : Gros ventre : voyez bedaine
- sens visé :
  - lemmes anglais : belly
  - glose : the underpart of the body of certain vertebrates such as snakes or fish
  - hyperonyme : underpart ; glose : a part lying on the lower side or underneath an animal's body; "the warbler has a white throat and underparts"; "a woodland mouse with white underparts"

### 134. `790eb448`

- mot français : « papillon » (nom)
- mot anglais : « butterfly valve »
- indication jointe à la traduction : Volet orientable servant de vanne / valve
- sens visé :
  - lemmes anglais : butterfly valve
  - glose : a valve in a carburetor that consists of a disc that turns and acts as a throttle
  - hyperonyme : valve ; glose : control consisting of a mechanical device for controlling the flow of a fluid

### 135. `5ed78133`

- mot français : « ascétisme » (nom)
- mot anglais : « asceticism »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : asceticism, ascesis
  - glose : rigorous self-denial and active self-restraint
  - hyperonyme : self-denial, self-discipline, self-control ; glose : the act of denying yourself; controlling your impulses

### 136. `f1ca76e2`

- mot français : « rachat » (nom)
- mot anglais : « redemption »
- indication jointe à la traduction : Rédemption
- sens visé :
  - lemmes anglais : redemption, repurchase, buyback
  - glose : the act of purchasing back something previously sold
  - hyperonyme : purchase ; glose : the acquisition of something for payment; "they closed the purchase with a handshake"

### 137. `3e8bb3e6`

- mot français : « agitateur » (nom)
- mot anglais : « stirrer »
- indication jointe à la traduction : Laboratoire
- sens visé :
  - lemmes anglais : scaremonger, stirrer
  - glose : a person who spreads frightening rumors and stirs up trouble
  - hyperonyme : alarmist ; glose : a person who alarms others needlessly

### 138. `6dbd8253`

- mot français : « intérêt » (nom)
- mot anglais : « stake »
- indication jointe à la traduction : Participation
- sens visé :
  - lemmes anglais : stake
  - glose : instrument of execution consisting of a vertical post that a victim is tied to for burning
  - hyperonyme : instrument of execution ; glose : an instrument designed and used to take the life of a condemned person

### 139. `16b44cd3`

- mot français : « gérance » (nom)
- mot anglais : « management »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : management, direction
  - glose : the act of managing something; "he was given overall management of the program"; "is the direction of the economy a function of government?"
  - hyperonyme : social control ; glose : control exerted (actively or passively) by group action

### 140. `ed2ac11b`

- mot français : « bécasseau maubèche » (nom)
- mot anglais : « knot »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : knot
  - glose : a hard cross-grained round piece of wood in a board where a branch emerged; "the saw buckled when it hit a knot"
  - hyperonyme : wood ; glose : the hard fibrous lignified substance under the bark of trees

### 141. `a69a90dd`

- mot français : « atmosphère » (nom)
- mot anglais : « air »
- indication jointe à la traduction : Ambiance
- sens visé :
  - lemmes anglais : air, airwave
  - glose : medium for radio and television broadcasting; "the program was on the air from 9 til midnight"; "the president used the airwaves to take his message to the people"
  - hyperonyme : medium ; glose : an intervening substance through which signals can travel as a means for communication

### 142. `31d839b0`

- mot français : « charge » (nom)
- mot anglais : « charge »
- indication jointe à la traduction : ce dont on est chargé : magistrature, poste | héraldique | lourde attaque contre un ennemi
- sens visé :
  - lemmes anglais : accusation, charge
  - glose : an assertion that someone is guilty of a fault or offence; "the newspaper published charges that Jones was guilty of drunken driving"
  - hyperonyme : assertion, averment, asseveration ; glose : a declaration that is made emphatically (as if no supporting evidence were necessary)

### 143. `0daf9afe`

- mot français : « dentition » (nom)
- mot anglais : « teething »
- indication jointe à la traduction : formation des dents
- sens visé :
  - lemmes anglais : teething, dentition, odontiasis
  - glose : the eruption through the gums of baby teeth
  - hyperonyme : growth, growing, maturation, development, ontogeny, ontogenesis ; glose : (biology) the process of an individual organism growing organically; a purely biological unfolding of events involved in an organism changing gradually from a simple to a more complex level; "he proposed an indicator of osseous development in children"

### 144. `c790873d`

- mot français : « cime » (nom)
- mot anglais : « summit »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : acme, height, elevation, peak, pinnacle, summit, superlative, meridian, tiptop, top
  - glose : the highest level or degree attainable; the highest stage of development; "his landscapes were deemed the acme of beauty"; "the artist's gifts are at their acme"; "at the height of her career"; "the peak of perfection"; "summer was at its peak"; "...catapulted Einstein to the pinnacle of fame"; "the summit of his ambition"; "so many highest superlatives achieved by man"; "at the top of his profession"
  - hyperonyme : degree, level, stage, point ; glose : a specific identifiable position in a continuum or series or especially in a process; "a remarkable degree of frankness"; "at what stage are the social sciences?"

### 145. `386bd51a`

- mot français : « étrille » (nom)
- mot anglais : « currycomb »
- indication jointe à la traduction : brosse
- sens visé :
  - lemmes anglais : currycomb
  - glose : a square comb with rows of small teeth; used to curry horses
  - hyperonyme : comb ; glose : a flat device with narrow pointed teeth on one edge; disentangles or arranges hair

### 146. `8ac59eba`

- mot français : « avril » (nom)
- mot anglais : « April »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : April, Apr
  - glose : the month following March and preceding May
  - hyperonyme : Gregorian calendar month ; glose : a month in the Gregorian calendar

### 147. `4f6142d4`

- mot français : « geste » (nom)
- mot anglais : « deed »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : deed, deed of conveyance, title
  - glose : a legal document signed and sealed and delivered to effect a transfer of property and to show the legal right to possess it; "he signed the deed"; "he kept the title to his car in the glove compartment"
  - hyperonyme : legal document, legal instrument, official document, instrument ; glose : (law) a document that states some contractual relationship or grants some right

### 148. `8f87b0a2`

- mot français : « infection » (nom)
- mot anglais : « infection »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : contagion, infection
  - glose : the communication of an attitude or emotional state among a number of people; "a contagion of mirth"; "the infection of his enthusiasm for poetry"
  - hyperonyme : communication ; glose : something that is communicated by or to or between people or groups

### 149. `3d9697bd`

- mot français : « page » (nom)
- mot anglais : « page »
- indication jointe à la traduction : (Informatique) Page de mémoire dans la mémoire paginée. | (Par analogie) (Par ellipse) Page web, élément contenu dans un site internet. | (Par métonymie) (Imprimerie) Impression contenue dans la page même. | (Sens figuré) Moment, haut fait. | Contenu de la page considéré sous le rapport littéraire. | Face d’une feuille de papier, de parchemin, de vélin, servant à l’écriture ou à l’impression. | Écriture.
- sens visé :
  - lemmes anglais : Page, Thomas Nelson Page
  - glose : United States diplomat and writer about the Old South (1853-1922)
  - hyperonyme : (aucun)

### 150. `598eb7ad`

- mot français : « colle » (nom)
- mot anglais : « paste »
- indication jointe à la traduction : Matière adhérente qui permet de faire tenir l’un contre l’autre deux objets.
- sens visé :
  - lemmes anglais : paste, library paste
  - glose : an adhesive made from water and flour or starch; used on paper and paperboard
  - hyperonyme : adhesive material, adhesive agent, adhesive ; glose : a substance that unites or bonds surfaces together

### 151. `867608a7`

- mot français : « axe » (nom)
- mot anglais : « axis »
- indication jointe à la traduction : Pièce de fer ou de bois qui passe par le centre d’un corps et qui sert à faire tourner ce corps sur lui-même
- sens visé :
  - lemmes anglais : axis
  - glose : a straight line through a body or figure that satisfies certain conditions
  - hyperonyme : line ; glose : a spatial location defined by a real or imaginary unidimensional extent

### 152. `64b031ae`

- mot français : « répertoire » (nom)
- mot anglais : « directory »
- indication jointe à la traduction : (Informatique) Liste des identificateurs
- sens visé :
  - lemmes anglais : directory
  - glose : an alphabetical list of names and addresses
  - hyperonyme : reference book, reference, reference work, book of facts ; glose : a book to which you can refer for authoritative facts; "he contributed articles to the basic reference work on that topic"

### 153. `a3f35673`

- mot français : « fouet » (nom)
- mot anglais : « whisk »
- indication jointe à la traduction : Ustensile de cuisine
- sens visé :
  - lemmes anglais : whisk, whisk broom
  - glose : a small short-handled broom used to brush clothes
  - hyperonyme : broom ; glose : a cleaning implement for sweeping; bundle of straws or twigs attached to a long handle

### 154. `48ecfffc`

- mot français : « rang » (nom)
- mot anglais : « ranking »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : ranking
  - glose : position on a scale in relation to others in a sport
  - hyperonyme : standing ; glose : social or financial or professional status or reputation; "of equal standing"; "a member in good standing"

### 155. `3673be53`

- mot français : « consommation » (nom)
- mot anglais : « drink »
- indication jointe à la traduction : Ce que l’on a bu
- sens visé :
  - lemmes anglais : drink, drinking, boozing, drunkenness, crapulence
  - glose : the act of drinking alcoholic beverages to excess; "drink was his downfall"
  - hyperonyme : intemperance, intemperateness ; glose : consumption of alcoholic drinks

### 156. `cce86fd7`

- mot français : « grâce » (nom)
- mot anglais : « grace »
- indication jointe à la traduction : Aide que Dieu donne aux hommes pour leur salut | Ce qui plait dans les attitudes | Prière que l’on fait après le repas
- sens visé :
  - lemmes anglais : Grace
  - glose : (Greek mythology) one of three sisters who were the givers of beauty and charm; a favorite subject for sculptors
  - hyperonyme : Greek deity ; glose : a deity worshipped by the ancient Greeks

### 157. `75203f93`

- mot français : « grincheux » (nom)
- mot anglais : « grouch »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : grouch, grump, crank, churl, crosspatch
  - glose : a bad-tempered person
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 158. `4839bd49`

- mot français : « combinaison » (nom)
- mot anglais : « overall »
- indication jointe à la traduction : Vêtement d’une seule pièce habillant le corps
- sens visé :
  - lemmes anglais : overall, boilersuit, boilers suit
  - glose : a loose protective coverall or smock worn over ordinary clothing for dirty work
  - hyperonyme : coverall ; glose : a loose-fitting protective garment that is worn over other clothing

### 159. `4f0c7983`

- mot français : « conspirateur » (nom)
- mot anglais : « conspirator »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : conspirator, coconspirator, plotter, machinator
  - glose : a member of a conspiracy
  - hyperonyme : criminal, felon, crook, outlaw, malefactor ; glose : someone who has committed a crime or has been legally convicted of a crime

### 160. `67e32724`

- mot français : « intromission » (nom)
- mot anglais : « intromission »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : insertion, introduction, intromission
  - glose : the act of putting one thing into another
  - hyperonyme : movement ; glose : the act of changing the location of something; "the movement of cargo onto the vessel"

### 161. `da35d0b3`

- mot français : « tonalité » (nom)
- mot anglais : « tone »
- indication jointe à la traduction : Caractère d’un ton
- sens visé :
  - lemmes anglais : tone, whole tone, step, whole step
  - glose : a musical interval of two semitones
  - hyperonyme : interval, musical interval ; glose : the difference in pitch between two notes

### 162. `04c04e47`

- mot français : « ladino » (nom)
- mot anglais : « Ladino »
- indication jointe à la traduction : Langue
- sens visé :
  - lemmes anglais : mestizo, ladino
  - glose : a person of mixed racial ancestry (especially mixed European and Native American ancestry)
  - hyperonyme : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 163. `f2797b07`

- mot français : « Angle » (nom)
- mot anglais : « Angle »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : slant, angle
  - glose : a biased way of looking at or presenting something
  - hyperonyme : point of view, viewpoint, stand, standpoint ; glose : a mental position from which things are viewed; "we should consider this problem from the viewpoint of the Russians"; "teaching history gave him a special point of view toward current events"

### 164. `9806c3d5`

- mot français : « plongée » (nom)
- mot anglais : « plunge »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dip, plunge
  - glose : a brief swim in water
  - hyperonyme : swimming, swim ; glose : the act of swimming; "it was the swimming they enjoyed most": "they took a short swim in the pool"

### 165. `14bb0485`

- mot français : « objurgation » (nom)
- mot anglais : « objurgation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : chiding, scolding, objurgation, tongue-lashing
  - glose : rebuking a person harshly
  - hyperonyme : rebuke, reproof, reproval, reprehension, reprimand ; glose : an act or expression of criticism and censure; "he had to take the rebuke with a smile on his face"

### 166. `7e59a3ee`

- mot français : « solive » (nom)
- mot anglais : « beam »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : beam, beam of light, light beam, ray, ray of light, shaft, shaft of light, irradiation
  - glose : a column of light (as from a beacon)
  - hyperonyme : light, visible light, visible radiation ; glose : (physics) electromagnetic radiation that can produce a visual sensation; "the light was filtered through a soft glass window"

### 167. `7aea5b73`

- mot français : « semestre » (nom)
- mot anglais : « term »
- indication jointe à la traduction : (Université) Partie de l’année universitaire
- sens visé :
  - lemmes anglais : term
  - glose : a limited period of time; "a prison term"; "he left school before the end of term"
  - hyperonyme : time period, period of time, period ; glose : an amount of time; "a time period of 30 years"; "hastened the period of time of his recovery"; "Picasso's blue period"

### 168. `4f0f89ec`

- mot français : « mise en page » (nom)
- mot anglais : « layout »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : layout
  - glose : a plan or design of something that is laid out
  - hyperonyme : design, plan ; glose : an arrangement scheme; "the awkward design of the keyboard made operation difficult"; "it was an excellent design for living"; "a plan for seating guests"

### 169. `173e6515`

- mot français : « squash » (nom)
- mot anglais : « squash »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : squash, squash racquets, squash rackets
  - glose : a game played in an enclosed court by two or four players who strike the ball with long-handled rackets
  - hyperonyme : court game ; glose : an athletic game played on a court

### 170. `3ae60b9a`

- mot français : « femme au foyer » (nom)
- mot anglais : « housewife »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : housewife, homemaker, lady of the house, woman of the house
  - glose : a wife who manages a household while her husband earns the family income
  - hyperonyme : wife, married woman ; glose : a married woman; a man's partner in marriage

### 171. `f3f53eb3`

- mot français : « ratiocination » (nom)
- mot anglais : « ratiocination »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : conclusion, ratiocination
  - glose : the proposition arrived at by logical reasoning (such as the proposition that must follow from the major and minor premises of a syllogism)
  - hyperonyme : proposition ; glose : (logic) a statement that affirms or denies something and is either true or false

### 172. `812ce9fb`

- mot français : « navet » (nom)
- mot anglais : « turkey »
- indication jointe à la traduction : Mauvais film.
- sens visé :
  - lemmes anglais : joker, turkey
  - glose : a person who does something thoughtless or annoying; "some joker is blocking the driveway"
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 173. `76fa78ea`

- mot français : « tare » (nom)
- mot anglais : « flaw »
- indication jointe à la traduction : Vice, défaut ou imperfection qui diminue la valeur d’un objet.
- sens visé :
  - lemmes anglais : flaw
  - glose : defect or weakness in a person's character; "he had his flaws, but he was great nonetheless"
  - hyperonyme : failing, weakness ; glose : a flaw or weak point; "he was quick to point out his wife's failings"

### 174. `32f0b33f`

- mot français : « fuite » (nom)
- mot anglais : « run »
- indication jointe à la traduction : Action de fuir
- sens visé :
  - lemmes anglais : run, tally
  - glose : a score in baseball made by a runner touching all four bases safely; "the Yankees scored 3 runs in the bottom of the 9th"; "their first tally came in the 3rd inning"
  - hyperonyme : score ; glose : the act of scoring in a game or sport; "the winning score came with less than a minute left to play"

### 175. `db7dcb0b`

- mot français : « juxtaposition » (nom)
- mot anglais : « juxtaposition »
- indication jointe à la traduction : 1 et 2
- sens visé :
  - lemmes anglais : juxtaposition
  - glose : a side-by-side position
  - hyperonyme : position, place ; glose : the particular portion of space occupied by something; "he put the lamp back in its place"

### 176. `07c251fe`

- mot français : « calotte » (nom)
- mot anglais : « cap »
- indication jointe à la traduction : chose qui a quelque rapport de forme ou de destination avec une calotte.
- sens visé :
  - lemmes anglais : cap, pileus
  - glose : a fruiting structure resembling an umbrella or a cone that forms the top of a stalked fleshy fungus such as a mushroom
  - hyperonyme : plant part, plant structure ; glose : any part of a plant or fungus

### 177. `642bf403`

- mot français : « continuation » (nom)
- mot anglais : « continuation »
- indication jointe à la traduction : Action de continuer | Le fait d’être continué, de se continuer | résultat de cette action | suite d’instructions qui reste à executer
- sens visé :
  - lemmes anglais : continuance, continuation
  - glose : the act of continuing an activity without interruption
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 178. `0c309e9d`

- mot français : « osselet » (nom)
- mot anglais : « bonelet »
- indication jointe à la traduction : anatomie
- sens visé :
  - lemmes anglais : ossicle, bonelet, ossiculum
  - glose : a small bone; especially one in the middle ear
  - hyperonyme : bone, os ; glose : rigid connective tissue that makes up the skeleton of vertebrates

### 179. `403b1736`

- mot français : « gris » (nom)
- mot anglais : « grey »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Grey, Charles Grey, Second Earl Grey
  - glose : Englishman who as Prime Minister implemented social reforms including the abolition of slavery throughout the British Empire (1764-1845)
  - hyperonyme : (aucun)

### 180. `2fb5d1a2`

- mot français : « chimie » (nom)
- mot anglais : « chemistry »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : chemistry, chemical science
  - glose : the science of matter; the branch of the natural sciences dealing with the composition of substances and their properties and reactions
  - hyperonyme : natural science ; glose : the sciences involved in the study of the physical world and its phenomena

### 181. `8e4dc509`

- mot français : « marche » (nom)
- mot anglais : « march »
- indication jointe à la traduction : Ensemble de pas | Manifestation | Musique
- sens visé :
  - lemmes anglais : March, Mar
  - glose : the month following February and preceding April
  - hyperonyme : Gregorian calendar month ; glose : a month in the Gregorian calendar

### 182. `06573412`

- mot français : « mécène » (nom)
- mot anglais : « patron »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : patron
  - glose : the proprietor of an inn
  - hyperonyme : owner, proprietor ; glose : (law) someone who owns (is legal possessor of) a business; "he is the owner of a chain of restaurants"

### 183. `594db8c6`

- mot français : « gros bonnet » (nom)
- mot anglais : « big cheese »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : big shot, big gun, big wheel, big cheese, big deal, big enchilada, big fish, head honcho
  - glose : an important influential person; "he thinks he's a big shot"; "she's a big deal in local politics"; "the Qaeda commander is a very big fish"
  - hyperonyme : important person, influential person, personage ; glose : a person whose actions and opinions strongly influence the course of events

### 184. `5fe03ff1`

- mot français : « bois » (nom)
- mot anglais : « timber »
- indication jointe à la traduction : Substance dure et fibreuse des arbres
- sens visé :
  - lemmes anglais : forest, woodland, timberland, timber
  - glose : land that is covered with trees and shrubs
  - hyperonyme : biome ; glose : a major biotic community characterized by the dominant forms of plant life and the prevailing climate
  - hyperonyme : land, dry land, earth, ground, solid ground, terra firma ; glose : the solid part of the earth's surface; "the plane turned away from the sea and moved back over land"; "the earth shook for several minutes"; "he dropped the logs on the ground"

### 185. `dd912e4b`

- mot français : « solidité » (nom)
- mot anglais : « solidity »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : solidity, solidness
  - glose : the quality of being solid and reliable financially or factually or morally; "the solidity of the evidence worked in his favor"; "the solidness of her faith gave her enduring hope"
  - hyperonyme : dependability, dependableness, reliability, reliableness ; glose : the quality of being dependable or reliable

### 186. `dd2c59a9`

- mot français : « pêche » (nom)
- mot anglais : « Fish »
- indication jointe à la traduction : Jeu de cartes
- sens visé :
  - lemmes anglais : fish
  - glose : the flesh of fish used as food; "in Japan most fish is eaten raw"; "after the scare about foot-and-mouth disease a lot of people started eating fish instead of meat"; "they have a chef who specializes in fish"
  - hyperonyme : food, solid food ; glose : any solid substance (as opposed to liquid) that is used as a source of nourishment; "food and drink"

### 187. `bbb931b4`

- mot français : « friche » (nom)
- mot anglais : « vacant lot »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : vacant lot, building site
  - glose : a lot on which there are no permanent buildings
  - hyperonyme : lot ; glose : a parcel of land having fixed boundaries; "he bought a lot on the lake"

### 188. `b842696f`

- mot français : « cercueil » (nom)
- mot anglais : « casket »
- indication jointe à la traduction : Caisse destinée à un défunt
- sens visé :
  - lemmes anglais : casket, jewel casket
  - glose : small and often ornate box for holding jewels or other valuables
  - hyperonyme : box ; glose : a (usually rectangular) container; may have a lid; "he rummaged through a box of spare parts"

### 189. `5c5ae2f5`

- mot français : « lance » (nom)
- mot anglais : « spear »
- indication jointe à la traduction : Arme à long bois, terminée par un fer pointu et qui était fort grosse vers la poignée
- sens visé :
  - lemmes anglais : spear, lance, shaft
  - glose : a long pointed rod used as a tool or weapon
  - hyperonyme : weapon, arm, weapon system ; glose : any instrument or instrumentality used in fighting or hunting; "he was licensed to carry a weapon"

### 190. `0e962598`

- mot français : « salle » (nom)
- mot anglais : « hall »
- indication jointe à la traduction : Pièce, ou partie d’une pièce, d’une habitation ou d’un bâtiment public réservée à un usage particulier
- sens visé :
  - lemmes anglais : Hall, Radclyffe Hall, Marguerite Radclyffe Hall
  - glose : English writer whose novel about a lesbian relationship was banned in Britain for many years (1883-1943)
  - hyperonyme : (aucun)

### 191. `0f15c3b7`

- mot français : « intimidation » (nom)
- mot anglais : « intimidation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : intimidation
  - glose : the feeling of discouragement in the face of someone's superior fame or wealth or status etc.
  - hyperonyme : discouragement, disheartenment, dismay ; glose : the feeling of despair in the face of obstacles

### 192. `f1bdb14f`

- mot français : « révélation » (nom)
- mot anglais : « revelation »
- indication jointe à la traduction : Action de révéler. | Chose révélée par Dieu. | Communications supposées des païens avec leurs dieux. | Enseignement direct ou inspiration par lesquels Dieu a fait connaître ses mystères, sa volonté, sa venue, etc. | Fait inattendu que l’on apprend soudain, ou qui, une fois connu en explique un grand nombre d’autres. | Informations, orales ou écrites, qui expliquent des événements obscurs, ou font connaître des faits nouveaux. | Manifestation directe de la pensée et de la volonté divines. | Manifestation soudaine des qualités, d'un talent qu’on ignorait, chez quelqu'un.
- sens visé :
  - lemmes anglais : disclosure, revelation, revealing
  - glose : the speech act of making something evident
  - hyperonyme : speech act ; glose : the use of language to perform some act

### 193. `e2a1b9db`

- mot français : « cuvelage » (nom)
- mot anglais : « casing »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : casing
  - glose : the outermost covering of a pneumatic tire
  - hyperonyme : covering ; glose : an artifact that covers something else (usually to protect or shelter or conceal it)

### 194. `045ae037`

- mot français : « défaut » (nom)
- mot anglais : « fault »
- indication jointe à la traduction : (En particulier) Ce qui n’est pas conforme aux règles de l’art | Imperfection morale
- sens visé :
  - lemmes anglais : defect, fault, flaw
  - glose : an imperfection in an object or machine; "a flaw caused the crystal to shatter"; "if there are any defects you should send it back to the manufacturer"
  - hyperonyme : imperfection, imperfectness ; glose : the state or an instance of being imperfect

### 195. `6905dc69`

- mot français : « verge » (nom)
- mot anglais : « birch rod »
- indication jointe à la traduction : brins liés ensemble avec lesquels on fouette ou fustige
- sens visé :
  - lemmes anglais : birch, birch rod
  - glose : a switch consisting of a twig or a bundle of twigs from a birch tree; used to hit people as punishment; "my father never spared the birch"
  - hyperonyme : switch ; glose : a flexible implement used as an instrument of punishment

### 196. `89b76d17`

- mot français : « dixieland » (nom)
- mot anglais : « dixieland »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Confederacy, Confederate States, Confederate States of America, South, Dixie, Dixieland
  - glose : the southern states that seceded from the United States in 1861
  - hyperonyme : (aucun)

### 197. `5c0405ce`

- mot français : « équivalent » (nom)
- mot anglais : « equivalent »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : equivalent
  - glose : a person or thing equal to another in value or measure or force or effect or significance etc; "send two dollars or the equivalent in stamps"
  - hyperonyme : cognition, knowledge, noesis ; glose : the psychological result of perception and learning and reasoning

### 198. `ddb6e587`

- mot français : « dominion » (nom)
- mot anglais : « dominion »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Dominion
  - glose : one of the self-governing nations in the British Commonwealth
  - hyperonyme : state, nation, country, land, commonwealth, res publica, body politic ; glose : a politically organized body of people under a single government; "the state has elected a new president"; "African nations"; "students who had come to the nation's capitol"; "the country's largest manufacturer"; "an industrialized land"

### 199. `1b718779`

- mot français : « dédicace » (nom)
- mot anglais : « dedication »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : commitment, dedication
  - glose : a message that makes a pledge
  - hyperonyme : message, content, subject matter, substance ; glose : what a communication that is about something is about

### 200. `3985dc61`

- mot français : « armature » (nom)
- mot anglais : « framework »
- indication jointe à la traduction : Composants qui maintiennent un ouvrage
- sens visé :
  - lemmes anglais : model, theoretical account, framework
  - glose : a hypothetical description of a complex entity or process; "the computer program was based on a model of the circulatory and respiratory systems"
  - hyperonyme : hypothesis, possibility, theory ; glose : a tentative insight into the natural world; a concept that is not yet verified but that if true would explain certain facts or phenomena; "a scientific hypothesis that survives experimental testing becomes a scientific theory"; "he proposed a fresh theory of alkalis that later was accepted in chemical practices"

### 201. `c763c9a0`

- mot français : « heures supplémentaires » (nom)
- mot anglais : « overtime »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : overtime, extra time
  - glose : playing time beyond regulation, to break a tie
  - hyperonyme : time period, period of time, period ; glose : an amount of time; "a time period of 30 years"; "hastened the period of time of his recovery"; "Picasso's blue period"

### 202. `b524cc87`

- mot français : « envoi » (nom)
- mot anglais : « package »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : package, bundle, packet, parcel
  - glose : a collection of things wrapped or boxed together
  - hyperonyme : collection, aggregation, accumulation, assemblage ; glose : several things grouped together or considered as a whole

### 203. `10c98985`

- mot français : « frère » (nom)
- mot anglais : « brother »
- indication jointe à la traduction : Fils proche | Terme religieux marquant l’appartenance à un ordre
- sens visé :
  - lemmes anglais : Brother
  - glose : (Roman Catholic Church) a title given to a monk and used as form of address; "a Benedictine Brother"
  - hyperonyme : monk, monastic ; glose : a male religious living in a cloister and devoting himself to contemplation and prayer and work

### 204. `d9c68ad7`

- mot français : « nuitée » (nom)
- mot anglais : « night »
- indication jointe à la traduction : Espace d’une nuit, notamment pour le sommeil.
- sens visé :
  - lemmes anglais : Nox, Night
  - glose : Roman goddess of night; daughter of Erebus; counterpart of Greek Nyx
  - hyperonyme : (aucun)

### 205. `7a22b807`

- mot français : « jusquiame » (nom)
- mot anglais : « henbane »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : henbane, black henbane, stinking nightshade, Hyoscyamus niger
  - glose : poisonous fetid Old World herb having sticky hairy leaves and yellow-brown flowers; yields hyoscyamine and scopolamine
  - hyperonyme : herb, herbaceous plant ; glose : a plant lacking a permanent woody stem; many are flowering garden plants or potherbs; some having medicinal properties; some are pests

### 206. `12f134f3`

- mot français : « lutte » (nom)
- mot anglais : « struggle »
- indication jointe à la traduction : (Sens figuré) Guerre ; dispute ; controverse ; conflit.
- sens visé :
  - lemmes anglais : conflict, struggle, battle
  - glose : an open clash between two opposing groups (or individuals); "the harder the conflict the more glorious the triumph"--Thomas Paine; "police tried to control the battle between the pro- and anti-abortion mobs"
  - hyperonyme : group action ; glose : action taken by a group of people

### 207. `bdbc75c7`

- mot français : « réverbère » (nom)
- mot anglais : « streetlight »
- indication jointe à la traduction : Lanterne contenant une lampe munie d’un ou de plusieurs réflecteurs
- sens visé :
  - lemmes anglais : streetlight, street lamp
  - glose : a lamp supported on a lamppost; for illuminating a street
  - hyperonyme : lamp ; glose : an artificial source of visible illumination

### 208. `30e63791`

- mot français : « gros bonnet » (nom)
- mot anglais : « big deal »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : big shot, big gun, big wheel, big cheese, big deal, big enchilada, big fish, head honcho
  - glose : an important influential person; "he thinks he's a big shot"; "she's a big deal in local politics"; "the Qaeda commander is a very big fish"
  - hyperonyme : important person, influential person, personage ; glose : a person whose actions and opinions strongly influence the course of events

### 209. `17395d41`

- mot français : « Géant » (nom)
- mot anglais : « Giant »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : giant, goliath, behemoth, monster, colossus
  - glose : someone or something that is abnormally large and powerful
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 210. `439ee54a`

- mot français : « praxis » (nom)
- mot anglais : « praxis »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : practice, praxis
  - glose : translating an idea into action; "a hard theory to put into practice"; "differences between theory and praxis of communism"
  - hyperonyme : implementation, effectuation ; glose : the act of implementing (providing a practical means for accomplishing something); carrying into effect

### 211. `1fb3117e`

- mot français : « sol » (nom)
- mot anglais : « G »
- indication jointe à la traduction : Note de musique
- sens visé :
  - lemmes anglais : gram, gramme, gm, g
  - glose : a metric unit of weight equal to one thousandth of a kilogram
  - hyperonyme : metric weight unit, weight unit ; glose : a decimal unit of weight based on the gram

### 212. `92885e35`

- mot français : « junior » (nom)
- mot anglais : « junior »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Junior, Jr, Jnr
  - glose : a son who has the same first name as his father
  - hyperonyme : son, boy ; glose : a male human offspring; "their son became a famous judge"; "his boy is taller than he is"

### 213. `b7a0ad5e`

- mot français : « pouls » (nom)
- mot anglais : « pulse »
- indication jointe à la traduction : Battement des artères...
- sens visé :
  - lemmes anglais : pulse, pulsation, heartbeat, beat
  - glose : the rhythmic contraction and expansion of the arteries with each beat of the heart; "he could feel the beat of her heart"
  - hyperonyme : periodic event, recurrent event ; glose : an event that recurs at intervals

### 214. `f75027cd`

- mot français : « antécédent » (nom)
- mot anglais : « antecedent »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : antecedent, forerunner
  - glose : anything that precedes something similar in time; "phrenology was an antecedent of modern neuroscience"
  - hyperonyme : temporal relation ; glose : a relation involving time

### 215. `3d7b6bde`

- mot français : « radiofréquence » (nom)
- mot anglais : « radio frequency »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : radio frequency
  - glose : an electromagnetic wave frequency between audio and infrared
  - hyperonyme : frequency, frequence, oftenness ; glose : the number of occurrences within a given time period; "the frequency of modulation was 40 cycles per second"; "the frequency of his seizures increased as he grew older"

### 216. `d98c3381`

- mot français : « notation » (nom)
- mot anglais : « credit rating »
- indication jointe à la traduction : Notation qualitative d'une société ou d’un titre émis par une société.
- sens visé :
  - lemmes anglais : credit rating, credit
  - glose : an estimate, based on previous dealings, of a person's or an organization's ability to fulfill their financial commitments
  - hyperonyme : estimate, estimation, approximation, idea ; glose : an approximate calculation of quantity or degree or worth; "an estimate of what it would cost"; "a rough idea how long it would take"

### 217. `67dc2ceb`

- mot français : « balançoire à bascule » (nom)
- mot anglais : « seesaw »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : seesaw, teeter, teeter-totter, teetertotter, teeterboard, tilting board, dandle board
  - glose : a plaything consisting of a board balanced on a fulcrum; the board is ridden up and down by children at either end
  - hyperonyme : plaything, toy ; glose : an artifact designed to be played with

### 218. `a711b7b2`

- mot français : « barre » (nom)
- mot anglais : « wheel »
- indication jointe à la traduction : Commande du gouvernail d’un navire
- sens visé :
  - lemmes anglais : wheel
  - glose : a simple machine consisting of a circular frame with spokes (or a solid disc) that can rotate on a shaft or axle (as in vehicles or other machines)
  - hyperonyme : machine, simple machine ; glose : a device for overcoming resistance at one point by applying force at some other point

### 219. `995923b5`

- mot français : « nourriture » (nom)
- mot anglais : « nourishment »
- indication jointe à la traduction : (à trier)
- sens visé :
  - lemmes anglais : nourishment
  - glose : the act of nourishing; "her nourishment of the orphans saved many lives"
  - hyperonyme : care, attention, aid, tending ; glose : the work of providing treatment for or attending to someone or something; "no medical care was required"; "the old car needs constant attention"

### 220. `c5531484`

- mot français : « trépied » (nom)
- mot anglais : « tripod »
- indication jointe à la traduction : Dans l’Antiquité | Tout support à trois pieds
- sens visé :
  - lemmes anglais : tripod
  - glose : a three-legged rack used for support
  - hyperonyme : rack, stand ; glose : a support for displaying various articles; "the newspapers were arranged on a rack"

### 221. `2a059cd4`

- mot français : « transmission » (nom)
- mot anglais : « transmission »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : transmission
  - glose : communication by means of transmitted signals
  - hyperonyme : communication, communicating ; glose : the activity of communicating; the activity of conveying information; "they could not act without official communication from Moscow"

### 222. `435533fe`

- mot français : « curate » (nom)
- mot anglais : « curate »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : curate, minister of religion, minister, parson, pastor, rector
  - glose : a person authorized to conduct religious worship; "clergymen are usually called ministers in Protestant churches"
  - hyperonyme : clergyman, reverend, man of the cloth ; glose : a member of the clergy and a spiritual leader of the Christian Church

### 223. `e9a14fdf`

- mot français : « golfe » (nom)
- mot anglais : « gulf »
- indication jointe à la traduction : baie marine, large ou profonde
- sens visé :
  - lemmes anglais : gulf
  - glose : an arm of a sea or ocean partly enclosed by land; larger than a bay
  - hyperonyme : body of water, water ; glose : the part of the earth's surface covered with water (such as a river or lake or ocean); "they invaded our territorial waters"; "they were sitting by the water's edge"

### 224. `75b18b92`

- mot français : « argus » (nom)
- mot anglais : « argus »
- indication jointe à la traduction : genre de phasianidé
- sens visé :
  - lemmes anglais : Argus
  - glose : (Greek mythology) a giant with 100 eyes; was guardian of the heifer Io and was slain by Hermes
  - hyperonyme : giant ; glose : an imaginary figure of superhuman size and strength; appears in folklore and fairy tales

### 225. `347767f2`

- mot français : « convoi » (nom)
- mot anglais : « convoy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : convoy
  - glose : a procession of land vehicles traveling together
  - hyperonyme : procession ; glose : the group action of a collection of people or animals or vehicles moving ahead in more or less regular formation; "processions were forbidden"

### 226. `5e826d9d`

- mot français : « trou » (nom)
- mot anglais : « hole »
- indication jointe à la traduction : (Argot) (Langage des prisons) Cachot où sont détenus les prisonniers punis d'infractions aux règles. | (Golf) Cavité où il faut introduire la balle. | (Physique) (Électronique) Particule fictive à charge positive représentant l'absence d'un électron. | (Sens figuré) Lacune, manque, vide | Ouverture au travers d’un corps
- sens visé :
  - lemmes anglais : fix, hole, jam, mess, muddle, pickle, kettle of fish
  - glose : informal terms for a difficult situation; "he got into a terrible fix"; "he made a muddle of his marriage"
  - hyperonyme : difficulty ; glose : a condition or state of affairs almost beyond one's ability to deal with and requiring great effort to bear or overcome; "grappling with financial difficulties"

### 227. `59285ebd`

- mot français : « flotteur » (nom)
- mot anglais : « raftsman »
- indication jointe à la traduction : Ouvrier qui fait des trains de bois
- sens visé :
  - lemmes anglais : raftsman, raftman, rafter
  - glose : someone who travels by raft
  - hyperonyme : traveler, traveller ; glose : a person who changes location

### 228. `f7e3e4dd`

- mot français : « Hongrois » (nom)
- mot anglais : « Magyar »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Hungarian, Magyar
  - glose : the official language of Hungary (also spoken in Rumania); belongs to the Ugric family of languages
  - hyperonyme : Ugric, Ugrian ; glose : one of the two branches of the Finno-Ugric family of languages; spoken in Hungary and northwestern Siberia

### 229. `443e1889`

- mot français : « messie » (nom)
- mot anglais : « messiah »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Messiah
  - glose : the awaited king of the Jews; the promised and expected deliverer of the Jewish people
  - hyperonyme : (aucun)

### 230. `d8492e1e`

- mot français : « babiole » (nom)
- mot anglais : « bauble »
- indication jointe à la traduction : (Par extension) Chose de peu d’importance ou de peu de valeur, bagatelle, pacotille | (Vieilli) Jouet d’enfants
- sens visé :
  - lemmes anglais : bauble
  - glose : a mock scepter carried by a court jester
  - hyperonyme : scepter, sceptre, verge, wand ; glose : a ceremonial or emblematic staff

### 231. `647fd17a`

- mot français : « fer à repasser » (nom)
- mot anglais : « iron »
- indication jointe à la traduction : instrument ménager
- sens visé :
  - lemmes anglais : iron, branding iron
  - glose : implement used to brand live stock
  - hyperonyme : implement ; glose : instrumentation (a piece of equipment or tool) used to effect an end

### 232. `50e22b06`

- mot français : « abc » (nom)
- mot anglais : « basics »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : basics, rudiments
  - glose : a statement of fundamental facts or principles
  - hyperonyme : fact ; glose : a statement or assertion of verified information about something that is the case or has happened; "he supported his argument with an impressive array of facts"

### 233. `30eaad9f`

- mot français : « artifice » (nom)
- mot anglais : « wile »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : trickery, chicanery, chicane, guile, wile, shenanigan
  - glose : the use of tricks to deceive someone (usually to extract money from them)
  - hyperonyme : deception, deceit, dissembling, dissimulation ; glose : the act of deceiving

### 234. `e49315bd`

- mot français : « henry » (nom)
- mot anglais : « henry »
- indication jointe à la traduction : Unité de mesure d’inductance
- sens visé :
  - lemmes anglais : henry, H
  - glose : a unit of inductance in which an induced electromotive force of one volt is produced when the current is varied at the rate of one ampere per second
  - hyperonyme : inductance unit ; glose : a measure of the property of an electric circuit by which an electromotive force is induced in it

### 235. `8b623dfd`

- mot français : « poil pubien » (nom)
- mot anglais : « pubes »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pubes, pubic region, loins
  - glose : the lower part of the abdomen just above the external genital organs
  - hyperonyme : area, region ; glose : a part of an animal that has a special function or is supplied by a given artery or nerve; "in the abdominal region"

### 236. `18e594ea`

- mot français : « menora » (nom)
- mot anglais : « menorah »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : menorah
  - glose : (Judaism) a candelabrum with nine branches; used during the Hanukkah festival
  - hyperonyme : candelabrum, candelabra ; glose : branched candlestick; ornamental; has several lights

### 237. `00e6669b`

- mot français : « teinte » (nom)
- mot anglais : « shade »
- indication jointe à la traduction : (Peinture) Nuance de couleur.
- sens visé :
  - lemmes anglais : tad, shade
  - glose : a slight amount or degree of difference; "a tad too expensive"; "not a tad of difference"; "the new model is a shade better than the old one"
  - hyperonyme : small indefinite quantity, small indefinite amount ; glose : an indefinite quantity that is below average size or magnitude

### 238. `b31a3ba3`

- mot français : « pompe » (nom)
- mot anglais : « press-up »
- indication jointe à la traduction : En musculation
- sens visé :
  - lemmes anglais : pushup, press-up
  - glose : an arm exercise performed lying face to the floor and pushing the body up and down with the arms
  - hyperonyme : arm exercise ; glose : exercise designed to strengthen the arm muscles

### 239. `387f234a`

- mot français : « gestalt » (nom)
- mot anglais : « gestalt »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : gestalt
  - glose : a configuration or pattern of elements so unified as a whole that it cannot be described merely as a sum of its parts
  - hyperonyme : form, shape, pattern ; glose : a perceptual structure; "the composition presents problems for students of musical form"; "a visual pattern must include not only objects but the spaces between them"

### 240. `496b77e3`

- mot français : « enculé » (nom)
- mot anglais : « bugger »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : sodomite, sodomist, sod, bugger
  - glose : someone who engages in anal copulation (especially a male who engages in anal copulation with another male)
  - hyperonyme : pervert, deviant, deviate, degenerate ; glose : a person whose behavior deviates from what is acceptable especially in sexual behavior

### 241. `5d132a7e`

- mot français : « colophane » (nom)
- mot anglais : « rosin »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : resin, rosin
  - glose : any of a class of solid or semisolid viscous substances obtained either as exudations from certain plants or prepared by polymerization of simple molecules
  - hyperonyme : organic compound ; glose : any compound of carbon and another element or a radical

### 242. `70fc82f5`

- mot français : « shoshone » (nom)
- mot anglais : « Shoshone »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Shoshone, Shoshoni
  - glose : a member of the North American Indian people (related to the Aztecs) of the southwestern United States
  - hyperonyme : Indian, American Indian, Red Indian ; glose : a member of the race of people living in America when Europeans arrived

### 243. `c092e57e`

- mot français : « éclat » (nom)
- mot anglais : « splinter »
- indication jointe à la traduction : Partie détachée brusquement d’un corps qui éclate
- sens visé :
  - lemmes anglais : splinter, sliver
  - glose : a small thin sharp bit or wood or glass or metal; "he got a splinter in his finger"; "it broke into slivers"
  - hyperonyme : bit, chip, flake, fleck, scrap ; glose : a small fragment of something broken off from the whole; "a bit of rock caught him in the eye"

### 244. `dded7069`

- mot français : « gare » (nom)
- mot anglais : « station »
- indication jointe à la traduction : Gare de chemin de fer
- sens visé :
  - lemmes anglais : station
  - glose : a facility equipped with special equipment and personnel for a particular purpose; "he started looking for a gas station"; "the train pulled into the station"
  - hyperonyme : facility, installation ; glose : a building or place that provides a particular service or is used for a particular industry; "the assembly plant is an enormous facility"

### 245. `5112fbb4`

- mot français : « pique » (nom)
- mot anglais : « pike »
- indication jointe à la traduction : (Militaire) Sorte d’arme formée d’un long bois dont le bout est garni d’un fer plat et pointu.
- sens visé :
  - lemmes anglais : pike
  - glose : medieval weapon consisting of a spearhead attached to a long pole or pikestaff; superseded by the bayonet
  - hyperonyme : weapon, arm, weapon system ; glose : any instrument or instrumentality used in fighting or hunting; "he was licensed to carry a weapon"

### 246. `54d21178`

- mot français : « égout » (nom)
- mot anglais : « sewer »
- indication jointe à la traduction : Conduit par où s’écoulent les eaux et les immondices d’une ville.
- sens visé :
  - lemmes anglais : sewer
  - glose : someone who sews; "a sewer of fine gowns"
  - hyperonyme : needleworker ; glose : someone who does work (as sewing or embroidery) with a needle

