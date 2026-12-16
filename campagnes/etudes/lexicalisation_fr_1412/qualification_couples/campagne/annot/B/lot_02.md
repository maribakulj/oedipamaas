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

## Lot 2 sur 8

Éléments 116 à 230 de la feuille (115 dans ce lot). Réponds à tous, dans le fichier `reponses_lot_02.json`.

## Éléments (115)

### 116. `89261419`

- mot français : « règlement » (nom)
- sens proposé :
  - lemmes anglais : payment, defrayal, defrayment
  - glose : the act of paying money
  - hyperonyme : commerce, commercialism, mercantilism ; glose : transactions (sales and purchases) having the objective of supplying commodities (goods and services)

### 117. `d993ab31`

- mot français : « combustible fossile » (nom)
- sens proposé :
  - lemmes anglais : fossil fuel
  - glose : fuel consisting of the remains of organisms preserved in rocks in the earth's crust with high carbon and hydrogen content
  - hyperonyme : fuel ; glose : a substance that can be consumed to produce energy; "more fuel is needed during the winter months"; "they developed alternative fuels for aircraft"

### 118. `77846a25`

- mot français : « revenir » (verbe)
- sens proposé :
  - lemmes anglais : retort, come back, repay, return, riposte, rejoin
  - glose : answer back
  - hyperonyme : answer, reply, respond ; glose : react verbally; "She didn't want to answer"; "answer the question"; "We answered that we would accept the invitation"

### 119. `a854ab91`

- mot français : « rang » (nom)
- sens proposé :
  - lemmes anglais : ranking
  - glose : position on a scale in relation to others in a sport
  - hyperonyme : standing ; glose : social or financial or professional status or reputation; "of equal standing"; "a member in good standing"

### 120. `ab47aaeb`

- mot français : « agrément » (nom)
- sens proposé :
  - lemmes anglais : acclaim, acclamation, plaudits, plaudit, eclat
  - glose : enthusiastic approval; "the book met with modest acclaim"; "he acknowledged the plaudits of the crowd"; "they gave him more eclat than he really deserved"
  - hyperonyme : approval, commendation ; glose : a message expressing a favorable opinion; "words of approval seldom passed his lips"

### 121. `480ac24e`

- mot français : « motif » (nom)
- sens proposé :
  - lemmes anglais : cause, reason, grounds
  - glose : a justification for something existing or happening; "he had no cause to complain"; "they had good reason to rejoice"
  - hyperonyme : justification ; glose : a statement in explanation of some action or belief

### 122. `3269ff24`

- mot français : « égout » (nom)
- sens proposé :
  - lemmes anglais : sewer
  - glose : someone who sews; "a sewer of fine gowns"
  - hyperonyme : needleworker ; glose : someone who does work (as sewing or embroidery) with a needle

### 123. `ee8b1c5c`

- mot français : « processus » (nom)
- sens proposé :
  - lemmes anglais : process, cognitive process, mental process, operation, cognitive operation
  - glose : (psychology) the performance of some composite cognitive activity; an operation that affects mental contents; "the process of thinking"; "the cognitive operation of remembering"
  - hyperonyme : cognition, knowledge, noesis ; glose : the psychological result of perception and learning and reasoning

### 124. `37d39687`

- mot français : « mnémotechnique » (adjectif)
- sens proposé :
  - lemmes anglais : mnemonic, mnemotechnic, mnemotechnical
  - glose : of or relating to or involved the practice of aiding the memory; "mnemonic device"
  - hyperonyme : (aucun)

### 125. `450f77fc`

- mot français : « extension de nom de fichier » (nom)
- sens proposé :
  - lemmes anglais : extension, filename extension, file name extension
  - glose : a string of characters beginning with a period and followed by one or more letters; the optional second part of a PC computer filename; "most applications provide extensions for the files they create"; "most BASIC files use the filename extension .BAS"
  - hyperonyme : string ; glose : a linear sequence of symbols (characters or words or phrases)

### 126. `fdaebb0c`

- mot français : « connivence » (nom)
- sens proposé :
  - lemmes anglais : complicity
  - glose : guilt as an accomplice in a crime or offense
  - hyperonyme : guilt, guiltiness ; glose : the state of having committed an offense

### 127. `a64f712b`

- mot français : « colle » (nom)
- sens proposé :
  - lemmes anglais : detention
  - glose : a punishment in which a student must stay at school after others have gone home; "the detention of tardy pupils"
  - hyperonyme : punishment, penalty, penalization, penalisation ; glose : the act of punishing

### 128. `3e3b4c99`

- mot français : « exploitation laitière » (nom)
- sens proposé :
  - lemmes anglais : dairy, dairy farm
  - glose : a farm where dairy products are produced
  - hyperonyme : farm ; glose : workplace consisting of farm buildings and cultivated land as a unit; "it takes several people to work the farm"

### 129. `fafb2ff5`

- mot français : « dessus-de-lit » (nom)
- sens proposé :
  - lemmes anglais : bedspread, bedcover, bed cover, bed covering, counterpane, spread
  - glose : decorative cover for a bed
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 130. `d9e7080a`

- mot français : « indulgence » (nom)
- sens proposé :
  - lemmes anglais : clemency, mercifulness, mercy
  - glose : leniency and compassion shown toward offenders by a person or agency charged with administering justice; "he threw himself on the mercy of the court"
  - hyperonyme : lenience, leniency ; glose : lightening a penalty or excusing from a chore by judges or parents or teachers

### 131. `4ec74afe`

- mot français : « insouciance » (nom)
- sens proposé :
  - lemmes anglais : airiness, buoyancy
  - glose : the property of something weightless and insubstantial
  - hyperonyme : lightness, weightlessness ; glose : the property of being comparatively small in weight; "the lightness of balsa wood"

### 132. `1df7a3be`

- mot français : « gare » (nom)
- sens proposé :
  - lemmes anglais : station
  - glose : a facility equipped with special equipment and personnel for a particular purpose; "he started looking for a gas station"; "the train pulled into the station"
  - hyperonyme : facility, installation ; glose : a building or place that provides a particular service or is used for a particular industry; "the assembly plant is an enormous facility"

### 133. `f298b9a4`

- mot français : « celtis » (nom)
- sens proposé :
  - lemmes anglais : Celtis, genus Celtis
  - glose : large genus of trees and shrubs with berrylike fruit
  - hyperonyme : dicot genus, magnoliopsid genus ; glose : genus of flowering plants having two cotyledons (embryonic leaves) in the seed which usually appear at germination

### 134. `34378cd2`

- mot français : « darse » (verbe)
- sens proposé :
  - lemmes anglais : dock
  - glose : maneuver into a dock; "dock the ships"
  - hyperonyme : steer, maneuver, manoeuver, manoeuvre, direct, point, head, guide, channelize, channelise ; glose : direct the course; determine the direction of travelling

### 135. `f35157e8`

- mot français : « vulcain » (nom)
- sens proposé :
  - lemmes anglais : red admiral, Vanessa atalanta
  - glose : of temperate Europe and Asia; having black wings with red and white markings
  - hyperonyme : nymphalid, nymphalid butterfly, brush-footed butterfly, four-footed butterfly ; glose : medium to large butterflies found worldwide typically having brightly colored wings and much-reduced nonfunctional forelegs carried folded on the breast

### 136. `48c573e5`

- mot français : « épisode » (nom)
- sens proposé :
  - lemmes anglais : episode, installment, instalment
  - glose : a part of a broadcast serial
  - hyperonyme : broadcast, program, programme ; glose : a radio or television show; "did you see his program last night?"

### 137. `b419e3aa`

- mot français : « page » (nom)
- sens proposé :
  - lemmes anglais : Page, Thomas Nelson Page
  - glose : United States diplomat and writer about the Old South (1853-1922)
  - hyperonyme : (aucun)

### 138. `864a0448`

- mot français : « abime » (nom)
- sens proposé :
  - lemmes anglais : gulf, disconnect, disconnection
  - glose : an unbridgeable disparity (as from a failure of understanding); "he felt a gulf between himself and his former friends"; "there is a vast disconnect between public opinion and federal policy"
  - hyperonyme : disparity ; glose : inequality or difference in some respect

### 139. `1b108316`

- mot français : « plongée » (nom)
- sens proposé :
  - lemmes anglais : dip, plunge
  - glose : a brief swim in water
  - hyperonyme : swimming, swim ; glose : the act of swimming; "it was the swimming they enjoyed most": "they took a short swim in the pool"

### 140. `3d2ca584`

- mot français : « physique » (nom)
- sens proposé :
  - lemmes anglais : human body, physical body, material body, soma, build, figure, physique, anatomy, shape, bod, chassis, frame, form, flesh
  - glose : alternative names for the body of a human being; "Leonardo studied the human body"; "he has a strong physique"; "the spirit is willing but the flesh is weak"
  - hyperonyme : body, organic structure, physical structure ; glose : the entire structure of an organism (an animal, plant, or human being); "he felt as if his whole body were on fire"

### 141. `f809632f`

- mot français : « allusion » (nom)
- sens proposé :
  - lemmes anglais : hint, clue
  - glose : a slight indication
  - hyperonyme : indication, indicant ; glose : something that serves to indicate or suggest; "an indication of foul play"; "indications of strain"; "symptoms are the prime indicants of disease"

### 142. `ee1b5dd0`

- mot français : « Socinien / socinien » (nom)
- sens proposé :
  - lemmes anglais : Socinian
  - glose : an adherent of the teachings of Socinus; a Christian who rejects the divinity of Christ and the Trinity and original sin; influenced the development of Unitarian theology
  - hyperonyme : disciple, adherent ; glose : someone who believes and helps to spread the doctrine of another

### 143. `e70c39fd`

- mot français : « toucher » (verbe)
- sens proposé :
  - lemmes anglais : twiddle, fiddle with
  - glose : manipulate, as in a nervous or unconscious manner; "He twiddled his thumbs while waiting for the interview"
  - hyperonyme : manipulate ; glose : hold something in one's hands and move it

### 144. `48b8a155`

- mot français : « ascétisme » (nom)
- sens proposé :
  - lemmes anglais : asceticism, ascesis
  - glose : rigorous self-denial and active self-restraint
  - hyperonyme : self-denial, self-discipline, self-control ; glose : the act of denying yourself; controlling your impulses

### 145. `20218004`

- mot français : « journal » (nom)
- sens proposé :
  - lemmes anglais : journal
  - glose : the part of the axle contained by a bearing
  - hyperonyme : axle ; glose : a shaft on which a wheel rotates

### 146. `e6377bd4`

- mot français : « force aérienne » (nom)
- sens proposé :
  - lemmes anglais : air force, airforce
  - glose : the airborne branch of a country's armed forces
  - hyperonyme : military service, armed service, service ; glose : a force that is a branch of the armed forces

### 147. `4da0a525`

- mot français : « exil » (nom)
- sens proposé :
  - lemmes anglais : exile, expatriate, expat
  - glose : a person who is voluntarily absent from home or country; "American expatriates"
  - hyperonyme : absentee ; glose : one that is absent or not in residence

### 148. `ba2babca`

- mot français : « accommodation » (nom)
- sens proposé :
  - lemmes anglais : acclimatization, acclimatisation, acclimation
  - glose : adaptation to a new climate (a new temperature or altitude or environment)
  - hyperonyme : adaptation, adaption, adjustment ; glose : the process of adapting to something (such as environmental conditions)

### 149. `dcde6cc7`

- mot français : « marin » (nom)
- sens proposé :
  - lemmes anglais : sailor, crewman
  - glose : any member of a ship's crew
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills

### 150. `db7ec186`

- mot français : « cybernétique » (nom)
- sens proposé :
  - lemmes anglais : cybernetics
  - glose : (biology) the field of science concerned with processes of communication and control (especially the comparison of these processes in biological and artificial systems)
  - hyperonyme : information science, informatics, information processing, IP ; glose : the sciences concerned with gathering, manipulating, storing, retrieving, and classifying recorded information

### 151. `76fda21b`

- mot français : « barre » (nom)
- sens proposé :
  - lemmes anglais : wheel
  - glose : a simple machine consisting of a circular frame with spokes (or a solid disc) that can rotate on a shaft or axle (as in vehicles or other machines)
  - hyperonyme : machine, simple machine ; glose : a device for overcoming resistance at one point by applying force at some other point

### 152. `684b3353`

- mot français : « culte » (nom)
- sens proposé :
  - lemmes anglais : cult
  - glose : followers of an exclusive system of religious beliefs and practices
  - hyperonyme : religion, faith, organized religion ; glose : an institution to express belief in a divine power; "he was raised in the Baptist religion"; "a member of his own faith contradicted him"

### 153. `8db63032`

- mot français : « pas » (nom)
- sens proposé :
  - lemmes anglais : no
  - glose : a negative; "his no was loud and clear"
  - hyperonyme : negative ; glose : a reply of denial; "he answered in the negative"

### 154. `c22ef7f4`

- mot français : « dédicace » (nom)
- sens proposé :
  - lemmes anglais : commitment, dedication
  - glose : a message that makes a pledge
  - hyperonyme : message, content, subject matter, substance ; glose : what a communication that is about something is about

### 155. `2b89bd57`

- mot français : « radiofréquence » (nom)
- sens proposé :
  - lemmes anglais : radio frequency
  - glose : an electromagnetic wave frequency between audio and infrared
  - hyperonyme : frequency, frequence, oftenness ; glose : the number of occurrences within a given time period; "the frequency of modulation was 40 cycles per second"; "the frequency of his seizures increased as he grew older"

### 156. `ad20a8d0`

- mot français : « cinéma » (nom)
- sens proposé :
  - lemmes anglais : film, cinema, celluloid
  - glose : a medium that disseminates moving pictures; "theater pieces transferred to celluloid"; "this story would be good cinema"; "film coverage of sporting events"
  - hyperonyme : medium ; glose : a means or instrumentality for storing or communicating information

### 157. `5640e715`

- mot français : « mante religieuse » (nom)
- sens proposé :
  - lemmes anglais : praying mantis, praying mantid, Mantis religioso
  - glose : the common mantis
  - hyperonyme : mantis, mantid ; glose : predacious long-bodied large-eyed insect of warm regions; rests with forelimbs raised as in prayer

### 158. `145095f2`

- mot français : « cuvelage » (nom)
- sens proposé :
  - lemmes anglais : casing
  - glose : the outermost covering of a pneumatic tire
  - hyperonyme : covering ; glose : an artifact that covers something else (usually to protect or shelter or conceal it)

### 159. `eba76eb4`

- mot français : « rachat » (nom)
- sens proposé :
  - lemmes anglais : redemption, repurchase, buyback
  - glose : the act of purchasing back something previously sold
  - hyperonyme : purchase ; glose : the acquisition of something for payment; "they closed the purchase with a handshake"

### 160. `37a57d37`

- mot français : « transmettre » (verbe)
- sens proposé :
  - lemmes anglais : hand
  - glose : guide or conduct or usher somewhere; "hand the elderly lady into the taxi"
  - hyperonyme : lead, take, direct, conduct, guide ; glose : take somebody somewhere; "We lead him to our chief"; "can you take me to the main entrance?"; "He conducted us to the palace"

### 161. `6a4bc696`

- mot français : « œuf » (nom)
- sens proposé :
  - lemmes anglais : ovum, egg cell
  - glose : the female reproductive cell; the female gamete
  - hyperonyme : gamete ; glose : a mature sexual reproductive cell having a single set of unpaired chromosomes

### 162. `70e01d79`

- mot français : « fuite » (nom)
- sens proposé :
  - lemmes anglais : run, tally
  - glose : a score in baseball made by a runner touching all four bases safely; "the Yankees scored 3 runs in the bottom of the 9th"; "their first tally came in the 3rd inning"
  - hyperonyme : score ; glose : the act of scoring in a game or sport; "the winning score came with less than a minute left to play"

### 163. `184afecc`

- mot français : « trou » (nom)
- sens proposé :
  - lemmes anglais : fix, hole, jam, mess, muddle, pickle, kettle of fish
  - glose : informal terms for a difficult situation; "he got into a terrible fix"; "he made a muddle of his marriage"
  - hyperonyme : difficulty ; glose : a condition or state of affairs almost beyond one's ability to deal with and requiring great effort to bear or overcome; "grappling with financial difficulties"

### 164. `172e9a00`

- mot français : « ardeur » (nom)
- sens proposé :
  - lemmes anglais : love, passion
  - glose : any object of warm affection or devotion; "the theater was her first love"; "he has a passion for cock fighting";
  - hyperonyme : object ; glose : the focus of cognitions or feelings; "objects of thought"; "the object of my affection"

### 165. `2e76c5da`

- mot français : « insérer » (verbe)
- sens proposé :
  - lemmes anglais : slip in, stick in, sneak in, insert
  - glose : insert casually; "She slipped in a reference to her own work"
  - hyperonyme : add, append, supply ; glose : state or say further; "`It doesn't matter,' he supplied"

### 166. `5cd44494`

- mot français : « tribut » (nom)
- sens proposé :
  - lemmes anglais : cost
  - glose : the total spent for goods or services including money and time and labor
  - hyperonyme : outgo, spending, expenditure, outlay ; glose : money paid out; an amount spent

### 167. `36a29d35`

- mot français : « pièce » (nom)
- sens proposé :
  - lemmes anglais : Ward, Montgomery Ward, Aaron Montgomery Ward
  - glose : United States businessman who in 1872 established a successful mail-order business (1843-1913)
  - hyperonyme : (aucun)

### 168. `dfba6aa0`

- mot français : « remarque » (nom)
- sens proposé :
  - lemmes anglais : comment, commentary
  - glose : a written explanation or criticism or illustration that is added to a book or other textual material; "he wrote an extended comment on the proposal"
  - hyperonyme : statement ; glose : a message that is stated or declared; a communication (oral or written) setting forth particulars or facts etc; "according to his statement he was in London on that day"

### 169. `c9b08dc0`

- mot français : « récréation » (nom)
- sens proposé :
  - lemmes anglais : diversion, recreation
  - glose : an activity that diverts or amuses or stimulates; "scuba diving is provided as a diversion for tourists"; "for recreation he wrote poetry and solved crossword puzzles"; "drug abuse is often regarded as a form of recreation"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 170. `e948fd76`

- mot français : « chaîne de production » (nom)
- sens proposé :
  - lemmes anglais : production line, assembly line, line
  - glose : mechanical system in a factory whereby an article is conveyed through sites at which successive operations are performed on it
  - hyperonyme : mechanical system ; glose : a system of elements that interact on mechanical principles

### 171. `f9faf0bc`

- mot français : « permis » (nom)
- sens proposé :
  - lemmes anglais : dispensation
  - glose : a share that has been dispensed or distributed
  - hyperonyme : share, portion, part, percentage ; glose : assets belonging to or due to or contributed by an individual person or group; "he wanted his share in cash"

### 172. `80d392ca`

- mot français : « héroïne » (nom)
- sens proposé :
  - lemmes anglais : Hero
  - glose : (Greek mythology) priestess of Aphrodite who killed herself when her lover Leander drowned while trying to swim the Hellespont to see her
  - hyperonyme : (aucun)

### 173. `d2558b67`

- mot français : « bienveillance » (nom)
- sens proposé :
  - lemmes anglais : kindheartedness, kind-heartedness
  - glose : sympathy arising from a kind heart
  - hyperonyme : sympathy, fellow feeling ; glose : sharing the feelings of others (especially feelings of sorrow or anguish)

### 174. `7f885bfe`

- mot français : « canon » (nom)
- sens proposé :
  - lemmes anglais : round
  - glose : (often plural) a series of professional calls (usually in a set order); "the doctor goes on his rounds first thing every morning"; "the postman's rounds"; "we enjoyed our round of the local bars"
  - hyperonyme : call ; glose : a visit in an official or professional capacity; "the pastor's calls on his parishioners"; "the salesman's call on a customer"

### 175. `63099819`

- mot français : « feinte » (nom)
- sens proposé :
  - lemmes anglais : feint
  - glose : any distracting or deceptive maneuver (as a mock attack)
  - hyperonyme : maneuver, manoeuvre, tactical maneuver, tactical manoeuvre ; glose : a move made to gain a tactical end

### 176. `8e721362`

- mot français : « hyperpigmentation » (nom)
- sens proposé :
  - lemmes anglais : hyperpigmentation
  - glose : unusual darkening of the skin
  - hyperonyme : physical condition, physiological state, physiological condition ; glose : the condition or state of the body or bodily functions

### 177. `5063e195`

- mot français : « divergence » (nom)
- sens proposé :
  - lemmes anglais : separation
  - glose : the space where a division or parting occurs; "he hid in the separation between walls"
  - hyperonyme : space ; glose : an area reserved for some particular purpose; "the laboratory's floor space"

### 178. `a03bf916`

- mot français : « épaule » (nom)
- sens proposé :
  - lemmes anglais : shoulder
  - glose : the part of a garment that covers or fits over the shoulder; "an ornamental gold braid on the shoulder of his uniform"
  - hyperonyme : cloth covering ; glose : a covering made of cloth

### 179. `cb49322e`

- mot français : « zilch » (nom)
- sens proposé :
  - lemmes anglais : nothing, nil, nix, nada, null, aught, cipher, cypher, goose egg, naught, zero, zilch, zip, zippo
  - glose : a quantity of no importance; "it looked like nothing I had ever seen before"; "reduced to nil all the work we had done"; "we racked up a pathetic goose egg"; "it was all for naught"; "I didn't hear zilch about it"
  - hyperonyme : relative quantity ; glose : a quantity relative to some purpose

### 180. `896b97bc`

- mot français : « tycoon » (nom)
- sens proposé :
  - lemmes anglais : baron, big businessman, business leader, king, magnate, mogul, power, top executive, tycoon
  - glose : a very wealthy or powerful businessman; "an oil baron"
  - hyperonyme : businessman, man of affairs ; glose : a person engaged in commercial or industrial business (especially an owner or executive)

### 181. `f75dac8b`

- mot français : « nature » (nom)
- sens proposé :
  - lemmes anglais : character, reference, character reference
  - glose : a formal recommendation by a former employer to a potential future employer describing the person's qualifications and dependability; "requests for character references are all too often answered evasively"
  - hyperonyme : recommendation, testimonial, good word ; glose : something that recommends (or expresses commendation of) a person or thing as worthy or desirable

### 182. `ed4e6960`

- mot français : « grimace » (verbe)
- sens proposé :
  - lemmes anglais : grimace, make a face, pull a face
  - glose : contort the face to indicate a certain mental or emotional state; "He grimaced when he saw the amount of homework he had to do"
  - hyperonyme : communicate, intercommunicate ; glose : transmit thoughts or feelings; "He communicated his anxieties to the psychiatrist"

### 183. `b17787d2`

- mot français : « collège » (nom)
- sens proposé :
  - lemmes anglais : senior high school, senior high, high, highschool, high school
  - glose : a public secondary school usually including grades 9 through 12; "he goes to the neighborhood highschool"
  - hyperonyme : secondary school, lyceum, lycee, Gymnasium, middle school ; glose : a school for students intermediate between elementary school and college; usually grades 9 to 12

### 184. `f18cc87e`

- mot français : « même » (adjectif)
- sens proposé :
  - lemmes anglais : like, same
  - glose : equal in amount or value; "like amounts"; "equivalent amounts"; "the same amount"; "gave one six blows and the other a like number"; "the same number"
  - hyperonyme : (aucun)

### 185. `4c08ff4e`

- mot français : « voilement » (nom)
- sens proposé :
  - lemmes anglais : warp, buckle
  - glose : a shape distorted by twisting or folding
  - hyperonyme : distorted shape, distortion ; glose : a shape resulting from distortion

### 186. `1d9dbefd`

- mot français : « faible » (adjectif)
- sens proposé :
  - lemmes anglais : humble, low, lowly, modest, small
  - glose : low or inferior in station or quality; "a humble cottage"; "a lowly parish priest"; "a modest man of the people"; "small beginnings"
  - sens voisin (adjectif proche) : inferior ; glose : of or characteristic of low rank or importance

### 187. `0fdb62c0`

- mot français : « réalisateur » (nom)
- sens proposé :
  - lemmes anglais : director, theater director, theatre director
  - glose : someone who supervises the actors and directs the action in the production of a show
  - hyperonyme : supervisor ; glose : one who supervises or has charge and direction of

### 188. `5c641062`

- mot français : « inspection » (nom)
- sens proposé :
  - lemmes anglais : inspection, review
  - glose : a formal or official examination; "the platoon stood ready for review"; "we had to wait for the inspection before we could use the elevator"
  - hyperonyme : examination, scrutiny ; glose : the act of examining something closely (as for mistakes)

### 189. `3fdf5345`

- mot français : « Jonas » (nom)
- sens proposé :
  - lemmes anglais : Jonah
  - glose : (Old Testament) Jonah did not wish to become a prophet so God caused a great storm to throw him overboard from a ship; he was saved by being swallowed by a whale that vomited him out onto dry land
  - hyperonyme : (aucun)

### 190. `f932c153`

- mot français : « abîme » (nom)
- sens proposé :
  - lemmes anglais : black hole
  - glose : a region of space resulting from the collapse of a star; extremely high gravitational field
  - hyperonyme : region, part ; glose : the extended spatial location of something; "the farming regions of France"; "religions in all parts of the world"; "regions of outer space"

### 191. `17a8c06a`

- mot français : « navet » (nom)
- sens proposé :
  - lemmes anglais : joker, turkey
  - glose : a person who does something thoughtless or annoying; "some joker is blocking the driveway"
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 192. `97e8592c`

- mot français : « Junior / junior » (nom)
- sens proposé :
  - lemmes anglais : Junior, Jr, Jnr
  - glose : a son who has the same first name as his father
  - hyperonyme : son, boy ; glose : a male human offspring; "their son became a famous judge"; "his boy is taller than he is"

### 193. `9b584592`

- mot français : « suffoquer » (verbe)
- sens proposé :
  - lemmes anglais : suffocate, stifle, asphyxiate, choke
  - glose : impair the respiration of or obstruct the air passage of; "The foul air was slowly suffocating the children"
  - hyperonyme : obstruct, obturate, impede, occlude, jam, block, close up ; glose : block passage through; "obstruct the path"

### 194. `035e55e9`

- mot français : « quart » (adjectif)
- sens proposé :
  - lemmes anglais : fourth, 4th, quaternary
  - glose : coming next after the third and just before the fifth in position or time or degree or magnitude; "the quaternary period of geologic time extends from the end of the tertiary period to the present"
  - sens voisin (adjectif proche) : ordinal ; glose : being or denoting a numerical order in a series; "ordinal numbers"; "held an ordinal rank of seventh"

### 195. `f7fa3c4f`

- mot français : « emplette » (nom)
- sens proposé :
  - lemmes anglais : bargain, buy, steal
  - glose : an advantageous purchase; "she got a bargain at the auction"; "the stock was a real buy at that price"
  - hyperonyme : purchase ; glose : something acquired by purchase

### 196. `5216a6fe`

- mot français : « point » (verbe)
- sens proposé :
  - lemmes anglais : sharpen, taper, point
  - glose : give a point to; "The candles are tapered"
  - hyperonyme : change shape, change form, deform ; glose : assume a different shape or form

### 197. `7dda2382`

- mot français : « terrestre » (adjectif)
- sens proposé :
  - lemmes anglais : sublunar, sublunary, terrestrial
  - glose : of this earth; "transcendental motives for sublunary actions"; "fleeting sublunary pleasures"; "the nearest to an angelic being that treads this terrestrial ball"
  - sens voisin (adjectif proche) : earthly ; glose : of or belonging to or characteristic of this earth as distinguished from heaven; "earthly beings"; "believed that our earthly life is all that matters"; "earthly love"; "our earthly home"

### 198. `da3c3044`

- mot français : « exemple » (nom)
- sens proposé :
  - lemmes anglais : sample
  - glose : all or part of a natural object that is collected and preserved as an example of its class
  - hyperonyme : natural object ; glose : an object occurring naturally; not made by man

### 199. `df02bf87`

- mot français : « donner » (verbe)
- sens proposé :
  - lemmes anglais : confer, confabulate, confab, consult
  - glose : have a conference in order to talk something over; "We conferred about a plan of action"
  - hyperonyme : hash out, discuss, talk over ; glose : speak with others about (something); talk (something) over in detail; have a discussion; "We discussed our household budget"

### 200. `4a83e9a2`

- mot français : « attitude » (nom)
- sens proposé :
  - lemmes anglais : position, stance, posture
  - glose : a rationalized mental attitude
  - hyperonyme : attitude, mental attitude ; glose : a complex mental state involving beliefs and feelings and values and dispositions to act in certain ways; "he had the attitude that work was fun"

### 201. `483f09ff`

- mot français : « bécasseau maubèche » (nom)
- sens proposé :
  - lemmes anglais : knot
  - glose : a hard cross-grained round piece of wood in a board where a branch emerged; "the saw buckled when it hit a knot"
  - hyperonyme : wood ; glose : the hard fibrous lignified substance under the bark of trees

### 202. `77af290d`

- mot français : « adorateur » (nom)
- sens proposé :
  - lemmes anglais : worshiper, worshipper
  - glose : someone who admires too much to recognize faults
  - hyperonyme : admirer, adorer ; glose : someone who admires a young woman; "she had many admirers"

### 203. `582a79c7`

- mot français : « amphisbène » (nom)
- sens proposé :
  - lemmes anglais : Amphisbaena, genus Amphisbaena, Amphisbaenia, genus Amphisbaenia
  - glose : type genus of the Amphisbaenidae
  - hyperonyme : reptile genus ; glose : a genus of reptiles

### 204. `0faded8b`

- mot français : « militaire » (nom)
- sens proposé :
  - lemmes anglais : military, armed forces, armed services, military machine, war machine
  - glose : the military forces of a nation; "their military is the largest in the region"; "the military machine is the same one we faced in 1991 but now it is weaker"
  - hyperonyme : force, personnel ; glose : group of people willing to obey orders; "a public force is necessary to give security to the rights of citizens"

### 205. `adf2e12d`

- mot français : « cercle » (nom)
- sens proposé :
  - lemmes anglais : round
  - glose : an outburst of applause; "there was a round of applause"
  - hyperonyme : applause, hand clapping, clapping ; glose : a demonstration of approval by clapping the hands together

### 206. `ca891410`

- mot français : « Avril / avril » (nom)
- sens proposé :
  - lemmes anglais : April, Apr
  - glose : the month following March and preceding May
  - hyperonyme : Gregorian calendar month ; glose : a month in the Gregorian calendar

### 207. `6a0a2129`

- mot français : « cadenas » (verbe)
- sens proposé :
  - lemmes anglais : lock, interlock, interlace
  - glose : hold in a locking position; "He locked his hands around her neck"
  - hyperonyme : hold, take hold ; glose : have or hold in one's hands or grip; "Hold this bowl for a moment, please"; "A crazy idea took hold of him"

### 208. `3843e641`

- mot français : « furcula » (nom)
- sens proposé :
  - lemmes anglais : wishbone, wishing bone
  - glose : the furcula of a domestic fowl
  - hyperonyme : furcula ; glose : a forked bone formed by the fusion of the clavicles of most birds

### 209. `629ff813`

- mot français : « sabbat » (nom)
- sens proposé :
  - lemmes anglais : Sabbath
  - glose : a day of rest and worship: Sunday for most Christians; Saturday for the Jews and a few Christians; Friday for Muslims
  - hyperonyme : rest day, day of rest ; glose : a day set aside for rest

### 210. `5281e065`

- mot français : « cinétique » (adjectif)
- sens proposé :
  - lemmes anglais : energizing, energising, kinetic
  - glose : supplying motive force; "the complex civilization of which Rome was the kinetic center"- H.O.Taylor
  - sens voisin (adjectif proche) : dynamic, dynamical ; glose : characterized by action or forcefulness or force of personality; "a dynamic market"; "a dynamic speaker"; "the dynamic president of the firm"

### 211. `3c75016d`

- mot français : « attarder » (verbe)
- sens proposé :
  - lemmes anglais : loiter, lounge, footle, lollygag, loaf, lallygag, hang around, mess about, tarry, linger, lurk, mill about, mill around
  - glose : be about; "The high school students like to loiter in the Central Square"; "Who is this man that is hanging around the department?"
  - hyperonyme : be ; glose : have the quality of being; (copula, used with an adjective or a predicate noun); "John is rich"; "This is not a good answer"

### 212. `ea969846`

- mot français : « intérieur » (adjectif)
- sens proposé :
  - lemmes anglais : inward
  - glose : relating to or existing in the mind or thoughts; "a concern with inward reflections"
  - sens voisin (adjectif proche) : indwelling ; glose : existing or residing as an inner activating spirit or force or principle; "an indwelling divinity"; "an indwelling goodness"

### 213. `13772d51`

- mot français : « labeur » (nom)
- sens proposé :
  - lemmes anglais : British Labour Party, Labour Party, Labour, Labor
  - glose : a political party formed in Great Britain in 1900; characterized by the promotion of labor's interests and formerly the socialization of key industries
  - hyperonyme : labor party, labour party ; glose : a left-of-center political party formed to represent the interest of ordinary working people

### 214. `17667c2c`

- mot français : « sinus » (nom)
- sens proposé :
  - lemmes anglais : sine, sin
  - glose : ratio of the length of the side opposite the given angle to the length of the hypotenuse of a right-angled triangle
  - hyperonyme : trigonometric function, circular function ; glose : function of an angle expressed as a ratio of the length of the sides of right-angled triangle containing the angle

### 215. `eb37e728`

- mot français : « constipation » (nom)
- sens proposé :
  - lemmes anglais : constipation, irregularity
  - glose : irregular and infrequent or difficult evacuation of the bowels; can be a symptom of intestinal obstruction or diverticulitis
  - hyperonyme : symptom ; glose : (medicine) any sensation or change in bodily function that is experienced by a patient and is associated with a particular disease

### 216. `6c4f5731`

- mot français : « petit » (adjectif)
- sens proposé :
  - lemmes anglais : microscopic, microscopical
  - glose : visible under a microscope; using a microscope
  - sens voisin (adjectif proche) : visible, seeable ; glose : capable of being seen; or open to easy view; "a visible object"; "visible stars"; "mountains visible in the distance"; "a visible change of expression"; "visible files"

### 217. `fc5996bb`

- mot français : « batterie de cuisine » (nom)
- sens proposé :
  - lemmes anglais : cooking utensil, cookware
  - glose : a kitchen utensil made of material that does not melt easily; used for cooking
  - hyperonyme : kitchen utensil ; glose : a utensil used in preparing food

### 218. `223e7d66`

- mot français : « atmosphère » (nom)
- sens proposé :
  - lemmes anglais : air, airwave
  - glose : medium for radio and television broadcasting; "the program was on the air from 9 til midnight"; "the president used the airwaves to take his message to the people"
  - hyperonyme : medium ; glose : an intervening substance through which signals can travel as a means for communication

### 219. `c1f87209`

- mot français : « tasse » (nom)
- sens proposé :
  - lemmes anglais : cup
  - glose : a punch served in a pitcher instead of a punch bowl
  - hyperonyme : punch ; glose : an iced mixed drink usually containing alcohol and prepared for multiple servings; normally served in a punch bowl

### 220. `c258956d`

- mot français : « ficelle » (nom)
- sens proposé :
  - lemmes anglais : Strand
  - glose : a street in west central London famous for its theaters and hotels
  - hyperonyme : (aucun)

### 221. `16bc7fbd`

- mot français : « casse-pied » (nom)
- sens proposé :
  - lemmes anglais : gadfly
  - glose : any of various large flies that annoy livestock
  - hyperonyme : fly ; glose : two-winged insects characterized by active flight

### 222. `6cb1996b`

- mot français : « subversive » (nom)
- sens proposé :
  - lemmes anglais : revolutionist, revolutionary, subversive, subverter
  - glose : a radical supporter of political or social revolution
  - hyperonyme : radical ; glose : a person who has radical ideas or opinions

### 223. `c432dab3`

- mot français : « recherche » (nom)
- sens proposé :
  - lemmes anglais : pursuit, pursuance, quest
  - glose : a search for an alternative that meets cognitive criteria; "the pursuit of love"; "life is more than the pursuance of fame"; "a quest for wealth"
  - hyperonyme : search ; glose : the examination of alternative hypotheses; "his search for a move that would avoid checkmate was unsuccessful"

### 224. `2da0bd9a`

- mot français : « outrage » (nom)
- sens proposé :
  - lemmes anglais : contempt
  - glose : a willful disobedience to or disrespect for the authority of a court or legislative body
  - hyperonyme : disobedience, noncompliance ; glose : the failure to obey

### 225. `d9215d08`

- mot français : « gouffre » (nom)
- sens proposé :
  - lemmes anglais : pit, cavity
  - glose : a sizeable hole (usually in the ground); "they dug a pit to bury the body"
  - hyperonyme : hole, hollow ; glose : a depression hollowed out of solid matter

### 226. `d8a62e50`

- mot français : « attribut » (nom)
- sens proposé :
  - lemmes anglais : complement
  - glose : one of a series of enzymes in the blood serum that are part of the immune response
  - hyperonyme : enzyme ; glose : any of several complex proteins that are produced by cells and act as catalysts in specific biochemical reactions

### 227. `fe9377cd`

- mot français : « absorption » (nom)
- sens proposé :
  - lemmes anglais : pickings, taking
  - glose : the act of someone who picks up or takes something; "the pickings were easy"; "clothing could be had for the taking"
  - hyperonyme : action ; glose : something done (usually as opposed to something said); "there were stories of murders and other unnatural actions"

### 228. `94e3d970`

- mot français : « appeler » (verbe)
- sens proposé :
  - lemmes anglais : name, identify
  - glose : give the name or identifying characteristics of; refer to by name or some other identifying characteristic property; "Many senators were named in connection with the scandal"; "The almanac identifies the auspicious months"
  - hyperonyme : denote, refer ; glose : have as a meaning; "`multi-' denotes `many' "

### 229. `ab342a41`

- mot français : « sexe » (nom)
- sens proposé :
  - lemmes anglais : sexual activity, sexual practice, sex, sex activity
  - glose : activities associated with sexual intercourse; "they had sex in the back seat"
  - hyperonyme : bodily process, body process, bodily function, activity ; glose : an organic process that takes place in the body; "respiratory activity"

### 230. `cf500590`

- mot français : « témoigner » (verbe)
- sens proposé :
  - lemmes anglais : testify, attest, take the stand, bear witness
  - glose : give testimony in a court of law
  - hyperonyme : declare ; glose : state emphatically and authoritatively; "He declared that he needed more money to carry out the task he was charged with"

