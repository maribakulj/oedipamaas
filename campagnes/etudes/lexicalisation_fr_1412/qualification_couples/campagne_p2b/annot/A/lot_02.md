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

### 124. `7418735f`

- mot français : « bosse » (nom)
- mot anglais : « dent »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dent
  - glose : an appreciable consequence (especially a lessening); "it made a dent in my bank account"
  - hyperonyme : consequence, effect, outcome, result, event, issue, upshot ; glose : a phenomenon that follows and is caused by some previous phenomenon; "the magnetic effect was greater when the rod was lengthwise"; "his decision had depressing consequences for business"; "he acted very wise after the event"

### 125. `3d9697bd`

- mot français : « page » (nom)
- mot anglais : « page »
- indication jointe à la traduction : (Informatique) Page de mémoire dans la mémoire paginée. | (Par analogie) (Par ellipse) Page web, élément contenu dans un site internet. | (Par métonymie) (Imprimerie) Impression contenue dans la page même. | (Sens figuré) Moment, haut fait. | Contenu de la page considéré sous le rapport littéraire. | Face d’une feuille de papier, de parchemin, de vélin, servant à l’écriture ou à l’impression. | Écriture.
- sens visé :
  - lemmes anglais : Page, Thomas Nelson Page
  - glose : United States diplomat and writer about the Old South (1853-1922)
  - hyperonyme : (aucun)

### 126. `c620603f`

- mot français : « fils de pute » (nom)
- mot anglais : « motherfucker »
- indication jointe à la traduction : Personne méprisable
- sens visé :
  - lemmes anglais : asshole, bastard, cocksucker, dickhead, shit, mother fucker, motherfucker, prick, whoreson, son of a bitch, SOB
  - glose : insulting terms of address for people who are stupid or irritating or ridiculous
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 127. `9b5cf4a0`

- mot français : « accouchement » (nom)
- mot anglais : « labor »
- indication jointe à la traduction : (Reproduction) Action d’accoucher
- sens visé :
  - lemmes anglais : British Labour Party, Labour Party, Labour, Labor
  - glose : a political party formed in Great Britain in 1900; characterized by the promotion of labor's interests and formerly the socialization of key industries
  - hyperonyme : labor party, labour party ; glose : a left-of-center political party formed to represent the interest of ordinary working people

### 128. `0c309e9d`

- mot français : « osselet » (nom)
- mot anglais : « bonelet »
- indication jointe à la traduction : anatomie
- sens visé :
  - lemmes anglais : ossicle, bonelet, ossiculum
  - glose : a small bone; especially one in the middle ear
  - hyperonyme : bone, os ; glose : rigid connective tissue that makes up the skeleton of vertebrates

### 129. `8ac59eba`

- mot français : « avril » (nom)
- mot anglais : « April »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : April, Apr
  - glose : the month following March and preceding May
  - hyperonyme : Gregorian calendar month ; glose : a month in the Gregorian calendar

### 130. `31d839b0`

- mot français : « charge » (nom)
- mot anglais : « charge »
- indication jointe à la traduction : ce dont on est chargé : magistrature, poste | héraldique | lourde attaque contre un ennemi
- sens visé :
  - lemmes anglais : accusation, charge
  - glose : an assertion that someone is guilty of a fault or offence; "the newspaper published charges that Jones was guilty of drunken driving"
  - hyperonyme : assertion, averment, asseveration ; glose : a declaration that is made emphatically (as if no supporting evidence were necessary)

### 131. `e9a14fdf`

- mot français : « golfe » (nom)
- mot anglais : « gulf »
- indication jointe à la traduction : baie marine, large ou profonde
- sens visé :
  - lemmes anglais : gulf
  - glose : an arm of a sea or ocean partly enclosed by land; larger than a bay
  - hyperonyme : body of water, water ; glose : the part of the earth's surface covered with water (such as a river or lake or ocean); "they invaded our territorial waters"; "they were sitting by the water's edge"

### 132. `d6be0a52`

- mot français : « stand » (nom)
- mot anglais : « stand »
- indication jointe à la traduction : Présentoir, étalage | Tablette ou support
- sens visé :
  - lemmes anglais : bandstand, outdoor stage, stand
  - glose : a platform where a (brass) band can play in the open air
  - hyperonyme : platform ; glose : a raised horizontal surface; "the speaker mounted the platform"

### 133. `f7e3e4dd`

- mot français : « Hongrois » (nom)
- mot anglais : « Magyar »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Hungarian, Magyar
  - glose : the official language of Hungary (also spoken in Rumania); belongs to the Ugric family of languages
  - hyperonyme : Ugric, Ugrian ; glose : one of the two branches of the Finno-Ugric family of languages; spoken in Hungary and northwestern Siberia

### 134. `f795e4c6`

- mot français : « sabbat » (nom)
- mot anglais : « sabbath »
- indication jointe à la traduction : assemblée démoniaque
- sens visé :
  - lemmes anglais : Sabbath
  - glose : a day of rest and worship: Sunday for most Christians; Saturday for the Jews and a few Christians; Friday for Muslims
  - hyperonyme : rest day, day of rest ; glose : a day set aside for rest

### 135. `85549087`

- mot français : « échantillonnage » (nom)
- mot anglais : « sampling »
- indication jointe à la traduction : Action d’échantillonner
- sens visé :
  - lemmes anglais : sample distribution, sample, sampling
  - glose : items selected at random from a population and used to test hypotheses about the population
  - hyperonyme : distribution, statistical distribution ; glose : (statistics) an arrangement of values of a variable showing their observed or theoretical frequency of occurrence

### 136. `424babb0`

- mot français : « fretin » (nom)
- mot anglais : « small fry »
- indication jointe à la traduction : chose peu importante
- sens visé :
  - lemmes anglais : pip-squeak, squirt, small fry
  - glose : someone who is small and insignificant
  - hyperonyme : cipher, cypher, nobody, nonentity ; glose : a person of no influence

### 137. `2a059cd4`

- mot français : « transmission » (nom)
- mot anglais : « transmission »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : transmission
  - glose : communication by means of transmitted signals
  - hyperonyme : communication, communicating ; glose : the activity of communicating; the activity of conveying information; "they could not act without official communication from Moscow"

### 138. `43c2faf9`

- mot français : « capitaine de vaisseau » (nom)
- mot anglais : « captain »
- indication jointe à la traduction : Grade OF-5 de la marine
- sens visé :
  - lemmes anglais : captain, skipper
  - glose : the naval officer in command of a military ship
  - hyperonyme : commissioned naval officer ; glose : a commissioned officer in the navy

### 139. `5ed78133`

- mot français : « ascétisme » (nom)
- mot anglais : « asceticism »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : asceticism, ascesis
  - glose : rigorous self-denial and active self-restraint
  - hyperonyme : self-denial, self-discipline, self-control ; glose : the act of denying yourself; controlling your impulses

### 140. `c4e2ac08`

- mot français : « anneau » (nom)
- mot anglais : « ring »
- indication jointe à la traduction : (Algèbre) Structure algébrique | (Astronomie) Anneau planétaire | (Géométrie) Figure plane délimitée par deux cercles concentriques | Bague | Cercle fait d’une matière dure et qui sert à attacher quelque chose | Quelque chose qui rappelle cette forme
- sens visé :
  - lemmes anglais : ring, halo, annulus, doughnut, anchor ring
  - glose : a toroidal shape; "a ring of ships in the harbor"; "a halo of smoke"
  - hyperonyme : toroid ; glose : the doughnut-shaped object enclosed by a torus

### 141. `f1bdb14f`

- mot français : « révélation » (nom)
- mot anglais : « revelation »
- indication jointe à la traduction : Action de révéler. | Chose révélée par Dieu. | Communications supposées des païens avec leurs dieux. | Enseignement direct ou inspiration par lesquels Dieu a fait connaître ses mystères, sa volonté, sa venue, etc. | Fait inattendu que l’on apprend soudain, ou qui, une fois connu en explique un grand nombre d’autres. | Informations, orales ou écrites, qui expliquent des événements obscurs, ou font connaître des faits nouveaux. | Manifestation directe de la pensée et de la volonté divines. | Manifestation soudaine des qualités, d'un talent qu’on ignorait, chez quelqu'un.
- sens visé :
  - lemmes anglais : disclosure, revelation, revealing
  - glose : the speech act of making something evident
  - hyperonyme : speech act ; glose : the use of language to perform some act

### 142. `c645bfdf`

- mot français : « directeur » (nom)
- mot anglais : « administrator »
- indication jointe à la traduction : Personne qui dirige un établissement, un service
- sens visé :
  - lemmes anglais : administrator, decision maker
  - glose : someone who administers a business
  - hyperonyme : head, chief, top dog ; glose : a person who is in charge; "the head of the whole operation"

### 143. `1a30329f`

- mot français : « récréation » (nom)
- mot anglais : « recreation »
- indication jointe à la traduction : Dans les maisons d’éducation, temps accordé aux élèves, pour se délasser, pour se divertir. | Divers ouvrages où l’on tire de la science des sujets de récréation. | Occupation, exercice qui fait diversion au travail et qui sert de délassement.
- sens visé :
  - lemmes anglais : diversion, recreation
  - glose : an activity that diverts or amuses or stimulates; "scuba diving is provided as a diversion for tourists"; "for recreation he wrote poetry and solved crossword puzzles"; "drug abuse is often regarded as a form of recreation"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 144. `ebd0aa03`

- mot français : « ensorceleur » (nom)
- mot anglais : « enchanter »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : enchanter
  - glose : a sorcerer or magician
  - hyperonyme : sorcerer, magician, wizard, necromancer, thaumaturge, thaumaturgist ; glose : one who practices magic or sorcery

### 145. `d108a432`

- mot français : « wattage » (nom)
- mot anglais : « wattage »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : electrical power, electric power, wattage
  - glose : the product of voltage and current
  - hyperonyme : power ; glose : (physics) the rate of doing work; measured in watts (= joules/second)

### 146. `0cac4868`

- mot français : « coulisse » (nom)
- mot anglais : « groove »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : groove, vallecula
  - glose : (anatomy) any furrow or channel on a bodily structure or part
  - hyperonyme : body part ; glose : any part of an organism such as an organ or extremity

### 147. `48c1b64e`

- mot français : « défaut » (nom)
- mot anglais : « flaw »
- indication jointe à la traduction : (Arts) Parties faibles ou défectueuses | Imperfection morale | Imperfection physique
- sens visé :
  - lemmes anglais : defect, fault, flaw
  - glose : an imperfection in an object or machine; "a flaw caused the crystal to shatter"; "if there are any defects you should send it back to the manufacturer"
  - hyperonyme : imperfection, imperfectness ; glose : the state or an instance of being imperfect

### 148. `07cd8587`

- mot français : « méfait » (nom)
- mot anglais : « malfeasance »
- indication jointe à la traduction : mauvaise action
- sens visé :
  - lemmes anglais : malfeasance
  - glose : wrongful conduct by a public official
  - hyperonyme : wrongdoing, wrongful conduct, misconduct, actus reus ; glose : activity that transgresses moral or civil law; "he denied any wrongdoing"

### 149. `6f812629`

- mot français : « couverture » (nom)
- mot anglais : « blanket »
- indication jointe à la traduction : Grande pièce d’étoffe épaisse
- sens visé :
  - lemmes anglais : blanket, cover
  - glose : bedding that keeps a person warm in bed; "he pulled the covers over his head and went to sleep"
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 150. `c9734156`

- mot français : « camarade » (nom)
- mot anglais : « fellow »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : mate, fellow
  - glose : one of a pair; "he lost the mate to his shoe"; "one eye was blue but its fellow was brown"
  - hyperonyme : singleton ; glose : a single object (as distinguished from a pair)

### 151. `db7dcb0b`

- mot français : « juxtaposition » (nom)
- mot anglais : « juxtaposition »
- indication jointe à la traduction : 1 et 2
- sens visé :
  - lemmes anglais : juxtaposition
  - glose : a side-by-side position
  - hyperonyme : position, place ; glose : the particular portion of space occupied by something; "he put the lamp back in its place"

### 152. `4debf94e`

- mot français : « timon » (nom)
- mot anglais : « pole »
- indication jointe à la traduction : Pièce d’attelage
- sens visé :
  - lemmes anglais : Pole
  - glose : a native or inhabitant of Poland
  - hyperonyme : European ; glose : a native or inhabitant of Europe

### 153. `d573dfae`

- mot français : « arête » (nom)
- mot anglais : « ridge »
- indication jointe à la traduction : Ligne formée par la réunion de deux surfaces inclinées l’une sur l’autre.
- sens visé :
  - lemmes anglais : ridge
  - glose : a long narrow natural elevation on the floor of the ocean
  - hyperonyme : geological formation, formation ; glose : (geology) the geological features of the earth

### 154. `2e1b6685`

- mot français : « stratification » (nom)
- mot anglais : « stratification »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : stratification
  - glose : a layered configuration
  - hyperonyme : shape, form, configuration, contour, conformation ; glose : any spatial attributes (especially as defined by outline); "he could barely make out their shapes"

### 155. `a53ada3f`

- mot français : « remarque » (nom)
- mot anglais : « comment »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : comment, commentary
  - glose : a written explanation or criticism or illustration that is added to a book or other textual material; "he wrote an extended comment on the proposal"
  - hyperonyme : statement ; glose : a message that is stated or declared; a communication (oral or written) setting forth particulars or facts etc; "according to his statement he was in London on that day"

### 156. `f721dc6e`

- mot français : « défaillance » (nom)
- mot anglais : « faint »
- indication jointe à la traduction : Perte momentanée des forces physiques accompagnée souvent d’une perte de connaissance.
- sens visé :
  - lemmes anglais : faint, swoon, syncope, deliquium
  - glose : a spontaneous loss of consciousness caused by insufficient blood to the brain
  - hyperonyme : loss of consciousness ; glose : the occurrence of a loss of the ability to perceive and respond

### 157. `347767f2`

- mot français : « convoi » (nom)
- mot anglais : « convoy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : convoy
  - glose : a procession of land vehicles traveling together
  - hyperonyme : procession ; glose : the group action of a collection of people or animals or vehicles moving ahead in more or less regular formation; "processions were forbidden"

### 158. `a7b671ec`

- mot français : « noyau » (nom)
- mot anglais : « core »
- indication jointe à la traduction : (Mathématiques) Algèbre linéaire
- sens visé :
  - lemmes anglais : core
  - glose : the chamber of a nuclear reactor containing the fissile material where the reaction takes place
  - hyperonyme : chamber ; glose : a natural or artificial enclosed space

### 159. `7e644a25`

- mot français : « bois » (nom)
- mot anglais : « timber »
- indication jointe à la traduction : Substance dure et fibreuse des arbres
- sens visé :
  - lemmes anglais : timber
  - glose : a beam made of wood
  - hyperonyme : beam ; glose : long thick piece of wood or metal or concrete, etc., used in construction

### 160. `d24efb8c`

- mot français : « bunker » (nom)
- mot anglais : « bunker »
- indication jointe à la traduction : (Golf) Fosse de sable artificielle | (Militaire) casemate
- sens visé :
  - lemmes anglais : bunker, dugout
  - glose : a fortification of earth; mostly or entirely below ground
  - hyperonyme : fortification, munition ; glose : defensive structure consisting of walls or mounds built around a stronghold to strengthen it

### 161. `b485edc6`

- mot français : « romani » (nom)
- mot anglais : « Romany »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Gypsy, Gipsy, Romany, Rommany, Romani, Roma, Bohemian
  - glose : a member of a people with dark skin and hair who speak Romany and who traditionally live by seasonal work and fortunetelling; they are believed to have originated in northern India but now are living on all continents (but mostly in Europe, North Africa, and North America)
  - hyperonyme : Indian ; glose : a native or inhabitant of India

### 162. `c76c60a3`

- mot français : « floraison » (nom)
- mot anglais : « flowering »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : blossoming, flowering, florescence, inflorescence, anthesis, efflorescence
  - glose : the time and process of budding and unfolding of blossoms
  - hyperonyme : growth, growing, maturation, development, ontogeny, ontogenesis ; glose : (biology) the process of an individual organism growing organically; a purely biological unfolding of events involved in an organism changing gradually from a simple to a more complex level; "he proposed an indicator of osseous development in children"

### 163. `d98c3381`

- mot français : « notation » (nom)
- mot anglais : « credit rating »
- indication jointe à la traduction : Notation qualitative d'une société ou d’un titre émis par une société.
- sens visé :
  - lemmes anglais : credit rating, credit
  - glose : an estimate, based on previous dealings, of a person's or an organization's ability to fulfill their financial commitments
  - hyperonyme : estimate, estimation, approximation, idea ; glose : an approximate calculation of quantity or degree or worth; "an estimate of what it would cost"; "a rough idea how long it would take"

### 164. `c092e57e`

- mot français : « éclat » (nom)
- mot anglais : « splinter »
- indication jointe à la traduction : Partie détachée brusquement d’un corps qui éclate
- sens visé :
  - lemmes anglais : splinter, sliver
  - glose : a small thin sharp bit or wood or glass or metal; "he got a splinter in his finger"; "it broke into slivers"
  - hyperonyme : bit, chip, flake, fleck, scrap ; glose : a small fragment of something broken off from the whole; "a bit of rock caught him in the eye"

### 165. `23291845`

- mot français : « épistolier » (nom)
- mot anglais : « letter writer »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : correspondent, letter writer
  - glose : someone who communicates by means of letters
  - hyperonyme : communicator ; glose : a person who communicates with others

### 166. `a6b0e477`

- mot français : « effort » (nom)
- mot anglais : « load »
- indication jointe à la traduction : Pression exercée par un corps
- sens visé :
  - lemmes anglais : load
  - glose : the power output of a generator or power plant
  - hyperonyme : electrical power, electric power, wattage ; glose : the product of voltage and current

### 167. `17395d41`

- mot français : « Géant » (nom)
- mot anglais : « Giant »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : giant, goliath, behemoth, monster, colossus
  - glose : someone or something that is abnormally large and powerful
  - hyperonyme : anomaly, unusual person ; glose : a person who is unusual

### 168. `037e08be`

- mot français : « camarilla » (nom)
- mot anglais : « camarilla »
- indication jointe à la traduction : coterie, clique
- sens visé :
  - lemmes anglais : cabal, faction, junto, camarilla
  - glose : a clique (often secret) that seeks power usually through intrigue
  - hyperonyme : clique, coterie, ingroup, inner circle, pack, camp ; glose : an exclusive circle of people with a common purpose

### 169. `946e2f8f`

- mot français : « amphisbène » (nom)
- mot anglais : « amphisbaena »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Amphisbaena, genus Amphisbaena, Amphisbaenia, genus Amphisbaenia
  - glose : type genus of the Amphisbaenidae
  - hyperonyme : reptile genus ; glose : a genus of reptiles

### 170. `ff1138db`

- mot français : « rachat » (nom)
- mot anglais : « repurchase »
- indication jointe à la traduction : Action de racheter
- sens visé :
  - lemmes anglais : redemption, repurchase, buyback
  - glose : the act of purchasing back something previously sold
  - hyperonyme : purchase ; glose : the acquisition of something for payment; "they closed the purchase with a handshake"

### 171. `89557774`

- mot français : « vaccin » (nom)
- mot anglais : « jab »
- indication jointe à la traduction : (Par métonymie) L’inoculation elle-même, la vaccination.
- sens visé :
  - lemmes anglais : jab, jabbing, poke, poking, thrust, thrusting
  - glose : a sharp hand gesture (resembling a blow); "he warned me with a jab with his finger"; "he made a thrusting motion with his fist"
  - hyperonyme : gesture ; glose : motion of hands or body to emphasize or help to express a thought or feeling

### 172. `8f87b0a2`

- mot français : « infection » (nom)
- mot anglais : « infection »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : contagion, infection
  - glose : the communication of an attitude or emotional state among a number of people; "a contagion of mirth"; "the infection of his enthusiasm for poetry"
  - hyperonyme : communication ; glose : something that is communicated by or to or between people or groups

### 173. `7d5c47a1`

- mot français : « fossé » (nom)
- mot anglais : « chasm »
- indication jointe à la traduction : séparation
- sens visé :
  - lemmes anglais : chasm
  - glose : a deep opening in the earth's surface
  - hyperonyme : opening, gap ; glose : an open or empty space in or between things; "there was a small opening between the trees"; "the explosion made a gap in the wall"

### 174. `c59501f5`

- mot français : « député » (nom)
- mot anglais : « congressman »
- indication jointe à la traduction : (France) (Canada)Selon les régimes, personne élue comme représentant d’une nation pour faire partie de la chambre basse ou unique du parlement.
- sens visé :
  - lemmes anglais : congressman, congresswoman, representative
  - glose : a member of the United States House of Representatives
  - hyperonyme : legislator ; glose : someone who makes or enacts laws

### 175. `fc35e6f9`

- mot français : « mars » (nom)
- mot anglais : « March »
- indication jointe à la traduction : Troisième mois
- sens visé :
  - lemmes anglais : march
  - glose : a steady advance; "the march of science"; "the march of time"
  - hyperonyme : progress, progression, procession, advance, advancement, forward motion, onward motion ; glose : the act of moving forward (as toward a goal)

### 176. `921269e2`

- mot français : « avènement » (nom)
- mot anglais : « coming »
- indication jointe à la traduction : Venue de Jésus-Christ sur terre.
- sens visé :
  - lemmes anglais : approach, approaching, coming
  - glose : the temporal property of becoming nearer in time; "the approach of winter"
  - hyperonyme : timing ; glose : the time when something happens

### 177. `d3f0f296`

- mot français : « émission » (nom)
- mot anglais : « show »
- indication jointe à la traduction : Présentation par la radio ou par la télévision
- sens visé :
  - lemmes anglais : display, show
  - glose : something intended to communicate a particular impression; "made a display of strength"; "a show of impatience"; "a good show of looking interested"
  - hyperonyme : demonstration, demo ; glose : a visual presentation showing how something works; "the lecture was accompanied by dramatic demonstrations"; "the lecturer shot off a pistol as a demonstration of the startle response"

### 178. `4c62b6d5`

- mot français : « héroïne » (nom)
- mot anglais : « hero »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : Hero
  - glose : (Greek mythology) priestess of Aphrodite who killed herself when her lover Leander drowned while trying to swim the Hellespont to see her
  - hyperonyme : (aucun)

### 179. `328cea19`

- mot français : « croisé » (nom)
- mot anglais : « crusader »
- indication jointe à la traduction : Un de ceux qui s’engageaient par un vœu solennel dans une croisade
- sens visé :
  - lemmes anglais : Crusader
  - glose : a warrior who engages in a holy war; "the Crusaders tried to recapture the Holy Land from the Muslims"
  - hyperonyme : warrior ; glose : someone engaged in or experienced in warfare

### 180. `fc163d35`

- mot français : « fax » (nom)
- mot anglais : « fax »
- indication jointe à la traduction : appareil | document numérisé
- sens visé :
  - lemmes anglais : facsimile, facsimile machine, fax
  - glose : duplicator that transmits the copy by wire or radio
  - hyperonyme : duplicator, copier ; glose : apparatus that makes copies of typed, written or drawn material

### 181. `de3b31d3`

- mot français : « adorateur » (nom)
- mot anglais : « worshipper »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : worshiper, worshipper
  - glose : someone who admires too much to recognize faults
  - hyperonyme : admirer, adorer ; glose : someone who admires a young woman; "she had many admirers"

### 182. `67d5ad3c`

- mot français : « dixième » (nom)
- mot anglais : « tenth »
- indication jointe à la traduction : Fraction | Ordinal
- sens visé :
  - lemmes anglais : one-tenth, tenth, tenth part, ten percent
  - glose : a tenth part; one part in ten equal parts
  - hyperonyme : common fraction, simple fraction ; glose : the quotient of two integers

### 183. `0d2cd715`

- mot français : « dinde » (nom)
- mot anglais : « turkey »
- indication jointe à la traduction : Femelle du dindon | Viande
- sens visé :
  - lemmes anglais : joker, turkey
  - glose : a person who does something thoughtless or annoying; "some joker is blocking the driveway"
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 184. `b31a3ba3`

- mot français : « pompe » (nom)
- mot anglais : « press-up »
- indication jointe à la traduction : En musculation
- sens visé :
  - lemmes anglais : pushup, press-up
  - glose : an arm exercise performed lying face to the floor and pushing the body up and down with the arms
  - hyperonyme : arm exercise ; glose : exercise designed to strengthen the arm muscles

### 185. `f1677953`

- mot français : « bienveillance » (nom)
- mot anglais : « kindheartedness »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : kindheartedness, kind-heartedness
  - glose : sympathy arising from a kind heart
  - hyperonyme : sympathy, fellow feeling ; glose : sharing the feelings of others (especially feelings of sorrow or anguish)

### 186. `32c08bb2`

- mot français : « tasse » (nom)
- mot anglais : « cup »
- indication jointe à la traduction : Récipient
- sens visé :
  - lemmes anglais : cup
  - glose : a punch served in a pitcher instead of a punch bowl
  - hyperonyme : punch ; glose : an iced mixed drink usually containing alcohol and prepared for multiple servings; normally served in a punch bowl

### 187. `6284d32d`

- mot français : « moustache » (nom)
- mot anglais : « whiskers »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : beard, face fungus, whiskers
  - glose : the hair growing on the lower part of a man's face
  - hyperonyme : facial hair ; glose : hair on the face (especially on the face of a man)

### 188. `a711b7b2`

- mot français : « barre » (nom)
- mot anglais : « wheel »
- indication jointe à la traduction : Commande du gouvernail d’un navire
- sens visé :
  - lemmes anglais : wheel
  - glose : a simple machine consisting of a circular frame with spokes (or a solid disc) that can rotate on a shaft or axle (as in vehicles or other machines)
  - hyperonyme : machine, simple machine ; glose : a device for overcoming resistance at one point by applying force at some other point

### 189. `27dbaa1f`

- mot français : « collaborateur » (nom)
- mot anglais : « collaborator »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : collaborator, cooperator, partner, pardner
  - glose : an associate in an activity or endeavor or sphere of common interest; "the musician and the librettist were collaborators"; "sexual partners"
  - hyperonyme : associate ; glose : a person who joins with others in some activity or endeavor; "he had to consult his associate before continuing"

### 190. `4e564a84`

- mot français : « plume » (nom)
- mot anglais : « plume »
- indication jointe à la traduction : Plume d’oiseau
- sens visé :
  - lemmes anglais : plume
  - glose : a feather or cluster of feathers worn as an ornament
  - hyperonyme : adornment ; glose : a decoration of color or interest that is added to relieve plainness

### 191. `cb94b41a`

- mot français : « interdiction » (nom)
- mot anglais : « prohibition »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : prohibition, ban, proscription
  - glose : a decree that prohibits something
  - hyperonyme : decree, edict, fiat, order, rescript ; glose : a legally binding command or decision entered on the court record (as if issued by a court or judge); "a friend in New Mexico said that the order caused no trouble out there"

### 192. `8cebfe43`

- mot français : « incertitude » (nom)
- mot anglais : « uncertainty »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : uncertainty, uncertainness, precariousness
  - glose : being unsettled or in doubt or dependent on chance; "the uncertainty of the outcome"; "the precariousness of his income"
  - hyperonyme : quality ; glose : an essential and distinguishing attribute of something or someone; "the quality of mercy is not strained"--Shakespeare

### 193. `0f15c3b7`

- mot français : « intimidation » (nom)
- mot anglais : « intimidation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : intimidation
  - glose : the feeling of discouragement in the face of someone's superior fame or wealth or status etc.
  - hyperonyme : discouragement, disheartenment, dismay ; glose : the feeling of despair in the face of obstacles

### 194. `1379c403`

- mot français : « pilotage » (nom)
- mot anglais : « piloting »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : navigation, pilotage, piloting
  - glose : the guidance of ships or airplanes from place to place
  - hyperonyme : steering, guidance, direction ; glose : the act of setting and holding a course; "a new council was installed under the direction of the king"

### 195. `30ff166a`

- mot français : « sommation » (nom)
- mot anglais : « warning »
- indication jointe à la traduction : Action de sommer, de mettre en demeure.
- sens visé :
  - lemmes anglais : admonition, monition, warning, word of advice
  - glose : cautionary advice about something imminent (especially imminent danger or other unpleasantness); "a letter of admonition about the dangers of immorality"; "the warning was to beware of surprises"; "his final word of advice was not to play with matches"
  - hyperonyme : advice ; glose : a proposal for an appropriate course of action

### 196. `20233da0`

- mot français : « Polonais » (nom)
- mot anglais : « Pole »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pole
  - glose : one of two antipodal points where the Earth's axis of rotation intersects the Earth's surface
  - hyperonyme : geographic point, geographical point ; glose : a point on the surface of the Earth

### 197. `f1ca76e2`

- mot français : « rachat » (nom)
- mot anglais : « redemption »
- indication jointe à la traduction : Rédemption
- sens visé :
  - lemmes anglais : redemption, repurchase, buyback
  - glose : the act of purchasing back something previously sold
  - hyperonyme : purchase ; glose : the acquisition of something for payment; "they closed the purchase with a handshake"

### 198. `fb603528`

- mot français : « salle » (nom)
- mot anglais : « hall »
- indication jointe à la traduction : Pièce, ou partie d’une pièce, d’une habitation ou d’un bâtiment public réservée à un usage particulier
- sens visé :
  - lemmes anglais : Hall, Charles Martin Hall
  - glose : United States chemist who developed an economical method of producing aluminum from bauxite (1863-1914)
  - hyperonyme : (aucun)

### 199. `5e826d9d`

- mot français : « trou » (nom)
- mot anglais : « hole »
- indication jointe à la traduction : (Argot) (Langage des prisons) Cachot où sont détenus les prisonniers punis d'infractions aux règles. | (Golf) Cavité où il faut introduire la balle. | (Physique) (Électronique) Particule fictive à charge positive représentant l'absence d'un électron. | (Sens figuré) Lacune, manque, vide | Ouverture au travers d’un corps
- sens visé :
  - lemmes anglais : fix, hole, jam, mess, muddle, pickle, kettle of fish
  - glose : informal terms for a difficult situation; "he got into a terrible fix"; "he made a muddle of his marriage"
  - hyperonyme : difficulty ; glose : a condition or state of affairs almost beyond one's ability to deal with and requiring great effort to bear or overcome; "grappling with financial difficulties"

### 200. `50e22b06`

- mot français : « abc » (nom)
- mot anglais : « basics »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : basics, rudiments
  - glose : a statement of fundamental facts or principles
  - hyperonyme : fact ; glose : a statement or assertion of verified information about something that is the case or has happened; "he supported his argument with an impressive array of facts"

### 201. `49e4f3db`

- mot français : « T » (nom)
- mot anglais : « T »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : metric ton, MT, tonne, t
  - glose : a unit of weight equivalent to 1000 kilograms
  - hyperonyme : metric weight unit, weight unit ; glose : a decimal unit of weight based on the gram

### 202. `a3bae19c`

- mot français : « leurre » (nom)
- mot anglais : « decoy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : decoy, steerer
  - glose : a beguiler who leads someone into danger (usually as part of a plot)
  - hyperonyme : accomplice, confederate ; glose : a person who joins with another in carrying out some plan (especially an unethical or illegal plan)
  - hyperonyme : deceiver, cheat, cheater, trickster, beguiler, slicker ; glose : someone who leads you to believe something that is not true

### 203. `4e02fa88`

- mot français : « dialecte » (nom)
- mot anglais : « dialect »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : dialect, idiom, accent
  - glose : the usage or vocabulary that is characteristic of a specific group of people; "the immigrants spoke an odd dialect of English"; "he has a strong German accent"; "it has been said that a language is a dialect with an army and navy"
  - hyperonyme : non-standard speech ; glose : speech that differs from the usual accepted, easily recognizable speech of native adult members of a speech community

### 204. `69b2ec33`

- mot français : « étudiant » (nom)
- mot anglais : « student »
- indication jointe à la traduction : Personne étudiant à l’université
- sens visé :
  - lemmes anglais : student, pupil, educatee
  - glose : a learner who is enrolled in an educational institution
  - hyperonyme : enrollee ; glose : a person who enrolls in (or is enrolled in) a class or course of study

### 205. `f1cb8903`

- mot français : « processus » (nom)
- mot anglais : « process »
- indication jointe à la traduction : Suite d’actions conduisant à un but défini.
- sens visé :
  - lemmes anglais : process, cognitive process, mental process, operation, cognitive operation
  - glose : (psychology) the performance of some composite cognitive activity; an operation that affects mental contents; "the process of thinking"; "the cognitive operation of remembering"
  - hyperonyme : cognition, knowledge, noesis ; glose : the psychological result of perception and learning and reasoning

### 206. `9c008bae`

- mot français : « dauphin » (nom)
- mot anglais : « crown prince »
- indication jointe à la traduction : prince héritier
- sens visé :
  - lemmes anglais : crown prince
  - glose : a male heir apparent to a throne
  - hyperonyme : prince ; glose : a male member of a royal family other than the sovereign (especially the son of a sovereign)

### 207. `a162815e`

- mot français : « mouchard » (nom)
- mot anglais : « peephole »
- indication jointe à la traduction : Espion, indicateur pour la police
- sens visé :
  - lemmes anglais : peephole, spyhole, eyehole
  - glose : a hole (in a door or an oven etc) through which you can peep
  - hyperonyme : hole ; glose : an opening deliberately made in or through something

### 208. `14bb0485`

- mot français : « objurgation » (nom)
- mot anglais : « objurgation »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : chiding, scolding, objurgation, tongue-lashing
  - glose : rebuking a person harshly
  - hyperonyme : rebuke, reproof, reproval, reprehension, reprimand ; glose : an act or expression of criticism and censure; "he had to take the rebuke with a smile on his face"

### 209. `08e7a5f1`

- mot français : « courge » (nom)
- mot anglais : « squash »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : squash, squash vine
  - glose : any of numerous annual trailing plants of the genus Cucurbita grown for their fleshy edible fruits
  - hyperonyme : vine ; glose : a plant with a weak stem that derives support from climbing, twining, or creeping along a surface

### 210. `fde2fb65`

- mot français : « éclat » (nom)
- mot anglais : « sliver »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : splinter, sliver
  - glose : a small thin sharp bit or wood or glass or metal; "he got a splinter in his finger"; "it broke into slivers"
  - hyperonyme : bit, chip, flake, fleck, scrap ; glose : a small fragment of something broken off from the whole; "a bit of rock caught him in the eye"

### 211. `fb39c2c7`

- mot français : « importance » (nom)
- mot anglais : « importance »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : importance, grandness
  - glose : a prominent status; "a person of importance"
  - hyperonyme : standing ; glose : social or financial or professional status or reputation; "of equal standing"; "a member in good standing"

### 212. `033c3d28`

- mot français : « fléau » (nom)
- mot anglais : « plague »
- indication jointe à la traduction : (Figuré) Toute grande calamité | (Par extension) Être ou chose nuisible, redoutable ; calamité
- sens visé :
  - lemmes anglais : plague
  - glose : any large scale calamity (especially when thought to be sent by God)
  - hyperonyme : calamity, catastrophe, disaster, tragedy, cataclysm ; glose : an event resulting in great loss and misfortune; "the whole city was affected by the irremediable calamity"; "the earthquake was a disaster"

### 213. `8299894d`

- mot français : « nouvelle lune » (nom)
- mot anglais : « new moon »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : new moon, new phase of the moon
  - glose : the time at which the Moon appears as a narrow waxing crescent
  - hyperonyme : phase of the moon ; glose : a time when the Moon presents a particular recurring appearance

### 214. `a69a90dd`

- mot français : « atmosphère » (nom)
- mot anglais : « air »
- indication jointe à la traduction : Ambiance
- sens visé :
  - lemmes anglais : air, airwave
  - glose : medium for radio and television broadcasting; "the program was on the air from 9 til midnight"; "the president used the airwaves to take his message to the people"
  - hyperonyme : medium ; glose : an intervening substance through which signals can travel as a means for communication

### 215. `6966ef77`

- mot français : « cime » (nom)
- mot anglais : « top »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : acme, height, elevation, peak, pinnacle, summit, superlative, meridian, tiptop, top
  - glose : the highest level or degree attainable; the highest stage of development; "his landscapes were deemed the acme of beauty"; "the artist's gifts are at their acme"; "at the height of her career"; "the peak of perfection"; "summer was at its peak"; "...catapulted Einstein to the pinnacle of fame"; "the summit of his ambition"; "so many highest superlatives achieved by man"; "at the top of his profession"
  - hyperonyme : degree, level, stage, point ; glose : a specific identifiable position in a continuum or series or especially in a process; "a remarkable degree of frankness"; "at what stage are the social sciences?"

### 216. `fca8fc92`

- mot français : « pride » (nom)
- mot anglais : « Pride »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : pride, pridefulness
  - glose : a feeling of self-respect and personal worth
  - hyperonyme : feeling ; glose : the experiencing of affective and emotional states; "she had a feeling of euphoria"; "he had terrible feelings of guilt"; "I disliked him and the feeling was mutual"

### 217. `6dbd8253`

- mot français : « intérêt » (nom)
- mot anglais : « stake »
- indication jointe à la traduction : Participation
- sens visé :
  - lemmes anglais : stake
  - glose : instrument of execution consisting of a vertical post that a victim is tied to for burning
  - hyperonyme : instrument of execution ; glose : an instrument designed and used to take the life of a condemned person

### 218. `60f8cff1`

- mot français : « charge » (nom)
- mot anglais : « accusation »
- indication jointe à la traduction : ce qui est retenu contre un accusé
- sens visé :
  - lemmes anglais : accusation, charge
  - glose : an assertion that someone is guilty of a fault or offence; "the newspaper published charges that Jones was guilty of drunken driving"
  - hyperonyme : assertion, averment, asseveration ; glose : a declaration that is made emphatically (as if no supporting evidence were necessary)

### 219. `452f43b5`

- mot français : « rock » (nom)
- mot anglais : « rock »
- indication jointe à la traduction : Style de musique
- sens visé :
  - lemmes anglais : Rock, John Rock
  - glose : United States gynecologist and devout Catholic who conducted the first clinical trials of the oral contraceptive pill (1890-1984)
  - hyperonyme : (aucun)

### 220. `ce7ea105`

- mot français : « astérie » (nom)
- mot anglais : « asteroid »
- indication jointe à la traduction : Terme zoologique désignant une étoile de mer, échinoderme de la classe des Asteroidea
- sens visé :
  - lemmes anglais : asteroid
  - glose : any of numerous small celestial bodies composed of rock and metal that move around the sun (mainly between the orbits of Mars and Jupiter)
  - hyperonyme : minor planet, planetoid ; glose : any of numerous small celestial bodies that move around the sun

### 221. `39b97cfa`

- mot français : « mégère » (nom)
- mot anglais : « termagant »
- indication jointe à la traduction : Femme méchante
- sens visé :
  - lemmes anglais : shrew, termagant
  - glose : a scolding nagging bad-tempered woman
  - hyperonyme : unpleasant woman, disagreeable woman ; glose : a woman who is an unpleasant person

### 222. `9aadd51c`

- mot français : « monsieur » (nom)
- mot anglais : « master »
- indication jointe à la traduction : Maître de maison
- sens visé :
  - lemmes anglais : maestro, master
  - glose : an artist of consummate skill; "a master of the violin"; "one of the old masters"
  - hyperonyme : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination

### 223. `23b5f112`

- mot français : « enseignement » (nom)
- mot anglais : « instruction »
- indication jointe à la traduction : Action de transmettre des connaissances à un élève
- sens visé :
  - lemmes anglais : education, instruction, teaching, pedagogy, didactics, educational activity
  - glose : the activities of educating or instructing; activities that impart knowledge or skill; "he received no formal education"; "our instruction was carefully programmed"; "good classroom teaching is seldom rewarded"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 224. `8e33af7e`

- mot français : « histoire » (nom)
- mot anglais : « story »
- indication jointe à la traduction : Récit, aventure, conte
- sens visé :
  - lemmes anglais : report, news report, story, account, write up
  - glose : a short account of the news; "the report of his speech"; "the story was on the 11 o'clock news"; "the account of his speech that was given on the evening news made the governor furious"
  - hyperonyme : news ; glose : information reported in a newspaper or news magazine; "the news of my death was greatly exaggerated"

### 225. `e8c9f679`

- mot français : « abime » (nom)
- mot anglais : « gulf »
- indication jointe à la traduction : Gouffre très profond
- sens visé :
  - lemmes anglais : gulf, disconnect, disconnection
  - glose : an unbridgeable disparity (as from a failure of understanding); "he felt a gulf between himself and his former friends"; "there is a vast disconnect between public opinion and federal policy"
  - hyperonyme : disparity ; glose : inequality or difference in some respect

### 226. `74f70c7c`

- mot français : « boléro » (nom)
- mot anglais : « bolero »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bolero
  - glose : music written in the rhythm of the bolero dance
  - hyperonyme : dance music ; glose : music to dance to

### 227. `84b76d19`

- mot français : « exploration » (nom)
- mot anglais : « exploration »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : exploration, geographic expedition
  - glose : to travel for the purpose of discovery
  - hyperonyme : expedition ; glose : a journey organized for a particular purpose

### 228. `af03b232`

- mot français : « chaos » (nom)
- mot anglais : « disarray »
- indication jointe à la traduction : Confusion totale
- sens visé :
  - lemmes anglais : disarray, disorderliness
  - glose : untidiness (especially of clothing and appearance)
  - hyperonyme : untidiness, messiness ; glose : the trait of being untidy and messy

### 229. `2a190399`

- mot français : « mise » (nom)
- mot anglais : « ante »
- indication jointe à la traduction : Ce qu’on met au jeu ou dans une affaire
- sens visé :
  - lemmes anglais : ante
  - glose : (poker) the initial contribution that each player makes to the pot
  - hyperonyme : stake, stakes, bet, wager ; glose : the money risked on a gamble

### 230. `1b718779`

- mot français : « dédicace » (nom)
- mot anglais : « dedication »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : commitment, dedication
  - glose : a message that makes a pledge
  - hyperonyme : message, content, subject matter, substance ; glose : what a communication that is about something is about

### 231. `d194e8bd`

- mot français : « objectif » (nom)
- mot anglais : « aim »
- indication jointe à la traduction : But que l’on cherche à atteindre
- sens visé :
  - lemmes anglais : purpose, intent, intention, aim, design
  - glose : an anticipated outcome that is intended or that guides your planned actions; "his intent was to provide a new translation"; "good intentions are not enough"; "it was created with the conscious aim of answering immediate needs"; "he made no secret of his designs"
  - hyperonyme : goal, end ; glose : the state of affairs that a plan is intended to achieve and that (when achieved) terminates behavior intended to achieve it; "the ends justify the means"

### 232. `09f492e4`

- mot français : « girafe » (nom)
- mot anglais : « giraffe »
- indication jointe à la traduction : Animal
- sens visé :
  - lemmes anglais : giraffe, camelopard, Giraffa camelopardalis
  - glose : tallest living quadruped; having a spotted coat and small horns and very long neck and legs; of savannahs of tropical Africa
  - hyperonyme : ruminant ; glose : any of various cud-chewing hoofed mammals having a stomach divided into four (occasionally three) compartments

### 233. `a2627bea`

- mot français : « sauvetage » (nom)
- mot anglais : « save »
- indication jointe à la traduction : Baseball
- sens visé :
  - lemmes anglais : save
  - glose : (sports) the act of preventing the opposition from scoring; "the goalie made a brilliant save"; "the relief pitcher got credit for a save"
  - hyperonyme : prevention, bar ; glose : the act of preventing; "there was no bar against leaving"; "money was allocated to study the cause and prevention of influenza"

### 234. `3617ed67`

- mot français : « indulgence » (nom)
- mot anglais : « clemency »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : clemency, mercifulness, mercy
  - glose : leniency and compassion shown toward offenders by a person or agency charged with administering justice; "he threw himself on the mercy of the court"
  - hyperonyme : lenience, leniency ; glose : lightening a penalty or excusing from a chore by judges or parents or teachers

### 235. `e8e69519`

- mot français : « taux » (nom)
- mot anglais : « rate »
- indication jointe à la traduction : loyer de l’argent | somme à laquelle une personne est taxée | taux d’intérêt déterminé par le marché
- sens visé :
  - lemmes anglais : pace, rate
  - glose : the relative speed of progress or change; "he lived at a fast pace"; "he works at a great rate"; "the pace of events accelerated"
  - hyperonyme : temporal property ; glose : a property relating to time

### 236. `799ec95f`

- mot français : « ogre » (nom)
- mot anglais : « ogre »
- indication jointe à la traduction : Monstre, géant qui passe pour se nourrir de chair humaine
- sens visé :
  - lemmes anglais : monster, fiend, devil, demon, ogre
  - glose : a cruel wicked and inhuman person
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 237. `84c879ea`

- mot français : « commerçant » (nom)
- mot anglais : « tradesman »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : shopkeeper, tradesman, storekeeper, market keeper
  - glose : a merchant who owns or manages a shop
  - hyperonyme : merchant, merchandiser ; glose : a businessperson engaged in retail trade

### 238. `f7eedd78`

- mot français : « déficience » (nom)
- mot anglais : « impairment »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : disability, disablement, handicap, impairment
  - glose : the condition of being unable to perform as a consequence of physical or mental unfitness; "reading disability"; "hearing impairment"
  - hyperonyme : unfitness, softness ; glose : poor physical condition; being out of shape or out of condition (as from a life of ease and luxury)

### 239. `ef6b4451`

- mot français : « forme » (nom)
- mot anglais : « form »
- indication jointe à la traduction : Figure extérieure d’un corps, configuration d’une chose | Manière dont une chose est ou peut être faite, présentée, traitée | linguistique, morphologie | linguistique, sémantique
- sens visé :
  - lemmes anglais : form, variant, strain, var.
  - glose : (biology) a group of organisms within a species that differ in trivial ways from similar groups; "a new strain of microorganisms"
  - hyperonyme : taxonomic group, taxonomic category, taxon ; glose : animal or plant group having natural relations

### 240. `b736984d`

- mot français : « emplette » (nom)
- mot anglais : « buy »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : bargain, buy, steal
  - glose : an advantageous purchase; "she got a bargain at the auction"; "the stock was a real buy at that price"
  - hyperonyme : purchase ; glose : something acquired by purchase

### 241. `2bc889f4`

- mot français : « labeur » (nom)
- mot anglais : « labour »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : British Labour Party, Labour Party, Labour, Labor
  - glose : a political party formed in Great Britain in 1900; characterized by the promotion of labor's interests and formerly the socialization of key industries
  - hyperonyme : labor party, labour party ; glose : a left-of-center political party formed to represent the interest of ordinary working people

### 242. `50407644`

- mot français : « piste » (nom)
- mot anglais : « lead »
- indication jointe à la traduction : Ce qui aide à découvrir
- sens visé :
  - lemmes anglais : lead, lead-in, lede
  - glose : the introductory section of a story; "it was an amusing lead-in to a very serious matter"
  - hyperonyme : section, subdivision ; glose : a self-contained part of a larger composition (written or musical); "he always turns first to the business section"; "the history of this work is discussed in the next section"

### 243. `fd10288a`

- mot français : « turcie » (nom)
- mot anglais : « levee »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : levee
  - glose : a formal reception of visitors or guests (as at a royal court)
  - hyperonyme : reception ; glose : a formal party of people; as after a wedding

### 244. `a99c107c`

- mot français : « ascenseur » (nom)
- mot anglais : « lift »
- indication jointe à la traduction : Appareil mécanique (1) et
- sens visé :
  - lemmes anglais : aerodynamic lift, lift
  - glose : the component of the aerodynamic forces acting on an airfoil that opposes gravity
  - hyperonyme : aerodynamic force ; glose : forces acting on airfoils in motion relative to the air (or other gaseous fluids)

### 245. `0020ca9e`

- mot français : « arcane » (nom)
- mot anglais : « arcanum »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : secret, arcanum
  - glose : information known only to a special group; "the secret of Cajun cooking"
  - hyperonyme : information, info ; glose : a message received and understood

### 246. `267141d5`

- mot français : « rutabaga » (nom)
- mot anglais : « rutabaga »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : rutabaga, turnip cabbage, swede, Swedish turnip, rutabaga plant, Brassica napus napobrassica
  - glose : a cruciferous plant with a thick bulbous edible yellow root
  - hyperonyme : turnip plant ; glose : any of several widely cultivated plants having edible roots

