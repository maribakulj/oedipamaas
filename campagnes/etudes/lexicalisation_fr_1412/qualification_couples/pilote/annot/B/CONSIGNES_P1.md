# Consignes d'annotation lexicale

Ces consignes sont les mêmes pour tous les annotateurs. Lis la partie commune, puis la partie du jugement qui t'est demandé.

## Partie commune

**Ce que tu fais.** On te donne une feuille d'éléments (fichier JSON ou Markdown, mêmes éléments). Pour chacun, tu rends un jugement sur le français. Tu travailles élément par élément, sans chercher à savoir d'où il vient ni pourquoi il figure sur la feuille : cela ne change rien à la réponse correcte, et tu n'en as aucune information.

**Ce que tu ne fais pas.** Tu ne consultes aucune ressource extérieure : ni dictionnaire, ni moteur de recherche, ni fichier de l'ordinateur autre que ta feuille. Ta connaissance de la langue suffit ; si elle ne suffit pas, la réponse est `indecidable`. Tu ne cherches pas d'autres feuilles. Tu ne discutes pas la consigne dans ta réponse : si une règle te paraît ambiguë, applique-la au mieux, dis-le dans la justification.

**Que regarder.** Dans cet ordre : (1) la *glose* (la définition anglaise du sens) ; (2) les *lemmes anglais* du sens (les mots qui le désignent, quasi-synonymes) ; (3) les *hyperonymes* (le genre plus général : « un X est une sorte de... »). La glose décide ; les lemmes et les hyperonymes servent à la comprendre. Une seule glose peut contenir plusieurs exemples : le sens est celui de la glose, pas celui d'un exemple isolé.

**Les trois réponses.**

- `oui` : tu peux défendre la réponse positive avec ta connaissance de la langue, et tu pourrais citer ou imaginer un emploi réel.
- `non` : tu peux défendre la réponse négative. Le motif est alors obligatoire (codes ci-dessous).
- `indecidable` : ni `oui` ni `non` ne peut être défendu après réflexion, parce que (a) le mot ou le sens est trop rare ou trop technique pour que tu saches, (b) la glose est trop vague pour savoir de quel sens il s'agit, ou (c) deux lectures raisonnables de la consigne donnent des réponses différentes. Ne l'emploie pas pour éviter de choisir, ni par prudence : un doute léger se tranche (oui ou non) et se dit dans la justification. Dans la justification, dis ce qui manque.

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

Si plusieurs motifs s'appliquent, choisis celui qui explique le mieux pourquoi le sens est faux, dans l'ordre : `autre_categorie`, `autre_casse`, `mot_absent`, `autre_sens`, `sens_voisin`.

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

