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

### 116. `f70d54ce`

- mot français : « maracas » (nom)
- sens proposé :
  - lemmes anglais : bones, castanets, clappers, finger cymbals
  - glose : a percussion instrument consisting of a pair of hollow pieces of wood or bone (usually held between the thumb and fingers) that are made to click together (as by Spanish dancers) in rhythm with the dance
  - hyperonyme : percussion instrument, percussive instrument ; glose : a musical instrument in which the sound is produced by one object striking another

### 117. `6ddf1c77`

- mot français : « objectif » (nom)
- sens proposé :
  - lemmes anglais : goal, end
  - glose : the state of affairs that a plan is intended to achieve and that (when achieved) terminates behavior intended to achieve it; "the ends justify the means"
  - hyperonyme : content, cognitive content, mental object ; glose : the sum or range of what has been perceived, discovered, or learned

### 118. `e2e02fa1`

- mot français : « jeter » (verbe)
- sens proposé :
  - lemmes anglais : cough up, pony up, spit up
  - glose : give reluctantly; "He coughed up some money for his children's tuition"
  - hyperonyme : give ; glose : transfer possession of something concrete or abstract to somebody; "I gave her my money"; "can you give me lessons?"; "She gave the children lots of love and tender loving care"

### 119. `263758c6`

- mot français : « scandale » (nom)
- sens proposé :
  - lemmes anglais : stumbling block
  - glose : any obstacle or impediment
  - hyperonyme : obstacle ; glose : an obstruction that stands in the way (and must be removed or surmounted or circumvented)

### 120. `001c2a8b`

- mot français : « continuer » (verbe)
- sens proposé :
  - lemmes anglais : restrain, keep, keep back, hold back
  - glose : keep under control; keep in check; "suppress a smile"; "Keep your temper"; "keep your cool"
  - hyperonyme : inhibit, bottle up, suppress ; glose : control and refrain from showing; of emotions, desires, impulses, or behavior

### 121. `3caca83f`

- mot français : « impression » (nom)
- sens proposé :
  - lemmes anglais : impression
  - glose : the act of pressing one thing on or into the surface of another; "he watched the impression of the seal on the hot wax"
  - hyperonyme : press, pressure, pressing ; glose : the act of pressing; the exertion of pressure; "he gave the button a press"; "he used pressure to stop the bleeding"; "at the pressing of a button"

### 122. `adfd10b8`

- mot français : « forme » (nom)
- sens proposé :
  - lemmes anglais : form, variant, strain, var.
  - glose : (biology) a group of organisms within a species that differ in trivial ways from similar groups; "a new strain of microorganisms"
  - hyperonyme : taxonomic group, taxonomic category, taxon ; glose : animal or plant group having natural relations

### 123. `af345222`

- mot français : « continuation » (nom)
- sens proposé :
  - lemmes anglais : continuance, continuation
  - glose : the act of continuing an activity without interruption
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 124. `1a65489a`

- mot français : « mallette » (nom)
- sens proposé :
  - lemmes anglais : briefcase
  - glose : a case with a handle; for carrying papers or files or books
  - hyperonyme : case ; glose : a portable container for carrying several objects; "the musicians left their instrument cases backstage"

### 125. `31223706`

- mot français : « assistance » (nom)
- sens proposé :
  - lemmes anglais : Service, Robert William Service
  - glose : Canadian writer (born in England) who wrote about life in the Yukon Territory (1874-1958)
  - hyperonyme : (aucun)

### 126. `4cbfa1b9`

- mot français : « saucisse » (nom)
- sens proposé :
  - lemmes anglais : banger
  - glose : (British informal) pork sausage
  - hyperonyme : pork sausage ; glose : sausage containing pork

### 127. `975c8ddc`

- mot français : « Renaissance / renaissance » (nom)
- sens proposé :
  - lemmes anglais : Renaissance, Renascence
  - glose : the period of European history at the close of the Middle Ages and the rise of the modern world; a cultural rebirth from the 14th through the middle of the 17th centuries
  - hyperonyme : (aucun)

### 128. `13e1928c`

- mot français : « charrette » (nom)
- sens proposé :
  - lemmes anglais : streetcar, tram, tramcar, trolley, trolley car
  - glose : a wheeled vehicle that runs on rails and is propelled by electricity
  - hyperonyme : self-propelled vehicle ; glose : a wheeled vehicle that carries in itself a means of propulsion

### 129. `e2c91bd9`

- mot français : « suçon » (nom)
- sens proposé :
  - lemmes anglais : hickey, love bite
  - glose : a temporary red mark on a person's skin resulting from kissing or sucking by their lover
  - hyperonyme : erythema ; glose : abnormal redness of the skin resulting from dilation of blood vessels (as in sunburn or inflammation)

### 130. `555dfb27`

- mot français : « faisceau » (nom)
- sens proposé :
  - lemmes anglais : package, bundle, packet, parcel
  - glose : a collection of things wrapped or boxed together
  - hyperonyme : collection, aggregation, accumulation, assemblage ; glose : several things grouped together or considered as a whole

### 131. `f68be291`

- mot français : « métaphysique » (adjectif)
- sens proposé :
  - lemmes anglais : metaphysical
  - glose : highly abstract and overly theoretical; "metaphysical reasoning"
  - sens voisin (adjectif proche) : theoretical, theoretic ; glose : concerned primarily with theories or hypotheses rather than practical considerations; "theoretical science"

### 132. `a64f712b`

- mot français : « colle » (nom)
- sens proposé :
  - lemmes anglais : detention
  - glose : a punishment in which a student must stay at school after others have gone home; "the detention of tardy pupils"
  - hyperonyme : punishment, penalty, penalization, penalisation ; glose : the act of punishing

### 133. `8bc378ad`

- mot français : « cabane » (nom)
- sens proposé :
  - lemmes anglais : shed
  - glose : an outbuilding with a single story; used for shelter or storage
  - hyperonyme : outbuilding ; glose : a building that is subordinate to and separate from a main building

### 134. `ed6ec13c`

- mot français : « dissident » (adjectif)
- sens proposé :
  - lemmes anglais : dissident, heretical, heterodox
  - glose : characterized by departure from accepted beliefs or standards
  - sens voisin (adjectif proche) : unorthodox ; glose : breaking with convention or tradition; "an unorthodox lifestyle"

### 135. `eb0cabe6`

- mot français : « charbon » (verbe)
- sens proposé :
  - lemmes anglais : coal
  - glose : take in coal; "The big ship coaled"
  - hyperonyme : take in, gather in ; glose : fold up; "take in the sails"

### 136. `d499fc2b`

- mot français : « platine » (nom)
- sens proposé :
  - lemmes anglais : platter
  - glose : a large shallow dish used for serving food
  - hyperonyme : flatware ; glose : tableware that is relatively flat and fashioned as a single piece

### 137. `8b43af00`

- mot français : « plume » (nom)
- sens proposé :
  - lemmes anglais : plume
  - glose : a feather or cluster of feathers worn as an ornament
  - hyperonyme : adornment ; glose : a decoration of color or interest that is added to relieve plainness

### 138. `90ad369e`

- mot français : « détruire » (verbe)
- sens proposé :
  - lemmes anglais : destroy, destruct
  - glose : do away with, cause the destruction or undoing of; "The fire destroyed the house"
  - hyperonyme : unmake, undo ; glose : deprive of certain characteristics

### 139. `c70cfd2b`

- mot français : « répertoire » (nom)
- sens proposé :
  - lemmes anglais : directory
  - glose : an alphabetical list of names and addresses
  - hyperonyme : reference book, reference, reference work, book of facts ; glose : a book to which you can refer for authoritative facts; "he contributed articles to the basic reference work on that topic"

### 140. `b325ee51`

- mot français : « être d'accord » (verbe)
- sens proposé :
  - lemmes anglais : agree
  - glose : be agreeable or suitable; "White wine doesn't agree with me"
  - hyperonyme : suit ; glose : be agreeable or acceptable; "This time suits me"

### 141. `c9f9d8bf`

- mot français : « croix » (verbe)
- sens proposé :
  - lemmes anglais : intersect, cross
  - glose : meet at a point
  - hyperonyme : meet, run into, encounter, run across, come across, see ; glose : come together; "I'll probably see you at the meeting"; "How nice to see you again!"

### 142. `7ff62d0f`

- mot français : « courge » (nom)
- sens proposé :
  - lemmes anglais : squash, squash vine
  - glose : any of numerous annual trailing plants of the genus Cucurbita grown for their fleshy edible fruits
  - hyperonyme : vine ; glose : a plant with a weak stem that derives support from climbing, twining, or creeping along a surface

### 143. `74ef82ce`

- mot français : « suite » (nom)
- sens proposé :
  - lemmes anglais : sequence
  - glose : several repetitions of a melodic phrase in different keys
  - hyperonyme : repeat, repetition ; glose : an event that repeats; "the events today were a repeat of yesterday's"

### 144. `6c4b44c3`

- mot français : « statut » (nom)
- sens proposé :
  - lemmes anglais : article, clause
  - glose : a separate section of a legal document (as a statute or contract or will)
  - hyperonyme : section, subdivision ; glose : a self-contained part of a larger composition (written or musical); "he always turns first to the business section"; "the history of this work is discussed in the next section"

### 145. `fed15206`

- mot français : « terme » (nom)
- sens proposé :
  - lemmes anglais : formula, expression
  - glose : a group of symbols that make a mathematical statement
  - hyperonyme : mathematical statement ; glose : a statement of a mathematical relation

### 146. `5b049beb`

- mot français : « inimitié » (nom)
- sens proposé :
  - lemmes anglais : feud
  - glose : a bitter quarrel between two parties
  - hyperonyme : conflict, struggle, battle ; glose : an open clash between two opposing groups (or individuals); "the harder the conflict the more glorious the triumph"--Thomas Paine; "police tried to control the battle between the pro- and anti-abortion mobs"

### 147. `74f40290`

- mot français : « mise » (nom)
- sens proposé :
  - lemmes anglais : ante
  - glose : (poker) the initial contribution that each player makes to the pot
  - hyperonyme : stake, stakes, bet, wager ; glose : the money risked on a gamble

### 148. `2261c46e`

- mot français : « astérie » (nom)
- sens proposé :
  - lemmes anglais : asteroid
  - glose : any of numerous small celestial bodies composed of rock and metal that move around the sun (mainly between the orbits of Mars and Jupiter)
  - hyperonyme : minor planet, planetoid ; glose : any of numerous small celestial bodies that move around the sun

### 149. `db38cd5f`

- mot français : « lurcher » (nom)
- sens proposé :
  - lemmes anglais : lurker, skulker, lurcher
  - glose : someone waiting in concealment
  - hyperonyme : waiter ; glose : a person who waits or awaits

### 150. `ba8e4015`

- mot français : « avènement » (nom)
- sens proposé :
  - lemmes anglais : approach, approaching, coming
  - glose : the temporal property of becoming nearer in time; "the approach of winter"
  - hyperonyme : timing ; glose : the time when something happens

### 151. `e556ac18`

- mot français : « fils de pute » (nom)
- sens proposé :
  - lemmes anglais : asshole, bastard, cocksucker, dickhead, shit, mother fucker, motherfucker, prick, whoreson, son of a bitch, SOB
  - glose : insulting terms of address for people who are stupid or irritating or ridiculous
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 152. `9212a3d6`

- mot français : « roche » (nom)
- sens proposé :
  - lemmes anglais : Rock, John Rock
  - glose : United States gynecologist and devout Catholic who conducted the first clinical trials of the oral contraceptive pill (1890-1984)
  - hyperonyme : (aucun)

### 153. `af58f132`

- mot français : « spacieux » (adjectif)
- sens proposé :
  - lemmes anglais : roomy, spacious
  - glose : (of buildings and rooms) having ample space; "a roomy but sparsely furnished apartment"; "a spacious ballroom"
  - sens voisin (adjectif proche) : commodious, convenient ; glose : large and roomy (`convenient' is archaic in this sense); "a commodious harbor"; "a commodious building suitable for conventions"

### 154. `7cd0e921`

- mot français : « météo » (nom)
- sens proposé :
  - lemmes anglais : meteorology
  - glose : the earth science dealing with phenomena of the atmosphere (especially weather)
  - hyperonyme : earth science ; glose : any of the sciences that deal with the earth or its parts

### 155. `140e2448`

- mot français : « Nabuchodonosor II » (nom)
- sens proposé :
  - lemmes anglais : Nebuchadnezzar, Nebuchadnezzar II, Nebuchadrezzar, Nebuchadrezzar II
  - glose : (Old Testament) king of Chaldea who captured and destroyed Jerusalem and exiled the Israelites to Babylonia (630?-562 BC)
  - hyperonyme : (aucun)

### 156. `2f9bebaf`

- mot français : « méthode » (nom)
- sens proposé :
  - lemmes anglais : proficiency, technique
  - glose : skillfulness in the command of fundamentals deriving from practice and familiarity; "practice greatly improves proficiency"
  - hyperonyme : skillfulness ; glose : the state of being cognitively skillful

### 157. `d682b05e`

- mot français : « transmission » (nom)
- sens proposé :
  - lemmes anglais : transmission
  - glose : communication by means of transmitted signals
  - hyperonyme : communication, communicating ; glose : the activity of communicating; the activity of conveying information; "they could not act without official communication from Moscow"

### 158. `63b56df2`

- mot français : « maison » (nom)
- sens proposé :
  - lemmes anglais : home, nursing home, rest home
  - glose : an institution where people are cared for; "a home for the elderly"
  - hyperonyme : institution ; glose : an establishment consisting of a building or complex of buildings where an organization for the promotion of some cause is situated

### 159. `ec57eb50`

- mot français : « couvre-lit » (nom)
- sens proposé :
  - lemmes anglais : quilt, comforter, comfort, puff
  - glose : bedding made of two layers of cloth filled with stuffing and stitched together
  - hyperonyme : bedclothes, bed clothing, bedding ; glose : coverings that are used on a bed

### 160. `c8015ffd`

- mot français : « bois » (nom)
- sens proposé :
  - lemmes anglais : forest, woodland, timberland, timber
  - glose : land that is covered with trees and shrubs
  - hyperonyme : biome ; glose : a major biotic community characterized by the dominant forms of plant life and the prevailing climate
  - hyperonyme : land, dry land, earth, ground, solid ground, terra firma ; glose : the solid part of the earth's surface; "the plane turned away from the sea and moved back over land"; "the earth shook for several minutes"; "he dropped the logs on the ground"

### 161. `a16933a2`

- mot français : « accouchement » (nom)
- sens proposé :
  - lemmes anglais : British Labour Party, Labour Party, Labour, Labor
  - glose : a political party formed in Great Britain in 1900; characterized by the promotion of labor's interests and formerly the socialization of key industries
  - hyperonyme : labor party, labour party ; glose : a left-of-center political party formed to represent the interest of ordinary working people

### 162. `16389b2e`

- mot français : « fond » (nom)
- sens proposé :
  - lemmes anglais : fountainhead, headspring, head
  - glose : the source of water from which a stream arises; "they tracked him back toward the head of the stream"
  - hyperonyme : beginning, origin, root, rootage, source ; glose : the place where something begins, where it springs into being; "the Italian beginning of the Renaissance"; "Jupiter was the origin of the radiation"; "Pittsburgh is the source of the Ohio River"; "communism's Russian root"

### 163. `ab342a41`

- mot français : « sexe » (nom)
- sens proposé :
  - lemmes anglais : sexual activity, sexual practice, sex, sex activity
  - glose : activities associated with sexual intercourse; "they had sex in the back seat"
  - hyperonyme : bodily process, body process, bodily function, activity ; glose : an organic process that takes place in the body; "respiratory activity"

### 164. `dd2d0225`

- mot français : « poil pubien » (nom)
- sens proposé :
  - lemmes anglais : pubes, pubic region, loins
  - glose : the lower part of the abdomen just above the external genital organs
  - hyperonyme : area, region ; glose : a part of an animal that has a special function or is supplied by a given artery or nerve; "in the abdominal region"

### 165. `a543165e`

- mot français : « nourriture » (nom)
- sens proposé :
  - lemmes anglais : nourishment
  - glose : the act of nourishing; "her nourishment of the orphans saved many lives"
  - hyperonyme : care, attention, aid, tending ; glose : the work of providing treatment for or attending to someone or something; "no medical care was required"; "the old car needs constant attention"

### 166. `037db90d`

- mot français : « sommation » (nom)
- sens proposé :
  - lemmes anglais : admonition, monition, warning, word of advice
  - glose : cautionary advice about something imminent (especially imminent danger or other unpleasantness); "a letter of admonition about the dangers of immorality"; "the warning was to beware of surprises"; "his final word of advice was not to play with matches"
  - hyperonyme : advice ; glose : a proposal for an appropriate course of action

### 167. `77846a25`

- mot français : « revenir » (verbe)
- sens proposé :
  - lemmes anglais : retort, come back, repay, return, riposte, rejoin
  - glose : answer back
  - hyperonyme : answer, reply, respond ; glose : react verbally; "She didn't want to answer"; "answer the question"; "We answered that we would accept the invitation"

### 168. `ecb5538a`

- mot français : « dauphin » (nom)
- sens proposé :
  - lemmes anglais : crown prince
  - glose : a male heir apparent to a throne
  - hyperonyme : prince ; glose : a male member of a royal family other than the sovereign (especially the son of a sovereign)

### 169. `e11e03fc`

- mot français : « payer » (verbe)
- sens proposé :
  - lemmes anglais : pay
  - glose : bear (a cost or penalty), in recompense for some action; "You'll pay for this!"; "She had to pay the penalty for speaking out rashly"; "You'll pay for this opinion later"
  - hyperonyme : digest, endure, stick out, stomach, bear, stand, tolerate, support, brook, abide, suffer, put up ; glose : put up with something or somebody unpleasant; "I cannot bear his constant criticism"; "The new secretary had to endure a lot of unprofessional remarks"; "he learned to tolerate the heat"; "She stuck out two years in a miserable marriage"

### 170. `7af9be43`

- mot français : « Argus / argus » (nom)
- sens proposé :
  - lemmes anglais : Argus
  - glose : (Greek mythology) a giant with 100 eyes; was guardian of the heifer Io and was slain by Hermes
  - hyperonyme : giant ; glose : an imaginary figure of superhuman size and strength; appears in folklore and fairy tales

### 171. `1d4c5ea0`

- mot français : « heel » (nom)
- sens proposé :
  - lemmes anglais : heel
  - glose : the bottom of a shoe or boot; the back part of a shoe or boot that touches the ground and provides elevation
  - hyperonyme : bottom, underside, undersurface ; glose : the lower side of anything

### 172. `ee1b5dd0`

- mot français : « Socinien / socinien » (nom)
- sens proposé :
  - lemmes anglais : Socinian
  - glose : an adherent of the teachings of Socinus; a Christian who rejects the divinity of Christ and the Trinity and original sin; influenced the development of Unitarian theology
  - hyperonyme : disciple, adherent ; glose : someone who believes and helps to spread the doctrine of another

### 173. `39824971`

- mot français : « envoi » (nom)
- sens proposé :
  - lemmes anglais : package, bundle, packet, parcel
  - glose : a collection of things wrapped or boxed together
  - hyperonyme : collection, aggregation, accumulation, assemblage ; glose : several things grouped together or considered as a whole

### 174. `6bfb934f`

- mot français : « bureaucrate » (nom)
- sens proposé :
  - lemmes anglais : bureaucrat, administrative official
  - glose : an official of a bureaucracy
  - hyperonyme : official, functionary ; glose : a worker who holds or is invested with an office

### 175. `483f09ff`

- mot français : « bécasseau maubèche » (nom)
- sens proposé :
  - lemmes anglais : knot
  - glose : a hard cross-grained round piece of wood in a board where a branch emerged; "the saw buckled when it hit a knot"
  - hyperonyme : wood ; glose : the hard fibrous lignified substance under the bark of trees

### 176. `39872577`

- mot français : « spire » (nom)
- sens proposé :
  - lemmes anglais : turn
  - glose : taking a short walk out and back; "we took a turn in the park"
  - hyperonyme : walk ; glose : the act of walking somewhere; "he took a walk after lunch"

### 177. `50b6b8e6`

- mot français : « déchéance » (nom)
- sens proposé :
  - lemmes anglais : privation, deprivation
  - glose : act of depriving someone of food or money or rights; "nutritional privation"; "deprivation of civil rights"
  - hyperonyme : social control ; glose : control exerted (actively or passively) by group action

### 178. `9590587f`

- mot français : « réaliser » (verbe)
- sens proposé :
  - lemmes anglais : understand, realize, realise, see
  - glose : perceive (an idea or situation) mentally; "Now I see!"; "I just can't see your point"; "Does she realize how important this decision is?"; "I don't understand the idea"
  - hyperonyme : (aucun)

### 179. `914c1e1c`

- mot français : « importance » (nom)
- sens proposé :
  - lemmes anglais : importance, grandness
  - glose : a prominent status; "a person of importance"
  - hyperonyme : standing ; glose : social or financial or professional status or reputation; "of equal standing"; "a member in good standing"

### 180. `c231412f`

- mot français : « arche » (nom)
- sens proposé :
  - lemmes anglais : Ark, Ark of the Covenant
  - glose : (Judaism) sacred chest where the ancient Hebrews kept the two tablets containing the Ten Commandments
  - hyperonyme : (aucun)

### 181. `94f6444c`

- mot français : « Polonais » (nom)
- sens proposé :
  - lemmes anglais : perch, rod, pole
  - glose : a linear measure of 16.5 feet
  - hyperonyme : linear unit, linear measure ; glose : a unit of measurement of length

### 182. `4f0fefe2`

- mot français : « fouet » (nom)
- sens proposé :
  - lemmes anglais : whisk, whisk broom
  - glose : a small short-handled broom used to brush clothes
  - hyperonyme : broom ; glose : a cleaning implement for sweeping; bundle of straws or twigs attached to a long handle

### 183. `e022a8e2`

- mot français : « montrer » (verbe)
- sens proposé :
  - lemmes anglais : show
  - glose : make visible or noticeable; "She showed her talent for cooking"; "Show me your etchings, please"
  - hyperonyme : (aucun)

### 184. `71ddcba4`

- mot français : « coupe » (nom)
- sens proposé :
  - lemmes anglais : baseball swing, swing, cut
  - glose : in baseball; a batter's attempt to hit a pitched ball; "he took a vicious cut at the ball"
  - hyperonyme : stroke, shot ; glose : (sports) the act of swinging or striking at a ball with a club or racket or bat or cue or hand; "it took two strokes to get out of the bunker"; "a good shot requires good balance and tempo"; "he left me an almost impossible shot"

### 185. `eef5afb7`

- mot français : « local » (nom)
- sens proposé :
  - lemmes anglais : premises
  - glose : land and the buildings on it; "bread is baked on the premises"; "the were evicted from the premises"
  - hyperonyme : site, land site ; glose : the piece of land on which something is located (or is to be located); "a good site for the school"

### 186. `968bf692`

- mot français : « rédacteur en chef » (nom)
- sens proposé :
  - lemmes anglais : editor, editor in chief
  - glose : a person responsible for the editorial aspects of publication; the person who determines the final content of a text (especially of a newspaper or magazine)
  - hyperonyme : skilled worker, trained worker, skilled workman ; glose : a worker who has acquired special skills

### 187. `1cf4ddec`

- mot français : « maintenance » (nom)
- sens proposé :
  - lemmes anglais : sustenance, sustentation, sustainment, maintenance, upkeep
  - glose : the act of sustaining life by food or providing a means of subsistence; "they were in want of sustenance"; "fishing was their main sustainment"
  - hyperonyme : support ; glose : the activity of providing for or maintaining by supplying with money or necessities; "his support kept the family together"; "they gave him emotional support during difficult times"

### 188. `48db4950`

- mot français : « entrailles » (nom)
- sens proposé :
  - lemmes anglais : uterus, womb
  - glose : a hollow muscular organ in the pelvic cavity of females; contains the developing fetus
  - hyperonyme : female internal reproductive organ ; glose : the reproductive organs of a woman

### 189. `5d349353`

- mot français : « congrès » (nom)
- sens proposé :
  - lemmes anglais : convention, normal, pattern, rule, formula
  - glose : something regarded as a normative example; "the convention of not naming the main character"; "violence is the rule not the exception"; "his formula for impressing visitors"
  - hyperonyme : practice ; glose : knowledge of how something is usually done; "it is not the local practice to wear shorts to dinner"

### 190. `4f3f13f4`

- mot français : « croire » (verbe)
- sens proposé :
  - lemmes anglais : intend, mean, think
  - glose : have in mind as a purpose; "I mean no harm"; "I only meant to help you"; "She didn't think to harm me"; "We thought to return early that night"
  - hyperonyme : (aucun)

### 191. `11cd50b9`

- mot français : « fier-à-bras » (nom)
- sens proposé :
  - lemmes anglais : daredevil, madcap, hothead, swashbuckler, lunatic, harum-scarum
  - glose : a reckless impetuous irresponsible person
  - hyperonyme : adventurer, venturer ; glose : a person who enjoys taking risks

### 192. `0c8ed8d1`

- mot français : « imaginer » (verbe)
- sens proposé :
  - lemmes anglais : find, feel
  - glose : come to believe on the basis of emotion, intuitions, or indefinite grounds; "I feel that he doesn't like me"; "I find him to be obnoxious"; "I found the movie rather entertaining"
  - hyperonyme : reason, reason out, conclude ; glose : decide by reasoning; draw or come to a conclusion; "We reasoned that it was cheaper to rent than to buy a house"

### 193. `2da0bd9a`

- mot français : « outrage » (nom)
- sens proposé :
  - lemmes anglais : contempt
  - glose : a willful disobedience to or disrespect for the authority of a court or legislative body
  - hyperonyme : disobedience, noncompliance ; glose : the failure to obey

### 194. `cb49322e`

- mot français : « zilch » (nom)
- sens proposé :
  - lemmes anglais : nothing, nil, nix, nada, null, aught, cipher, cypher, goose egg, naught, zero, zilch, zip, zippo
  - glose : a quantity of no importance; "it looked like nothing I had ever seen before"; "reduced to nil all the work we had done"; "we racked up a pathetic goose egg"; "it was all for naught"; "I didn't hear zilch about it"
  - hyperonyme : relative quantity ; glose : a quantity relative to some purpose

### 195. `e51d85a5`

- mot français : « nourriture » (nom)
- sens proposé :
  - lemmes anglais : nosh
  - glose : (Yiddish) a snack or light meal
  - hyperonyme : bite, collation, snack ; glose : a light informal meal

### 196. `b8f77008`

- mot français : « support » (nom)
- sens proposé :
  - lemmes anglais : basis, base, foundation, fundament, groundwork, cornerstone
  - glose : the fundamental assumptions from which something is begun or developed or calculated or explained; "the whole argument rested on a basis of conjecture"
  - hyperonyme : assumption, supposition, supposal ; glose : a hypothesis that is taken for granted; "any society is built upon certain assumptions"

### 197. `b8143aca`

- mot français : « précédent » (adjectif)
- sens proposé :
  - lemmes anglais : previous, old
  - glose : just preceding something else in time or order; "the previous owner"; "my old house was larger"
  - sens voisin (adjectif proche) : preceding ; glose : existing or coming before

### 198. `9c07e3dd`

- mot français : « conspirateur » (nom)
- sens proposé :
  - lemmes anglais : conspirator, coconspirator, plotter, machinator
  - glose : a member of a conspiracy
  - hyperonyme : criminal, felon, crook, outlaw, malefactor ; glose : someone who has committed a crime or has been legally convicted of a crime

### 199. `a061b9bb`

- mot français : « bassine » (nom)
- sens proposé :
  - lemmes anglais : dishpan
  - glose : large pan for washing dishes
  - hyperonyme : pan ; glose : shallow container made of metal

### 200. `ae7fcb4e`

- mot français : « restreindre » (verbe)
- sens proposé :
  - lemmes anglais : reduce
  - glose : undergo meiosis; "The cells reduce"
  - hyperonyme : separate, divide, part ; glose : come apart; "The two pieces that we had glued separated"

### 201. `89ff8950`

- mot français : « délit » (nom)
- sens proposé :
  - lemmes anglais : misdemeanor, misdemeanour, infraction, violation, infringement
  - glose : a crime less serious than a felony
  - hyperonyme : crime, offense, criminal offense, criminal offence, offence, law-breaking ; glose : (criminal law) an act punishable by law; usually considered an evil act; "a long record of crimes"

### 202. `c9b08dc0`

- mot français : « récréation » (nom)
- sens proposé :
  - lemmes anglais : diversion, recreation
  - glose : an activity that diverts or amuses or stimulates; "scuba diving is provided as a diversion for tourists"; "for recreation he wrote poetry and solved crossword puzzles"; "drug abuse is often regarded as a form of recreation"
  - hyperonyme : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 203. `b419e3aa`

- mot français : « page » (nom)
- sens proposé :
  - lemmes anglais : Page, Thomas Nelson Page
  - glose : United States diplomat and writer about the Old South (1853-1922)
  - hyperonyme : (aucun)

### 204. `e40230b7`

- mot français : « Lycie » (nom)
- sens proposé :
  - lemmes anglais : Lycia
  - glose : an ancient region on the coast of southwest Asia Minor
  - hyperonyme : (aucun)

### 205. `c1fbafc3`

- mot français : « tout » (nom)
- sens proposé :
  - lemmes anglais : whole, unit
  - glose : an assemblage of parts that is regarded as a single entity; "how big is that part compared to the whole?"; "the team is a unit"
  - hyperonyme : object, physical object ; glose : a tangible and visible entity; an entity that can cast a shadow; "it was full of rackets, balls and other objects"

### 206. `4a820aab`

- mot français : « Romain / romain » (nom)
- sens proposé :
  - lemmes anglais : roman, roman type, roman letters, roman print
  - glose : a typeface used in ancient Roman inscriptions
  - hyperonyme : proportional font ; glose : any font whose different characters have different widths

### 207. `1ac555f9`

- mot français : « succint » (adjectif)
- sens proposé :
  - lemmes anglais : compendious, compact, succinct, summary
  - glose : briefly giving the gist of something; "a short and compendious book"; "a compact style is brief and pithy"; "succinct comparisons"; "a summary formulation of a wide-ranging subject"
  - sens voisin (adjectif proche) : concise ; glose : expressing much in few words; "a concise explanation"

### 208. `f4548241`

- mot français : « quarantaine » (nom)
- sens proposé :
  - lemmes anglais : quarantine
  - glose : enforced isolation of patients suffering from a contagious disease in order to prevent the spread of disease
  - hyperonyme : isolation ; glose : a state of separation between persons or groups

### 209. `6244ad09`

- mot français : « vitellus » (nom)
- sens proposé :
  - lemmes anglais : egg yolk, yolk
  - glose : the yellow spherical part of an egg that is surrounded by the albumen
  - hyperonyme : ingredient, fixings ; glose : food that is a component of a mixture in cooking; "the recipe lists all the fixings for a salad"

### 210. `3269ff24`

- mot français : « égout » (nom)
- sens proposé :
  - lemmes anglais : sewer
  - glose : someone who sews; "a sewer of fine gowns"
  - hyperonyme : needleworker ; glose : someone who does work (as sewing or embroidery) with a needle

### 211. `46f205a1`

- mot français : « antérieur » (adjectif)
- sens proposé :
  - lemmes anglais : former, late, previous
  - glose : (used especially of persons) of the immediate past; "the former president"; "our late President is still very active"; "the previous occupant of the White House"
  - sens voisin (adjectif proche) : past ; glose : earlier than the present time; no longer current; "time past"; "his youth is past"; "this past Thursday"; "the past year"

### 212. `2d9fccf7`

- mot français : « exploration » (nom)
- sens proposé :
  - lemmes anglais : exploration, geographic expedition
  - glose : to travel for the purpose of discovery
  - hyperonyme : expedition ; glose : a journey organized for a particular purpose

### 213. `7826c5b5`

- mot français : « babiole » (nom)
- sens proposé :
  - lemmes anglais : bauble
  - glose : a mock scepter carried by a court jester
  - hyperonyme : scepter, sceptre, verge, wand ; glose : a ceremonial or emblematic staff

### 214. `a2a675e7`

- mot français : « sol » (nom)
- sens proposé :
  - lemmes anglais : sol, colloidal solution, colloidal suspension
  - glose : a colloid that has a continuous liquid phase in which a solid is suspended in a liquid
  - hyperonyme : colloid ; glose : a mixture with properties between those of a solution and fine suspension

### 215. `f27ed1f6`

- mot français : « intention » (nom)
- sens proposé :
  - lemmes anglais : design, plan
  - glose : an arrangement scheme; "the awkward design of the keyboard made operation difficult"; "it was an excellent design for living"; "a plan for seating guests"
  - hyperonyme : arrangement, organization, organisation, system ; glose : an organized structure for arranging or classifying; "he changed the arrangement of the topics"; "the facts were familiar but it was in the organization of them that he was original"; "he tried to understand their system of classification"

### 216. `f6db121e`

- mot français : « acharnement » (nom)
- sens proposé :
  - lemmes anglais : determination
  - glose : deciding or controlling something's outcome or nature; "the determination of grammatical inflections"
  - hyperonyme : decision making, deciding ; glose : the cognitive process of reaching a decision; "a good executive must be good at decision making"

### 217. `9b413247`

- mot français : « questeur » (nom)
- sens proposé :
  - lemmes anglais : treasurer, financial officer
  - glose : an officer charged with receiving and disbursing funds
  - hyperonyme : money handler, money dealer ; glose : a person who receives or invests or pays out money

### 218. `97e89caa`

- mot français : « ab » (nom)
- sens proposé :
  - lemmes anglais : AB, type AB, group AB
  - glose : the blood group whose red cells carry both the A and B antigens
  - hyperonyme : blood group, blood type ; glose : human blood cells (usually just the red blood cells) that have the same antigens

### 219. `20b3e49b`

- mot français : « sénat » (nom)
- sens proposé :
  - lemmes anglais : senate
  - glose : assembly possessing high legislative powers
  - hyperonyme : legislature, legislative assembly, legislative body, general assembly, law-makers ; glose : persons who make or amend or repeal laws

### 220. `ba674445`

- mot français : « tâche » (nom)
- sens proposé :
  - lemmes anglais : problem, job
  - glose : a state of difficulty that needs to be resolved; "she and her husband are having problems"; "it is always a job to contact him"; "urban problems such as traffic congestion and smog"
  - hyperonyme : difficulty ; glose : a condition or state of affairs almost beyond one's ability to deal with and requiring great effort to bear or overcome; "grappling with financial difficulties"

### 221. `c5338b43`

- mot français : « choix » (nom)
- sens proposé :
  - lemmes anglais : call
  - glose : a request; "many calls for Christmas stories"; "not many calls for buggywhips"
  - hyperonyme : request, asking ; glose : the verbal act of requesting

### 222. `f1e71ccf`

- mot français : « frontière » (nom)
- sens proposé :
  - lemmes anglais : end
  - glose : the part you are expected to play; "he held up his end"
  - hyperonyme : contribution, part, share ; glose : the part played by a person in bringing about a result; "I am proud of my contribution in advancing the project"; "they all did their share of the work"

### 223. `8e1bac57`

- mot français : « terrestre » (adjectif)
- sens proposé :
  - lemmes anglais : planetary, terrestrial
  - glose : of or relating to or characteristic of the planet Earth or its inhabitants; "planetary rumblings and eructations"- L.C.Eiseley ; "the planetary tilt"; "this terrestrial ball"
  - hyperonyme : (aucun)

### 224. `378b0a76`

- mot français : « éclairement » (nom)
- sens proposé :
  - lemmes anglais : illuminance, illumination
  - glose : the luminous flux incident on a unit area
  - hyperonyme : luminosity, brightness, brightness level, luminance, luminousness, light ; glose : the quality of being luminous; emitting or reflecting light; "its luminosity is measured relative to that of our sun"

### 225. `ace9d4da`

- mot français : « rutabaga » (nom)
- sens proposé :
  - lemmes anglais : rutabaga, turnip cabbage, swede, Swedish turnip, rutabaga plant, Brassica napus napobrassica
  - glose : a cruciferous plant with a thick bulbous edible yellow root
  - hyperonyme : turnip plant ; glose : any of several widely cultivated plants having edible roots

### 226. `fc5996bb`

- mot français : « batterie de cuisine » (nom)
- sens proposé :
  - lemmes anglais : cooking utensil, cookware
  - glose : a kitchen utensil made of material that does not melt easily; used for cooking
  - hyperonyme : kitchen utensil ; glose : a utensil used in preparing food

### 227. `68788acd`

- mot français : « fromager » (adjectif)
- sens proposé :
  - lemmes anglais : tinny
  - glose : of or containing tin
  - hyperonyme : (aucun)

### 228. `a0eaa7fe`

- mot français : « élaborer » (verbe)
- sens proposé :
  - lemmes anglais : explicate, formulate, develop
  - glose : elaborate, as of theories and hypotheses; "Could you develop the ideas in your thesis"
  - hyperonyme : speculate, theorize, theorise, conjecture, hypothesize, hypothesise, hypothecate, suppose ; glose : to believe especially on uncertain or tentative grounds; "Scientists supposed that large dinosaurs lived in swamps"

### 229. `4b613182`

- mot français : « ogre » (nom)
- sens proposé :
  - lemmes anglais : monster, fiend, devil, demon, ogre
  - glose : a cruel wicked and inhuman person
  - hyperonyme : unpleasant person, disagreeable person ; glose : a person who is not pleasant or agreeable

### 230. `678e641b`

- mot français : « intérêt » (nom)
- sens proposé :
  - lemmes anglais : weight
  - glose : the vertical force exerted by a mass as a result of gravity
  - hyperonyme : physical property ; glose : any property used to characterize matter and energy and their interactions

