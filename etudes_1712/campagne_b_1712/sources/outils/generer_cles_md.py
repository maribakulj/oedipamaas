#!/usr/bin/env python3
"""Génère CLES_PRIORITAIRES.md : les tableaux viennent des TSV de sources/donnees ; le texte par famille est la rédaction du dossier (entrée manuelle, ci-dessous).
Usage : python3 -I generer_cles_md.py DOSSIER_DONNEES SORTIE.md
"""
import csv, sys, collections
D, OUT = sys.argv[1], sys.argv[2]
def lire(n): return list(csv.DictReader(open(f"{D}/{n}", encoding='utf-8'), delimiter='\t'))
cles = lire('cles_prioritaires.tsv'); ecart = lire('ecartees.tsv'); exs = lire('exemples_banc.tsv'); cand = lire('candidats_iconclass.tsv')
ex_par = collections.defaultdict(list)
for e in exs: ex_par[(e['langue'], e['cle'])].append(e['cas'])
fam = collections.OrderedDict()
for c in cles: fam.setdefault(c['famille'], []).append(c)

# --- rédaction par famille (jugements du rédacteur : chaque fait externe renvoie à une référence R.. de sources/references_verifiees.tsv ou est marqué « non vérifié ») ---
T = {}
T['F01'] = dict(titre="Marie, mère de Jésus (« la Vierge »)",
 ancres="11F « la Vierge Marie » (rubrique, sans atome de nom) ; 11F2 « Marie (sans l'enfant Jésus) » ; 11F235 « Vierge ouvrante » (un type de statue, pas un individu) ; 11H(BRUNO)34 « la Sainte Vierge apparaît à St Bruno » (porte VIERGE) ; 11H(JOACHIM) « père de Marie », dont la liste de noms contient MARY (clé parasite, voir § 5).",
 cand="Vérifiés au niveau du titre d'article : Marie, mère de Jésus (R22) ; Marie-Madeleine (R07, famille F12) ; Marie d'Égypte, Marie de Cléophas, Marie mère de Jean Marc (R22, titres d'index, pages non ouvertes). À établir : les autres saintes Marie (R33, R34) ; les porteurs du prénom hors Bible (le banc contient « Marie-Anne de Bourbon », cas dc-019, qui n'est pas Marie).",
 src="R22, R07 ; R33 et R34 pour les saintes ; R01 pour les notations.",
 amb="« Vierge » est un titre de Marie, mais aussi un type d'objet (Vierge ouvrante, 11F235), un type d'image et un qualificatif (saintes « vierges et martyres », libellé de 11HH(MARGARET)). VIERGE (fr, 26 notations) et VIRGIN (en, 6) ne couvrent pas les mêmes notations : l'alias VIERGE = MARIE = VIRGIN = MARY doit être posé explicitement, et il est certain seulement dans le domaine de l'iconographie chrétienne. MARIE (fr) et MARY (en) comptent 298 et 325 notations ; dans le banc, MARIE en anglais apparaît une fois comme nom français dans un texte anglais.",
 clot="Aucune source ne clôt « tous les individus nommés Marie ». Au mieux : relecteur, pour un périmètre déclaré (personnages bibliques et saintes d'une source d'autorité) ; sinon postulée.")
T['F02'] = dict(titre="Jésus-Christ",
 ancres="11D « le Christ » ; 73C « la vie publique de Jésus-Christ » ; 73D « la Passion » ; 73E « de la Résurrection à la Pentecôte » ; 11H(JOSEPH) dont la liste de noms contient CHRIST (libellé « père adoptif du Christ ») : clé parasite, voir § 5.",
 cand="Un individu : Jésus de Nazareth (R22, titre d'index « Jesus Christ »). Alias à poser : CHRIST, JESUS, JESUS-CHRIST, CHRIST-CHILD (Enfant Jésus, 11D232). Candidats d'homonymie à établir : « Christ » comme type d'image (Christ de pitié) ou comme titre d'autres figures.",
 src="R22 (titre d'index) ; R01.",
 amb="Trois clés françaises pour un seul individu (CHRIST 271, JESUS 216, JESUS-CHRIST 505 notations) : si une seule est close, les conclusions diffèrent selon le mot employé par le texte. L'enfant et l'adulte sont le même individu à deux âges (identité narrative, pas une question de clôture). CHRIST apparaît en liste de noms de 24 notations « individu » (11H(JOSEPH) et ses sous-notations) pour une autre raison que la désignation.",
 clot="Le plus simple de la liste : un individu. Relecteur plausible ; source seule insuffisante (R22 non lu en détail).")
T['F03'] = dict(titre="Jean (l'Évangéliste, le Baptiste, autres)",
 ancres="11H(JOHN) « l'apôtre Jean l'Évangéliste » (liste de noms : JEAN, JOHN, JOHN THE EVANGELIST) ; 11H(JOHN THE BAPTIST) « Jean Baptiste » ; 11H(JOHN & PAUL) « les frères martyrs Jean et Paul de Rome » ; 73C1 « histoire de Jean Baptiste » ; 73A « Jean le Baptiste et la Vierge ».",
 cand="Vérifiés au niveau du titre : Jean l'Évangéliste (R08), Jean le Baptiste (R09) ; Jean de Rome, martyr avec Paul (libellé Iconclass). À établir : Jean Marc (R22, titre d'index), Jean de Patmos (identité avec l'Évangéliste : à lire dans R08, non fait), les saints Jean (Chrysostome, de la Croix, de Dieu, etc.) par R33, R34.",
 src="R08, R09, R22 ; R33, R34 ; R01.",
 amb="La clé JOHN est celle de 11H(JOHN) (l'Évangéliste), alors que dans le banc elle désigne le Baptiste (co-022, ep-005) ou l'Évangéliste (co-002) : la clé ne tranche pas. BAPTIST (3 cas) est une épithète lue comme un nom. Graphies : « Jean-Baptiste » avec trait d'union (fr, 5 cas, 21 textes) a pour clé JEAN-BAPTISTE, sans aucune notation, alors que « Jean Baptiste » sans trait d'union a 109 notations : appariement manqué. « Jean l'Évangéliste » : clé JEAN L'EVANGELISTE (2 notations) distincte de JOHN THE EVANGELIST.",
 clot="Relecteur, sur périmètre déclaré. La question d'identité entre l'apôtre, l'Évangéliste et l'auteur de l'Apocalypse exige une source dite ; elle n'est pas tranchée ici.")
T['F04'] = dict(titre="Joseph",
 ancres="11H(JOSEPH) « Joseph de Nazareth, époux de Marie » ; 11I62(JOSEPH) « Joseph (hors du contexte biblique) » (personnages masculins de l'Ancien Testament) ; 71D « Genèse : histoire de Joseph ».",
 cand="Vérifiés au niveau du titre : Joseph de Nazareth (R10), Joseph d'Arimathie (R22, titre d'index) ; le patriarche, fils de Jacob (Iconclass 71D, 11I62(JOSEPH)). À établir : les saints Joseph (R33, R34).",
 src="R10, R22 ; R01 ; R33, R34.",
 amb="Au moins trois Joseph bibliques très fréquents en iconographie. Dans le banc, « Joseph of Arimathea » (cas mn-015) est lu avec la forme « Joseph » seule (contexte relevé dans exemples_banc.tsv) : lecture tronquée possible, à confirmer par l'ingénieur du moteur.",
 clot="Relecteur sur périmètre biblique : une concordance du texte biblique peut clore la liste des Joseph du canon (clôture attestée par source pour l'énumération, par relecteur pour l'identification).")
T['F05'] = dict(titre="Pierre",
 ancres="11H(PETER) « l'apôtre Pierre, premier évêque de Rome » ; 11H(PETER NOLASCO) « co-fondateur de l'ordre des Mercédaires » ; 73F « vies et actes des apôtres ».",
 cand="Vérifiés : Pierre l'apôtre (R11) ; Pierre Nolasque (libellé Iconclass). À établir : les autres saints Pierre (R33, R34).",
 src="R11 ; R01 ; R33, R34.",
 amb="« Simon Pierre » et « Simon » sont des alias de naissance à poser (clé SIMON, hors lot). PIERRE est aussi le nom commun « pierre » : la clé est la même, l'individu n'est pas visé.",
 clot="Relecteur sur périmètre déclaré.")
T['F06'] = dict(titre="Jérôme",
 ancres="11H(JEROME) « le moine et ermite Jérôme (Hieronymus) » (liste de noms : HIERONYMUS, JEROME).",
 cand="Vérifiés : Jérôme de Stridon (R06), Jérôme de Prague (R26), Jérôme de Pavie, Jérôme Émilien, Jérôme Hermosilla (R27). Homonyme hors hagiographie, connaissance générale du rédacteur non vérifiée ici : le peintre Hieronymus Bosch (Jérôme Bosch).",
 src="R06, R26, R27 ; R32 (chapitre de la Légende dorée sur Jérôme) ; R01.",
 amb="La clé accent-pliée JEROME confond « Jérôme » et « Jerome ». HIERONYMUS est une clé distincte, à poser comme alias certain de JEROME (latin). Le dépôt garde déjà la perte « JEROME contre JEROME DE PRAGUE » du K vertical (docs/BILAN_NOYAU_0_4.md, D-quater) : ce cas est réel.",
 clot="Relecteur sur périmètre (saints et auteurs de la tradition latine) ; source seule insuffisante.")
T['F07'] = dict(titre="Judith",
 ancres="71U « le livre de Judith » ; 71U41 « Judith et Holopherne ». Aucune notation « à nom » 11HH(JUDITH) n'a de libellé.",
 cand="Vérifié : Judith, héroïne du livre de Judith (R12). Homonymes à établir (autres Judith bibliques et saintes).",
 src="R12 ; R31 (Liber Iudith, texte non ouvert).",
 amb="L'ambiguïté du banc est celle du texte : « Judith ou Tomyris » (mn-019), « n'est pas Judith : c'est Salomé » (pi-022). La clôture de la clé n'y répond pas ; la distinction entre Judith, Salomé et Tomyris est un fait de K (distincts).",
 clot="Source (livre de Judith) + relecteur pour l'identification.")
T['F08'] = dict(titre="Holopherne",
 ancres="71U2 « la campagne d'Holopherne » ; 71U21, 71U22.",
 cand="Vérifié : Holopherne, général dans le livre de Judith (R12). Autres porteurs : à établir.",
 src="R12 ; R31.",
 amb="Graphies HOLOPHERNE (fr), HOLOFERNES (en) : alias de graphie, certains. Le banc donne 6 cas en français, 3 en anglais.",
 clot="Source + relecteur, périmètre biblique.")
T['F09'] = dict(titre="Tobie et Tobit",
 ancres="71T « le livre de Tobit » ; 71T7 « histoire de Tobias : le retour de Tobias » ; 71T8 « mort de Tobit ».",
 cand="Vérifiés : Tobias (le fils) et Tobias l'Ancien, père, dit aussi Tobit (R13). Le banc (pi-001, sa-014) montre les deux.",
 src="R13 ; R31 (Liber Thobis) ; R01.",
 amb="Les deux personnages portent le même nom en tradition latine ; Iconclass FR distingue « Tobie » (fils) et « Tobit » (père, 32 notations) : TOBIT est une clé distincte, hors lot, à poser avec TOBIAS/TOBIE. La répartition des noms entre les deux individus change selon la tradition (R13 ; à confirmer par le relecteur dans R31).",
 clot="Source (livre) + relecteur ; effectif minimal 2.")
T['F10'] = dict(titre="Hérode",
 ancres="11I72(HEROD) « Hérode (hors du contexte biblique) » ; 73B (naissance et jeunesse du Christ) ; 73C (vie publique).",
 cand="Vérifiés : Hérode le Grand, Archélaüs, Antipas, Agrippa I, Agrippa II (R14) ; Hérode de Chalcis et « Hérode II Philippe » en plus (R23). Hérodiade est une autre personne (clé HERODIADE, hors lot).",
 src="R14, R23 ; R22 (titre d'index) ; R01.",
 amb="Même clé, individus différents selon la scène : Hérode le Grand (massacre des Innocents), Antipas (Baptiste, Passion), Agrippa I (Actes). Dans le banc, « le roi Hérode » ordonne la mort de Jean-Baptiste (mn-009) : le texte dit « roi » alors qu'Antipas est tétrarque (R23) ; identification par le contexte narratif. En anglais, la clé est HEROD ; les listes d'Iconclass portent aussi les clés de l'autre langue.",
 clot="Source (dynastie hérodienne) pour l'énumération ; relecteur pour l'identification par scène.")
T['F11'] = dict(titre="Martin",
 ancres="11H(MARTIN) « Martin, évêque de Tours ».",
 cand="Vérifié : Martin de Tours (R17). À établir : les autres saints Martin, les papes Martin (R33, R34).",
 src="R17 ; R32 ; R33, R34.",
 amb="Nom très courant, aussi patronyme et toponyme (Saint-Martin) : la clé ne distingue pas. Le banc ne montre que Martin de Tours (cas co-007, nr-004, pi-003, la cape partagée).",
 clot="Relecteur sur périmètre déclaré.")
T['F12'] = dict(titre="Marie-Madeleine",
 ancres="11HH(MARY MAGDALENE) « la pécheresse pénitente » : **notation non compilée** (lettres doublées, § 5) ; 73D17 et 73E25 (scènes) ; 11M30 « les trois Vertus théologales ~ Barbe, Catherine et Marie Madeleine ».",
 cand="Vérifié : Marie-Madeleine (R07). Les traditions qui fusionnent ou distinguent Marie de Béthanie et la pécheresse sont à lire dans R07 (non fait ici) ; le libellé Iconclass « la pécheresse pénitente » choisit une identification.",
 src="R07 ; R22 ; R01.",
 amb="Graphie : « Marie-Madeleine » avec trait d'union (fr, 2 cas, 6 textes) a pour clé MARIE-MADELEINE, sans notation ; la clé MARIE MADELEINE (sans trait d'union) a 39 notations : appariement manqué.",
 clot="Relecteur ; identité composite.")
T['F13'] = dict(titre="Raphaël",
 ancres="71T51 « la rencontre de Tobie et de l'ange Raphaël » ; 71T43 ; 11G (anges).",
 cand="Vérifiés : l'archange Raphaël (R15) ; Raphaël, le peintre (R15, titre d'index ; R35 pour l'enregistrement ULAN « Raphael », dates non lues).",
 src="R15, R35 ; R01.",
 amb="Le banc ne contient que l'ange (ep-017, ee-005, pi-001, sa-014), mais un catalogue d'œuvres cite souvent « d'après Raphaël » : l'homonymie ange/peintre est la plus aiguë ici et le banc ne l'exerce pas. En anglais, « angel Raphael » est lu comme un seul nom ANGEL RAPHAEL (4 cas, 8 textes), sans notation, alors que RAPHAEL en a 9.",
 clot="Relecteur ; deux individus au moins.")
T['F14'] = dict(titre="Salomé",
 ancres="11I73(SALOME) « Salomé (hors du contexte biblique) » ; 73C (vie publique, la mort du Baptiste).",
 cand="Vérifiés : deux Salomé, la fille d'Hérodiade et la sainte femme du Calvaire et du tombeau (R16).",
 src="R16 ; R01.",
 amb="Dans le banc, c'est toujours la fille d'Hérodiade (co-022, ep-013, mn-009, rq-019). L'origine du nom donné à cette dernière (le texte évangélique ne la nomme pas) est une connaissance générale du rédacteur, non vérifiée ici.",
 clot="Source (R16) + relecteur ; effectif minimal 2.")
T['F15'] = dict(titre="Abraham",
 ancres="11I62(ABRAHAM) « Abraham (hors du contexte biblique) » ; 71C « Genèse : les patriarches ».",
 cand="Un individu attendu : le patriarche (aucune source n'a été ouverte pour Abraham dans ce dossier ; chercher dans R31 et R22). Alias Abram avant Genèse 17 : connaissance générale, non vérifiée.",
 src="R31 (texte non ouvert) ; R01.",
 amb="Le noyau a posé une hypothèse designation_supposee sur ABRAHAM (en) dans un texte du banc (mn-006) : l'effet est observé.",
 clot="Relecteur ; simple.")
T['F16'] = dict(titre="Anne",
 ancres="96D(ANNA) « Anna, sœur de Didon » (compilée) ; 11HH(ANNA) « Anna, mère de Marie » (non compilée) ; 73A222 « Sainte Anne Trinitaire » (scène, porte la clé ANNE) ; 71T1 « le mariage de Tobit et d'Anna » ; 71F8112 « Elqana offre un sacrifice avec Anne et Peninna » (en : Hannah, mère de Samuel).",
 cand="Vérifiés par libellés Iconclass : Anne mère de Marie, Anne sœur de Didon, Anna épouse de Tobit, Anne (Hannah en anglais) mère de Samuel. Vue dans le banc : la prophétesse Anne (sa-010), en plus d'Anne mère de Tobie (sa-014) et d'Anne sœur de Didon (nr-005). Soit au moins cinq individus pour la seule clé ANNE, trois d'entre eux dans trois cas du banc. Aucune source ouverte pour la prophétesse.",
 src="R01 ; R31 (Luc, Tobit, 1 Samuel : textes non ouverts) ; R33, R34.",
 amb="Une même clé française couvre cinq individus au moins ; en anglais le même individu (la mère de Samuel) s'écrit Hannah (clé HANNAH, hors lot) : l'alias FR/EN n'est pas l'identité de clé. Parmi les notations « à nom » compilées, la seule est 96D(ANNA) (la sœur de Didon) alors que 11HH(ANNA), la mère de Marie, n'est pas compilée : un texte sur « sainte Anne » est donc rapproché d'abord du récit de l'Énéide au niveau des notations à nom, tandis que les scènes de Sainte Anne (73A) portent la clé sans notation à nom. Le banc contient aussi « Marie-Anne de Bourbon » (dc-019), qui n'est pas Anne.",
 clot="Relecteur ; effectif attendu 5 ou plus ; la plus ambiguë des clés du lot.")
T['F17'] = dict(titre="Minerve (Athéna)",
 ancres="92C2 « Minerve (Pallas, Athéna) ».",
 cand="Une divinité, trois noms dans le libellé Iconclass (Minerve, Pallas, Athéna). MINERVE (fr) a 71 notations, MINERVA (en) 71.",
 src="R01 ; R30 est consacré aux Muses seulement : une source pour Athéna reste à choisir (non vérifiée).",
 amb="Le banc contient une inscription « MINERVA » sur une médaille (rq-017) : une inscription est lue comme un nom. L'alias Minerve = Pallas = Athéna est une identification entre panthéons.",
 clot="Relecteur ; simple, mais source à choisir.")
T['F18'] = dict(titre="Pâris (Troie), Paris (ville)",
 ancres="95A(PARIS) « Pâris (Alexandre) » ; 11H(DENIS) « Denis, évêque de Paris » dont la liste de noms contient PARIS (le lieu : clé parasite, § 5) ; 94C à 94H (guerre de Troie).",
 cand="Vérifiés : Pâris, prince troyen (R28, Iconclass 95A(PARIS)) ; Paris, la ville et son archidiocèse (R20). Saint Denis n'est pas un « Paris ».",
 src="R20, R28 ; R01.",
 amb="C'est l'exemple de docs/SPECIFICATION_K.md, § 4. Dans le banc, 11 cas portent la clé PARIS (identiques en français et en anglais) : **10 sont le lieu de production de l'œuvre** (co-018, dc-009, dc-018, dc-019, ee-010, mn-010, mn-018, pi-005, rq-010, sa-022) et un seul, pi-009, est Pâris le Troyen (« Jugement de Pâris »). Les notations d'Iconclass visées par la clé sont celles de Pâris le Troyen (42 en fr, 74 en en) : le rapprochement entre le lieu de production et le prince troyen est exactement l'erreur que la clôture doit empêcher. « Pâris » (fr, avec accent) et « Paris » ont la même clé du moteur (accents pliés), pas la même clé de recherche de la spécification.",
 clot="Source pour la ville (un lieu, une référence géographique) ; relecteur pour le prince. À traiter en lot 1.")
T['F19'] = dict(titre="Caïn et Abel",
 ancres="11I62(ABEL) « Abel (hors du contexte biblique) » ; 71A81 « le sacrifice de Caïn et d'Abel » ; 71A7 « enfance de Caïn et d'Abel ». Aucune notation « à nom » (CAIN).",
 cand="Deux individus attendus : Caïn, Abel (aucune source ouverte pour ce dossier ; R31, Genèse).",
 src="R31 (texte non ouvert) ; R01.",
 amb="Le noyau a posé designation_supposee sur CAIN et ABEL en anglais et en français (cas ep-018, ee-017) : effet observé. Iconclass a une notation à nom pour Abel et aucune pour Caïn (asymétrie).",
 clot="Relecteur ; simple.")
T['F20'] = dict(titre="Isaac",
 ancres="71C2 « histoire d'Isaac ».",
 cand="Un individu attendu : le patriarche (aucune source ouverte pour Isaac). Homonymes à établir.",
 src="R31 (non ouvert) ; R01.",
 amb="Hypothèse designation_supposee observée sur ISAAC (en), cas mn-006. La clé fr ISAAC a la même graphie (92 notations dans les deux langues).",
 clot="Relecteur ; simple.")
T['F21'] = dict(titre="Marguerite",
 ancres="11HH(MARGARET) « Marguerite d'Antioche, vierge et martyre » : **non compilée** ; 11H(FOURTEEN HOLY HELPERS) (la liste de noms contient MARGARET, voir G02).",
 cand="Vérifiés au niveau du titre : Marguerite d'Antioche (R18), Marguerite d'Écosse et Marguerite de Cortone (R18, titres d'index) ; la Légende dorée (R32) a deux chapitres « Marguerite » (l'un dit « aussi appelée Pélagie »).",
 src="R18, R32 ; R33, R34 ; R01.",
 amb="Dans le banc, « St Margaret » du cas mn-023 est Marguerite d'Antioche (la Légende dorée est citée dans le texte) ; hypothèse designation_supposee observée sur MARGARET (en, 2 textes). La clé MARGARET (en) compte 30 notations, presque toutes les notations du groupe des Quatorze saints auxiliaires, non celles de la sainte seule (non compilées). MARGUERITE et MARGARET sont deux clés ; MARGUERITE apparaît aussi dans la même liste de noms.",
 clot="Relecteur ; effectif minimal 3.")
T['G01'] = dict(titre="Les Sept Dormants d'Éphèse (groupe)",
 ancres="11H(SEVEN SLEEPERS) « les Sept Dormants (enfants) d'Éphèse » (29 notations « individu »).",
 cand="Sept individus par liste ; **trois listes de noms** dans R05 : Syméon Métaphraste (Maximillian, Jamblichos, Martin, John, Dionysios, Exakostodianos, Antoninos) ; Grégoire de Tours (Achillides, Diomedes, Diogenus, Probatus, Stephanus, Sambatus, Quiriacus) ; Martyrologe romain, 27 juillet (Maximianus, Malchus, Martinianus, Dionysius, Joannes, Serapion, Constantinus). Identité d'un nom à l'autre : incertaine (Maximianus et Maximillian ?).",
 src="R05, R32 ; R01.",
 amb="Variante de clé : SEVEN SLEEPERS OF EPHESUS (30 notations en, 31 fr). Le groupe est un individu collectif ; ses membres en sont d'autres : le K doit dire lequel la clé désigne.",
 clot="Clôture attestée par source possible **relativement à une liste** (le Martyrologe, par exemple) ; les trois listes ne sont pas fusionnables sans jugement.")
T['G02'] = dict(titre="Les Quatorze saints auxiliaires (groupe)",
 ancres="11H(FOURTEEN HOLY HELPERS) : libellé « Acace, Barbe, Blaise, Catherine, Christophe, Cyriaque, Denis, Érasme, Eustache, Georges, Gilles, Marguerite, Pantaléon, Vital » ; sa liste de noms compilée est un seul atome de 25 noms alternatifs.",
 cand="Quatorze membres (libellé Iconclass), variantes entre listes : Acace/Agathius, Érasme/Elme, Marguerite d'Antioche/la Vierge ; substitutions régionales (Antoine, Léonard, Nicolas, Sébastien, Oswald, Sixte II, Apolline, Dorothée, Wolfgang, Roch) ; la France ajoute la Vierge (R24). Date du culte à Vierzehnheiligen : 24/09/1445 (R24).",
 src="R24 (consultation) ; R01 ; R33.",
 amb="Un atome à 25 noms alternatifs signifie qu'un seul de ces noms (« Barbara ») suffit à satisfaire la désignation du groupe : question de compilation, hors de ce dossier, mais qui conditionne le sens de la clôture.",
 clot="Source pour une liste donnée (R24 est une consultation, pas une source de clôture) ; une source primaire est à choisir.")
T['G03'] = dict(titre="Les Sept Maccabées (groupe)",
 ancres="11H(MACCABEES, SEVEN) « les sept Maccabées ».",
 cand="Sept frères et leur mère, **non nommés** dans R19 (2 Maccabées 7 selon R19). Les noms des traditions tardives ne sont pas vérifiés ici.",
 src="R19 ; R31 (Liber II Maccabaeorum, non ouvert).",
 amb="Clôture par comptage (sept) sans noms : K a besoin d'identifiants d'individus, pas de noms. Modéliser sept individus anonymes est une décision à prendre. Clés voisines : SEVEN MACCABEES, MACCABEES, SEVEN.",
 clot="Comptage par source ; noms par relecteur ou jamais.")
T['G04'] = dict(titre="Les Trois Hébreux de la fournaise (groupe)",
 ancres="11I62(THREE HEBREWS) « Trois Hébreux (hors du contexte biblique) ».",
 cand="Trois individus ; noms en double jeu (hébreux et babyloniens ; formes grecque et latine) : connaissance générale du rédacteur (livre de Daniel), **non vérifiée dans ce dossier** (le texte de Daniel n'a pas été ouvert).",
 src="R31 (index seulement) ; R01.",
 amb="Clés TROIS HEBREUX (fr), THREE HEBREWS (en). Les noms d'un individu sont plusieurs ; l'alias entre jeux de noms doit être sourcé.",
 clot="Source (livre de Daniel) à ouvrir ; relecteur pour l'alias.")
T['G05'] = dict(titre="Les Sept Sages de la Grèce (groupe)",
 ancres="98B(SEVEN SAGES) : libellé « Bias, Chilon, Cléobule, Périandre (ou bien Myson), Pittacus, Solon, Thalès ».",
 cand="Sept individus selon la liste de Platon (Thalès, Pittacos, Bias, Solon, Cléobule, Myson, Chilon) ; Diogène Laërce met Périandre à la place de Myson ; Éphore et Plutarque mettent Anacharsis ; Épiménide aussi cité ; Dicéarque en donne dix, Hippobotos douze, Hermippos dix-sept (R25, consultation). Le libellé Iconclass embrasse déjà la variante Périandre/Myson.",
 src="R25 (consultation) ; R36 (Platon, non vérifié) ; R01.",
 amb="Le « sept » ne suffit pas à clore : la liste dépend de la source ; l'ensemble des candidats atteint au moins onze noms.",
 clot="Clôture par source **relative à la liste de Platon** possible ; absolue impossible.")
T['G06'] = dict(titre="Les Muses (groupe)",
 ancres="92D41 « les Muses agissant ensemble (en groupe) » ; 92D « divinités secondaires du Ciel ».",
 cand="Neuf noms (R30, avec Hésiode, Théogonie 75, R29 vers confirmés par reproductions seulement) : Calliope, Clio, Uranie, Thalie, Melpomène, Polymnie, Érato, Euterpe, Terpsichore (graphies de R30). Des traditions à nombre différent existent (connaissance générale non vérifiée).",
 src="R29 (partiel), R30 ; R01.",
 amb="Graphies multiples (Clio/Cleio/Kleio, Polymnie/Polyhymnie) : autant d'alias de graphie. La clé MUSES ne nomme pas de membre ; chaque membre a sa clé (hors lot).",
 clot="Clôture attestée par source possible (liste canonique d'Hésiode), à confirmer sur le texte.")
T['G07'] = dict(titre="Les Dioscures (groupe)",
 ancres="94R « histoire des Dioscures : Castor (le dompteur de chevaux) et Pollux (le boxeur) ».",
 cand="Deux individus (libellé Iconclass) : Castor et Pollux. Alias Polydeucès : connaissance générale, non vérifiée.",
 src="R01 ; source primaire à choisir.",
 amb="Clés DIOSCURI et DIOSCURES (variantes de graphie, 19 et 18 notations).",
 clot="Source à choisir ; la liste de deux membres est donnée par le libellé.")
T['G08'] = dict(titre="Les Quatre saints couronnés (groupe)",
 ancres="11H(CROWNED MARTYRS, FOUR) (sous-notations 11H(CROWNED MARTYRS, FOUR)11 et 12).",
 cand="R21 donne cinq noms pour « quatre » (Claude, Nicostrate, Simpronien/Symphorien, Castorius/Castor, Simplice), signale une orthographe variable, et distingue quatre martyrs d'Albano (Secundus, Severianus, Carpophorus, Victorinus) sans lien avec le groupe.",
 src="R21 ; R01.",
 amb="Deux groupes « quatre » distincts dans la tradition, sous un même nom commun : l'ambiguïté est dans la source.",
 clot="Source (R21, reproduction) + relecteur pour trancher les noms.")

L = []
w = L.append
w("# Campagne B : clés prioritaires de désignation (dossier préparatoire, 17/12/2026)\n")
w("> **Rien dans ce dossier n'est une attestation.** Aucun relecteur n'est désigné, aucune liste d'individus n'a été relue, aucune clôture n'est attestée. Le fait qu'un individu soit nommé dans une ressource ne dit rien de l'exhaustivité d'une désignation (F-1, décision du 17/12). Ce document identifie des clés, des candidats, des sources et des ambiguïtés ; il ne ferme aucune liste.\n")
w("Rôle : `researcher`. Contrat : décision de la propriétaire du 17/12 sur F-1, campagne B. Aucune référence scellée, aucun jeu indépendant, aucun script de construction de qualification n'ont été ouverts ; aucun fichier du dépôt n'a été modifié. Données et scripts : `sources/` (voir `sources/MANIFESTE.md`). Rédigé avec des requêtes web génériques (`sources/requetes_web.md`).\n")
w("## 1. Ce que « clé » veut dire ici\n")
w("Le moteur appelle **clé** un nom propre normalisé (`normaliser_nom/2` : capitales, quelques accents retirés, espaces simples ; « Jérôme » devient JEROME) et la désignation d'un nom dans une langue est le couple (langue, clé) : `designe(L, Cle, I)` et `exhaustif(designe(L, Cle))` (docs/NOYAU_0_4.md, § 6 ; `oedipamaas/socle/noms_propres.pl`). C'est le sens retenu ici.\n")
w("**Écart avec la consigne.** La consigne parle de « clés Iconclass ». Iconclass a deux mécanismes proches mais différents (R02) : les *clés* au sens d'Iconclass, précédées du signe plus (`25F23(LION)(+12)`), qui nuancent une notation, et les **noms entre parenthèses** (`11H(JEROME)`, 11H pour les saints et 11HH pour les saintes, R03), que le compilateur du moteur lit pour produire les atomes `nom(…)`. Ce dossier part de ces atomes : une « clé prioritaire » est un couple (langue, clé du moteur) ; ses **notations Iconclass** (notation et libellé lus dans `iconclass.pl`) sont données comme ancres. Si la propriétaire voulait les clés `(+…)` d'Iconclass, la question serait différente (elles ne désignent pas d'individus) : à confirmer.\n")
w("**Unité de travail : la famille.** Une famille regroupe les clés du moteur qui visent les mêmes individus (JOHN, JEAN, JOHN THE EVANGELIST, BAPTIST pour Jean). Le relecteur traite une famille d'un seul tenant : alias et distinctions se décident entre langues. On compte 48 clés (L, Cle) dans 29 familles (21 de personnes, 8 de groupes dénombrés).\n")
w("## 2. Comment les clés ont été choisies\n")
w("### 2.1 Données lues (hors jeu scellé)\n")
w("| objet | quoi | empreinte |\n|---|---|---|")
w("| notations et libellés | `/home/user/donnees/base/iconclass.pl` (Iconclass, commit 0595358b…, CC0) | SHA-256 `a644bc56…debc1c` (conforme au manifeste local) |")
w("| requêtes compilées | `/home/user/donnees/base/requetes_index.pl` (chaîne reconstruite le 15/12 ; **périmée** par rapport à `main` : 7 fichiers de code ont changé depuis, d'après `donnees/mesures/f26_f2_1712/RESULTATS.md`) | SHA-256 `65c7b649…b76e8f81a72` |")
w("| banc de développement v3 | 216 cas, 1 494 textes (743 en, 751 fr) : sorties du moteur du 17/12 : `donnees/mesures/f26_f2_1712/brut/brut_dev_v3_avec_crochet.json` ; contrôle de partition : aucun cas de qualification (RESULTATS.md, § 2) | SHA-256 `29b06e48…d95b0` (conforme à `SHA256SUMS`) |\n")
w("Le banc vertical (600 textes) n'est pas disponible ; l'échantillon au cinquième (120 textes, `textes_vertical_branche.json`) n'a pas servi à la fréquence : les sorties n'y gardent pas les noms lus. Une mesure de remplacement a été essayée puis écartée (§ 2.4).\n")
w("### 2.2 Les mesures par clé (toutes recalculables : `sources/outils/lancer.sh`)\n")
w("- **cas_dev** : nombre de cas (sur 216) où le moteur lit, dans au moins un texte de la langue L, un nom dont la clé est (L, Cle) ; **textes_dev** : nombre de textes (sur 1 494). C'est la fréquence « dans les bancs ».")
w("- **hyp** : nombre de textes dont le noyau porte une hypothèse `designation_supposee` sur cette clé : c'est l'effet **observé** de l'absence de clôture sur un statut (les conclusions par nom sont alors conditionnelles).")
w("- **S** : nombre de notations (de la langue L) dont la condition suffisante compilée contient la clé dans un atome `nom` **requis** (présent dans toute lecture de la formule : conjonctions, intersection des alternatives). Établir ces codes par la clé demande donc la désignation ; sans clôture, ils restent conditionnels. **N** : idem pour la condition nécessaire (un code qui peut être écarté si la désignation échoue). C'est l'effet **structurel** sur la fiabilité des annotations.\n")
w("### 2.3 Critère de priorité\n")
w("Une clé (L, Cle) est retenue si elle appartient à une famille de **personnes** ou de **groupes nommés** (nature jugée par le rédacteur, `sources/entrees_manuelles/typologie_cles.tsv`) et remplit l'une des trois conditions, appliquées dans cet ordre :\n")
w("- **A (fréquence)** : cas_dev ≥ 3 et S ≥ 1 ; rang par (cas_dev, S) décroissants. 33 clés.")
w("- **E (effet observé)** : sinon, hyp ≥ 1. 7 clés (ABRAHAM en, ISAAC en, ABEL en et fr, CAIN en et fr, MARGARET en).")
w("- **B (groupe dénombré)** : clé d'un groupe nommé à effectif fixé, hors fréquence du banc, avec au moins 5 notations ; 8 clés, qui servent de cas de clôture par une liste que la source définit. Choix du rédacteur : cette condition n'est **pas** une mesure de fréquence.\n")
w("Le script **refuse** une clé de la typologie qui ne remplit aucune des trois conditions. Les clés de lieux, d'objets et de techniques lues par le moteur (ANVERS, BIBLE, ROME, FLORENCE, FRESCO, ETCHING, etc.) sont écartées et listées en § 4 : c'est un choix de périmètre, à valider.\n")
w("**Couverture de ce choix.** Les 48 clés touchent 3 442 des 41 397 couples (notation, langue) dont la condition suffisante exige un atome nom (8,3 %). Pour toucher 50 % de ces couples, un recouvrement glouton demande 322 clés ; 75 %, 782 ; 90 %, 1 267 ; 100 %, 3 153 (sur 7 770 clés distinctes). Ces chiffres sont structurels (Iconclass seul, aucune fréquence de corpus) : **la liste prioritaire est un début, pas une couverture**.\n")
w("### 2.4 Limites de cette mesure\n")
w("- **Le banc est écrit par des agents pour tester des phénomènes**, non tiré d'un catalogue réel : la fréquence d'une clé y reflète le plan de test (24 cas par famille de phénomènes). Une fréquence réelle exige un corpus de descriptions réelles, que ce dossier n'a pas.")
w("- Le moteur lit comme « nom » des mots qui n'en sont pas (FRESCO, ETCHING, 17TH, BOOK, TAPISSERIE, BAPTIST) et fusionne parfois un nom commun avec un nom (ANGEL RAPHAEL) : la typologie corrige à la main, non le décompte.")
w("- **Mesure essayée et écartée.** Sur le banc vertical (1/5), les requêtes de statut `etablie_sous_hypotheses` dont la formule contient une clé ne se rattachent pas à la présence de cette clé dans le texte (ex. KU KLUX KLAN, `etablie_sous_hypotheses` sur 29 textes) : le statut vient d'une autre alternative de la formule. Elle n'est donc pas utilisée.")
w("- La compilation peut avoir changé depuis le 15/12 (base périmée) ; l'égalité des requêtes avec celles de `main` n'est pas vérifiée.")
w("- Les 2 035 notations `11HH(…)` (saintes) et tout nom à lettres doublées sont **non compilées** (`lettres_doublees`, 9 559 lignes de requêtes dans l'index) : pour ces notations, la désignation par nom n'a aujourd'hui aucun effet sur le codage. Les clés de saintes du lot (F12, F16, F21) pèsent donc moins que leur fréquence n'indique, tant que ce point n'est pas levé.")
w("- Hypothèse du rédacteur, non mesurée : la clôture se fera par famille et non par clé isolée.\n")
w("## 3. Les 48 clés par rang\n")
w("| rang | critère | famille | langue | clé | cas /216 | textes /1 494 | hyp | S | N | cas du banc (jusqu'à 3) |\n|---|---|---|---|---|---|---|---|---|---|---|")
for c in cles:
    w(f"| {c['rang']} | {c['tier']} | {c['famille']} | {c['langue']} | {c['cle']} | {c['cas_dev']} | {c['textes_dev']} | {c['textes_hyp_designation']} | {c['n_suff_requis']} | {c['n_nec_requis']} | {', '.join(ex_par.get((c['langue'], c['cle']), [])) or '—'} |")
w("\nLecture : un rang élevé veut dire fréquent dans le banc (A) ou effet observé (E) ; les groupes (B) sont classés par S. Les effectifs des clés des groupes dans le banc sont nuls : leur priorité est structurelle.\n")
w("## 4. Clés lues dans le banc et écartées, appariements manqués\n")
w("### 4.1 Écartées (non éligibles : lieux, objets) ; avec fréquence, pour que l'écart reste visible\n")
w("| langue | clé | cas | textes | hyp | S |\n|---|---|---|---|---|---|")
for e in ecart: w(f"| {e['langue']} | {e['cle']} | {e['cas_dev']} | {e['textes_dev']} | {e['textes_hyp_designation']} | {e['n_suff_requis']} |")
w("\nSi la propriétaire veut inclure les lieux, ROME (fr 87, en 53 notations), JERUSALEM (160) et FLORENCE (49) sont les plus lourds.\n")
w("### 4.2 Appariements manqués (nom lu sans notation de même clé, alors qu'une variante de graphie en a)\n")
w("| langue | clé lue dans le banc | cas | textes | notations de cette clé | variante qui en a |\n|---|---|---|---|---|---|")
w("| fr | JEAN-BAPTISTE | 5 | 21 | 0 | JEAN BAPTISTE : 109 |")
w("| fr | MARIE-MADELEINE | 2 | 6 | 0 | MARIE MADELEINE : 39 |")
w("| en | ANGEL RAPHAEL | 4 | 8 | 0 | RAPHAEL : 9 |\n")
w("Ces trois lignes sont des **faits mesurés** (agreg.tsv) ; leur cause (normalisation des traits d'union, inclusion du nom commun) est du ressort du moteur, non de ce dossier. Pour la clôture, elles imposent de poser les variantes comme clés distinctes de la même famille.\n")
w("## 5. Ambiguïtés transversales\n")
w("1. **Une clé n'est pas un individu** (docs/SPECIFICATION_K.md, § 4) : PARIS, JEROME, JOHN, HEROD, ANNE couvrent plusieurs individus dans le banc ou les ressources.")
w("2. **Accents.** `normaliser_nom` replie « Pâris » et « Paris » : une seule clé PARIS, alors que la clé de recherche de la spécification les distingue.")
w("3. **Traits d'union et noms composés** : § 4.2.")
w("4. **Clés parasites dans les listes de noms compilées** (faits vus dans `requetes_index.pl`) : la liste de noms de 11H(JOSEPH) est [CHRIST, JOSEPH, JOSEPH DE NAZARETH] (le libellé dit « père adoptif du Christ ») ; celle de 11H(JOACHIM) est [JOACHIM, MARY] ; celle de 11H(DENIS) est [DENIS, DIONYSIUS, PARIS] ; celle des Quatorze saints auxiliaires a 25 noms. Un atome `nom` est satisfait par un seul nom de sa liste : CHRIST, MARY ou PARIS suffisent à rapprocher ces notations. Cela touche le sens de toute clôture sur ces clés ; la correction éventuelle est une affaire de compilation, hors de ce dossier.")
w("5. **Titre contre nom** : Vierge, Christ, Baptiste.")
w("6. **Nom commun contre nom propre** : PIERRE, INNOCENTS ; **inscription contre désignation** : « MINERVA » sur une médaille (rq-017).")
w("7. **FR/EN** : les alias entre langues sont à poser (Tobie/Tobias, Jérôme/Jerome/Hieronymus, Jean/John, Hérode/Herod, Pierre/Peter) ; chaque langue a ses clés et ses notations.")
w("8. **Noms variables selon les bases** : le fil d'Iconclass R03 relève ADALBERT, ADALBERT OF EGMOND, ADALBERT VON EGMOND pour un même saint ; Iconclass lui-même laisse un nom libre entre parenthèses (R02, R03) : **Iconclass ne peut pas clore** les individus d'un nom, il en reçoit toujours de nouveaux.\n")
w("## 6. Fiche par famille\n")
w("Chaque fiche donne : clés (mesures du § 3), notations ancres (libellés lus dans `iconclass.pl`, en/fr), individus candidats (et ce qui est vérifié), sources (références du § 7), ambiguïtés, régime de clôture atteignable (**anticipation du rédacteur, non vérifiée**). Les extraits de contexte du banc sont dans `sources/donnees/exemples_banc.tsv`.\n")
for f, items in fam.items():
    t = T[f]
    ks = ', '.join(f"{c['langue']}:{c['cle']} (rang {c['rang']})" for c in items)
    w(f"### {f}. {t['titre']}\n")
    w(f"- **Clés** : {ks}.")
    w(f"- **Notations ancres** : {t['ancres']}")
    w(f"- **Individus candidats** : {t['cand']}")
    w(f"- **Sources** : {t['src']}")
    w(f"- **Ambiguïtés de désignation** : {t['amb']}")
    w(f"- **Clôture atteignable (anticipation)** : {t['clot']}\n")
w("## 7. Références\n")
w("Détail, URL, état de vérification du 17/12/2026 et droits : `sources/references_verifiees.tsv`. Résumé :\n")
ref = list(csv.DictReader(open(f"{D}/../references_verifiees.tsv", encoding='utf-8'), delimiter='\t'))
w("| id | référence | état | droits |\n|---|---|---|---|")
for r in ref:
    w(f"| {r['id']} | {r['reference'][:230].replace('|','/')}{'…' if len(r['reference'])>230 else ''} ({r['url'].split(' ; ')[0]}) | {r['statut']} | {r['licence_ou_droits']} |")
w("\nAucun identifiant Wikidata, VIAF ou ULAN n'est donné, hormis R35 (partiel) : l'API Wikidata a refusé les requêtes (limite de débit) et un identifiant ULAN essayé au hasard s'est révélé être celui d'un autre artiste. Les identifiants externes sont à relever par le relecteur dans les bases elles-mêmes.\n")
w("## 8. Doutes, limites, points à trancher\n")
w("1. **Sens de « clé »** (§ 1) : à confirmer par la propriétaire.\n2. **Lieux et objets** exclus (§ 4.1) : à valider.\n3. **Fréquence** : un banc de test, non un corpus (§ 2.4) : si un corpus réel de descriptions devient disponible, refaire la mesure (le script est prêt, `sources/outils/lancer.sh`).\n4. **Clés parasites et appariements manqués** (§ 4.2, § 5.4) : à signaler à l'orchestrateur et à l'ingénieur du moteur ; ce dossier ne les corrige pas.\n5. **11HH non compilé** : les clés de saintes pèsent peu tant que la compilation ne les prend pas en charge.\n6. **Groupes** : la désignation d'un groupe (« les Sept Dormants ») et celle de ses membres sont deux objets de K ; la modélisation est une décision conceptuelle (voir PROCEDURE_RELECTURE.md, § 9).\n7. **Périmètre d'une clôture** : voir PROCEDURE_RELECTURE.md, § 2 et § 9.\n8. Les candidats « à établir » le sont réellement : aucun effectif d'individus n'est donné comme établi au-delà du minimum vérifié (`sources/entrees_manuelles/familles.tsv`, colonne `n_min_verifie`).\n")
open(OUT, 'w', encoding='utf-8').write('\n'.join(L) + '\n')
print(len(L), 'lignes')
