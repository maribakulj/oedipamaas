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

## Jugement 2a

**Question.** « Le mot anglais proposé est-il une traduction correcte d'un sens du mot français ? »

On te donne un mot français (un nom), un mot anglais, et parfois une *indication* qui accompagne la traduction (par exemple la précision du sens visé). Il n'y a pas de description de sens sur cette feuille. Demande-toi : un bon dictionnaire bilingue donnerait-il ce mot anglais comme équivalent du mot français, pour au moins un de ses sens ? Si oui, peu importe que ce sens soit le principal ou un sens secondaire.

- `oui` : équivalent reconnu, même pour un sens rare ou spécialisé du mot français. L'indication jointe peut être fausse ou incomplète ; si le mot anglais traduit bien un autre sens du mot français, réponds `oui`.
- `non` : le mot anglais n'est pas un équivalent. Motifs : `sans_rapport` (aucun rapport de sens) ; `sens_voisin` (trop général, trop précis ou seulement apparenté) ; `autre_categorie` (le mot anglais traduit un mot français d'une autre catégorie) ; `forme_fautive` (pas un mot anglais ou forme mal écrite) ; `autre`.
- `indecidable` : tu ne peux pas savoir (terme anglais ou français trop rare, indication contradictoire).

Les mots composés et les expressions anglais (« post office ») sont acceptés s'ils traduisent le mot français. Un sigle ou une forme en majuscules est jugé tel qu'il est écrit.

### Exemples (aucun n'est tiré des éléments à juger ; réponses rédigées pour illustrer, sans valeur de référence)

- mot français : « livre » (nom)
- mot anglais : « pound »
- indication jointe à la traduction : Unité monétaire
- réponse : **oui** ; justification : « livre » se traduit « pound » (livre sterling) ; l'indication précise le sens monétaire.

- mot français : « banque » (nom)
- mot anglais : « bank »
- indication jointe à la traduction : (aucune)
- réponse : **oui** ; justification : Équivalent usuel.

- mot français : « chaleur » (nom)
- mot anglais : « winter »
- indication jointe à la traduction : (aucune)
- réponse : **non** (motif `sans_rapport`) ; justification : Exemple fabriqué : « winter » (l'hiver) n'a aucun rapport avec la chaleur.

- mot français : « chaise » (nom)
- mot anglais : « furniture »
- indication jointe à la traduction : (aucune)
- réponse : **non** (motif `sens_voisin`) ; justification : Exemple fabriqué : « furniture » (le mobilier) est plus général que « chaise » et n'en est pas l'équivalent.

## Adjudication

Tu es l'adjudicateur. Deux annotateurs ont jugé les éléments ci-dessous avec la consigne qui précède (partie commune et jugement 2a), et leurs avis diffèrent. Tu rends **le jugement final** de chaque élément : `oui`, `non` (avec un motif de la liste du jugement 2a) ou `indecidable`, avec une justification courte (une ligne, 30 mots au plus). Sur cette feuille il n'y a ni glose, ni lemmes anglais, ni hyperonymes : le jugement 2a décide.

**Comment trancher.** Tu appliques la **consigne** au mot français, au mot anglais et à l'indication jointe, pas aux avis. Les avis sont anonymes, rangés au hasard, et n'ont ni poids ni ordre : ni le nombre de mots, ni l'assurance, ni la place ne comptent. Un avis peut contenir une raison que tu n'avais pas vue : vérifie-la avec la consigne et retiens-la seulement si la consigne la soutient. Tu peux répondre autre chose que les deux avis (par exemple `indecidable`) si la consigne l'impose. Si une justification ne correspond pas à la réponse donnée, dis-le dans ta justification.

**Quand les avis ont la même réponse `non` et des motifs différents**, ta réponse est `non` ; choisis le motif d'après la consigne (définition de chaque motif du jugement 2a).

**Règle et type pour chaque élément.** Pour chaque élément, tu notes : `type` (un code de la liste ci-dessous) et `regle` (une ligne : la règle de la consigne que tu appliques, ou, si la consigne ne tranche pas, la règle que tu retiens). Tu tiens aussi un **journal des règles** : pour chaque type que tu emploies (sauf `aucune`), une seule règle générale, la même pour tous les éléments de ce type. Si tu rencontres deux fois un cas du même type, tu appliques la même règle. Quand la consigne ne tranche pas un cas, choisis une règle, écris-la au journal, applique-la partout, et dis dans `regle` que la consigne ne tranche pas.

**Types** :

- `aucune` : pas d'ambiguïté de la consigne : l'un des deux avis applique mal la consigne ou manque une connaissance
- `casse_fr_en` : la casse du mot français et celle du mot anglais diffèrent, ou la majuscule change le mot (« Un sigle ou une forme en majuscules est jugé tel qu'il est écrit »)
- `emprunt` : le mot anglais est un emprunt (au français ou à une autre langue) ou un mot étranger conservé tel quel
- `genre` : le mot français désigne un genre ou un sexe (masculin, féminin) que le mot anglais ne porte pas, ou l'inverse (hero / heroine)
- `sigle_ou_mot_rare` : sigle, abréviation ou mot rare ou technique, que l'on peut ne pas connaître : la frontière entre hésitation et ignorance
- `faux_ami` : mot anglais de forme proche d'un mot français mais de sens différent ou seulement apparenté
- `equivalent_moins_courant` : l'équivalent anglais est possible ou donné par certains dictionnaires, mais n'est pas l'équivalent le plus courant
- `autre` : autre type : à décrire dans la règle

**Format de réponse.** Un fichier JSON : une liste d'objets `{id, reponse, motif, justification, type, regle}`, un par élément, avec l'`id` de la feuille (`motif` seulement si `reponse` vaut `non`). Un second fichier JSON, le journal : un objet `{type: règle générale}`. Aucun élément ne manque ni n'est répété. Ce format remplace celui de la partie commune.

**Limites.** Tu ne consultes aucune ressource extérieure. Tu ne cherches pas à reconstituer qui a donné quel avis ni pourquoi les éléments figurent sur la feuille.
