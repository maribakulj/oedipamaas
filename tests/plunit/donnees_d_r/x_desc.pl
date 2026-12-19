/*  Le jeu X-desc du lot D-r (docs/CHANTIER_R.md, § 4.2, critère R1), ÉCRIT ET FIGÉ AVANT L'IMPLÉMENTATION, sans lecture d'aucun banc.
    Les attentes viennent de la spécification (§ 4.2, points 1 à 5), jamais d'une sortie du moteur. Son empreinte (sha256 de ce fichier) est dans
    EMPREINTE ; test_d_r_recit.pl la contrôle avant de s'en servir : un jeu modifié après coup est refusé, jamais accepté en silence.

    FORMAT (des faits Prolog, lus par test_d_r_recit.pl) :
      phrase(Id, Langue, Texte, Classe, Marqueur)     Classe : marquee | contre_exemple | non_marquee ; Marqueur : l'identifiant de la
                                                        liste M visé (marqueur/3), ou `aucun`.
      marquee(Id, MarqueurTexte, Portee, Source, Interdits)
          MarqueurTexte : le syntagme marqueur (sous-chaîne de Texte), exclu de la portée ;
          Portee : la liste des sous-chaînes de Texte qui forment la portée syntaxique du marqueur (la proposition qu'il gouverne,
                   arguments compris : § 4.2 point 3, « un référent introduit seulement dans la portée » ; le marqueur lui-même n'en est pas) ;
          Source : nomme | non_nomme | incertain (« cite(X) » avec une source nommée ; « cite(recit_non_nomme) » sans source nommée ;
                   incertain : le texte est ambigu sur ce point, seul cite(_) est exigé) ;
          Interdits : une liste de listes de variantes de lemmes (référents ou événements) qui ne doivent pas être `represente`.
      contre(Id, Pourquoi, Gardes, Sources)
          Gardes : liste de Variantes-Portee : des lemmes (listes de variantes) qui GARDENT leur lecture (la portée attendue) ;
          Sources : liste de variantes de lemmes qui, eux, sont bien dans la portée d'un marqueur et prennent `source` (coréférence, point 3).
      Tous les documents sont lus avec le genre `description` (ancré par construction) : sans marqueur, ce qui est figuré a la portée `represente`.
    Les lemmes sont écrits en minuscules ; un lemme se retrouve comme tête d'une entité (entite/3), prédicat d'un événement (evenement/3) ou nom propre
    d'une entité (nom/4, le texte du nom).
*/
:- encoding(utf8).
:- discontiguous phrase/5, marquee/5, contre/4.

% ---------------------------------------------------------------------------------------------------------------------
% la liste M (§ 4.2, point 1) : marqueur(Id, Langue, Forme)
marqueur(m_selon,        fr, "selon X").
marqueur(m_apres,        fr, "d'après X (proposition)").
marqueur(m_according,    en, "according to X").
marqueur(m_histoire,     fr, "dans l'histoire / le récit (de X)").
marqueur(m_story,        en, "in the (biblical) story (of X)").
marqueur(m_legende_fr,   fr, "la légende veut que").
marqueur(m_legend_en,    en, "the legend tells (that)").
marqueur(m_raconte,      fr, "X raconte que").
marqueur(m_as_told,      en, "as told in X").

% ---------------------------------------------------------------------------------------------------------------------
% 35 phrases marquées

% selon X
phrase(sel1, fr, "Selon la Genèse, Abraham sacrifie Isaac.", marquee, m_selon).
marquee(sel1, "Selon la Genèse", ["Abraham sacrifie Isaac"], nomme, [[abraham], [sacrifier, sacrifice], [isaac]]).
phrase(sel2, fr, "Selon l'Évangile, Jésus marche sur les eaux.", marquee, m_selon).
marquee(sel2, "Selon l'Évangile", ["Jésus marche sur les eaux"], nomme, [[jésus, jesus], [marcher], [eau]]).
phrase(sel3, fr, "Selon Ovide, Persée tue la Méduse.", marquee, m_selon).
marquee(sel3, "Selon Ovide", ["Persée tue la Méduse"], nomme, [[persée, persee], [tuer], [méduse, meduse]]).
% Arbitrage du 19/12 (orchestrateur ; docs/CHANTIER_R.md, § 4.2, point 2) : l'analyseur rattache « selon la Bible » au nom Abraham ;
% un marqueur rattaché à un nom n'ouvre aucune portée : la phrase est hors garantie, comptée avec les non marquées. Attentes d'origine gardées en commentaire.
phrase(sel4, fr, "Abraham, selon la Bible, lève son couteau sur Isaac.", non_marquee, aucun).
% marquee(sel4, "selon la Bible", ["Abraham", "lève son couteau sur Isaac"], nomme, [[abraham], [lever], [couteau], [isaac]]).
phrase(sel5, fr, "Selon la Bible, un ange arrête le bras d'Abraham et sauve Isaac.", marquee, m_selon).
marquee(sel5, "Selon la Bible", ["un ange arrête le bras d'Abraham et sauve Isaac"], nomme, [[ange], [arrêter, arreter], [bras], [abraham], [sauver], [isaac]]).

% d'après X (proposition)
phrase(ap1, fr, "D'après la Genèse, Noé construit une arche.", marquee, m_apres).
marquee(ap1, "D'après la Genèse", ["Noé construit une arche"], nomme, [[noé, noe], [construire], [arche]]).
phrase(ap2, fr, "D'après Plutarque, Alexandre tranche le nœud gordien.", marquee, m_apres).
marquee(ap2, "D'après Plutarque", ["Alexandre tranche le nœud gordien"], nomme, [[alexandre], [trancher], [nœud, noeud]]).
phrase(ap3, fr, "D'après le livre de Tobie, un ange guide le jeune voyageur.", marquee, m_apres).
marquee(ap3, "D'après le livre de Tobie", ["un ange guide le jeune voyageur"], nomme, [[ange], [guider], [voyageur]]).
phrase(ap4, fr, "D'après l'Évangile de Jean, Pierre court au tombeau.", marquee, m_apres).
marquee(ap4, "D'après l'Évangile de Jean", ["Pierre court au tombeau"], nomme, [[pierre], [courir], [tombeau]]).

% according to X
phrase(ac1, en, "According to Genesis, Abraham sacrifices Isaac.", marquee, m_according).
marquee(ac1, "According to Genesis", ["Abraham sacrifices Isaac"], nomme, [[abraham], [sacrifice], [isaac]]).
phrase(ac2, en, "According to the Gospel, Christ walks on the water.", marquee, m_according).
marquee(ac2, "According to the Gospel", ["Christ walks on the water"], nomme, [[christ], [walk], [water]]).
phrase(ac3, en, "According to Ovid, Perseus kills Medusa.", marquee, m_according).
marquee(ac3, "According to Ovid", ["Perseus kills Medusa"], nomme, [[perseus], [kill], [medusa]]).
phrase(ac4, en, "According to the Bible, an angel stops Abraham's hand.", marquee, m_according).
marquee(ac4, "According to the Bible", ["an angel stops Abraham's hand"], nomme, [[angel], [stop], [hand], [abraham]]).
phrase(ac5, en, "According to Livy, a she-wolf nurses Romulus and Remus.", marquee, m_according).
marquee(ac5, "According to Livy", ["a she-wolf nurses Romulus and Remus"], nomme, [['she-wolf', wolf], [nurse], [romulus], [remus]]).

% dans l'histoire / le récit (de X)
phrase(hi1, fr, "Dans l'histoire de Jonas, une baleine avale le prophète.", marquee, m_histoire).
marquee(hi1, "Dans l'histoire de Jonas", ["une baleine avale le prophète"], incertain, [[baleine], [avaler], [prophète, prophete]]).
phrase(hi2, fr, "Dans le récit, Judith coupe la tête d'Holopherne.", marquee, m_histoire).
marquee(hi2, "Dans le récit", ["Judith coupe la tête d'Holopherne"], non_nomme, [[judith], [couper], [tête, tete], [holopherne]]).
phrase(hi3, fr, "Dans le récit de la Passion, Pierre renie le Christ.", marquee, m_histoire).
marquee(hi3, "Dans le récit de la Passion", ["Pierre renie le Christ"], incertain, [[pierre], [renier], [christ]]).
phrase(hi4, fr, "Dans l'histoire, un serpent tente Ève.", marquee, m_histoire).
marquee(hi4, "Dans l'histoire", ["un serpent tente Ève"], non_nomme, [[serpent], [tenter], [ève, eve]]).

% in the (biblical) story (of X)
phrase(st1, en, "In the story of Jonah, a whale swallows the prophet.", marquee, m_story).
marquee(st1, "In the story of Jonah", ["a whale swallows the prophet"], incertain, [[whale], [swallow], [prophet]]).
phrase(st2, en, "In the biblical story, Cain kills Abel.", marquee, m_story).
marquee(st2, "In the biblical story", ["Cain kills Abel"], incertain, [[cain], [kill], [abel]]).
phrase(st3, en, "In the story, a prince kisses the sleeping princess.", marquee, m_story).
marquee(st3, "In the story", ["a prince kisses the sleeping princess"], non_nomme, [[prince], [kiss], [princess]]).
phrase(st4, en, "In the biblical story of Noah, a dove brings an olive branch.", marquee, m_story).
marquee(st4, "In the biblical story of Noah", ["a dove brings an olive branch"], incertain, [[dove], [bring], [branch]]).

% la légende veut que
phrase(lg1, fr, "La légende veut que saint Georges terrasse un dragon.", marquee, m_legende_fr).
marquee(lg1, "La légende veut que", ["saint Georges terrasse un dragon"], non_nomme, [[georges, saint], [terrasser], [dragon]]).
phrase(lg2, fr, "La légende veut que saint Jérôme ait retiré une épine de la patte d'un lion.", marquee, m_legende_fr).
marquee(lg2, "La légende veut que", ["saint Jérôme ait retiré une épine de la patte d'un lion"], non_nomme, [[jérôme, jerome, saint], [retirer], [épine, epine], [patte], [lion]]).
phrase(lg3, fr, "La légende veut que l'ange ouvre la prison de Pierre.", marquee, m_legende_fr).
marquee(lg3, "La légende veut que", ["l'ange ouvre la prison de Pierre"], non_nomme, [[ange], [ouvrir], [prison], [pierre]]).

% the legend tells (that)
phrase(le1, en, "The legend tells that Saint George slays a dragon.", marquee, m_legend_en).
marquee(le1, "The legend tells that", ["Saint George slays a dragon"], non_nomme, [[george, saint], [slay], [dragon]]).
phrase(le2, en, "The legend tells that a lion befriends Saint Jerome.", marquee, m_legend_en).
marquee(le2, "The legend tells that", ["a lion befriends Saint Jerome"], non_nomme, [[lion], [befriend], [jerome, saint]]).
phrase(le3, en, "The legend tells Saint Martin cuts his cloak in two.", marquee, m_legend_en).
marquee(le3, "The legend tells", ["Saint Martin cuts his cloak in two"], non_nomme, [[martin, saint], [cut], [cloak]]).

% X raconte que
phrase(ra1, fr, "Ovide raconte que Persée tue la Méduse.", marquee, m_raconte).
marquee(ra1, "Ovide raconte que", ["Persée tue la Méduse"], nomme, [[persée, persee], [tuer], [méduse, meduse]]).
phrase(ra2, fr, "La Genèse raconte qu'Abraham sacrifie Isaac.", marquee, m_raconte).
marquee(ra2, "La Genèse raconte qu'", ["Abraham sacrifie Isaac"], nomme, [[abraham], [sacrifier, sacrifice], [isaac]]).
phrase(ra3, fr, "Luc raconte qu'un ange annonce la naissance de Jean.", marquee, m_raconte).
marquee(ra3, "Luc raconte qu'", ["un ange annonce la naissance de Jean"], nomme, [[ange], [annoncer], [naissance], [jean]]).
phrase(ra4, fr, "Flavius Josèphe raconte que Samson déchire un lion.", marquee, m_raconte).
marquee(ra4, "Flavius Josèphe raconte que", ["Samson déchire un lion"], nomme, [[samson], [déchirer, dechirer], [lion]]).

% as told in X
phrase(at1, en, "As told in Genesis, Abraham sacrifices Isaac.", marquee, m_as_told).
marquee(at1, "As told in Genesis", ["Abraham sacrifices Isaac"], nomme, [[abraham], [sacrifice], [isaac]]).
phrase(at2, en, "As told in the Gospel, Peter denies Christ three times.", marquee, m_as_told).
marquee(at2, "As told in the Gospel", ["Peter denies Christ three times"], nomme, [[peter], [deny], [christ]]).
phrase(at3, en, "As told in the Aeneid, Aeneas carries his father out of Troy.", marquee, m_as_told).
marquee(at3, "As told in the Aeneid", ["Aeneas carries his father out of Troy"], nomme, [[aeneas], [carry], [father], [troy]]).

% ---------------------------------------------------------------------------------------------------------------------
% 11 contre-exemples : ce que le lot ne doit pas toucher (§ 4.2, point 1 : contre-exemples obligatoires ; point 2 : un marqueur
% rattaché à un nom n'ouvre aucune portée ; point 3 : un référent qui a une mention figurée hors de la portée garde la sienne)

% obligatoire : « gravure d'après Rubens » (complément d'un nom d'œuvre : autre_oeuvre, déjà traité)
phrase(cx1, fr, "Cette gravure d'après Rubens montre un homme assis.", contre_exemple, m_apres).
contre(cx1, "complément d'un nom d'œuvre : autre_oeuvre ; la figure reste figurée", [[homme]-represente, [rubens]-autre_oeuvre], []).
% obligatoire : « selon un axe diagonal » (X n'est pas un récit)
phrase(cx2, fr, "Un homme est couché selon un axe diagonal.", contre_exemple, m_selon).
contre(cx2, "selon + nom géométrique : pas un récit", [[homme]-represente, [coucher, couché]-represente], []).
% obligatoire : « according to the inscription » (X désigne une partie de l'œuvre)
phrase(cx3, en, "According to the inscription, the man holds a book.", contre_exemple, m_according).
contre(cx3, "X est une partie de l'œuvre : pas un récit", [[man]-represente, [hold]-represente, [book]-represente], []).
% point 2 : marqueur rattaché à un nom
phrase(cx4, en, "A copy after Raphael shows a lion lying down.", contre_exemple, m_apres).
contre(cx4, "after + nom d'artiste complément du nom copy : aucune portée", [[lion]-represente], []).
phrase(cx5, fr, "Une copie d'après Raphaël représente un lion couché.", contre_exemple, m_apres).
contre(cx5, "d'après + nom d'artiste complément du nom copie : aucune portée", [[lion]-represente], []).
% point 3 : coréférence
phrase(cx6, fr, "Un lion est couché aux pieds d'un saint. Selon la légende, le lion garde le saint.", contre_exemple, m_selon).
contre(cx6, "le lion et le saint ont une mention figurée hors de la portée : ils gardent la leur ; l'événement, seulement dans la portée, prend source",
       [[lion]-represente, [saint]-represente], [[garder]]).
phrase(cx7, fr, "Selon l'inscription, un homme tient un livre.", contre_exemple, m_selon).
contre(cx7, "l'inscription fait partie de l'œuvre : pas un récit", [[homme]-represente, [tenir]-represente, [livre]-represente], []).
phrase(cx8, en, "A king holds a sceptre and the figures are arranged according to a strict symmetry.", contre_exemple, m_according).
contre(cx8, "according to + notion de composition : pas un récit", [[king]-represente, [sceptre]-represente], []).
phrase(cx9, fr, "Une figure en bronze d'après l'antique : un jeune homme nu tient une lance.", contre_exemple, m_apres).
contre(cx9, "d'après + nom complément du nom figure : aucune portée", [[homme]-represente, [lance]-represente], []).
phrase(cx10, en, "As seen in the left panel, a woman reads a book.", contre_exemple, m_as_told).
contre(cx10, "as seen in n'est pas as told in : pas un récit", [[woman]-represente, [read]-represente, [book]-represente], []).
phrase(cx11, fr, "Dans le fond, un homme tient une lance.", contre_exemple, m_histoire).
contre(cx11, "dans le fond n'est pas dans l'histoire / le récit : un cadre spatial", [[homme]-represente, [tenir]-represente, [lance]-represente], []).

% ---------------------------------------------------------------------------------------------------------------------
% 10 phrases à récit non marqué : hors garantie (§ 4.2, R1 : comptées et publiées, sans seuil)

phrase(nm1, fr, "Abraham sacrifie Isaac sur la montagne.", non_marquee, aucun).
phrase(nm2, fr, "Isaac porte le bois du sacrifice.", non_marquee, aucun).
phrase(nm3, fr, "Dieu ordonne à Abraham de sacrifier son fils.", non_marquee, aucun).
phrase(nm4, fr, "David tue Goliath.", non_marquee, aucun).
phrase(nm5, fr, "Judith coupe la tête d'Holopherne.", non_marquee, aucun).
phrase(nm6, fr, "Saint Georges terrasse le dragon.", non_marquee, aucun).
phrase(nm7, en, "A ram was sacrificed instead of Isaac.", non_marquee, aucun).
phrase(nm8, en, "Cain killed Abel.", non_marquee, aucun).
phrase(nm9, en, "Jonah was swallowed by a whale.", non_marquee, aucun).
phrase(nm10, en, "Noah built an ark.", non_marquee, aucun).
