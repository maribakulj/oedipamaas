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

## Adjudication

Tu es l'adjudicateur. Deux annotateurs ont jugé les éléments ci-dessous avec la consigne qui précède, et leurs avis diffèrent. Tu rends **le jugement final** de chaque élément.

**Comment trancher.** Tu appliques la **consigne** au mot et au sens, pas aux avis. Les avis sont anonymes, rangés au hasard, et n'ont ni poids ni ordre : ni le nombre de mots, ni l'assurance, ni la place ne comptent. Un avis peut contenir une raison que tu n'avais pas vue : vérifie-la avec la consigne et retiens-la seulement si la consigne la soutient. Tu peux répondre autre chose que les deux avis (par exemple `indecidable`) si la consigne l'impose. Si une justification ne correspond pas à la réponse donnée, dis-le dans ta justification.

**Quand les avis ont la même réponse `non` et des motifs différents**, ta réponse est `non` ; choisis le motif d'après la consigne (ordre des motifs, tests de la relation et de la casse).

**Règle et type pour chaque élément.** Pour chaque élément, tu notes : `type` (un code de la liste ci-dessous) et `regle` (une ligne : la règle de la consigne que tu appliques, ou, si la consigne ne tranche pas, la règle que tu retiens). Tu tiens aussi un **journal des règles** : pour chaque type que tu emploies (sauf `aucune`), une seule règle générale, la même pour tous les éléments de ce type. Si tu rencontres deux fois un cas du même type, tu appliques la même règle. Deux cas ne sont pas tranchés par la consigne : l'**usage élargi** d'un mot de sens précis (une espèce pour la famille) et la **forme telle qu'écrite** qui aurait le sens même rarement avant que le test de casse ne s'applique (le chiffre romain en minuscules). Pour ces deux types, choisis une règle, écris-la au journal, applique-la partout, et dis dans `regle` que la consigne ne tranche pas.

**Types** :

- `aucune` : pas d'ambiguïté de la consigne : l'un des deux avis applique mal la consigne ou manque une connaissance
- `forme_non_lemmatisee` : pluriel, féminin ou forme conjuguée qui n'est pas une forme d'entrée (précision 4)
- `double_casse` : plusieurs formes affichées « a / b », ou formes qui ne diffèrent que par la casse
- `sens_pluriel_ou_pronominal` : sens qui n'existe qu'au pluriel ou à la forme pronominale
- `locution_ou_mot_seul` : le sens est porté par une locution ou une expression, pas par le mot seul (précision 1)
- `plus_precis_plus_general` : sens plus précis ou plus général qu'un sens du mot (précision 2)
- `usage_elargi` : usage élargi d'un mot de sens précis (une espèce pour la famille, une marque pour la catégorie) : la consigne v3 ne tranche pas
- `forme_ecrite_avant_casse` : la forme telle qu'écrite pourrait avoir le sens, même rarement, avant le test de casse : la consigne v3 ne tranche pas
- `propre_ou_figure` : sens propre ou figuré (précision 3)
- `technique_ou_etranger` : sens technique ou sens étranger, charge de la preuve (précision 5)
- `test_de_la_casse` : autre casse, nom propre, sigle (précision 6)
- `categorie` : catégorie grammaticale indiquée
- `hesitation_ou_ignorance` : oui, non ou indécidable : la frontière hésitation / ignorance
- `autre` : autre type : à décrire dans la règle

**Format de réponse.** Un fichier JSON : une liste d'objets `{id, reponse, motif, justification, type, regle}`, un par élément, avec l'`id` de la feuille (`motif` seulement si `reponse` vaut `non`). Un second fichier JSON, le journal : un objet `{type: règle générale}`. Aucun élément ne manque ni n'est répété. Ce format remplace celui de la partie commune.

**Limites.** Tu ne consultes aucune ressource extérieure. Tu ne cherches pas à reconstituer qui a donné quel avis ni pourquoi les éléments figurent sur la feuille.
