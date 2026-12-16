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

## Jugement 2b

**Question.** « Le synset visé correspond-il à un sens du mot français pour lequel le mot anglais est une traduction correcte ? » (Un *synset* est un sens décrit par ses lemmes anglais, sa glose et ses hyperonymes.)

Tu ne reçois cette feuille que pour des traductions déjà jugées correctes. Le mot anglais est polysémique en général : il a plusieurs sens. On te demande si le sens visé est **celui qui traduit le mot français**, et non un autre sens du mot anglais.

- `oui` : le sens décrit (glose, lemmes) est le sens du mot français que traduit le mot anglais.
- `non` : le synset décrit autre chose. Motifs : `autre_sens_du_mot_anglais` (un autre sens du mot anglais, sans rapport avec le sens du mot français) ; `sens_voisin` (un sens proche, plus général ou plus précis, mais pas celui qui est traduit) ; `autre_categorie` (le synset est d'une autre catégorie que le mot traduit) ; `autre_casse` (le synset est celui d'une forme anglaise à majuscule, nom propre ou sigle) ; `autre`.
- `indecidable` : la glose est trop vague ou le sens du mot français visé ne peut pas être reconnu.

Un synset qui contient le mot anglais parmi ses lemmes n'est pas pour autant le bon sens : c'est précisément ce qu'on veut savoir.

### Précisions du jugement 2b

**1. `sens_voisin` ou `autre_sens_du_mot_anglais` : le test de la relation.** `sens_voisin` n'est permis que si tu peux écrire, dans la justification, **le sens du mot anglais qui traduit réellement le mot français** et **la relation** qui le relie au synset visé : cas plus particulier, cas plus général, outil et résultat de son usage (action, coup, trace), contenant et contenu, partie et tout, sens propre et figuré (ou étendu), cause et effet. Sinon, c'est `autre_sens_du_mot_anglais` (le synset est un sens du mot anglais que tu ne sais relier par aucune relation nommable au sens traduit). Dans les deux cas la réponse est `non` : le motif décrit seulement la distance entre les deux sens.

**2. Registre, intensité, portée de la glose.** Le registre (familier, soutenu, rare) et l'intensité ne changent pas le sens. Les précisions de la glose introduites par « especially », « usually », « often », « typically », « such as », « e.g. » ou données en exemple entre guillemets **ne restreignent pas** le sens ; une restriction posée dans le corps même de la définition (sans ces marqueurs) le restreint. Test de la phrase neutre : le mot français, dans un de ses sens, et le mot anglais, dans le sens décrit, pourraient-ils désigner la même chose dans la même phrase ? Si oui, `oui`, même avec une nuance. Si le synset désigne un cas plus particulier ou plus général que le mot français ne désigne pas seul, `non` avec `sens_voisin` (relation : plus particulier ou plus général).

### Exemples (aucun n'est tiré des éléments à juger ; réponses rédigées pour illustrer, sans valeur de référence)

- mot français : « livre » (nom)
- mot anglais : « book »
- indication jointe à la traduction : Ensemble de pages reliées
- sens visé :
  - lemmes anglais : book, volume
  - glose : physical objects consisting of a number of pages bound together; "he used a large book as a doorstop"
  - hyperonyme : product, production ; glose : an artifact that has been created by someone or some process; "they improve their product every year"; "they export most of their agricultural production"
- réponse : **oui** ; justification : Le livre-objet : « book, volume » est le sens traduit.

- mot français : « livre » (nom)
- mot anglais : « pound »
- indication jointe à la traduction : Unité monétaire
- sens visé :
  - lemmes anglais : hammer, pound, hammering, pounding
  - glose : the act of pounding (delivering repeated heavy blows); "the sudden hammer of fists caught him off guard"; "the pounding of feet on the hallway"
  - hyperonyme : blow ; glose : a powerful stroke with the fist or a weapon; "a blow on the head"
- réponse : **non** (motif `autre_sens_du_mot_anglais`) ; justification : Le sens visé est l'action de frapper (« pound » = pilonner), sans rapport avec la monnaie ou la masse.

- mot français : « souris » (nom)
- mot anglais : « mouse »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : mouse, computer mouse
  - glose : a hand-operated electronic device that controls the coordinates of a cursor on your computer screen as you move it around on a pad; on the bottom of the device is a ball that rolls on the surface of the pad; "a mouse takes much more room than a trackball"
  - hyperonyme : electronic device ; glose : a device that accomplishes its purpose electronically
- réponse : **oui** ; justification : La souris d'ordinateur est un sens du mot français et « computer mouse » le traduit.

- mot français : « souris » (nom)
- mot anglais : « mouse »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : shiner, black eye, mouse
  - glose : a swollen bruise caused by a blow to the eye
  - hyperonyme : bruise, contusion ; glose : an injury that doesn't break the skin but results in some discoloration
- réponse : **non** (motif `autre_sens_du_mot_anglais`) ; justification : Le sens visé est l'œil au beurre noir (« mouse, shiner ») : autre sens du mot anglais, absent du français.

- mot français : « cathédrale » (nom)
- mot anglais : « cathedral »
- indication jointe à la traduction : (aucune)
- sens visé :
  - lemmes anglais : cathedral, duomo
  - glose : the principal Christian church building of a bishop's diocese
  - hyperonyme : church, church building ; glose : a place for public (especially Christian) worship; "the church was empty"
- réponse : **oui** ; justification : L'église principale d'un diocèse : c'est le sens du mot français.

## Adjudication

Tu es l'adjudicateur. Deux annotateurs ont jugé les éléments ci-dessous avec la consigne qui précède (partie commune et jugement 2b), et leurs avis diffèrent. Tu rends **le jugement final** de chaque élément : `oui`, `non` (avec un motif de la liste du jugement 2b) ou `indecidable`, avec une justification courte (une ligne, 30 mots au plus). Chaque élément porte, comme sur la feuille d'annotation, le mot français, le mot anglais, l'indication jointe à la traduction et le sens visé (lemmes anglais, glose, hyperonymes) : le jugement 2b décide.

**Comment trancher.** Tu appliques la **consigne** au mot français, au mot anglais, à l'indication jointe et au sens visé, pas aux avis. Les avis sont anonymes, rangés au hasard, et n'ont ni poids ni ordre : ni le nombre de mots, ni l'assurance, ni la place ne comptent. Un avis peut contenir une raison que tu n'avais pas vue : vérifie-la avec la consigne et retiens-la seulement si la consigne la soutient. Tu peux répondre autre chose que les deux avis (par exemple `indecidable`) si la consigne l'impose. Si une justification ne correspond pas à la réponse donnée, dis-le dans ta justification.

**Quand les avis ont la même réponse `non` et des motifs différents**, ta réponse est `non` ; choisis le motif d'après la consigne (définition de chaque motif du jugement 2b et précision 1).

**Règle et type pour chaque élément.** Pour chaque élément, tu notes : `type` (un code de la liste ci-dessous) et `regle` (une ligne : la règle de la consigne que tu appliques, ou, si la consigne ne tranche pas, la règle que tu retiens). Tu tiens aussi un **journal des règles** : pour chaque type que tu emploies (sauf `aucune`), une seule règle générale, la même pour tous les éléments de ce type. Si tu rencontres deux fois un cas du même type, tu appliques la même règle. Quand la consigne ne tranche pas un cas, choisis une règle, écris-la au journal, applique-la partout, et dis dans `regle` que la consigne ne tranche pas.

**Types.** La liste est fermée. Les types sont de simples étiquettes pour ranger tes règles : ils ne disent pas quelle réponse donner et n'ont aucune portée sémantique ; le contenu d'un type est la règle que tu écris au journal. Un cas qui n'entre dans aucun autre type est `autre`.

- `aucune` : pas d'ambiguïté de la consigne : l'un des deux avis applique mal la consigne ou manque une connaissance
- `casse_fr_en` : la casse du mot français, celle du mot anglais et celle des lemmes du synset visé ne coïncident pas : par exemple un mot anglais à majuscule dont le synset est en minuscules (casse inverse), un synset à majuscule dont le mot anglais est en minuscules, ou une majuscule de convention
- `indication_contre_synset` : l'indication jointe à la traduction vise un autre sens du mot français que celui du synset visé
- `sens_voisin_contre_autre_sens` : frontière entre les motifs `sens_voisin` et `autre_sens_du_mot_anglais` : le test de la relation (précision 1 du jugement 2b) ne départage pas les deux avis
- `propre_figure` : le synset visé et le sens traduit diffèrent par le propre et le figuré (ou le sens étendu)
- `action_agent_cause_effet` : le synset visé et le sens traduit sont reliés par une action, un agent, un résultat, une cause ou un effet
- `plus_general_plus_precis` : le synset visé est plus général ou plus précis que le sens traduit (cas particulier, cas général)
- `autre` : autre type : à décrire dans la règle

**Format de réponse.** Un fichier JSON : une liste d'objets `{id, reponse, motif, justification, type, regle}`, un par élément, avec l'`id` de la feuille (`motif` seulement si `reponse` vaut `non`). Un second fichier JSON, le journal : un objet `{type: règle générale}`. Aucun élément ne manque ni n'est répété. Ce format remplace celui de la partie commune.

**Limites.** Tu ne consultes aucune ressource extérieure. Tu ne cherches pas à reconstituer qui a donné quel avis ni pourquoi les éléments figurent sur la feuille.
