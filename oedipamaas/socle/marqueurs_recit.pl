/*  La liste M des marqueurs de récit rapporté (docs/CHANTIER_R.md, § 4.2, lot D-r ; docs/REGISTRE_DECISIONS.md, § XII, Q-R13 (a)).

    Des DONNÉES : déclarées, versionnées, avec une empreinte (empreinte_m/1, écrite dans versions.marqueurs_recit par la commande).
    La logique qui les lit (la portée syntaxique d'un marqueur, les assertions qui prennent la portée `source`) est dans
    interpretation.pl, section « Le récit rapporté ». Rien ici n'est dérivé d'un banc : la liste vient de la spécification
    (§ 4.2, point 1) et de la grammaire des langues (fr, en) ; tout ce qui n'y est pas est HORS GARANTIE (§ 4.2, R1 : les phrases à
    récit non marqué sont comptées et publiées, sans seuil).

    Lire une assertion dans la portée d'un marqueur de M : portee(A, source), enonciateur(A, cite(X)) (cite(recit_non_nomme) sans source
    nommée). Une assertion de portée `source` n'appuie rien (satisfaction:qualifie/5 exige `represente`, `oeuvre` pour une œuvre).

    LES QUATRE FORMES de marqueur (le champ Forme de marqueur/6 ; chacune est une construction, pas une chaîne de caractères) :

      prep_source        un complément oblique d'un PRÉDICAT DE PROPOSITION introduit par « selon », « d'après », « according to », dont le nom
                         est une source (un nom propre, un nom commun de source_commune/2, ou un nom de source_a_complement/2 qui a un nom propre pour
                         complément : « le livre de Tobie ») : portée = la proposition que le prédicat gouverne. Un oblique de la RACINE de l'analyse
                         est un oblique d'un prédicat, même si la racine est un nom (analyse nominale d'une proposition).
      nom_de_recit_obl   un complément oblique d'un prédicat de proposition introduit par « dans », « in », dont le nom est un nom de récit
                         (nom_de_recit/2) : « dans l'histoire (de X) », « dans le récit », « in the (biblical) story (of X) ».
      verbe_de_recit_que un verbe de récit (verbe_de_recit/2) suivi de « que » / « that » : « X raconte que… », « the legend tells that… » ; « that » est
                         facultatif quand le sujet est un nom de récit placé juste avant le verbe (« the legend tells (that) » : « the legend tells Saint Martin
                         cuts his cloak ») ;
                         et les verbes de la légende (verbe_de_legende/2 : « la légende veut que… ») dont le sujet est un nom de récit.
                         Portée = la proposition complément (ccomp) ; à défaut de ccomp dans l'analyse, la fin de la phrase après « que » / « that »
                         (REPLI DÉCLARÉ : une analyse défaillante ne doit pas laisser passer le récit).
      comme_raconte      une proposition adverbiale (advcl) introduite par « comme » / « as » dont le verbe est un verbe ou un participe de récit
                         (participe_de_recit/2) et dont la source est un nom propre ou un nom de source : « as told in X », « comme le raconte X ».

    Un marqueur RATTACHÉ À UN NOM (nmod : « gravure d'après Rubens », « Portrait de X selon Y ») n'ouvre AUCUNE portée (§ 4.2, point 2). Un marqueur
    sans tête gouvernante (la racine de l'analyse, c'est-à-dire une analyse défaillante) a pour portée le reste de sa phrase (REPLI DÉCLARÉ).

    CONTRE-EXEMPLES obligatoires (§ 4.2, point 1), gardés comme faits (contre_exemple/3) : « gravure d'après Rubens » (complément d'un nom d'œuvre :
    autre_oeuvre, déjà traité), « selon un axe diagonal » (le nom n'est pas une source), « according to the inscription » (X désigne l'œuvre ou une
    de ses parties : ce n'est pas un récit). Les exemples (marqueur/6, dernier argument des faits) ne sont PAS les tests : ceux du lot sont écrits à
    part, dans tests/plunit/donnees_d_r/ (R1).

    marqueur(+Id, +Langue, +Forme, +Gabarit, +Exemple, +ContreExemple) : un marqueur ; Gabarit : le motif en clair ; Exemple : une phrase où il ouvre
    une portée ; ContreExemple : une phrase de même surface où il n'en ouvre pas. Chaque marqueur a au moins un exemple et un contre-exemple (contrôlé
    par controler_m/1, appelé par la suite de tests du lot).  */
:- module(marqueurs_recit, [ version_m/1,            % -Version : l'entier de la liste M
                             empreinte_m/1,           % -Sha256 : l'empreinte (hexadécimale) du contenu de M, indépendante des commentaires
                             descripteur_m/1,         % -Dict : {version, empreinte} (versions.marqueurs_recit)
                             controler_m/1,           % -Erreurs : [] si chaque marqueur a son exemple et son contre-exemple, et si les contre-exemples obligatoires y sont
                             marqueur/6,
                             contre_exemple/3,
                             source_commune/2,
                             source_a_complement/2,
                             nom_de_recit/2,
                             sujet_de_legende/2,
                             verbe_de_recit/2,
                             verbe_de_legende/2,
                             participe_de_recit/2,
                             histoire_de_discipline/1
                           ]).
:- encoding(utf8).
:- use_module(library(crypto)).
:- use_module(library(lists)).
:- use_module(library(apply)).

version_m(1).

% --- Les marqueurs, avec exemple et contre-exemple ---------------------------------------------------------------------------

marqueur(selon_fr, fr, prep_source, "selon X (X : une source)",
         "Selon la Genèse, Abraham sacrifie son fils Isaac.",
         "Les personnages sont disposés selon un axe diagonal.").
marqueur(d_apres_fr, fr, prep_source, "d'après X, rattaché à un prédicat (X : une source)",
         "Abraham lève le couteau, d'après le récit de la Bible.",
         "Gravure d'après Rubens.").
marqueur(according_to_en, en, prep_source, "according to X (X : une source)",
         "According to Vasari, the saint holds a palm.",
         "According to the inscription, the painting dates from 1603.").
marqueur(dans_le_recit_fr, fr, nom_de_recit_obl, "dans l'histoire / le récit / la légende (de X)",
         "Dans le récit de la Genèse, un ange retient le bras d'Abraham.",
         "Dans l'histoire de l'art, cette composition est célèbre.").
marqueur(in_the_story_en, en, nom_de_recit_obl, "in the (biblical) story / legend / tale (of X)",
         "In the biblical story of Abraham, an angel stops the sacrifice.",
         "In the foreground, a lion lies on the ground.").
marqueur(legende_veut_fr, fr, verbe_de_recit_que, "la légende veut que, la tradition veut que",
         "La légende veut que le saint tue le dragon.",
         "Le peintre veut que la lumière vienne de la gauche.").
marqueur(legend_tells_en, en, verbe_de_recit_que, "the legend tells (that), the story says that",
         "The legend tells that the saint slays the dragon.",
         "The painter tells the model to turn her head.").
marqueur(raconte_que_fr, fr, verbe_de_recit_que, "X raconte que, X relate que, X rapporte que",
         "Ovide raconte que Daphné se change en laurier.",
         "Il raconte une histoire à l'enfant.").
marqueur(tells_that_en, en, verbe_de_recit_que, "X recounts that, X relates that",
         "Ovid recounts that Daphne becomes a laurel.",
         "The inscription records the name of the donor.").
marqueur(comme_raconte_fr, fr, comme_raconte, "comme le raconte X, comme le rapporte X",
         "Caïn tue Abel, comme le raconte la Genèse.",
         "Il tient le livre comme un bouclier.").
marqueur(as_told_en, en, comme_raconte, "as told in X, as recounted by X",
         "Abraham sacrifices Isaac, as told in Genesis.",
         "The lion is shown as a symbol of strength.").

% les contre-exemples obligatoires du § 4.2 (point 1) : Id du marqueur dont ils sont le contre-exemple, phrase, raison
contre_exemple(d_apres_fr, "Gravure d'après Rubens.", "le complément d'un nom d'œuvre : autre_oeuvre, déjà traité ; un marqueur rattaché à un nom n'ouvre aucune portée").
contre_exemple(selon_fr, "Les personnages sont disposés selon un axe diagonal.", "le nom n'est pas une source : « axe » désigne la composition").
contre_exemple(according_to_en, "According to the inscription, the painting dates from 1603.", "X désigne l'œuvre ou une de ses parties : ce n'est pas un récit").

% --- Les classes de mots (par langue ; des lemmes) ---------------------------------------------------------------------------

% les noms communs qui désignent une source (un nom propre l'est toujours : « selon Vasari », « selon la Genèse ») ; jamais l'œuvre ni ses
% parties (inscription, légende d'une image au sens de cartouche, composition, axe, diagonale…) : une liste fermée, ce qui n'y est pas n'est
% pas un marqueur (le contre-exemple « selon un axe diagonal »)
source_commune(fr, L) :- memberchk(L, [bible, évangile, genèse, exode, écriture, écritures, testament, apocryphe, récit, histoire,
    légende, tradition, mythe, mythologie, fable, conte, chronique, hagiographie, texte, source, auteur, poète, historien,
    chroniqueur, biographe, hagiographe, évangéliste, narrateur, écrivain, version, midrash, coran]).
source_commune(en, L) :- memberchk(L, [bible, gospel, genesis, exodus, scripture, scriptures, testament, apocrypha, story, account,
    tale, narrative, legend, tradition, myth, mythology, fable, chronicle, text, source, author, poet, historian, chronicler,
    biographer, hagiographer, evangelist, narrator, writer, version, midrash, koran, quran]).

% les noms qui ne désignent une source qu'avec un nom propre pour complément : « d'après le livre de Tobie », « according to the Book of Genesis »
% (jamais seuls : « selon le livre » peut être un objet de la figure)
source_a_complement(fr, L) :- memberchk(L, [livre, épître]).
source_a_complement(en, L) :- memberchk(L, [book, epistle]).

% les noms de récit : « dans le récit », « in the story » ; « histoire » est ambigu (l'histoire d'une discipline : voir histoire_de_discipline/1)
% (ni « tradition » — « dans la tradition de Caravage » est un style —, ni « épisode », ni « account » : trop ambigus ; « selon la tradition » reste une source)
nom_de_recit(fr, L) :- memberchk(L, [histoire, récit, légende, conte, fable, mythe]).
nom_de_recit(en, L) :- memberchk(L, [story, tale, narrative, legend, myth, fable]).

% le sujet qui fait d'un verbe courant un verbe de récit : « la légende veut que », « the tradition holds that »
sujet_de_legende(La, L) :- ( nom_de_recit(La, L) ; L == tradition ).

% « dans l'histoire de l'art » : l'histoire d'une discipline n'est pas un récit (contre-exemple de dans_le_recit_fr)
histoire_de_discipline(L) :- memberchk(L, [art, peinture, sculpture, gravure, musique, architecture, photographie, dessin, littérature,
    estampe, style, mode, ville, siècle, époque]).

% les verbes de récit (suivis de « que » / « that ») ; la source est leur sujet
verbe_de_recit(fr, L) :- memberchk(L, [raconter, relater, narrer, conter, rapporter]).
verbe_de_recit(en, L) :- memberchk(L, [recount, relate, narrate, tell]).
% les verbes qui ne sont un récit que sous un sujet de récit (« la légende veut que » ; « the legend says that »)
verbe_de_legende(fr, L) :- memberchk(L, [vouloir, dire, prétendre, affirmer]).
verbe_de_legende(en, L) :- memberchk(L, [say, hold, claim, go]).
% les participes ou verbes de « comme le raconte X », « as told in X »
% (le lemme ou la forme : l'analyseur lemmatise parfois mal « raconte » ; lemme_ou_forme est testé par interpretation.pl)
participe_de_recit(fr, L) :- memberchk(L, [raconter, raconte, racontent, raconté, relater, relate, relatent, relaté, rapporter, rapporte, rapportent,
    rapporté, narrer, narre, narrent, narré, conter, conte, content, conté]).
participe_de_recit(en, L) :- memberchk(L, [tell, tells, told, recount, recounts, recounted, relate, relates, related, narrate, narrates,
    narrated, report, reports, reported]).

% --- L'empreinte et le contrôle ----------------------------------------------------------------------------------------------

% le contenu de M : toutes les clauses des prédicats de données, sous forme canonique (les commentaires et la mise en page n'y comptent pas)
contenu_m(Termes) :-
    findall(T, ( member(F/N, [version_m/1, marqueur/6, contre_exemple/3, source_commune/2, source_a_complement/2, nom_de_recit/2, sujet_de_legende/2, verbe_de_recit/2,
                              verbe_de_legende/2, participe_de_recit/2, histoire_de_discipline/1]),
                 functor(Tete, F, N), clause(Tete, Corps), ( Corps == true -> T = Tete ; T = (Tete :- Corps) ) ),
            Termes).

empreinte_m(Hex) :-
    contenu_m(Termes),
    Termes \== [],
    % les variables d'une règle sont numérotées (A, B…) : l'empreinte ne dépend pas de leurs noms internes
    with_output_to(string(S), forall(member(T0, Termes),
                                     ( copy_term(T0, T), numbervars(T, 0, _), write_term(T, [quoted(true), numbervars(true)]), write('.'), nl ))),
    crypto_data_hash(S, Hex, [algorithm(sha256), encoding(utf8)]).

descripteur_m(_{version: V, empreinte: Hex}) :- version_m(V), empreinte_m(H0), string_concat("sha256:", H0, Hex).

% controler_m(-Erreurs) : chaque marqueur a un exemple et un contre-exemple non vides, une forme connue, et les trois contre-exemples obligatoires
% du § 4.2 y figurent ; [] si tout va bien
controler_m(Es) :-
    findall(E, erreur_de_m(E), Es0), sort(Es0, Es).

erreur_de_m(marqueur_sans_exemple(Id)) :-
    marqueur(Id, _, _, _, Ex, Ce), \+ ( string(Ex), Ex \== "", string(Ce), Ce \== "" ).
erreur_de_m(forme_inconnue(Id, F)) :-
    marqueur(Id, _, F, _, _, _), \+ memberchk(F, [prep_source, nom_de_recit_obl, verbe_de_recit_que, comme_raconte]).
erreur_de_m(identifiant_repete(Id)) :-
    marqueur(Id, _, _, _, _, _), aggregate_all(count, marqueur(Id, _, _, _, _, _), N), N > 1.
erreur_de_m(contre_exemple_obligatoire_absent(Phrase)) :-
    member(Phrase, ["Gravure d'après Rubens.", "Les personnages sont disposés selon un axe diagonal.",
                    "According to the inscription, the painting dates from 1603."]),
    \+ contre_exemple(_, Phrase, _).
erreur_de_m(contre_exemple_sans_marqueur(Id)) :-
    contre_exemple(Id, _, _), \+ marqueur(Id, _, _, _, _, _).
