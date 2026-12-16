"""Qualification des couples : écrit CONSIGNES.md (consigne unique des annotateurs, campagne et pilote) avec des exemples HORS échantillon et HORS pilote.

    python3 -I 09_consignes.py OUT_DIR COUPLES_JSON WORDNET_PL WN_G_PL

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : script Python d'expérimentation hors moteur ; bibliothèque standard seulement. Le texte est produit par un script pour que les exemples
(lemmes anglais, gloses) soient recopiés de WordNet sans faute et affichés exactement comme sur les feuilles. Les réponses des exemples sont des illustrations rédigées par le chercheur : ce ne sont
pas des étiquettes de la campagne. Chaque couple d'exemple est vérifié présent dans K (couples.json) ; les lemmes des exemples sont exclus du tirage du pilote (08_pilote.py) et ne sont pas dans la campagne.
Transmission : l'orchestrateur ne donne à un annotateur P1 que `## Partie commune` et `## Jugement 1` (extraction : 10_extraire_consignes.py), pour qu'il ne voie pas le jugement 2 avant le gel de P1."""
import sys, re, json, pathlib, collections

OUT, COUPLES, WN, WNG = pathlib.Path(sys.argv[1]), sys.argv[2], sys.argv[3], sys.argv[4]
rx = re.compile(r"s\((\d{9}),(\d+),'((?:[^'\\]|\\.|'')*)',([nvasr]),(\d+),(\d+)\)\.")
un = lambda t: t.replace("''", "'").replace('\\\\', '\\').replace("\\'", "'")
lem = collections.defaultdict(list); hyp = collections.defaultdict(list); sim = collections.defaultdict(list); gl = {}
for l in open(WN, encoding='utf-8'):
    m = rx.fullmatch(l.rstrip('\n'))
    if m:
        lem[m[1]].append((int(m[2]), un(m[3]).replace('_', ' ')))
    else:
        m = re.fullmatch(r'(hyp|sim)\((\d{9}),(\d{9})\)\.', l.rstrip('\n'))
        if m:
            (hyp if m[1] == 'hyp' else sim)[m[2]].append(m[3])
for l in open(WNG, encoding='utf-8'):
    m = re.fullmatch(r"g\((\d{9}),'((?:[^'\\]|\\.|'')*)'\)\.", l.rstrip('\n'))
    if m:
        gl[m[1]] = un(m[2])
POS = {'n': '1', 'v': '2', 'a': '3'}
NOMCAT = {'n': 'nom', 'v': 'verbe', 'a': 'adjectif'}
K = {(c['fkey'], c['synset']) for c in json.load(open(COUPLES, encoding='utf-8'))}
camp = {e['fkey'] for e in json.load(open(OUT / 'cle' / 'echantillon.json', encoding='utf-8'))}


def sens(s, titre):
    i = POS[s[-1]] + s[:8]
    o = ['- %s :' % titre, '  - lemmes anglais : %s' % ', '.join(x[1] for x in sorted(lem[i])), '  - glose : %s' % gl[i]]
    hs = sorted(hyp.get(i, []))[:2]
    for h in hs:
        o.append('  - hyperonyme : %s ; glose : %s' % (', '.join(x[1] for x in sorted(lem[h])), gl[h]))
    if not hs:
        for h in sorted(sim.get(i, []))[:1]:
            o.append('  - sens voisin (adjectif proche) : %s ; glose : %s' % (', '.join(x[1] for x in sorted(lem[h])), gl[h]))
        if not sim.get(i):
            o.append('  - hyperonyme : (aucun)')
    return o


def ex_p1(mot, synset, rep, motif, why):
    assert (mot, synset) in K and mot not in camp, (mot, synset)
    cat = NOMCAT[synset[-1]]
    L = ['- mot français : « %s » (%s)' % (mot, cat)] + sens(synset, 'sens proposé')
    return L + ['- réponse : **%s**%s ; justification : %s' % (rep, (' (motif `%s`)' % motif) if motif else '', why), '']


def ex_p2(mot, w, indic, synset, rep, motif, why, couple=True):
    if synset:
        assert (mot, synset) in K and mot not in camp, (mot, synset)
    L = ['- mot français : « %s » (nom)' % mot, '- mot anglais : « %s »' % w, '- indication jointe à la traduction : %s' % indic]
    if synset:
        L += sens(synset, 'sens visé')
    return L + ['- réponse : **%s**%s ; justification : %s' % (rep, (' (motif `%s`)' % motif) if motif else '', why), '']


T = []
T += ["# Consignes d'annotation lexicale", '',
      "Ces consignes sont les mêmes pour tous les annotateurs. Lis la partie commune, puis la partie du jugement qui t'est demandé.", '',
      '## Partie commune', '',
      "**Ce que tu fais.** On te donne une feuille d'éléments (fichier JSON ou Markdown, mêmes éléments). Pour chacun, tu rends un jugement sur le français. Tu travailles élément par élément, sans chercher à savoir "
      "d'où il vient ni pourquoi il figure sur la feuille : cela ne change rien à la réponse correcte, et tu n'en as aucune information.", '',
      "**Ce que tu ne fais pas.** Tu ne consultes aucune ressource extérieure : ni dictionnaire, ni moteur de recherche, ni fichier de l'ordinateur autre que ta feuille. Ta connaissance de la langue suffit ; "
      "si elle ne suffit pas, la réponse est `indecidable`. Tu ne cherches pas d'autres feuilles. Tu ne discutes pas la consigne dans ta réponse : si une règle te paraît ambiguë, applique-la au mieux, dis-le dans la justification.", '',
      "**Que regarder.** Dans cet ordre : (1) la *glose* (la définition anglaise du sens) ; (2) les *lemmes anglais* du sens (les mots qui le désignent, quasi-synonymes) ; (3) les *hyperonymes* (le genre plus général : « un X est une sorte de... »). "
      "La glose décide ; les lemmes et les hyperonymes servent à la comprendre. Une seule glose peut contenir plusieurs exemples : le sens est celui de la glose, pas celui d'un exemple isolé.", '',
      "**Les trois réponses.**", '',
      "- `oui` : tu peux défendre la réponse positive avec ta connaissance de la langue, et tu pourrais citer ou imaginer un emploi réel.",
      "- `non` : tu peux défendre la réponse négative. Le motif est alors obligatoire (codes ci-dessous).",
      "- `indecidable` : ni `oui` ni `non` ne peut être défendu après réflexion, parce que (a) le mot ou le sens est trop rare ou trop technique pour que tu saches, (b) la glose est trop vague pour savoir de quel sens il s'agit, ou (c) deux lectures raisonnables de la consigne donnent des réponses différentes. "
      "Ne l'emploie pas pour éviter de choisir, ni par prudence. Dans la justification, dis ce qui manque.", '',
      "**Hésitation et ignorance.** `indecidable` répond à une *ignorance* (tu n'as pas de quoi juger), pas à une *hésitation* (tu juges, mais sans certitude). Règle : si, tout bien pesé, une réponse te paraît plus probable que l'autre, donne-la et écris « doute » dans la justification avec la raison du doute ; "
      "tu ne réponds `indecidable` que si c'est vraiment pile ou face, ou si tu ne connais pas assez le mot ou le domaine pour pencher. Une nuance d'intensité, de registre ou de connotation entre ta définition du mot et la glose n'est pas un doute sur le sens : si les deux peuvent désigner la même chose dans la même phrase, c'est `oui`.", '',
      "**Justification : obligatoire, une ligne** (30 mots au plus) pour chaque élément, y compris pour `oui`. Elle dit *pourquoi* (l'emploi, la différence de sens, la catégorie), pas seulement la réponse recopiée.", '',
      "**Les majuscules et les minuscules comptent.** « Grue » (la constellation) n'est pas « grue » (l'oiseau ou la machine). Une forme à majuscule (nom propre, constellation, sigle) est un autre mot que sa forme en minuscules.", '',
      "**Les catégories comptent.** « aimer » est un verbe : il n'a pas de sens d'adjectif. La catégorie est donnée sur la feuille (nom, verbe, adjectif) ; le sens doit être un sens du mot *dans cette catégorie*.", '',
      "**Les registres.** Un sens familier, argotique, vieilli, régional (belge, québécois, suisse, africain) ou spécialisé compte comme un sens du mot s'il est attesté. Un sens purement figuré compte s'il est courant ; une métaphore d'un seul auteur ne compte pas.", '',
      "**Format de réponse.** Un fichier JSON : une liste d'objets `{id, reponse, motif, justification}`, un par élément, dans n'importe quel ordre, avec l'`id` recopié. `motif` est présent seulement quand `reponse` vaut `non`. Aucun élément ne doit manquer ni être répété.", '']
T += ['## Jugement 1', '',
      "**Question.** « Le mot français donné a-t-il ce sens, dans cette catégorie grammaticale ? »", '',
      "On te donne un mot français (parfois deux formes séparées par « / » : le sens doit valoir pour la forme telle qu'écrite ; s'il ne vaut que pour l'une, réponds `non` avec le motif `autre_casse`), sa catégorie, "
      "et un sens décrit en anglais (lemmes, glose, hyperonymes). Les mots anglais décrivent le sens ; ils ne prouvent pas que le mot français l'a. **Ne cherche pas à retrouver le mot français à partir des mots anglais** : demande-toi si le mot français peut, dans un texte français, désigner ce que décrit la glose.", '',
      "**`oui`** quand un francophone cultivé reconnaît ce sens au mot. **`non`** quand le mot n'a pas ce sens, avec un des motifs :", '',
      "- `autre_sens` : le mot existe dans cette catégorie, mais avec d'autres sens (pas celui-ci) ;",
      "- `sens_voisin` : le mot a un sens proche (plus général, plus précis ou apparenté) mais pas exactement celui-ci. Un sens **plus précis** qu'un sens du mot (un cas particulier qu'une paraphrase suffit à désigner) n'est pas un sens du mot ; un sens **plus général** non plus ;",
      "- `autre_categorie` : le mot existe en français, mais pas dans cette catégorie grammaticale ;",
      "- `autre_casse` : ce sens est celui d'une forme écrite avec une autre casse (nom propre, sigle, majuscule) ;",
      "- `mot_absent` : le mot n'existe pas en français sous cette forme ;",
      "- `autre` : autre cas ; précise-le dans la justification.", '',
      "Si plusieurs motifs s'appliquent : `autre_categorie`, `autre_casse` et `mot_absent` passent d'abord (dans cet ordre) ; entre `autre_sens` et `sens_voisin`, applique le test de la relation ci-dessous.", '',
      '### Précisions du jugement 1', '',
      "**1. Le mot seul (test de la phrase neutre).** Le sens est un sens du *mot* si le mot **seul**, dans une phrase ordinaire, suffit à le désigner, sans complément ni précision ajoutés qui, eux, feraient le travail. "
      "Si c'est l'expression plus longue (« coup de ... », « ... d'esprit », « ... de Y ») qui désigne ce que décrit la glose et que le mot seul ne le fait pas, la réponse est `non`. "
      "Exemple de `non` : « pinceau » (l'outil) et « coup de pinceau » (la touche) : « il a donné un pinceau » ne veut pas dire cela. Exemple de `oui` : « il a vidé une bouteille » désigne naturellement le contenu : le mot seul a ce sens.", '',
      "**2. `sens_voisin` ou `autre_sens` : le test de la relation.** `sens_voisin` n'est permis que si tu peux écrire, dans la justification, **un sens que le mot a réellement** et **la relation** qui le relie au sens proposé : cas plus particulier, cas plus général, "
      "outil et résultat de son usage (action, coup, trace), contenant et contenu, partie et tout, sens propre et figuré, cause et effet. Sinon, c'est `autre_sens` (le sens proposé n'a aucun lien que tu saches nommer avec un sens du mot). "
      "Un sens plus précis qu'un sens du mot (« oiseau de proie » pour « oiseau ») ou plus général n'est pas un sens du mot : `non`, `sens_voisin`.", '',
      "**3. Propre et figuré.** Un sens figuré est un sens du mot si un dictionnaire courant le donne ou si tout francophone l'emploie sans l'expliquer (test de la phrase neutre appliqué à ce sens figuré). "
      "Si le sens proposé n'est que le littéral d'un mot dont tu ne connais que l'emploi figuré, ou l'inverse, applique le même test à lui : `oui` s'il passe, sinon `non` avec `sens_voisin` et la relation « propre et figuré ».", '',
      "**4. Une forme qui n'est pas une forme d'entrée.** Le mot est jugé comme **entrée de dictionnaire** (un infinitif pour un verbe, le masculin singulier pour un adjectif, le singulier pour un nom), dans la catégorie indiquée. "
      "Si la forme donnée n'est la forme d'entrée d'aucun mot (« chantons », forme conjuguée de « chanter », n'est pas une entrée), réponds `non` avec `mot_absent` : on ne remplace pas la forme par son infinitif ou son singulier. "
      "Si la forme est une forme d'entrée, même d'un mot d'une autre catégorie, juge cette entrée dans la catégorie indiquée : elle n'y a pas de sens, `autre_categorie`. "
      "Raison de la règle : on juge un mot tel qu'il est écrit sur la feuille ; si l'annotateur le remplaçait par son lemme, la réponse dépendrait de sa volonté de lemmatiser et non du mot.", '',
      "**5. Sens technique, sens étranger.** La charge de la preuve est la suivante. `oui` demande que tu puisses citer ou construire un emploi réel du mot avec ce sens. `non` demande que tu connaisses les sens du mot ou l'usage du domaine, et que tu puisses écrire dans la justification "
      "**ce que le mot signifie à la place**, ou **le mot que le français emploie pour ce sens**. Si tu ne peux fournir ni l'un ni l'autre (domaine que tu ne connais pas), c'est `indecidable`, pas `non`. "
      "Une réalité qui, en français, porte un autre nom ou n'a qu'un nom propre étranger (un lieu étranger, un sigle anglais) n'est pas un sens du mot : `non`, `autre_sens`.", '',
      "**6. `autre_casse` : le test de la casse.** Réponds `autre_casse` seulement si le mot, écrit avec l'autre casse (majuscule initiale, ou tout en minuscules), **aurait** ce sens (« Mercure » la planète, « mercure » le métal). "
      "Si même avec une autre casse le mot n'aurait pas ce sens, c'est `autre_sens`.", '',
      "### Exemples (aucun n'est tiré des éléments à juger ; réponses rédigées pour illustrer, sans valeur de référence)", '']
T += ex_p1('banque', '08420278-n', 'oui', None, "« banque » désigne l'établissement financier qui reçoit des dépôts.")
T += ex_p1('banque', '00169305-n', 'non', 'autre_sens', "« banque » n'est pas la manœuvre d'inclinaison d'un avion ; ce sens est celui de l'anglais bank.")
T += ex_p1('chaleur', '00372665-v', 'non', 'autre_categorie', "« chaleur » est un nom ; chauffer ou se réchauffer est un verbe, pas un sens de « chaleur ».")
T += ex_p1('grue', '09295455-n', 'non', 'autre_casse', "La constellation s'écrit « la Grue » avec majuscule ; « grue » désigne l'oiseau ou la machine.")
T += ex_p1('avocat', '10490557-n', 'non', 'sens_voisin', "« avocat » désigne tout défenseur de métier ; « défenseur commis d'office » est un cas particulier qui se dit par paraphrase.")
T += ["*Pas d'exemple d'`indecidable` : on ne veut pas laisser croire qu'il est fréquent. Un cas typique : un terme de blason ou de botanique que tu ne connais pas et que la glose ne permet pas de situer.*", '']
T += ['## Jugement 2a', '',
      "**Question.** « Le mot anglais proposé est-il une traduction correcte d'un sens du mot français ? »", '',
      "On te donne un mot français (un nom), un mot anglais, et parfois une *indication* qui accompagne la traduction (par exemple la précision du sens visé). Il n'y a pas de description de sens sur cette feuille. "
      "Demande-toi : un bon dictionnaire bilingue donnerait-il ce mot anglais comme équivalent du mot français, pour au moins un de ses sens ? Si oui, peu importe que ce sens soit le principal ou un sens secondaire.", '',
      "- `oui` : équivalent reconnu, même pour un sens rare ou spécialisé du mot français. L'indication jointe peut être fausse ou incomplète ; si le mot anglais traduit bien un autre sens du mot français, réponds `oui`.",
      "- `non` : le mot anglais n'est pas un équivalent. Motifs : `sans_rapport` (aucun rapport de sens) ; `sens_voisin` (trop général, trop précis ou seulement apparenté) ; `autre_categorie` (le mot anglais traduit un mot français d'une autre catégorie) ; `forme_fautive` (pas un mot anglais ou forme mal écrite) ; `autre`.",
      "- `indecidable` : tu ne peux pas savoir (terme anglais ou français trop rare, indication contradictoire).", '',
      "Les mots composés et les expressions anglais (« post office ») sont acceptés s'ils traduisent le mot français. Un sigle ou une forme en majuscules est jugé tel qu'il est écrit.", '',
      "### Exemples (aucun n'est tiré des éléments à juger ; réponses rédigées pour illustrer, sans valeur de référence)", '']
T += ex_p2('livre', 'pound', 'Unité monétaire', None, 'oui', None, "« livre » se traduit « pound » (livre sterling) ; l'indication précise le sens monétaire.")
T += ex_p2('banque', 'bank', '(aucune)', None, 'oui', None, "Équivalent usuel.")
T += ex_p2('chaleur', 'winter', '(aucune)', None, 'non', 'sans_rapport', "Exemple fabriqué : « winter » (l'hiver) n'a aucun rapport avec la chaleur.")
T += ex_p2('chaise', 'furniture', '(aucune)', None, 'non', 'sens_voisin', "Exemple fabriqué : « furniture » (le mobilier) est plus général que « chaise » et n'en est pas l'équivalent.")
T += ['## Jugement 2b', '',
      "**Question.** « Le synset visé correspond-il à un sens du mot français pour lequel le mot anglais est une traduction correcte ? » (Un *synset* est un sens décrit par ses lemmes anglais, sa glose et ses hyperonymes.)", '',
      "Tu ne reçois cette feuille que pour des traductions déjà jugées correctes. Le mot anglais est polysémique en général : il a plusieurs sens. On te demande si le sens visé est **celui qui traduit le mot français**, et non un autre sens du mot anglais.", '',
      "- `oui` : le sens décrit (glose, lemmes) est le sens du mot français que traduit le mot anglais.",
      "- `non` : le synset décrit autre chose. Motifs : `autre_sens_du_mot_anglais` (un autre sens du mot anglais, sans rapport avec le sens du mot français) ; `sens_voisin` (un sens proche, plus général ou plus précis, mais pas celui qui est traduit) ; `autre_categorie` (le synset est d'une autre catégorie que le mot traduit) ; `autre_casse` (le synset est celui d'une forme anglaise à majuscule, nom propre ou sigle) ; `autre`.",
      "- `indecidable` : la glose est trop vague ou le sens du mot français visé ne peut pas être reconnu.", '',
      "Un synset qui contient le mot anglais parmi ses lemmes n'est pas pour autant le bon sens : c'est précisément ce qu'on veut savoir.", '',
      '### Précisions du jugement 2b', '',
      "**1. `sens_voisin` ou `autre_sens_du_mot_anglais` : le test de la relation.** `sens_voisin` n'est permis que si tu peux écrire, dans la justification, **le sens du mot anglais qui traduit réellement le mot français** et **la relation** qui le relie au synset visé : cas plus particulier, cas plus général, "
      "outil et résultat de son usage (action, coup, trace), contenant et contenu, partie et tout, sens propre et figuré (ou étendu), cause et effet. Sinon, c'est `autre_sens_du_mot_anglais` (le synset est un sens du mot anglais que tu ne sais relier par aucune relation nommable au sens traduit). "
      "Dans les deux cas la réponse est `non` : le motif décrit seulement la distance entre les deux sens.", '',
      "**2. Registre, intensité, portée de la glose.** Le registre (familier, soutenu, rare) et l'intensité ne changent pas le sens. Les précisions de la glose introduites par « especially », « usually », « often », « typically », « such as », « e.g. » ou données en exemple entre guillemets **ne restreignent pas** le sens ; "
      "une restriction posée dans le corps même de la définition (sans ces marqueurs) le restreint. Test de la phrase neutre : le mot français, dans un de ses sens, et le mot anglais, dans le sens décrit, pourraient-ils désigner la même chose dans la même phrase ? Si oui, `oui`, même avec une nuance. "
      "Si le synset désigne un cas plus particulier ou plus général que le mot français ne désigne pas seul, `non` avec `sens_voisin` (relation : plus particulier ou plus général).", '',
      "### Exemples (aucun n'est tiré des éléments à juger ; réponses rédigées pour illustrer, sans valeur de référence)", '']
T += ex_p2('livre', 'book', 'Ensemble de pages reliées', '02870092-n', 'oui', None, "Le livre-objet : « book, volume » est le sens traduit.")
T += ex_p2('livre', 'pound', 'Unité monétaire', '01175316-n', 'non', 'autre_sens_du_mot_anglais', "Le sens visé est l'action de frapper (« pound » = pilonner), sans rapport avec la monnaie ou la masse.")
T += ex_p2('souris', 'mouse', '(aucune)', '03793489-n', 'oui', None, "La souris d'ordinateur est un sens du mot français et « computer mouse » le traduit.")
T += ex_p2('souris', 'mouse', '(aucune)', '14289387-n', 'non', 'autre_sens_du_mot_anglais', "Le sens visé est l'œil au beurre noir (« mouse, shiner ») : autre sens du mot anglais, absent du français.")
T += ex_p2('cathédrale', 'cathedral', '(aucune)', '02984203-n', 'oui', None, "L'église principale d'un diocèse : c'est le sens du mot français.")
(OUT / 'CONSIGNES.md').write_text('\n'.join(T) + '\n', encoding='utf-8')
print('CONSIGNES.md : %d lignes' % len(T))
