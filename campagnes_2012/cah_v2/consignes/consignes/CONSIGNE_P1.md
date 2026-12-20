# Consigne remise à l'annotateur : contre-annotation P1 (couple lemme français × sens)

> Préparation du 20/12 (version 2). **Aucun élément n'a été annoté par un humain à ce jour.** Ce document accompagne les feuilles
> `P1_*.tsv`. La justesse des étiquettes des agents reste **non mesurée** tant que cette contre-annotation n'est pas faite.

## Ce que vous faites

Pour chaque ligne de la feuille, vous répondez à la question : **« Le mot français donné a-t-il ce sens, dans cette catégorie
grammaticale ? »** Les réponses sont `oui`, `non` ou `indecidable` ; pour un `non`, un motif de la liste fermée de la consigne.
Vous n'avez rien d'autre que ce qui figure sur la ligne : lemme français, catégorie, lemmes anglais du sens, glose, et la ligne
« hyperonyme » ou « sens voisin » telle que la consigne gelée la décrit.

## Règles communes (§ 5.0 de la spécification de contre-annotation)

1. Vous jugez chaque élément **seul(e)**, sans moteur, sans autre annotateur, sans chercher ce que d'autres ont jugé.
2. Vous répondez à la question posée avec l'une des trois étiquettes de la consigne (`oui`, `non`, `indecidable`) ; pour un `non`, avec un motif de la liste fermée.
3. `indecidable` : la consigne ne permet pas de trancher (ambigu, deux lectures, trop vague). La case `ne_sait_pas` (0 ou 1)
   signifie autre chose : vous n'avez pas pu juger vous-même (mot inconnu, notation obscure, texte mal lu). Ne mettez pas
   `indecidable` pour un défaut de connaissance. Si vous cochez `ne_sait_pas` (valeur 1), la colonne `reponse` peut rester vide
   ou recevoir votre meilleure lecture.
4. Pas d'outil de traduction automatique ni de modèle de langue pour juger.
5. Vous ne corrigez pas la consigne : si elle vous gêne, répondez au mieux et écrivez la gêne dans `remarque`.
6. Séances de 90 minutes au plus, avec pause. Notez l'heure de début et de fin de chaque lot (`debut`, `fin`).
7. Vous ne connaissez pas les résultats de la campagne ; ne les cherchez pas.
8. Le lot « pilote » (10 éléments) sert à vous familiariser avec la feuille et la consigne ; ses réponses ne sont pas gardées pour
   la mesure.
9. Un même élément peut vous être présenté plus d'une fois, dans des lots différents. Jugez-le chaque fois comme s'il était
   nouveau, sans chercher à retrouver votre réponse précédente.

## Ressources

Aucune : ni dictionnaire, ni ressource lexicale, ni moteur de recherche, ni autre fichier que votre feuille (consigne gelée, partie
« Ce que tu ne fais pas »).

## La feuille TSV

Colonnes fournies (ne pas modifier) : `id_feuille`, `lemme_fr`, `categorie`, `synset_glose`, `synset_lemmes` (lemmes anglais du
sens), `synset_relation` (ligne « hyperonyme » ou « sens voisin » de la feuille gelée).

Colonnes à remplir :
- `reponse` : `oui`, `non` ou `indecidable` ;
- `motif` : seulement si `reponse` vaut `non`, un des codes `autre_sens`, `sens_voisin`, `autre_categorie`, `autre_casse`,
  `mot_absent`, `autre` (définitions dans la consigne gelée ci-dessous ; pour `autre`, préciser dans `remarque`) ;
- `ne_sait_pas`, `remarque`, `annotateur`, `debut`, `fin`.

- Remplissez uniquement les colonnes de réponse ; ne modifiez aucune autre colonne ni l'ordre des lignes.
- `ne_sait_pas` : 0 ou 1 (vide = 0). `annotateur` : votre code d'annotateur (donné avec la feuille), jamais votre nom.
- `debut`, `fin` : date et heure au format AAAA-MM-JJThh:mm (facultatif si l'outil les enregistre).
- `remarque` : texte libre, sans tabulation ni saut de ligne. La consigne gelée demande une justification d'une ligne : ici elle
  s'écrit dans `remarque`. Elle est **obligatoire** pour `indecidable` (dire ce qui manque), pour tout doute (écrire « doute » et la
  raison, comme le demande la consigne gelée) et pour toute gêne causée par la consigne ; elle est facultative autrement.

## Consigne gelée des agents (reproduction littérale)

Le texte ci-dessous est celui que les agents ont reçu (fichier `CONSIGNES_P1.md` de la campagne P1, empreinte SHA-256
`21477fcdcf4543d3052d0f1ecf0d1983f4000b6ec0b964d036f0bd2b97e901e1`). Il s'adresse à « tu » et parle d'un « fichier JSON » : pour vous, la forme de la réponse est celle de la feuille TSV
décrite plus haut ; la section « Format de réponse » du texte gelé ne s'applique pas à la forme, mais ses règles de fond
s'appliquent. Les exemples du texte gelé ne sont pas des éléments à juger.

<!-- DEBUT DE LA CONSIGNE GELEE -->
# Consignes d'annotation lexicale

Ces consignes sont les mêmes pour tous les annotateurs. Lis la partie commune, puis la partie du jugement qui t'est demandé.

## Partie commune

**Ce que tu fais.** On te donne une feuille d'éléments (fichier JSON ou Markdown, mêmes éléments). Pour chacun, tu rends un jugement sur le français. Tu travailles élément par élément, sans chercher à savoir d'où il vient ni pourquoi il figure sur la feuille : cela ne change rien à la réponse correcte, et tu n'en as aucune information.

**Ce que tu ne fais pas.** Tu ne consultes aucune ressource extérieure : ni dictionnaire, ni moteur de recherche, ni fichier de l'ordinateur autre que ta feuille. Ta connaissance de la langue suffit ; si elle ne suffit pas, la réponse est `indecidable`. Tu ne cherches pas d'autres feuilles. Tu ne discutes pas la consigne dans ta réponse : si une règle te paraît ambiguë, applique-la au mieux, dis-le dans la justification.

**Que regarder.** Dans cet ordre : (1) la *glose* (la définition anglaise du sens) ; (2) les *lemmes anglais* du sens (les mots qui le désignent, quasi-synonymes) ; (3) les *hyperonymes* (le genre plus général : « un X est une sorte de... »). La glose décide ; les lemmes et les hyperonymes servent à la comprendre. Une seule glose peut contenir plusieurs exemples : le sens est celui de la glose, pas celui d'un exemple isolé.

**Les trois réponses.**

- `oui` : tu peux défendre la réponse positive avec ta connaissance de la langue, et tu pourrais citer ou imaginer un emploi réel.
- `non` : tu peux défendre la réponse négative. Le motif est alors obligatoire (codes ci-dessous).
- `indecidable` : ni `oui` ni `non` ne peut être défendu après réflexion, parce que (a) le mot ou le sens est trop rare ou trop technique pour que tu saches, (b) la glose est trop vague pour savoir de quel sens il s'agit, ou (c) deux lectures raisonnables de la consigne donnent des réponses différentes. Ne l'emploie pas pour éviter de choisir, ni par prudence. Dans la justification, dis ce qui manque.

**Hésitation et ignorance.** `indecidable` répond à une *ignorance* (tu n'as pas de quoi juger), pas à une *hésitation* (tu juges, mais sans certitude). Règle : si, tout bien pesé, une réponse te paraît plus probable que l'autre, donne-la et écris « doute » dans la justification avec la raison du doute ; tu ne réponds `indecidable` que si c'est vraiment pile ou face, ou si tu ne connais pas assez le mot ou le domaine pour pencher. Une nuance d'intensité, de registre ou de connotation entre ta définition du mot et la glose n'est pas un doute sur le sens : si les deux peuvent désigner la même chose dans la même phrase, c'est `oui`.

**Justification : obligatoire, une ligne** (30 mots au plus) pour chaque élément, y compris pour `oui`. Elle dit *pourquoi* (l'emploi, la différence de sens, la catégorie), pas seulement la réponse recopiée.

**Les majuscules et les minuscules comptent.** « Grue » (la constellation) n'est pas « grue » (l'oiseau ou la machine). Une forme à majuscule (nom propre, constellation, sigle) est un autre mot que sa forme en minuscules.

**Les catégories comptent.** « aimer » est un verbe : il n'a pas de sens d'adjectif. La catégorie est donnée sur la feuille (nom, verbe, adjectif) ; le sens doit être un sens du mot *dans cette catégorie*.

**Les registres.** Un sens familier, argotique, vieilli, régional (belge, québécois, suisse, africain) ou spécialisé compte comme un sens du mot s'il est attesté. Un sens purement figuré compte s'il est courant ; une métaphore d'un seul auteur ne compte pas.

**Format de réponse.** Un fichier JSON : une liste d'objets `{id, reponse, motif, justification}`, un par élément, dans n'importe quel ordre, avec l'`id` recopié. `motif` est présent seulement quand `reponse` vaut `non`. Aucun élément ne doit manquer ni être répété.

## Jugement 1

**Question.** « Le mot français donné a-t-il ce sens, dans cette catégorie grammaticale ? »

On te donne un mot français (parfois deux formes séparées par « / » : le sens doit valoir pour la forme telle qu'écrite ; s'il ne vaut que pour l'une, réponds `non` avec le motif `autre_casse`), sa catégorie, et un sens décrit en anglais (lemmes, glose, hyperonymes). Les mots anglais décrivent le sens ; ils ne prouvent pas que le mot français l'a. **Ne cherche pas à retrouver le mot français à partir des mots anglais** : demande-toi si le mot français peut, dans un texte français, désigner ce que décrit la glose.

**`oui`** quand un francophone cultivé reconnaît ce sens au mot. **`non`** quand le mot n'a pas ce sens, avec un des motifs :

- `autre_sens` : le mot existe dans cette catégorie, mais avec d'autres sens (pas celui-ci) ;
- `sens_voisin` : le mot a un sens proche (plus général, plus précis ou apparenté) mais pas exactement celui-ci. Un sens **plus précis** qu'un sens du mot (un cas particulier qu'une paraphrase suffit à désigner) n'est pas un sens du mot ; un sens **plus général** non plus ;
- `autre_categorie` : le mot existe en français, mais pas dans cette catégorie grammaticale ;
- `autre_casse` : ce sens est celui d'une forme écrite avec une autre casse (nom propre, sigle, majuscule) ;
- `mot_absent` : le mot n'existe pas en français sous cette forme ;
- `autre` : autre cas ; précise-le dans la justification.

Si plusieurs motifs s'appliquent : `autre_categorie`, `autre_casse` et `mot_absent` passent d'abord (dans cet ordre) ; entre `autre_sens` et `sens_voisin`, applique le test de la relation ci-dessous.

### Précisions du jugement 1

**1. Le mot seul (test de la phrase neutre).** Le sens est un sens du *mot* si le mot **seul**, dans une phrase ordinaire, suffit à le désigner, sans complément ni précision ajoutés qui, eux, feraient le travail. Si c'est l'expression plus longue (« coup de ... », « ... d'esprit », « ... de Y ») qui désigne ce que décrit la glose et que le mot seul ne le fait pas, la réponse est `non`. Exemple de `non` : « pinceau » (l'outil) et « coup de pinceau » (la touche) : « il a donné un pinceau » ne veut pas dire cela. Exemple de `oui` : « il a vidé une bouteille » désigne naturellement le contenu : le mot seul a ce sens.

**2. `sens_voisin` ou `autre_sens` : le test de la relation.** `sens_voisin` n'est permis que si tu peux écrire, dans la justification, **un sens que le mot a réellement** et **la relation** qui le relie au sens proposé : cas plus particulier, cas plus général, outil et résultat de son usage (action, coup, trace), contenant et contenu, partie et tout, sens propre et figuré, cause et effet. Sinon, c'est `autre_sens` (le sens proposé n'a aucun lien que tu saches nommer avec un sens du mot). Un sens plus précis qu'un sens du mot (« oiseau de proie » pour « oiseau ») ou plus général n'est pas un sens du mot : `non`, `sens_voisin`.

**3. Propre et figuré.** Un sens figuré est un sens du mot si un dictionnaire courant le donne ou si tout francophone l'emploie sans l'expliquer (test de la phrase neutre appliqué à ce sens figuré). Si le sens proposé n'est que le littéral d'un mot dont tu ne connais que l'emploi figuré, ou l'inverse, applique le même test à lui : `oui` s'il passe, sinon `non` avec `sens_voisin` et la relation « propre et figuré ».

**4. Une forme qui n'est pas une forme d'entrée.** Le mot est jugé comme **entrée de dictionnaire** (un infinitif pour un verbe, le masculin singulier pour un adjectif, le singulier pour un nom), dans la catégorie indiquée. Si la forme donnée n'est la forme d'entrée d'aucun mot (« chantons », forme conjuguée de « chanter », n'est pas une entrée), réponds `non` avec `mot_absent` : on ne remplace pas la forme par son infinitif ou son singulier. Si la forme est une forme d'entrée, même d'un mot d'une autre catégorie, juge cette entrée dans la catégorie indiquée : elle n'y a pas de sens, `autre_categorie`. Raison de la règle : on juge un mot tel qu'il est écrit sur la feuille ; si l'annotateur le remplaçait par son lemme, la réponse dépendrait de sa volonté de lemmatiser et non du mot.

**5. Sens technique, sens étranger.** La charge de la preuve est la suivante. `oui` demande que tu puisses citer ou construire un emploi réel du mot avec ce sens. `non` demande que tu connaisses les sens du mot ou l'usage du domaine, et que tu puisses écrire dans la justification **ce que le mot signifie à la place**, ou **le mot que le français emploie pour ce sens**. Si tu ne peux fournir ni l'un ni l'autre (domaine que tu ne connais pas), c'est `indecidable`, pas `non`. Une réalité qui, en français, porte un autre nom ou n'a qu'un nom propre étranger (un lieu étranger, un sigle anglais) n'est pas un sens du mot : `non`, `autre_sens`.

**6. `autre_casse` : le test de la casse.** Réponds `autre_casse` seulement si le mot, écrit avec l'autre casse (majuscule initiale, ou tout en minuscules), **aurait** ce sens (« Mercure » la planète, « mercure » le métal). Si même avec une autre casse le mot n'aurait pas ce sens, c'est `autre_sens`.

### Exemples (aucun n'est tiré des éléments à juger ; réponses rédigées pour illustrer, sans valeur de référence)

- mot français : « banque » (nom)
- sens proposé :
  - lemmes anglais : depository financial institution, bank, banking concern, banking company
  - glose : a financial institution that accepts deposits and channels the money into lending activities; "he cashed a check at the bank"; "that bank holds the mortgage on my home"
  - hyperonyme : financial institution, financial organization, financial organisation ; glose : an institution (public or private) that collects funds (from the public or other institutions) and invests them in financial assets
- réponse : **oui** ; justification : « banque » désigne l'établissement financier qui reçoit des dépôts.

- mot français : « banque » (nom)
- sens proposé :
  - lemmes anglais : bank
  - glose : a flight maneuver; aircraft tips laterally about its longitudinal axis (especially in turning); "the plane went into a steep bank"
  - hyperonyme : flight maneuver, airplane maneuver ; glose : a maneuver executed by an aircraft
- réponse : **non** (motif `autre_sens`) ; justification : « banque » n'est pas la manœuvre d'inclinaison d'un avion ; ce sens est celui de l'anglais bank.

- mot français : « chaleur » (verbe)
- sens proposé :
  - lemmes anglais : heat, hot up, heat up
  - glose : gain heat or get hot; "The room heated up quickly"
  - hyperonyme : change state, turn ; glose : undergo a transformation or a change of position or action; "We turned from Socialism to Capitalism"; "The people turned against the President when he stole the election"
- réponse : **non** (motif `autre_categorie`) ; justification : « chaleur » est un nom ; chauffer ou se réchauffer est un verbe, pas un sens de « chaleur ».

- mot français : « grue » (nom)
- sens proposé :
  - lemmes anglais : Grus, Crane
  - glose : a small constellation in the southern hemisphere near Phoenix
  - hyperonyme : (aucun)
- réponse : **non** (motif `autre_casse`) ; justification : La constellation s'écrit « la Grue » avec majuscule ; « grue » désigne l'oiseau ou la machine.

- mot français : « avocat » (nom)
- sens proposé :
  - lemmes anglais : public defender
  - glose : a lawyer who represents indigent defendants at public expense
  - hyperonyme : lawyer, attorney ; glose : a professional person authorized to practice law; conducts lawsuits or gives legal advice
- réponse : **non** (motif `sens_voisin`) ; justification : « avocat » désigne tout défenseur de métier ; « défenseur commis d'office » est un cas particulier qui se dit par paraphrase.

*Pas d'exemple d'`indecidable` : on ne veut pas laisser croire qu'il est fréquent. Un cas typique : un terme de blason ou de botanique que tu ne connais pas et que la glose ne permet pas de situer.*

<!-- FIN DE LA CONSIGNE GELEE -->
