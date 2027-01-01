/*  Les définitions des notations d'Iconclass (docs/FONDEMENTS.md, § 3 ; étape 1 de § 9), dans le langage des
    assertions, selon le type du libellé (libelles_iconclass:type_de_libelle/4) :

      classe    une tête, ou une union de têtes : un référent dont le type est l'une d'elles, avec ses modificateurs
                exigés (« dead bird » : bird + dead) et ses compléments (« woman with a child »). L'union n'est qu'une
                lecture : elle n'est exploitable que si la coordination est reconnue énumération ou alternative (critère
                C1, fidelite:union_non_resolue/4) ; sinon la compilation est partielle (FONDEMENTS § 3.2, révision du
                15/12, et § 3.3, révision du 16/12 ; décision F-12 (a)). Une coordination conjonctive (« and », « et », « & »)
                n'est pas une union : chacun de ses termes est un groupe exigé ; une liste à plusieurs coordinateurs
                conjonctifs (« A and B, C and D ») est une juxtaposition de coordinations ; un libellé qui porte une coordination
                et, après un comitatif (« with », « avec »), une virgule ou un point-virgule sans coordinateur, est ambigu et
                garde l'union (docs/preuves/COORDINATION_DE_CLASSE.md). Cette lecture conjonctive est une option, désactivée
                par défaut (coordination_classes.pl) : sans elle, toute coordination garde l'union
      individu  un nom et ses variantes (« Lucy (Lucia) », le nom français) ; la description biographique (« apostle »,
                « first bishop of Rome ») n'est qu'une contrainte de compatibilité
      recit     la personne du récit (« (story of) Hercules (Heracles) »)
      attribut  un attribut et son porteur (« attributes of Cupid: blindfold »)
      genre     un genre ou un mode de l'œuvre (« landscapes », « portrayed alone »)
      concept   une idée personnifiée (« Loneliness; 'Solitudine' (Ripa) ») : têtes et titres cités
      scene     le graphe que le lecteur des textes tire du libellé (référents, événements, rôles, relations)
      rubrique  rien

    La lecture des classes, individus, attributs, genres et concepts suit la grammaire des libellés (têtes, « : »,
    énumérations, noms à majuscule) et non le lecteur des textes, qui n'est pas fait pour eux (même langage, pas même
    analyseur : FONDEMENTS § 3.1) ; celle des scènes passe par le lecteur des textes, et sa justesse se mesure.

    definition_tracee(+N, +Langue, -Def, -Trace)
        la même construction (FDEF-0) : Trace, liste de u(Groupe, Alternative, Unite, Origine), dit d'où vient chaque unité de
        Def ; Origine : les occurrences o(Partie, Phrase, Rang) qui l'ont créée (le titre qui précède un nom porté compris),
        ou heritee, biographie, parenthese(I) (I : le rang de la parenthèse facultatif parmi celles de la partie propre).
        definition/3 est la projection de cette trace : une seule construction.

    definition(+N, +Langue, -Def)
        Def = def(Type, Conditions, Marques)
        Conditions, termes :
          tete(R, [Mot…])               le référent R a pour type l'un de ces mots (union ; voir « classe » ci-dessus)
          nom(R, [Nom…])                le référent R porte l'un de ces noms (normalisés : PETER, LUCIA)
          propriete(R, Mot)             une propriété exigée du référent R
          complement(R, Rel, R2)        R est complété par R2 (« with », « avec », « of »)
          porteur(R, R2)                R est un attribut de R2
          compatible(R, Mot)            une description qui ne doit pas être contredite (individus)
          personne([Nom…])              la personne du récit ou de l'individu dont la notation fait partie (héritage, § 3.4)
          assertions(Faits)             le graphe d'une scène, assertions du lecteur
        Coordination conjonctive d'une classe ou d'un genre : les premiers groupes d'Exige sont les termes exigés (dans une
        juxtaposition de coordinations, les groupes de sa forme conjonctive : un terme de chaque coordination par groupe) ;
        exigences_en_union/4 rend les groupes avec l'union de la partie propre. Un genre dont la définition a des unités
        hors de la partie propre (aspects, héritage, parenthèses) garde l'union.
        Marques : celles du prétraitement (libelles_iconclass:pretraiter/3) de la partie propre.
*/
:- module(definitions, [ definition/3, type_libelle/2, exigences_en_union/4, definition_tracee/4 ]).
:- encoding(utf8).
:- use_module(arbre).
:- use_module(library(pcre)).
:- use_module(library(yall)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- use_module(library(aggregate)).
:- use_module(coordination_classes, []).
:- use_module(raisonnement, []).
:- use_module(interpretation, []).
:- use_module(libelles_iconclass, []).
:- use_module(necessaire_separee, []).
:- use_module(sujets, []).
:- use_module(noms_propres, [role_titre_de_saint/1]).
:- use_module(notation, []).
:- use_module(noms_relationnels).     % R-P : la forme des noms relationnels et leurs formes (partagées avec le lexique)

% Le type est recalculé sur la lecture en cache (libelles_iconclass:type_de_libelle/4) : changer la typologie ne
% demande pas de relire les libellés
:- table type_libelle/2.
type_libelle(N, T) :-
    (   libelles_lus:partie(N, en, 1, _, _, Ms, Ph) -> true ; libelles_lus:partie(N, fr, 1, _, _, Ms, Ph) ),
    once(libelles_iconclass:type_de_libelle(N, Ph, Ms, T)).
aspect_type(N, R, T) :-
    libelles_lus:partie(N, en, R, gabarit, _, Ms, Ph), once(libelles_iconclass:type_de_libelle(N, Ph, Ms, T0)),
    T0 \== individu, ( T0 == rubrique -> T = classe ; T = T0 ).

% La définition est sûre d'abord (FONDEMENTS § 3, décision de la propriétaire du 24/11) : tout ce que le libellé dit
% est exigé, sauf ce que la grammaire d'Iconclass marque comme facultatif (parenthèses, « possible attributes »,
% renvois, alternatives, biographie d'un individu). Une erreur de lecture rend une définition trop forte (un code
% manqué), jamais trop faible (un code faux). L'analyse syntaxique n'ajoute que des contraintes (rôles, porteur).
%   def(Type, Exige, Compatible, Contraintes, Marques)
%     Exige        une liste de groupes, tous exigés ; un groupe : un_de([Alternative…]), une alternative : une liste
%                  d'unités toutes exigées ; une unité : mot(Lemme), nom([Nom…]) (l'un des noms), genre(Lemme) (un
%                  prédicat sur l'œuvre)
%     Compatible   des mots qui ne doivent pas être contredits (la biographie d'un individu)
%     Contraintes  les conditions structurées de la lecture (conditions/7 : rôles d'une scène, porteur d'un attribut)
definition(N, L, Def) :- definition_tracee(N, L, Def, _).

definition_tracee(N, L, def(Type, Exige, Compatible, Contraintes, Ms), Trace) :-
    b_setval(definitions_langue, L),
    type_libelle(N, Type),
    libelles_lus:partie(N, L, 1, _, Net, Ms, Ph), !,
    ( conditions(Type, N, L, Net, Ph, Ms, Cs0) -> true ; Cs0 = [] ),
    exigences_propres(Type, L, Net, Ph, Cs0, Ms, E00),
    exigences_hors_partie_propre(Type, N, L, Ms, Autres),
    coordonner_exigences(Type, L, Ph, Autres, E00, E0),
    append(E0, Autres, Groupes),
    Groupes \== [],
    sans_traces(Groupes, Exige),
    trace_des_groupes(Groupes, Trace),
    findall(W, member(compatible(_, W), Cs0), Compatible),
    exclude(non_structurel, Cs0, Contraintes).

% La construction porte les origines : un groupe un_de([Alternative…]), une alternative : une liste d'Unite-Origine
sans_traces(Gs, Es) :- maplist(groupe_sans_traces, Gs, Es).
groupe_sans_traces(un_de(As0), un_de(As)) :- maplist(pairs_keys, As0, As).
trace_des_groupes(Gs, Trace) :-
    findall(u(G, A, U, O), ( nth1(G, Gs, un_de(As)), nth1(A, As, Al), member(U-O, Al) ), Trace).

% (la tête, les noms et les propriétés du référent principal r sont déjà dans Exige ; ceux des autres référents, un
% complément « with a child », un porteur « of Cupid », restent : la projection en vérifie la structure)
non_structurel(C) :- C =.. [F|_], memberchk(F, [compatible, genre, concept, aspect, personne]), !.
non_structurel(C) :- C =.. [F, r|_], memberchk(F, [tete, nom, propriete]).

% exigences_hors_partie_propre(+Type, +N, +L, +Marques, -Groupes) : les groupes qui ne viennent pas de la partie propre :
% aspects (parties de gabarit et de « ~ »), personne héritée, parenthèses
exigences_hors_partie_propre(Type, N, L, Marques, Groupes) :-
    exigences_d_aspects(N, L, E1),
    heritage(Type, N, L, Hs),
    findall(un_de([[nom(Ks)-heritee]]), member(personne(Ks), Hs), E2),
    exigences_de_parentheses(L, Marques, E3),
    append([E1, E2, E3], Groupes).

% genre_hors_domaine(+N, +L) : la définition du genre (N, L) a des unités hors des termes coordonnés : il est entièrement hors
% du domaine de la coordination (amendement A11 ; ni conjonction, ni note, ni raison)
genre_hors_domaine(N, L) :-
    b_setval(definitions_langue, L),
    (   libelles_lus:partie(N, L, 1, _, _, Marques, _) -> true ; existence_error(analyse_du_libelle, N-L) ),
    exigences_hors_partie_propre(genre, N, L, Marques, [_|_]).

% Une parenthèse en minuscules qui n'est ni une alternative, ni un exemple, ni une définition, ni un renvoi peut porter
% toute la distinction de la notation (« (female) » d'une lettre doublée, « (doctrine on) ») : elle est exigée (sûr
% d'abord ; quand elle n'est qu'un détail, « (high) hill », la définition n'est que trop forte). Ses mots pleins, tous.
exigences_de_parentheses(L, Ms, Gs) :-
    findall(C, member(facultatif(C), Ms), Cs),
    findall(un_de([UOs]), ( nth1(K, Cs, C), mots_de_parenthese(L, C, Us), Us \== [],
                            findall(U-parenthese(K), member(U, Us), UOs) ), Gs).
mots_de_parenthese(L, C, Us) :-
    jetons_de_parenthese(C, Ps),
    findall(mot(W), ( member(P, Ps), jeton_lu(P), downcase_atom(P, Pm), lemme_simple(L, Pm, W) ), Us0), list_to_set(Us0, Us).
% les jetons d'une parenthèse ; jeton_lu/1 : celui qui donne une unité (les autres ne peuvent pas être jugés : FDEF-5)
jetons_de_parenthese(C, Ps) :-
    split_string(C, " ,;:/", " ,;:/.()'", Ps0), exclude(==(""), Ps0, Ps1), maplist([S, P]>>atom_string(P, S), Ps1, Ps).
jeton_lu(P) :- \+ mot_ferme(P), alphabetique(P), \+ metalangage(P).
lemme_simple(en, P, W) :- ( lemmes_nom(P, [W|_]) -> true ; W = P ), !.
lemme_simple(_, P, P).

% --- Ce que la partie propre exige, par type -------------------------------------------------------------------------

exigences_propres(rubrique, _, _, _, _, _, []).
exigences_propres(individu, _, _, _, Cs, _, [un_de([[nom(a_remplir)-biographie]])]) :- memberchk(nom(_, a_remplir), Cs), !.
exigences_propres(Type, _, _, _, Cs, _, [un_de([[nom(Ks)-biographie]])]) :-
    memberchk(Type, [individu, recit]), !, memberchk(nom(_, Ks), Cs), Ks \== a_remplir.
exigences_propres(concept, L, Net, Ph, Cs, _, [un_de(Alts)]) :- !,
    ( memberchk(concept(Tetes), Cs) -> true ; Tetes = [] ),
    mots(Ph, Ws),
    titres_cites(Net, Ph, Titres), findall([nom([K])-Os], member(K-Os, Titres), Ts),
    segments(Ws, Ss),
    findall(A, ( member(S, Ss), \+ cite(S), unites_tracees(L, 1, S, A), A \== [] ), As0),
    (   As0 == [] -> tetes_de_concept(L, Ws, Paires), maplist(unite_de_la_tete(Paires), Tetes, As1) ; As1 = As0 ),
    append(As1, Ts, Alts), Alts \== [].
exigences_propres(attribut, L, _, Ph, Cs, _, [un_de(Alts)|Porteur]) :- !,
    mots(Ph, Ws), defini(Ws, D), segments_complets(L, D, Ss),
    findall(A, ( member(S, Ss), unites_tracees(L, 1, S, A), A \== [] ), Alts), Alts \== [],
    (   memberchk(nom(p, Ks), Cs) -> porteur_d_attribut(Ws, [nom(p, Ks)-Os], _), Porteur = [un_de([[nom(Ks)-Os]])]
    ;   memberchk(tete(p, Ws2), Cs) -> porteur_d_attribut(Ws, [tete(p, Ws2)-Os], _),
        findall([mot(W)-Os], member(W, Ws2), Ap), Porteur = [un_de(Ap)]
    ;   Porteur = []
    ).
exigences_propres(Type, L, _, Ph, _, _, Groupes) :-          % classe, genre, scène
    alternatives_tracees(Type, L, Ph, _, _, Paires),
    pairs_values(Paires, As),
    As \== [],
    (   Type == scene -> findall(un_de([A]), member(A, As), Groupes)      % une scène : tout ensemble
    ;   Groupes = [un_de(As)]                                              % une classe, un genre : l'une des têtes
    ).

unite_de_la_tete(Paires, T, [mot(T)-Os]) :- findall(O, member(T-O, Paires), Os0), sort(Os0, Os), Os \== [].

% alternatives_par_segment(+Type, +L, +Ph, -Mots, -Definis, -Paires) : Mots, tous les mots de la phrase lue ; Definis, ceux
% que le libellé définit (pour une classe : après le dernier « : ») ; Paires, I-Alternative pour chaque segment I (au
% numéro des segments de Definis) qui a des unités
alternatives_par_segment(Type, L, Ph, Ws0, Ws, Paires) :-
    alternatives_tracees(Type, L, Ph, Ws0, Ws, Tracees),
    findall(I-A, ( member(I-A0, Tracees), pairs_keys(A0, A) ), Paires).
alternatives_tracees(Type, L, Ph, Ws0, Ws, Paires) :-
    mots(Ph, Ws0), ( Type == classe -> defini(Ws0, Ws) ; Ws = Ws0 ),
    ( Type == scene -> segments(Ws, Ss) ; segments_complets(L, Ws, Ss) ),
    findall(I-A, ( nth1(I, Ss, S), unites_tracees(L, 1, S, A0), genres(Type, A0, A), A \== [] ), Paires).

% --- La coordination des classes (docs/preuves/COORDINATION_DE_CLASSE.md) --------------------------------------------

% coordonner_exigences(+Type, +L, +Ph, +Autres, +Union, -Exigences) : classe et genre : une coordination conjonctive donne un
% groupe exigé par terme (R1), les segments juxtaposés hors de la coordination restant des alternatives de chaque terme (R4).
% Une juxtaposition de coordinations (A16), disjonction de conjonctions, est écrite en forme conjonctive : un groupe par choix
% d'un terme dans chaque coordination. Sinon l'union est inchangée (R2, R4, abstentions de R3, régions de fréquence et de facultatif ; A11 : un genre qui a des
% groupes hors de la partie propre, Autres non vide). Les raisons d'abstention ou d'incomplétude sont données par la
% compilation en requêtes : une définition n'en a pas.
% Option désactivée par défaut (coordination_classes.pl) : sans elle, l'union est inchangée.
coordonner_exigences(_, _, _, _, Exigences, Exigences) :- \+ coordination_classes:coordination_classes_active, !.
coordonner_exigences(genre, _, _, [_|_], Exigences, Exigences) :- !.
coordonner_exigences(Type, L, Ph, _, [un_de(_)], Exigences) :-
    memberchk(Type, [classe, genre]),
    termes_coordonnes(Type, L, Ph, Groupes, Juxtaposees),
    once(member([_, _|_], Groupes)), !,
    findall(un_de(Alts), ( choisir_un_terme(Groupes, Choisies), append(Choisies, Juxtaposees, Alts) ), Exigences).
coordonner_exigences(_, _, _, _, Exigences, Exigences).

% termes_coordonnes(+Type, +L, +Ph, -Groupes, -Juxtaposees) : les termes lus d'une coordination conjonctive. Groupes, une liste
% par coordination (une seule, sauf juxtaposition de coordinations) de termes, chacun la liste non vide de ses alternatives ;
% Juxtaposees, les alternatives des segments hors des coordinations. Échoue sans coordination à exiger
termes_coordonnes(Type, L, Ph, Groupes, Juxtaposees) :-
    alternatives_tracees(Type, L, Ph, Ms, Ws, Paires),
    analyser_coordination(L, Ms, Ws, Conjonction, _),
    coordinations(Conjonction, Coordinations, Hors), !,
    findall(G, ( member(Termes, Coordinations),
                 findall(A, ( member(T, Termes), alternatives_des_segments(T, Paires, A), A \== [] ), G), G \== [] ), Groupes),
    alternatives_des_segments(Hors, Paires, Juxtaposees).

coordinations(conjonction(Termes, Hors), [Termes], Hors).
coordinations(juxtaposition(Groupes, Hors), Groupes, Hors).

% un terme dans chaque coordination : leurs alternatives, mises bout à bout
choisir_un_terme([], []).
choisir_un_terme([Groupe|Groupes], Alts) :- member(A, Groupe), choisir_un_terme(Groupes, As), append(A, As, Alts).

% termes_de_la_partie_propre(+N, +L, +Type, -Groupes, -Juxtaposees) : termes_coordonnes/5 sur la partie propre de (N, L)
termes_de_la_partie_propre(N, L, Type, Groupes, Juxtaposees) :-
    b_setval(definitions_langue, L),
    (   libelles_lus:partie(N, L, 1, _, _, _, Ph) -> true ; existence_error(analyse_du_libelle, N-L) ),
    (   termes_coordonnes(Type, L, Ph, Groupes0, Juxtaposees0) -> true
    ;   throw(error(definition_incoherente(N-L, sans_coordination), context(definitions:termes_de_la_partie_propre/5, _)))
    ),
    maplist([G0, G]>>maplist(pairs_keys, G0, G), Groupes0, Groupes),
    maplist(pairs_keys, Juxtaposees0, Juxtaposees).

alternatives_des_segments(Is, Paires, Alts) :- findall(A, ( member(I, Is), memberchk(I-A, Paires) ), Alts).

% groupes_de_la_partie_propre(+N, +L, +Type, -Union, -Coordonnes) : les groupes que la partie propre d'une classe ou d'un
% genre donne à la définition : Union, lue en union ; Coordonnes, avec la coordination (Union si elle ne change rien ; la
% règle A11, qui dépend des autres groupes de la définition, n'est pas appliquée ici : genre_hors_domaine/2)
groupes_de_la_partie_propre(N, L, Type, Union, Coordonnes) :-
    b_setval(definitions_langue, L),
    (   libelles_lus:partie(N, L, 1, _, Net, Ms, Ph) -> true ; existence_error(analyse_du_libelle, N-L) ),
    exigences_propres(Type, L, Net, Ph, [], Ms, Union0),
    coordonner_exigences(Type, L, Ph, [], Union0, Coordonnes0),
    sans_traces(Union0, Union),
    sans_traces(Coordonnes0, Coordonnes).

% exigences_en_union(+N, +L, +Def, -Exigences) : les groupes de la définition Def de (N, L) avec la coordination relue en union,
% comme avant le renforcement (le typage de K lit les têtes ici : R7). L'union est recalculée depuis la lecture du libellé
% (libelles_lus doit être chargé) ; une définition dont les premiers groupes ne sont ni l'union ni la coordination recalculées
% est une incohérence entre l'index et la lecture : une erreur, jamais un repli. Une définition d'un seul groupe n'a pas été
% renforcée (un renforcement exige au moins deux groupes) : elle est rendue telle quelle.
exigences_en_union(N, L, def(Type, Exige, _, _, _), Union) :-
    (   Exige = [_] -> Union = Exige
    ;   memberchk(Type, [classe, genre])
    ->  groupes_de_la_partie_propre(N, L, Type, Propre, Coordonnes),
        (   Coordonnes \== Propre, append(Coordonnes, Reste, Exige) -> append(Propre, Reste, Union)
        ;   append(Propre, _, Exige) -> Union = Exige
        ;   throw(error(definition_incoherente(N-L, Exige), context(definitions:exigences_en_union/4, _)))
        )
    ;   Union = Exige
    ).

% analyser_coordination(+L, +Mots, +Definis, -Conjonction, -Raisons) : la coordination des mots Definis, lue dans les chaînes
% « conj » de l'analyse (Universal Dependencies). Mots : la phrase entière (rattachements, marqueurs, régions).
% Conjonction :
%   aucune                     rien à exiger : pas de chaîne conjonctive entre deux segments (R2, R4), ou abstention (R3)
%   conjonction(Termes, Hors)  R1 : Termes, une liste (au moins deux) de listes de numéros de segments, un terme exigé chacune
%                              (le segment d'un conjoint, puis ceux que l'analyse rattache sous lui : des alternatives à
%                              l'intérieur du terme) ; Hors, les segments juxtaposés à la coordination (R4)
%   juxtaposition(Groupes, Hors)  A16 : une liste à plusieurs coordinations (« A and B, C and D ») ; Groupes, au moins deux
%                              listes de termes (comme ci-dessus), l'une ou l'autre suffit ; Hors, comme ci-dessus
% Raisons, triées, chacune rend la ligne partielle :
%   portee_coordination_ambigue, coordination_sous_exception, coordination_figee    R3 : la suffisante ne change pas
%   coordination_portee_comitative    A21 et A22 (D1), comme R3 : les mots Definis portent une coordination et un comitatif
%                              (« with », « avec ») après lequel une virgule ou un point-virgule, qu'aucun coordinateur ne
%                              suit, ouvre un autre segment ; le groupement est ambigu, la suffisante ne change pas
%   coordination_incomplete    Hors n'est pas vide, un terme a plus d'un segment, ou la liste est une juxtaposition de
%                              coordinations (A16) : la conjonction lue n'est pas celle de tous les termes de la liste
%   coordination_non_analysee  un « and », « et », « & » qu'aucune chaîne conjonctive ne couvre des deux côtés
%   coordination_sous_frequence  un « and », « et », « & » a un conjoint dans une région de fréquence ou de facultatif
%                              (A13) : retrait seulement, la conjonction des autres termes n'en dépend pas
% Un conjoint d'une région de fréquence ou de facultatif est retiré de sa chaîne : il n'est jamais exigé. Un segment marqué
% (segments_marques/4) est juxtaposé à la coordination (Hors), de même qu'un segment qui ne dépend d'un terme qu'à travers
% lui. Ni l'un ni les raisons ne dépendent du rattachement que l'analyse donne au segment marqué (A12, A13) : la liste lit
% son coordinateur dans le texte, devant lui.
% Les numéros sont ceux des segments de segments_de_base/2, donc de segments_complets/3.
analyser_coordination(L, Ms, Ws, Conjonction, Raisons) :-
    analyser_les_chaines(L, Ms, Ws, Conjonction, Raisons, _, _, _, _).

% analyser_les_chaines(+L, +Mots, +Definis, -Conjonction, -Raisons, -Segments, -Chaines, -Facultatifs, -Marques) :
% analyser_coordination/5, avec ce qu'elle a lu : les segments, les chaînes conjonctives retenues, les régions facultatives et
% les segments marqués (dependants_partages/5 les lit)
analyser_les_chaines(L, Ms, Ws, Conjonction, Raisons, Ss, Chaines, Facultatifs, Marques) :-
    segments_de_base(Ws, Ss),
    chaines_conjonctives(Ws, Toutes),
    necessaire_separee:regions_facultatives(L, [phrase(Ms)], Facultatifs),
    segments_marques(Ss, Toutes, Facultatifs, Marques),
    chaines_hors_des_marques(L, Ws, Ss, Facultatifs, Marques, Toutes, Reduites),
    include(chaine_entre_segments(Ss), Reduites, Chaines),
    findall(R, ( member(C, Chaines), raison_d_abstention(L, Ms, Ws, C, R) ), Abstentions),
    (   Chaines \== [], Abstentions == []
    ->  termes_des_chaines(Ms, Ss, Chaines, Marques, Termes, Hors),
        grouper_les_termes(Ws, Ss, Termes, Groupes),
        ( Groupes = [_, _|_] -> Conjonction = juxtaposition(Groupes, Hors) ; Conjonction = conjonction(Termes, Hors) )
    ;   Conjonction = aucune
    ),
    findall(coordination_incomplete, incomplete(Conjonction), Incompletes),
    coordinateurs_des_marques(L, Ws, Ss, Marques, AuxMarques),
    findall(I, ( member(I-c(conj, _), AuxMarques) ), EtsDesMarques),
    append(Facultatifs, EtsDesMarques, SousMarque),
    findall(coordination_non_analysee, et_non_analyse(Ws, SousMarque, Toutes), NonAnalyses),
    findall(coordination_sous_frequence,
            once(sous_frequence(Ss, Facultatifs, Toutes, Marques, Chaines, EtsDesMarques)), SousFrequence),
    append([Abstentions, Incompletes, NonAnalyses, SousFrequence], Raisons0), sort(Raisons0, Raisons).

incomplete(conjonction(Termes, Hors)) :- once(( Hors \== [] ; member([_, _|_], Termes) )).
incomplete(juxtaposition(_, _)).

% A16 : chaque coordinateur conjonctif ferme un groupe ; la virgule (ou le point-virgule) qui suit un groupe fermé sépare
% deux alternatives, sauf devant un coordinateur (« A, B, and C »). R1 (la virgule prend le coordinateur) ne vaut que pour
% les virgules qu'un coordinateur suit dans le même groupe : un reste sans coordinateur (« A and B, C, D ») est une
% juxtaposition, un terme par alternative. Lu dans le texte, donc indépendant des rattachements : que l'analyse fasse une
% chaîne ou plusieurs ne change rien. Un terme est du groupe où commence son segment
grouper_les_termes(Ws, Ss, Termes, Groupes) :-
    separations(Ws, Ws, ouvert, Separations, Fin),
    findall(G-T, ( member(T, Termes), T = [J|_], nth1(J, Ss, [mot(I, _, _, _, _, _, _, _, _)|_]),
                   aggregate_all(count, ( member(V, Separations), V < I ), G) ), Paires),
    group_pairs_by_key(Paires, ParGroupe),
    length(Separations, Dernier),
    findall(Gr, ( member(G-Ts, ParGroupe),
                  (   G =:= Dernier, G > 0, Fin == ouvert -> member(T, Ts), Gr = [T] ; Gr = Ts ) ), Groupes).

% les numéros des virgules et points-virgules qui séparent deux groupes ; Fin : ferme si le dernier groupe a son coordinateur
separations([], _, Etat, [], Etat).
separations([mot(I, F, _, _, _, _, _, _, _)|Ms], Ws, Etat, Vs, Fin) :-
    downcase_atom(F, W),
    (   memberchk(W, [and, et, '&']), \+ suivi_de_barre_ou(Ws, I) -> separations(Ms, Ws, ferme, Vs, Fin)
    ;   Etat == ferme, memberchk(W, [',', ';']), \+ coordinateur_en(Ws, I)
    ->  Vs = [I|Vs1], separations(Ms, Ws, ouvert, Vs1, Fin)
    ;   separations(Ms, Ws, Etat, Vs, Fin)
    ).
% un coordinateur suit immédiatement le mot I
coordinateur_en(Ws, I) :-
    I1 is I + 1, memberchk(mot(I1, F, _, _, _, _, _, _, _), Ws), downcase_atom(F, W), memberchk(W, [and, et, '&', or, ou]).

% --- A19 : le dépendant placé hors de l'étendue d'une coordination, et rattaché à un seul de ses termes -----------------

% dependants_partages(+L, +Mots, +Definis, -Partages, -Bloques) : pour chaque coordination conjonctive lue (une chaîne, dans un groupe),
% un dépendant (amod, nmod, acl, complément prépositionnel) d'un de ses conjoints, écrit avant le premier ou après le
% dernier, est ambigu entre portée locale et portée partagée : la lecture distribuée le donne à chaque conjoint.
% Partages, liste triée de partage(J, C, D, Is) : le terme de segment J, de conjoint C, reçoit le dépendant de racine D,
% dont les mots sont Is. Un dépendant d'une région de fréquence ou de facultatif, d'un segment marqué (A3) ou qui porte
% une disjonction ne se distribue pas ; sans coordination à exiger (aucune), rien ne se distribue. A20 b) : un conjoint
% qui a déjà un dépendant direct de même relation UD (étiquette entière) ne le reçoit pas ; Bloques, les partages refusés
% pour cette raison, de même forme (A22, D2 : la ligne reçoit partage_non_distribue)
dependants_partages(L, Ms, Ws, Partages, Bloques) :-
    analyser_les_chaines(L, Ms, Ws, Conjonction, _, Ss, Chaines, Facultatifs, Marques),
    (   coordinations(Conjonction, Groupes, _)
    ->  findall(M, ( member(I, Marques), nth1(I, Ss, S), member(mot(M, _, _, _, _, _, _, _, _), S) ), MotsMarques),
        append(Facultatifs, MotsMarques, Exclus),
        findall(E-P, partage(Ms, Ss, Groupes, Chaines, Exclus, E, P), EPs),
        findall(P, member(donne-P, EPs), Ps), sort(Ps, Partages),
        findall(P, member(bloque-P, EPs), Bs), sort(Bs, Bloques)
    ;   Partages = [], Bloques = []
    ).

% un partage candidat ; Etat : donne, ou bloque (A20 b)
partage(Ms, Ss, Groupes, Chaines, Exclus, Etat, partage(J, C, D, Is)) :-
    member(Groupe, Groupes), member(chaine(Membres, _), Chaines),
    findall(M-I, ( member(M, Membres), segment_du_mot(Ss, M, I), memberchk([I|_], Groupe) ), Paires),
    pairs_keys_values(Paires, Conjoints, Segments0), sort(Segments0, [_, _|_]),
    min_list(Conjoints, Min), max_list(Conjoints, Max),
    member(H, Conjoints), dependant(Ms, H, D),
    sous_arbre(Ms, D, Sous), \+ ( member(M1, Membres), memberchk(M1, Sous) ),
    hors_de_l_etendue(Ms, Sous, Min, Max),
    \+ ( member(X, Sous), memberchk(X, Exclus) ),
    \+ disjonction_parmi(Ms, Sous),
    member(C-J, Paires),
    ( porte_deja(Ms, C, H, D) -> Etat = bloque ; Etat = donne ),
    mots_du_dependant(Ss, Chaines, Sous, Is).

% A20 b) : le conjoint C, autre que le porteur H du dépendant D, a déjà un dépendant direct de même étiquette UD que D
% (« nmod:poss » n'est pas « nmod »)
porte_deja(Ms, C, H, D) :-
    C \== H,
    memberchk(mot(D, _, _, _, _, _, R, _, _), Ms),
    memberchk(mot(_, _, _, _, _, C, R, _, _), Ms).

% les dépendants d'un conjoint qui peuvent porter sur toute la coordination
dependant(Ms, H, D) :-
    member(mot(D, _, _, _, _, H, R, _, _), Ms),
    once(( relation_ud(R, amod) ; relation_ud(R, nmod) ; relation_ud(R, acl)
         ; ( relation_ud(R, obl) ; relation_ud(R, advcl) ),
           member(mot(_, _, _, _, _, D, Rc, _, _), Ms), relation_ud(Rc, case) )).

% les numéros (triés) du mot D et de tout ce qui en dépend
sous_arbre(Ms, D, Is) :- sous_arbre_(Ms, [D], [D], Is).
sous_arbre_(Ms, Front, Vus, Is) :-
    findall(I, ( member(mot(I, _, _, _, _, H, _, _, _), Ms), memberchk(H, Front), \+ memberchk(I, Vus) ), Nouveaux),
    (   Nouveaux == [] -> sort(Vus, Is) ; append(Vus, Nouveaux, Vus1), sous_arbre_(Ms, Nouveaux, Vus1, Is) ).

% hors de l'étendue : tous les mots du dépendant (la ponctuation ne compte pas) avant le premier conjoint, ou après le dernier
hors_de_l_etendue(Ms, Sous, Min, Max) :-
    findall(I, ( member(I, Sous), memberchk(mot(I, _, _, C, _, _, _, _, _), Ms), C \== 'PUNCT' ), Is),
    Is \== [], min_list(Is, A), max_list(Is, B), ( B < Min -> true ; A > Max ).

disjonction_parmi(Ms, Is) :-
    member(M, Ms), M = mot(I, _, _, _, _, _, D, _, _), memberchk(I, Is), relation_ud(D, cc),
    nature_du_coordinateur(Ms, M, disj, _), !.

% les mots que le dépendant apporte à un terme : sans ceux des segments dont tous les conjoints sont dans le dépendant (« with
% dog and cat » : « cat » est un terme à part, exigé comme tel)
mots_du_dependant(Ss, Chaines, Sous, Is) :-
    findall(M, ( member(S, Ss), segment_interne(S, Chaines, Sous), member(mot(M, _, _, _, _, _, _, _, _), S) ), Internes),
    subtract(Sous, Internes, Is).

segment_interne(S, Chaines, Sous) :-
    findall(M, ( member(chaine(Membres, _), Chaines), member(M, Membres), memberchk(mot(M, _, _, _, _, _, _, _, _), S) ), Ci),
    Ci \== [], subtract(Ci, Sous, []).

% segments_marques(+Segments, +Chaines, +Facultatifs, -Numeros) : les segments sous une marque de fréquence ou de facultatif :
% un conjoint ou tous les mots pleins de tête (ceux dont la tête est hors du segment, quelle qu'elle soit) sont dans la région,
% et aucun conjoint hors de la région n'y est
segments_marques(Ss, Chaines, Facultatifs, Marques) :-
    findall(M, ( member(chaine(Membres, _), Chaines), member(M, Membres) ), Conjoints),
    findall(I, ( nth1(I, Ss, S), segment_marque(S, Conjoints, Facultatifs) ), Marques).

segment_marque(S, Conjoints, Facultatifs) :-
    findall(I, member(mot(I, _, _, _, _, _, _, _, _), S), Is),
    findall(I, ( member(I, Is), memberchk(I, Conjoints) ), Ici),
    \+ ( member(I, Ici), \+ memberchk(I, Facultatifs) ),
    (   Ici \== [] -> true
    ;   findall(I, ( member(mot(I, F, _, _, _, H, _, _, _), S), \+ mot_ferme(F), alphabetique(F), \+ memberchk(H, Is) ),
                Tetes),
        Tetes \== [], subtract(Tetes, Facultatifs, [])
    ).

% chaines_hors_des_marques(+L, +Mots, +Segments, +Facultatifs, +Marques, +Chaines0, -Chaines) : les chaînes sans les mots des
% régions ; un coordinateur d'une région, ou rattaché à un mot d'un segment marqué, ne dit rien de la liste : celle-ci lit
% dans le texte le coordinateur qui précède un segment marqué, avec le dernier segment non marqué qui porte un de ses
% conjoints
chaines_hors_des_marques(L, Ws, Ss, Facultatifs, Marques, Toutes, Chaines) :-
    findall(M, ( member(I, Marques), nth1(I, Ss, S), member(mot(M, _, _, _, _, _, _, _, _), S) ), MotsMarques),
    maplist(sans_les_marques(Ws, Facultatifs, MotsMarques), Toutes, Reduites),
    coordinateurs_des_marques(L, Ws, Ss, Marques, AuxMarques),
    findall(P-K, ( member(I, Marques), nth1(I, Ss, S), delimiteurs_avant(Ws, S, Ds),
                   member(D, Ds), D = mot(Id, _, _, _, _, _, _, _, _), \+ memberchk(Id, Facultatifs),
                   memberchk(Id-K, AuxMarques), segment_porteur_avant(Ss, Marques, Reduites, I, P) ), Ajouts),
    maplist(avec_les_ajouts(Ss, Ajouts), Reduites, Chaines).

sans_les_marques(Ws, Facultatifs, MotsMarques, chaine(Membres0, _), chaine(Membres, Ks)) :-
    subtract(Membres0, Facultatifs, Membres),
    findall(M, ( member(M, Ws), M = mot(I, _, _, _, _, H, _, _, _),
                 \+ memberchk(I, Facultatifs), \+ memberchk(H, MotsMarques) ), Libres),
    coordinateurs(Libres, Ws, Membres0, Ks).

segment_porteur_avant(Ss, Marques, Chaines, I, P) :-
    findall(J, ( member(chaine(Membres, _), Chaines), member(M, Membres), segment_du_mot(Ss, M, J), J < I,
                 \+ memberchk(J, Marques) ), Js),
    max_list(Js, P).

avec_les_ajouts(Ss, Ajouts, chaine(Membres, Ks0), chaine(Membres, Ks)) :-
    findall(K, ( member(P-K, Ajouts), once(( member(M, Membres), segment_du_mot(Ss, M, P) )) ), Plus),
    append(Ks0, Plus, Ks).

% coordinateurs_des_marques(+L, +Mots, +Segments, +Marques, -Paires) : Id-c(Nature, Lemme) pour les coordinateurs écrits
% devant ou après un segment marqué ; le « ou » de « with or without », « or not » est le marqueur, pas un coordinateur
coordinateurs_des_marques(L, Ws, Ss, Marques, Paires) :-
    findall(Id-c(Nature, Lemme),
            ( member(I, Marques), ( J = I ; J is I + 1 ), nth1(J, Ss, S), delimiteurs_avant(Ws, S, Ds),
              member(mot(Id, F, _, C, Fs, H, D, P, E), Ds), \+ marqueur_d_option(L, Ws, Id),
              nature_du_coordinateur(Ws, mot(Id, F, F, C, Fs, H, D, P, E), Nature, Lemme) ), Paires0),
    sort(Paires0, Paires).

% les séparateurs de segments écrits juste devant le segment
delimiteurs_avant(Ws, [mot(I, _, _, _, _, _, _, _, _)|_], Ds) :- I0 is I - 1, delimiteurs_jusqu_a(Ws, I0, Ds).
delimiteurs_jusqu_a(Ws, I, Ds) :-
    (   memberchk(mot(I, F, L, C, Fs, H, D, P, E), Ws), downcase_atom(F, W), separateur_de_segments(W)
    ->  Ds = [mot(I, F, L, C, Fs, H, D, P, E)|Ds1], I0 is I - 1, delimiteurs_jusqu_a(Ws, I0, Ds1)
    ;   Ds = []
    ).

marqueur_d_option(L, Ws, I) :-
    memberchk(mot(I, F, _, _, _, _, _, _, _), Ws), downcase_atom(F, Fm),
    I1 is I + 1, memberchk(mot(I1, G, _, _, _, _, _, _, _), Ws), downcase_atom(G, Gm),
    (   necessaire_separee:avec_ou_sans(L, [_, Fm, Gm]) -> true ; necessaire_separee:ou_non(L, [Fm, Gm]) ).

% A13 : un « et » a un conjoint sous une marque : une chaîne conjonctive entre deux segments en a un dans la région ; un
% segment marqué est mis à part d'une coordination lue ; ou un « et » est écrit devant ou après un segment marqué
sous_frequence(Ss, Facultatifs, Toutes, _, _, _) :-
    member(Chaine, Toutes), chaine_entre_segments(Ss, Chaine), Chaine = chaine(Membres, _),
    member(M, Membres), memberchk(M, Facultatifs).
sous_frequence(_, _, _, [_|_], [_|_], _).
sous_frequence(_, _, _, _, _, [_|_]).

% un coordinateur conjonctif du texte, hors des régions facultatives et non écrit à côté d'un segment marqué (A13), qu'aucune
% chaîne à coordinateur conjonctif ne couvre : aucune n'a de conjoint avant lui et de conjoint après lui
et_non_analyse(Ws, SousMarque, Chaines) :-
    member(mot(I, F, _, _, _, _, _, _, _), Ws), downcase_atom(F, Fm), memberchk(Fm, [and, et, '&']),
    \+ memberchk(I, SousMarque),
    \+ suivi_de_barre_ou(Ws, I),
    \+ ( member(chaine(Membres, Ks), Chaines), memberchk(c(conj, _), Ks),
          once(( member(A, Membres), A < I )), once(( member(B, Membres), B > I )) ),
    !.

% « and / or », « et / ou » en trois jetons
suivi_de_barre_ou(Ws, I) :-
    I1 is I + 1, I2 is I + 2, memberchk(mot(I1, '/', _, _, _, _, _, _, _), Ws),
    memberchk(mot(I2, O, _, _, _, _, _, _, _), Ws), downcase_atom(O, Om), memberchk(Om, [or, ou]).

% une chaîne : chaine(Membres, Coordinateurs) ; Membres, les numéros (triés) des conjoints ; Coordinateurs, les
% c(Nature, Lemme) de ses « cc » (Nature : conj | disj). La tête d'une chaîne n'est ni une conjonction ni une ponctuation
% (« and/or » : « or » est analysé comme un conjoint de « and »)
chaines_conjonctives(Ws, Chaines) :-
    findall(H-I, ( member(mot(I, _, _, _, _, H, D, _, _), Ws), relation_ud(D, conj),
                   memberchk(mot(H, _, _, Ch, _, _, _, _, _), Ws), \+ memberchk(Ch, ['CCONJ', 'PUNCT', 'SYM']) ), Aretes),
    findall(N, ( member(H-I, Aretes), ( N = H ; N = I ) ), Ns0), sort(Ns0, Ns),
    composantes_conjointes(Ns, Aretes, Ensembles),
    findall(chaine(E, Ks), ( member(E, Ensembles), coordinateurs(Ws, Ws, E, Ks) ), Chaines).

relation_ud(D, R) :- atom(D), ( D == R -> true ; atom_concat(R, ':', P), atom_concat(P, _, D) ).

composantes_conjointes([], _, []).
composantes_conjointes([N|Ns], As, [C|Cs]) :-
    fermeture_conjointe(As, [N], C), subtract(Ns, C, Reste), composantes_conjointes(Reste, As, Cs).
fermeture_conjointe(As, C0, C) :-
    findall(Y, ( member(X, C0), ( member(X-Y, As) ; member(Y-X, As) ), \+ memberchk(Y, C0) ), Ys0), sort(Ys0, Ys),
    ( Ys == [] -> msort(C0, C) ; append(C0, Ys, C1), fermeture_conjointe(As, C1, C) ).

% les « cc » des membres parmi les mots Candidats (Ws : tous les mots, pour « and / or »)
coordinateurs(Candidats, Ws, Membres, Ks) :-
    findall(c(Nature, Lemme),
            ( member(M, Candidats), M = mot(_, _, _, _, _, H, D, _, _), relation_ud(D, cc), memberchk(H, Membres),
              nature_du_coordinateur(Ws, M, Nature, Lemme) ), Ks).

% « and/or », « et/ou » : une disjonction inclusive (R2)
nature_du_coordinateur(Ws, mot(I, F, L, _, _, _, _, _, _), Nature, Lemme) :-
    downcase_atom(F, Fm), downcase_atom(L, Lemme),
    (   memberchk(Fm, ['and/or', 'et/ou']) -> Nature = disj
    ;   memberchk(Lemme, [and, et, '&'])
    ->  ( suivi_de_barre_ou(Ws, I) -> Nature = disj ; Nature = conj )
    ;   memberchk(Lemme, [or, ou]) -> Nature = disj
    ).

% une chaîne ne change quelque chose que si elle a un coordinateur conjonctif et des conjoints dans deux segments au moins
chaine_entre_segments(Ss, chaine(Membres, Ks)) :-
    memberchk(c(conj, _), Ks),
    findall(I, ( member(M, Membres), segment_du_mot(Ss, M, I) ), Is0), sort(Is0, [_, _|_]).

segment_du_mot(Ss, M, I) :- nth1(I, Ss, S), memberchk(mot(M, _, _, _, _, _, _, _, _), S), !.

% R1 et R4 : un terme par segment qui porte un conjoint ; un autre segment va sous le terme dont il dépend (le premier
% conjoint rencontré en remontant ses têtes), sinon il est juxtaposé à la coordination. A12 : un segment marqué est
% juxtaposé, et la remontée s'arrête à ses mots
termes_des_chaines(Ms, Ss, Chaines, Marques, Termes, Hors) :-
    findall(M, ( member(chaine(Membres, _), Chaines), member(M, Membres) ), Conjoints0), sort(Conjoints0, Conjoints),
    findall(I, ( member(M, Conjoints), segment_du_mot(Ss, M, I) ), Is0), sort(Is0, Requis),
    findall(M, ( member(I, Marques), nth1(I, Ss, S), member(mot(M, _, _, _, _, _, _, _, _), S) ), Barrieres),
    findall(I-T, ( nth1(I, Ss, S), \+ memberchk(I, Requis), \+ memberchk(I, Marques),
                   terme_englobant(Ms, Ss, Conjoints, Barrieres, S, T) ), Sous),
    findall([J|Js], ( member(J, Requis), findall(I, member(I-J, Sous), Js) ), Termes),
    findall(I, ( nth1(I, Ss, _), \+ memberchk(I, Requis), \+ memberchk(I-_, Sous) ), Hors).

terme_englobant(Ms, Ss, Conjoints, Barrieres, S, J) :-
    findall(I, member(mot(I, _, _, _, _, _, _, _, _), S), Is),
    member(mot(_, _, _, C, _, H, _, _, _), S), C \== 'PUNCT', \+ memberchk(H, Is),
    conjoint_au_dessus(Ms, Conjoints, Barrieres, H, [], M), segment_du_mot(Ss, M, J), !.

conjoint_au_dessus(Ms, Conjoints, Barrieres, H, Vus, M) :-
    H \== 0, \+ memberchk(H, Vus), \+ memberchk(H, Barrieres),
    (   memberchk(H, Conjoints) -> M = H
    ;   memberchk(mot(H, _, _, _, _, H2, _, _, _), Ms), conjoint_au_dessus(Ms, Conjoints, Barrieres, H2, [H|Vus], M)
    ).

% R3 : les trois cas d'abstention
raison_d_abstention(_, _, _, chaine(_, Ks), portee_coordination_ambigue) :-
    memberchk(c(disj, _), Ks).
raison_d_abstention(_, Ms, _, chaine(Membres, _), coordination_sous_exception) :-
    sous_marqueur(Ms, Membres).
raison_d_abstention(L, _, Ws, chaine(Membres, Ks), coordination_figee) :-
    coordination_figee(L, Ws, Membres, Ks).
raison_d_abstention(L, _, Ws, _, coordination_portee_comitative) :-
    separateur_apres_un_comitatif(L, Ws).

% A21 : les lemmes comitatifs, une classe grammaticale fermée (deux prépositions, aucun mot plein)
comitatifs([with, avec]).

% separateur_apres_un_comitatif(+L, +Definis) : A22 (D1), le mécanisme d'A16 : après un comitatif, une virgule ou un
% point-virgule qu'aucun coordinateur ne suit ouvre un autre segment (un mot qui n'est pas une ponctuation le suit). Lu dans
% le texte, donc indépendant de tout rattachement
separateur_apres_un_comitatif(L, Ws) :-
    comitatif_en(L, Ws, C),
    member(mot(I, F, _, _, _, _, _, _, _), Ws), I > C, memberchk(F, [',', ';']), \+ coordinateur_en(Ws, I),
    member(mot(J, _, _, Categorie, _, _, _, _, _), Ws), J > I, Categorie \== 'PUNCT',
    !.

% un des mots lus est un comitatif, quel que soit son rattachement ; le marqueur d'option « with or without » n'en est pas un
comitatif_en(L, Ws, I) :-
    comitatifs(Comitatifs),
    member(mot(I, _, Lemme0, _, _, _, _, _, _), Ws), downcase_atom(Lemme0, Lemme), memberchk(Lemme, Comitatifs),
    \+ marqueur_d_option(L, Ws, I).

% (b) R3 : les marqueurs d'exception et de comparaison, une classe grammaticale fermée (spécification de la coordination
% des classes, § 2, R3 b, et amendement A5) ; aucun mot plein. Une locution est écrite avec des espaces
marqueurs_d_exception([than, except, but, que, sauf, 'excepté', hormis, 'à part']).

% la coordination dépend d'un marqueur (le pronom « que » n'en est pas un) : il porte sur l'un des conjoints, ou il précède
% la coordination et porte sur un mot qui la domine. Une locution porte par son dernier mot, qui peut lui-même la dominer
sous_marqueur(Ms, Membres) :-
    marqueurs_d_exception(Marqueurs), Membres = [Premier|_],
    member(Marqueur, Marqueurs), atomic_list_concat(Formes, ' ', Marqueur),
    occurrence_du_marqueur(Ms, Formes, mot(I, _, _, C, _, H, D, _, _)), C \== 'PRON',
    porte_sur(Ms, D, H, Cible),
    (   memberchk(Cible, Membres) -> true
    ;   I < Premier, ( A = Cible ; Formes = [_, _|_], A = I ), member(M, Membres), domine(Ms, A, M, [])
    ), !.

% les mots consécutifs de Ms qui ont ces formes ; Dernier, le dernier d'entre eux
occurrence_du_marqueur(Ms, Formes, Dernier) :-
    append(_, Suite, Ms), prefixe_de_formes(Formes, Suite, Dernier).
prefixe_de_formes([F|Fs], [M|Ms], Dernier) :-
    M = mot(_, F0, _, _, _, _, _, _, _), downcase_atom(F0, F1), elision_retiree(F1, F),
    ( Fs == [] -> Dernier = M ; prefixe_de_formes(Fs, Ms, Dernier) ).
% « autre que » : le second mot d'une locution figée porte par sa tête
porte_sur(Ms, D, H, Cible) :-
    (   relation_ud(D, fixed), memberchk(mot(H, _, _, _, _, H2, D2, _, _), Ms) -> porte_sur(Ms, D2, H2, Cible) ; Cible = H ).
domine(Ms, A, M, Vus) :-
    M \== 0, \+ memberchk(M, Vus), memberchk(mot(M, _, _, _, _, H, _, _, _), Ms), H \== 0,
    ( H == A -> true ; domine(Ms, A, H, [M|Vus]) ).

% (c) R3 : « X and Y » est une entrée composée de la ressource lexicale (WordNet en anglais, WOLF en français), pour deux
% conjoints consécutifs de la chaîne, formes ou lemmes
coordination_figee(L, Ws, Membres, Ks) :-
    append(_, [A, B|_], Membres),
    memberchk(mot(A, FA, LA, _, _, _, _, _, _), Ws), memberchk(mot(B, FB, LB, _, _, _, _, _, _), Ws),
    member(c(conj, K), Ks), conjonction_lexicale(L, K, Et),
    forme_ou_lemme(FA, LA, X), forme_ou_lemme(FB, LB, Y),
    atomic_list_concat([X, Et, Y], ' ', P),
    entree_lexicale(L, P), !.
conjonction_lexicale(en, K, Et) :- ( K == '&' -> member(Et, ['&', and]) ; Et = K ).
conjonction_lexicale(fr, K, Et) :- ( K == '&' -> member(Et, ['&', et]) ; Et = K ).
forme_ou_lemme(F, Lm, X) :- ( X = F ; downcase_atom(F, X) ; X = Lm ; downcase_atom(Lm, X) ).
entree_lexicale(en, P) :- wordnet:s(_, _, P, _, _, _), !.
entree_lexicale(fr, P) :- ressources:wolf(_, P), !.

% dans un libellé de genre, les mots de la représentation sont des prédicats sur l'œuvre
genres(genre, A0, A) :- !, maplist(genre_unite_tracee, A0, A).
genres(_, A, A).
genre_unite_tracee(U0-O, U-O) :- genre_unite(U0, U).
genre_unite(mot(W), genre(W)) :- ( libelles_iconclass:genre(W) ; libelles_iconclass:genre_mode(W) ), !.
genre_unite(U, U).

% les parties de gabarit et de « ~ » : chacune exige l'un de ses segments (« martyrdom, suffering, misfortune,
% death » : l'un des quatre), chaque segment avec tous ses mots (« miraculous activities » : miraculous et activity)
% (un aspect qui redit la catégorie du gabarit de la personne, « ~ male saint » pour 11H(PETER)5, est impliqué par la
% personne elle-même : ses mots ne sont pas une condition nouvelle)
exigences_d_aspects(N, L, Gs) :-
    mots_du_gabarit_de_personne(N, L, Mg),
    findall(un_de(As), ( segments_d_aspect(N, L, R, Ss),
                         findall(A, ( member(S, Ss), unites_tracees(L, R, S, A0), exclude(impliquee_tracee(Mg), A0, A1),
                                      maplist(genre_unite_tracee, A1, A), A \== [] ), As),      % « portrayed » : sur l'œuvre
                         As \== [] ), Gs).
segments_d_aspect(N, L, R, Ss) :-
    libelles_lus:partie(N, L, R, gabarit, Net, _, Ph), R > 1, \+ lettres_doublees(Net),
    mots(Ph, Ws), segments_complets(L, Ws, Ss).
impliquee_tracee(Mg, U-_) :- impliquee(Mg, U).

% occurrences_impliquees(+N, +L, -Occs) : les occurrences des unités d'aspect que la personne implique (impliquee/2) : écartées de la
% définition, elles sont dispensées par le bilan de FDEF
occurrences_impliquees(N, L, Occs) :-
    b_setval(definitions_langue, L),
    mots_du_gabarit_de_personne(N, L, Mg),
    findall(O, ( segments_d_aspect(N, L, R, Ss), member(S, Ss), unites_tracees(L, R, S, A0), member(U-Os, A0), impliquee(Mg, U),
                 member(O, Os) ), Occs0),
    sort(Occs0, Occs).

impliquee(Mg, mot(W)) :- memberchk(W, Mg), !.
impliquee(Mg, mot(W)) :- atomic_list_concat(Ps, ' ', W), Ps = [_, _|_], forall(member(P, Ps), ( memberchk(P, Mg) ; mot_ferme(P) )).

% les mots du libellé du gabarit de la personne dont la notation relève (11H(...) « male saints (with NAME) » :
% male, saint)
mots_du_gabarit_de_personne(N, L, Mg) :-
    (   libelles_iconclass:gabarit_ou_soi(N, G), libelles_iconclass:gabarit_de_personnes(N),
        libelles_lus:partie(G, L, 1, _, _, _, Ph)
    ->  mots(Ph, Ws), findall(W, ( member(M, Ws), M = mot(_, F, _, _, _, _, _, _, _), \+ mot_ferme(F), alphabetique(F),
                                    lemme(M, W) ), Mg)
    ;   Mg = []
    ).

% les unités d'un segment : ses noms propres (une suite de mots à majuscule, un nom), ses composés (WordNet en
% anglais, mots clés d'Iconclass en français), ses mots pleins ; ni mots des classes fermées, ni ponctuation
unites_tracees(L, R, S, Us) :-
    noms_traces(R, S, Ks), findall(nom([K])-Os, member(K-Os, Ks), Un),
    findall(I, ( member(M, S), propre(M), M = mot(I, _, _, _, _, _, _, _, _) ), Ip),
    unites_mots(L, R, S, S, Ip, Um),
    append(Un, Um, Us0), fusionner_unites(Us0, Us).

% les noms d'une suite de mots (noms/2), chacun avec les occurrences de ses suites et le titre qui les précède (« saint Luc » : D3,
% le titre d'un nom porté est porté avec l'appellation)
noms_traces(R, S, KOs) :-
    findall(K-Os, ( suite_propre(S, Suite), noms_de(Suite, K), occurrences_du_nom(R, S, Suite, Os) ), Paires0),
    keysort(Paires0, Paires), group_pairs_by_key(Paires, Groupes),
    findall(K-Os, ( member(K-Oss, Groupes), append(Oss, Os0), sort(Os0, Os) ), KOs).
occurrences_du_nom(R, S, Suite, Os) :-
    findall(I, member(mot(I, _, _, _, _, _, _, _, _), Suite), Is0),
    Suite = [mot(I0, _, _, _, _, _, _, _, _)|_],
    titres_avant(S, I0, Ts), append(Ts, Is0, Is), occurrences(R, Is, Os).
titres_avant(S, I0, Ts) :-
    I1 is I0 - 1,
    (   memberchk(mot(I1, F, _, _, _, _, _, _, _), S)
    ->  (   F == '.' -> titres_avant(S, I1, Ts)
        ;   titre(F) -> Ts = [I1]
        ;   Ts = []
        )
    ;   Ts = []
    ).
occurrences(R, Is, Os) :- findall(o(R, 1, I), member(I, Is), Os0), sort(Os0, Os).

% les unités sans doublon, dans l'ordre de leur première venue ; les origines d'une même unité sont réunies
fusionner_unites([], []).
fusionner_unites([U-O0|T], [U-O|R]) :-
    partition(meme_unite(U), T, Memes, Autres),
    pairs_values(Memes, Os), append([O0|Os], O1), sort(O1, O),
    fusionner_unites(Autres, R).
meme_unite(U, V-_) :- U == V.

% le métalangage d'Iconclass (« specific aspects », « etc. », « other ») ne décrit pas l'image : il n'est pas exigé
metalangage(F) :- downcase_atom(F, W), memberchk(W, [aspect, aspects, specific, etc, other, others, autre, autres, aspects]).

unites_mots(_, _, _, [], _, []).
unites_mots(L, R, S, [M|Ms], Couverts, Us) :-
    M = mot(I, F, _, _, _, _, _, _, _),
    (   ( memberchk(I, Couverts) ; mot_ferme(F) ; \+ alphabetique(F) ; titre(F) ; metalangage(F) )
    ->  unites_mots(L, R, S, Ms, Couverts, Us)
    ;   compose_couvrant(L, S, M, W, Cv)
    ->  append(Couverts, Cv, C1), portee_du_compose(L, S, M, W, Cv, Suite), occurrences(R, [I|Suite], Os),
        Us = [mot(W)-Os|Us1], unites_mots(L, R, S, Ms, C1, Us1)
    ;   lemme(M, W), occurrences(R, [I], Os), Us = [mot(W)-Os|Us1], unites_mots(L, R, S, Ms, Couverts, Us1)
    ).

% les mots (après le premier) que le composé W épelle : ceux que compose_couvrant/5 dit couverts en anglais ; en français, la suite qui
% donne W (compose/4) : le nombre de mots passés par la construction (Cv) est calculé sur les mots de W, qui peut en compter d'autres
% qu'elle (élision) : l'origine ne dit que ce que le composé contient
portee_du_compose(en, _, _, _, Cv, Cv).
portee_du_compose(fr, S, M, W, _, Is) :-
    once(( append(_, [M|Ap], S),
           between(1, 3, K), length(Suite, K), append(Suite, _, Ap),
           findall(F, member(mot(_, F, _, _, _, _, _, _, _), [M|Suite]), Fs),
           joindre(Fs, W0), downcase_atom(W0, W1), re_replace("’"/g, "'", W1, W2), atom_string(W, W2),
           findall(J, member(mot(J, _, _, _, _, _, _, _, _), Suite), Is) )).

% un composé dont M est le premier mot, et les mots qu'il couvre
compose_couvrant(en, S, M, W, Cv) :-
    append(_, [M, T|Ap], S), compose(en, [M, T|Ap], T, W), \+ sub_atom(W, _, _, _, ' of '), !,
    T = mot(J, _, _, _, _, _, _, _, _), Cv = [J].
compose_couvrant(en, S, M, W, Cv) :-
    append(_, [M|Ap], S), compose(en, [M|Ap], M, W), sub_atom(W, _, _, _, ' of '), !,
    Ap = [mot(J1, _, _, _, _, _, _, _, _), mot(J2, _, _, _, _, _, _, _, _)|_], Cv = [J1, J2].
compose_couvrant(fr, S, M, W, Cv) :-
    append(_, [M|Ap], S), compose(fr, [M|Ap], M, W), !,
    atomic_list_concat(Parts, ' ', W), length(Parts, K0),
    findall(J, ( between(1, 3, X), nth1(X, Ap, mot(J, _, _, _, _, _, _, _, _)) ), Js0),
    ( atom_length(W, _), sub_atom(W, _, _, _, '\'') -> K = K0 ; K is K0 - 1 ),
    length(Cv, K), append(Cv, _, Js0).

% --- Les mots d'une partie analysée ---------------------------------------------------------------------------------

mots([phrase(Ms)|_], Ms).                           % un libellé est une phrase (une partie propre)

% le lemme d'un mot ; en anglais, un nom passe par la morphologie de WordNet (« beasts » → beast)
% en français, sans lexique, le lemme d'UDPipe n'est gardé que s'il est attesté comme forme dans les libellés français
% (« bandeau » → « bandeare » ne l'est pas : on garde la forme), comme pour les profils (sujets.pl)
% (la langue est celle de la définition en cours : WordNet et sa morphologie ne jugent que l'anglais ; en français,
% « mars » n'est pas le pluriel de « mar »)
lemme(M, L) :- ( nb_current(definitions_langue, La) -> true ; La = en ), lemme(La, M, L).

lemme(en, mot(_, F, L0, C, _, _, _, _, _), L) :- !,
    ( C == 'PROPN' -> L1 = F ; L1 = L0 ), downcase_atom(L1, L2),
    downcase_atom(F, Fm),
    (   C == 'NOUN', lemmes_nom(Fm, [L3|_]), \+ wordnet:s(_, _, L2, n, _, _) -> L = L3
    ;   C == 'NOUN', sub_atom(L2, B, 1, A, '-'), A > 0, \+ sub_atom(L2, _, _, A, '-'),    % « dice-games » → dice-game
        sub_atom(L2, 0, B, _, Av), B1 is B + 1, sub_atom(L2, B1, A, 0, Ap),
        lemmes_nom(Ap, [Ap1|_]), Ap1 \== Ap
    ->  atomic_list_concat([Av, Ap1], '-', L)
    ;   L = L2
    ).
lemme(_, mot(_, F, L0, C, _, _, _, _, _), L) :-
    ( C == 'PROPN' -> L1 = F ; L1 = L0 ), downcase_atom(L1, L2),
    downcase_atom(F, Fm),
    (   C == 'NOUN', L2 \== Fm, \+ forme_fr(L2) -> L = Fm
    ;   L = L2
    ).

:- table forme_fr/1.
forme_fr(W) :- formes_fr(Fs), memberchk(W, Fs).
:- table formes_fr/1.
formes_fr(Fs) :-
    findall(W, ( libelles_lus:partie(_, fr, _, _, _, _, Ph), member(phrase(Ms), Ph),
                 member(mot(_, F, _, _, _, _, _, _, _), Ms), downcase_atom(F, W) ), Ws),
    sort(Ws, Fs).

nominal(mot(_, _, _, C, _, _, _, _, _)) :- memberchk(C, ['NOUN', 'PROPN']).
propre(mot(_, F, _, _, _, _, _, _, _)) :- sub_atom(F, 0, 1, _, C), char_type(C, upper(_)).

% les segments d'une liste de mots, coupés par « , », « ; », « and », « or », « et », « ou » (hors parenthèses, déjà
% retirées)
segments(Ms, Ss) :- segments_(Ms, [], Ss0), exclude(==([]), Ss0, Ss).
segments_([], Acc, [S]) :- reverse(Acc, S).
segments_([M|Ms], Acc, [S|Ss]) :-
    M = mot(_, F, _, _, _, _, _, _, _), downcase_atom(F, W), separateur_de_segments(W), !,
    reverse(Acc, S), segments_(Ms, [], Ss).
segments_([M|Ms], Acc, Ss) :- segments_(Ms, [M|Acc], Ss).

separateur_de_segments(W) :- memberchk(W, [',', ';', and, or, et, ou, '&']).

% Les segments d'une énumération, lus de la façon la plus exigeante quand la coordination est ambiguë (sûr d'abord) :
%   - un segment « e.g. … » (un exemple) n'est pas une alternative ;
%   - un segment sans nom (« two », « miraculous ») n'est pas une alternative : il se joint au segment suivant (au
%     précédent s'il est le dernier) ;
%   - un segment elliptique reprend le contexte partagé (distribuer/3).
segments_complets(L, Ws, Ss) :-
    segments_de_base(Ws, Ss2),
    distribuer(L, Ss2, Ss).
% les segments avant la reprise du contexte partagé : un à un ceux de segments_complets/3, sans mot emprunté
segments_de_base(Ws, Ss) :-
    segments(Ws, Ss0),
    exclude(segment_exemple, Ss0, Ss1),
    joindre_sans_nom(Ss1, Ss).

segment_exemple([mot(_, E, _, _, _, _, _, _, _), mot(_, '.', _, _, _, _, _, _, _), mot(_, G, _, _, _, _, _, _, _)|_]) :-
    downcase_atom(E, e), downcase_atom(G, g), !.
segment_exemple([mot(_, F, _, _, _, _, _, _, _)|_]) :- downcase_atom(F, W), memberchk(W, ['e.g.', eg, exemple, example, ex]), !.
segment_exemple([mot(_, P, _, _, _, _, _, _, _), mot(_, '.', _, _, _, _, _, _, _), mot(_, E, _, _, _, _, _, _, _)|_]) :-
    downcase_atom(P, p), downcase_atom(E, ex), !.

avec_nom(S) :- member(M, S), M = mot(_, F, _, _, _, _, _, _, _), \+ mot_ferme(F), alphabetique(F), nom_ou_connu(M), !.

joindre_sans_nom([], []).
joindre_sans_nom([S], [S]) :- !.
joindre_sans_nom([S1, S2|Ss], R) :-
    (   \+ avec_nom(S1) -> append(S1, S2, S12), joindre_sans_nom([S12|Ss], R)
    ;   Ss == [], \+ avec_nom(S2) -> append(S1, S2, S12), R = [S12]
    ;   R = [S1|R1], joindre_sans_nom([S2|Ss], R1)
    ).

adjectifs(S, As) :- include([M]>>( M = mot(_, _, _, 'ADJ', _, _, _, _, _) ), S, As).

% La coordination elliptique : un segment réduit à un groupe nominal sans verbe ni nom propre reprend le contexte
% partagé ; en anglais, ce qui précède la tête du premier segment (« hell represented as a cave or grotto » : hell
% represented as a grotto ; « miraculous activities and events » : miraculous events) ; en français aussi, puis ce qui
% suit la tête du dernier (« activités et événements miraculeux » : activités miraculeuses).
distribuer(_, [], []) :- !.
distribuer(_, [S], [S]) :- !.
distribuer(en, [S1|Ss], [S1|Ss1]) :- !,
    ( append(Contexte, [T|Reste], S1), nom_ou_connu(T), \+ ( member(T2, Reste), nom_ou_connu(T2) ) -> true ; Contexte = [] ),
    maplist(reprendre_avant(Contexte), Ss, Ss1).
distribuer(_, [S1|Ss0], Ss1) :-                          % en français : le contexte avant la tête (le premier nom :
    ( append(Cav, [T0|_], S1), nom_ou_connu(T0) -> true ; Cav = [] ),           % « contrôle des naissances » n'a
    maplist(reprendre_avant(Cav), Ss0, Ss00), Ss = [S1|Ss00],                   % pas de contexte avant), puis après
    last(Ss, Sd), ( append(Avant, [T|Contexte], Sd), nom_ou_connu(T), \+ ( member(T2, Avant), nom_ou_connu(T2) ) -> true ; Contexte = [] ),
    append(Av, [Sd], Ss), maplist(reprendre_apres(Contexte), Av, Av1), append(Av1, [Sd], Ss1).

reprendre_avant(C, S, S1) :- ( elliptique(S), un_seul_mot_plein(S), C \== [] -> append(C, S, S1) ; S1 = S ).
reprendre_apres(C, S, S1) :- ( elliptique(S), un_seul_mot_plein(S), C \== [] -> append(S, C, S1) ; S1 = S ).
% un segment qui a déjà son propre modifieur (« trade token » après « trade mark ») n'est pas elliptique : il ne
% reprend pas le contexte du premier (la reconstruction d'une ellipse ne vaut que pour un segment réduit à sa tête ;
% contre-expertise de la PR #16, docs/mesures/C3_CONTRE_EXPERTISE.md)
un_seul_mot_plein(S) :- include([M]>>( arg(4, M, C), \+ memberchk(C, ['DET', 'ADP', 'PUNCT', 'CCONJ']) ), S, [_]).

% un segment elliptique : sans verbe, sans nom propre, sans préposition (un ou quelques mots autour d'un nom)
elliptique(S0) :-                       % (une préposition ou un article en tête : « de fruits »)
    ( S0 = [mot(_, _, _, C0, _, _, _, _, _)|S1], memberchk(C0, ['ADP', 'DET']) -> S = S1 ; S = S0 ),
    \+ ( member(M, S), M = mot(_, _, _, C, _, _, _, _, _), memberchk(C, ['VERB', 'PROPN', 'ADP', 'AUX']) ).


% après le dernier « : », le terme défini (« beasts of prey, predatory animals: lion ») ; sinon tout
defini(Ms, D) :- ( append(_, [mot(_, ':', _, _, _, _, _, _, _)|D0], Ms), \+ memberchk(mot(_, ':', _, _, _, _, _, _, _), D0) -> D = D0 ; D = Ms ).
avant_deux_points(Ms, A) :- ( append(A, [mot(_, ':', _, _, _, _, _, _, _)|_], Ms) -> true ; A = Ms ).

% la tête d'un segment : en anglais, le dernier nom avant la première préposition (« beasts of prey » : beasts ;
% « predatory animals » : animals) ; en français, le premier nom (« arbre fruitier », « femme avec un enfant »)
tete_segment(en, S, T, Avant, Apres) :-
    ( append(Av0, [P|Ap], S), P = mot(_, _, _, 'ADP', _, _, _, _, _), Av0 \== [] -> true ; Av0 = S, Ap = [], P = none ),
    include(nom_ou_connu, Av0, Ns), last(Ns, T), append(Avant, [T|_], Av0),
    ( P == none -> Apres = [] ; Apres = [P|Ap] ).
tete_segment(fr, S, T, Avant, Apres) :-
    append(Avant, [T|Apres], S), nom_ou_connu(T), !.

% un nom, ou un mot que l'étiqueteur a mal rangé sur un libellé d'un seul mot et que WordNet connaît comme nom
% (« hill » rangé en verbe) ; jamais un mot d'une classe fermée (« le », « un », « de » pris pour un nom) ni un mot
% sans lettre
nom_ou_connu(M) :- M = mot(_, F, _, _, _, _, _, _, _), ( mot_ferme(F) ; \+ alphabetique(F) ), !, fail.
nom_ou_connu(M) :- nominal(M), !.
nom_ou_connu(mot(_, F, _, C, _, _, _, _, _)) :-
    memberchk(C, ['VERB', 'ADJ', 'ADP', 'X', 'ADV', 'INTJ', 'NUM', 'SYM', 'DET', 'PRON']), downcase_atom(F, W),
    ( lemmes_nom(W, [_|_]) -> true ; wordnet:s(_, _, W, n, _, _) ).

modificateurs(Avant, Apres, Ps) :-
    findall(W, ( member(M, Avant), M = mot(_, _, _, 'ADJ', _, _, _, _, _), lemme(M, W) ), P1),
    findall(W, ( member(M, Apres), M = mot(_, _, _, 'ADJ', _, _, _, _, _), \+ apres_preposition(Apres, M), lemme(M, W) ), P2),
    append(P1, P2, Ps).
apres_preposition(Apres, M) :- append(A, [M|_], Apres), member(mot(_, _, _, 'ADP', _, _, _, _, _), A).

% les compléments prépositionnels d'une tête : « with a child » → complement(R, with, R2), tete(R2, [child])
complements(R, Apres, Cs) :-
    findall(C, complement_(R, Apres, C), Cs0), append(Cs0, Cs).
complement_(R, Apres, [complement(R, Rel, R2), tete(R2, [W])]) :-
    append(_, [P|Reste], Apres), P = mot(I, _, _, 'ADP', _, _, _, _, _), lemme(P, Rel),
    \+ memberchk(Rel, [of, de, du, des, 'd\'']),                 % « of » fait partie du nom (« beasts of prey »)
    append(_, [T|_], Reste), nominal(T), \+ propre(T), lemme(T, W), !,
    atomic_list_concat([c, I], '_', R2).

% les noms propres d'une liste de mots : les suites de mots à majuscule (avec « of », « the », « de » entre deux)
noms(Ms, Ks) :-
    findall(K, ( suite_propre(Ms, S), noms_de(S, K) ), Ks0), sort(Ks0, Ks).
suite_propre(Ms, S) :-
    append(Avant, [M|Reste], Ms), propre(M), \+ dans_une_suite(Avant),
    suite(Reste, S1), S = [M|S1].
% le mot précédent est à majuscule, ou c'est un lien (« of », « de ») précédé d'un mot à majuscule : on est dans un nom
dans_une_suite(Avant) :- last(Avant, P), propre(P), !.
dans_une_suite(Avant) :-
    append(_, [P, Li], Avant), propre(P), Li = mot(_, F, _, _, _, _, _, _, _), downcase_atom(F, W),
    memberchk(W, [of, the, de, du, 'd\'', 'd’']).
suite([M|Ms], [M|S]) :- propre(M), !, suite(Ms, S).
suite([L, M|Ms], [L, M|S]) :-
    L = mot(_, F, _, _, _, _, _, _, _), downcase_atom(F, W), memberchk(W, [of, the, de, du, 'd\'', 'd’']), propre(M), !, suite(Ms, S).
suite(_, []).
noms_de(S, K) :-
    findall(F, member(mot(_, F, _, _, _, _, _, _, _), S), Fs0),
    exclude(titre, Fs0, Fs), Fs \== [],
    joindre(Fs, Nom0), raisonnement:normaliser_nom(Nom0, K0),           % « Pierre d'Alcantara »
    atom_codes(K0, Cs0), exclude([C]>>memberchk(C, `;:,.`), Cs0, Cs), atom_codes(K1, Cs), normalize_space(atom(K), K1),
    K \== ''.
% Le lemme d'une tête, ou d'un composé dont elle est la tête : en anglais, un composé que WordNet connaît (« still
% life », « book of hours ») ; en français, un composé qui est un mot clé français d'Iconclass (« nature morte », « lit
% de mort », « maison d'arrêt ») : Iconclass lui-même fournit le lexique des composés
lemme_de_tete(L, S, T, W) :- compose(L, S, T, W), !.
lemme_de_tete(_, _, T, W) :- lemme(T, W).

compose(en, S, T, W) :-
    append(Av, [T|Ap], S),
    (   last(Av, M), M = mot(_, F, _, _, _, _, _, _, _), downcase_atom(F, Fm), lemme(T, Lt),
        atomic_list_concat([Fm, Lt], ' ', W), wordnet:s(_, _, W, n, _, _)
    ;   Ap = [mot(_, Of, _, _, _, _, _, _, _), X|_], downcase_atom(Of, of), nominal(X), lemme(T, Lt),
        X = mot(_, Fx, _, _, _, _, _, _, _), downcase_atom(Fx, Xm),
        atomic_list_concat([Lt, of, Xm], ' ', W), wordnet:s(_, _, W, n, _, _)
    ), !.
compose(fr, S, T, W) :-
    append(_, [T|Ap], S), T = mot(_, Ft, _, _, _, _, _, _, _),
    between(1, 3, K), length(Suite, K), append(Suite, _, Ap),
    findall(F, member(mot(_, F, _, _, _, _, _, _, _), [T|Suite]), Fs),
    joindre(Fs, W0), downcase_atom(W0, W1), re_replace("’"/g, "'", W1, W2), atom_string(W, W2),
    mot_cle_fr(W), Ft \== '', !.

% joindre des mots sans espace après une élision (« d' » + « arrêt » → « d'arrêt »)
joindre([F], F) :- !.
joindre([F|Fs], W) :- joindre(Fs, W1), ( ( sub_atom(F, _, 1, 0, '\'') ; sub_atom(F, _, 1, 0, '’') ) -> atom_concat(F, W1, W) ; atomic_list_concat([F, W1], ' ', W) ).

:- table mot_cle_fr/1.
mot_cle_fr(W) :- mots_cles_fr(Ws), memberchk(W, Ws).
:- table mots_cles_fr/1.
mots_cles_fr(Ws) :-
    findall(W, ( iconclass:mot_cle(_, fr, K), downcase_atom(K, W0), sub_atom(W0, _, _, _, ' '),
                 re_replace("’"/g, "'", W0, W1), atom_string(W, W1) ), Ws0),
    sort(Ws0, Ws).

% --- Les conditions, par type ---------------------------------------------------------------------------------------

conditions(rubrique, _, _, _, _, _, []).
conditions(classe, _, L, _, Ph, Ms, Cs) :-
    mots(Ph, Ws0), defini(Ws0, Ws), segments(Ws, Ss),
    findall(seg(Tete, Ps, Co), ( member(S, Ss), tete_segment(L, S, T, Av, Ap), lemme_de_tete(L, S, T, Tete),
                                 modificateurs(Av, Ap, Ps), complements(r, Ap, Co) ), Segs),
    Segs \== [],
    findall(Te, member(seg(Te, _, _), Segs), Tetes0), sort(Tetes0, Tetes),
    (   Segs = [seg(_, Ps1, Co1)] -> findall(propriete(r, P), member(P, Ps1), Pc), append([[tete(r, Tetes)], Pc, Co1], Cs0)
    ;   Cs0 = [tete(r, Tetes)]                       % une union : les modificateurs propres à chaque tête ne sont pas
    ),                                               % exigés de l'union (précision : on garde la seule tête commune)
    nom_et_type(Ms, Ph, Cs0, Cs).
% les noms d'un individu : ceux du premier segment de sa partie propre (« the apostle Peter », pas « first bishop of
% Rome »), le nom de la notation, ses variantes (parenthèses, autre langue) ; un gabarit a un nom à remplir
% Les noms : celui de la notation (11H(PETER)), les variantes entre parenthèses, et les mots clés d'Iconclass de la
% forme « Nom (rôle) » dans les deux langues (« Pierre (St) », « Jean Baptiste (St) ») ; à défaut de nom de notation
% (un récit : « (story of) Hercules »), les noms du premier segment. Les mots à majuscule qui ne sont pas le nom
% (« Dominican », « bishop of Rome ») n'en sont pas.
% D2 : une clé n'est un nom de la personne que si elle l'identifie. Ni le complément d'un nom de relation du premier segment
% (« the father of Mary » : MARY n'est pas un nom de JOACHIM ; sans_complements_de_relation/4, R-C), ni le nom d'une
% autre personne citée par les mots clés (les membres de FOURTEEN HOLY HELPERS ; mots_cles_de_la_personne/3, R-K). Les deux
% règles ne font que retirer des clés d'une liste : jamais le nom de la notation, jamais une clé de plus.
% R-P (docs/CAMPAGNE_B_RP.md) : quand le nom de la notation est relationnel (FILIPPO'S SON, DION'S WIFE), le possesseur ne
% nomme pas la personne ; sa clé est retirée de la liste réunie (sans_possesseur/4).
conditions(individu, N, L, _, Ph, Ms, Cs) :-
    mots(Ph, Ws), avant_deux_points(Ws, Ws0), premier_segment(Ws0, Ws1),
    nom_de_la_notation(N, Kn),
    noms(Ws1, Ks00), noms_de_la_personne(Kn, Ks00, Ks01), sans_complements_de_relation(N, L, Kn, Ws1, [], Ks01, Ks0),
    findall(K, ( member(variante(V), Ms), variante_propre(L, V), raisonnement:normaliser_nom(V, K) ), Vs),
    mots_cles_de_la_personne(N, Kn, Kc),
    append([Kn, Ks0, Vs, Kc], Ks1), sort(Ks1, Ks),
    findall(compatible(r, W), ( member(M, Ws0), M = mot(_, _, _, 'NOUN', _, _, _, _, _), \+ propre(M), lemme(M, W) ), Cp),
    autre_langue(N, L, Ka),
    append(Ks, Ka, Ks2), sort(Ks2, Ks3),
    sans_possesseur(N, Kn, Ks3, Ks4),                                  % R-P
    formes_de_la_personne(N, L, Kn, Fs),                               % R-P3 : les formes relationnelles de la langue L
    append(Ks4, Fs, Ks5), sort(Ks5, Ks6),
    (   Ks6 \== [] -> Cs = [nom(r, Ks6)|Cp]
    ;   sub_atom(N, _, _, _, '(...)') -> Cs = [nom(r, a_remplir)|Cp]
    ).

conditions(recit, N, L, Net, Ph, Ms, Cs) :- conditions(individu, N, L, Net, Ph, Ms, Cs).
conditions(attribut, _, L, _, Ph, _, [porteur(r, p)|Cs]) :-
    mots(Ph, Ws), defini(Ws, D),
    porteur_d_attribut(Ws, PorteurTrace, T), pairs_keys(PorteurTrace, Porteur),
    segments(D, Ss),
    findall(Te, ( member(S, Ss), tete_segment(L, S, T, _, _), lemme_de_tete(L, S, T, Te) ), Tetes0), sort(Tetes0, Tetes),
    Tetes \== [],
    append([tete(r, Tetes)], Porteur, Cs).
conditions(genre, _, L, _, Ph, _, [genre(Tetes)]) :-
    mots(Ph, Ws), segments(Ws, Ss),
    findall(Te, ( member(S, Ss), ( tete_segment(L, S, T, _, _) -> true ; member(T, S), T = mot(_, _, _, 'VERB', _, _, _, _, _) ),
                  lemme(T, Te) ), Tetes0), sort(Tetes0, Tetes).
conditions(concept, _, L, Net, Ph, _, [concept(Tetes)|Ns]) :-
    mots(Ph, Ws),
    tetes_de_concept(L, Ws, Paires), pairs_keys(Paires, Tetes0), sort(Tetes0, Tetes),
    titres_cites(Net, Ph, Titres), findall(nom(r, [K]), member(K-_, Titres), Ns).
conditions(scene, _, L, Net, Ph, _, [assertions(Fs)]) :-
    interpretation:interpreter(Net, L, description, Ph, Fs0),
    include(utile, Fs0, Fs).

% le porteur d'un attribut, avec ses occurrences : [nom(p, [K])-Os], [tete(p, [W])-Os] ou [] ; T : le nom du porteur « of … »
% (libre sinon). Comportement d'origine conservé (definition/3 est identique) et à revoir hors de FDEF : conditions/7 lit les têtes
% des segments avec ce T lié, donc un porteur « of … » dont le nom n'est pas la tête d'un segment fait échouer la condition (plus de
% porteur)
porteur_d_attribut(Ws, Porteur, T) :-
    avant_deux_points(Ws, Av),
    (   noms_traces(1, Av, [K-Os|_]) -> Porteur = [nom(p, [K])-Os]
    ;   append(_, [mot(_, De, _, _, _, _, _, _, _)|Ap], Av), downcase_atom(De, Dm),
        memberchk(Dm, [of, de, du, des]), include(nominal, Ap, [T|_])
    ->  lemme(T, W), T = mot(I, _, _, _, _, _, _, _, _), Porteur = [tete(p, [W])-[o(1, 1, I)]]
    ;   Porteur = []
    ).

% les têtes des segments non cités d'un concept, chacune avec son occurrence
tetes_de_concept(L, Ws, Paires) :-
    segments(Ws, Ss),
    findall(Te-o(1, 1, I), ( member(S, Ss), \+ cite(S), tete_segment(L, S, T, _, _), lemme(T, Te),
                             T = mot(I, _, _, _, _, _, _, _, _) ), Paires).

% une variante entre parenthèses est un nom propre (en anglais, au sens de WordNet : « (Black) » n'en est pas un)
% (en anglais, aucun de ses mots n'est un mot commun de WordNet : « (Black) » n'est pas une variante, « (Heracles) »,
% « (Lucia) », « (Hieronymus) » en sont)
% (en anglais : chaque mot est inconnu de WordNet, ou y désigne un individu (une instance : « Heracles ») ; « Black »,
% « Franciscan » sont des classes de WordNet, pas des noms d'individus)
variante_propre(en, V) :- !, atom_string(A, V), atomic_list_concat(Ms, ' ', A), forall(member(M, Ms), mot_d_individu(M)).
variante_propre(_, _).
mot_d_individu(M) :-
    downcase_atom(M, W),
    \+ ( ( wordnet:s(S, _, W, n, _, _) ; wordnet:s(S, _, M, n, _, _) ; wordnet:s(S, _, W, a, _, _) ; wordnet:s(S, _, M, a, _, _) ),
         \+ wordnet:ins(S, _) ).

% un mot clé « Nom (rôle) » donne un nom de la personne si son rôle est un titre de personne (« (St) », « (Ste) »,
% « (San) ») ou s'il partage un mot avec le nom de la notation ; « Franciscans (order) », « Trajan (emperor) » pour
% saint Grégoire n'en sont pas
nom_de_la_personne(Mc, _, _) :-
    sub_atom(Mc, B, _, _, '('), sub_atom(Mc, B, _, 0, R0), downcase_atom(R0, R),
    re_match("^\\((st\\.?|ste\\.?|saint|sainte|san|santa|santo|sankt|sv\\.?|s\\.)\\)", R), !.
nom_de_la_personne(_, K, [Kn]) :-                    % le mot clé contient le nom entier de la notation
    atomic_list_concat(As, ' ', K), atomic_list_concat(Bs, ' ', Kn), subtract(Bs, As, []), !.

% un nom du premier segment (dans l'une ou l'autre langue) est un nom de la personne s'il partage un mot d'au moins
% quatre lettres avec le nom de la notation (« Pierre d'Alcantara » pour PETER OF ALCANTARA ; pas « Franciscan ») ;
% sans nom de notation (un récit : « (story of) Hercules »), tous les noms du premier segment
% un premier segment qui n'a qu'un nom (« l'apôtre Pierre », « Pierre d'Alcantara, moine franciscain ») le donne
% pour celui de la personne ; s'il en a plusieurs (« the Franciscan monk Peter of Alcantara »), seuls ceux qui
% partagent un mot avec le nom de la notation
noms_de_la_personne(_, [K], [K]) :- !.
noms_de_la_personne(Kn, Ks, Ks1) :- include(meme_personne(Kn), Ks, Ks1).

meme_personne([], _) :- !.
meme_personne([Kn], K) :-
    atomic_list_concat(Bs0, ' ', Kn), sans_mots_du_possesseur(Kn, Bs0, Bs),
    partage_un_mot(K, Bs).
% un mot d'au moins quatre lettres de la clé K (hors élision) est l'un des mots Bs
partage_un_mot(K, Bs) :-
    atomic_list_concat(As0, ' ', K), maplist(sans_elision, As0, As),
    member(X, As), atom_length(X, Lg), Lg >= 4, memberchk(X, Bs), !.
% deux clés de mots clés (R-K) qui ont un mot commun : aucune des deux n'est le nom d'une notation, pas de possesseur
mot_partage(A, B) :- atomic_list_concat(Bs, ' ', A), partage_un_mot(B, Bs).

% --- D2 : une clé n'est un nom de la personne que si elle l'identifie ----------------------------------------------
%
% R-C. Un nom propre du premier segment (de la langue, ou de l'autre langue) qui est le complément d'un nom de relation
% (« the father of Mary », « the bishop of Paris », « the king of the Franks ») ne désigne pas la personne : il est
% introduit par un lien (of, de, du, des, d', von, van, da, di), éventuellement suivi d'un article (the, le, la, les, l'),
% que précède un mot qui n'est pas lui-même un nom propre (« Joseph of Arimathea » : un nom propre, un seul nom). Sa clé
% est retirée de la liste QUE LE PREMIER SEGMENT APPORTE : une variante entre parenthèses, le nom de la notation, un mot clé
% admis qui apportent la même clé la gardent (amendement A1). Elle est aussi gardée si c'est le nom de la notation, si elle
% en partage un mot de quatre lettres (« the bishop of Alcantara » pour PETER OF ALCANTARA), ou si elle en est une forme
% morphologique ou une traduction (forme_du_nom/2 : NERO / NERON, AUGUSTUS / AUGUSTE : « l'histoire de Néron »).
% Le retrait vient APRÈS le filtre noms_de_la_personne/3 et n'est qu'une soustraction : retirer un nom d'une liste à
% plusieurs noms avant le filtre ferait retenir un autre nom par la règle du nom unique (182 clés parasites mesurées).
% Sans nom de notation (un récit : « (story of) Hercules »), la règle ne s'applique pas : rien ne dit alors quelle clé est
% celle de la personne.
sans_complements_de_relation(Kn, Ws, Ks0, Ks) :- sans_complements_de_relation(Kn, Ws, [], Ks0, Ks).
sans_complements_de_relation(Kn, Ws, Pro, Ks0, Ks) :- sans_complements_de_relation(Kn, Ws, [], Pro, Ks0, Ks).
% sans_complements_de_relation(+N, +L, +Kn, +Ws, +Pro, +Ks0, -Ks) : le premier segment Ws est celui du libellé de N dans la
% langue L ; D-c lit en plus celui de l'autre langue.
sans_complements_de_relation(N, L, Kn, Ws, Pro, Ks0, Ks) :-
    (   Kn == [] -> Ks = Ks0
    ;   autre_de(L, L2), segment_du_libelle(N, L2, WsAutre),
        sans_complements_de_relation(Kn, Ws, WsAutre, Pro, Ks0, Ks)
    ).
% WsAutre : le premier segment du libellé de l'autre langue (D-c) ; Pro : les clés qu'une autre source apporte (variantes)
% et que R-C ne retire pas
sans_complements_de_relation(Kn, Ws, WsAutre, Pro, Ks0, Ks) :-
    (   Kn == [] -> Ks = Ks0
    ;   complements_de_relation(Kn, Ws, WsAutre, Ex0), subtract(Ex0, Pro, Ex), subtract(Ks0, Ex, Ks)
    ).
autre_de(L, L2) :- ( L == en -> L2 = fr ; L2 = en ).
% le premier segment du libellé (partie 1) de la notation N dans la langue L ; [] sans libellé
segment_du_libelle(N, L, Ws1) :-
    (   libelles_lus:partie(N, L, 1, _, _, _, Ph)
    ->  mots(Ph, Ws), avant_deux_points(Ws, Ws0), premier_segment(Ws0, Ws1)
    ;   Ws1 = []
    ).
% les clés des compléments de relation (règle 1) qui ne sont pas protégés ; une clé gardée à l'un de ses rangs est gardée
complements_de_relation(Kn, Ws, WsAutre, Ex) :-
    complements_de_rang(Ws, Cs), complements_de_rang(WsAutre, Cs2),
    (   length(Cs, Nb), length(Cs2, Nb) -> maplist(protege_par(Kn), Cs, Cs2, Ps) ; maplist(protege_seul(Kn), Cs, Ps) ),
    findall(K, member(K-non, Ps), Ex0), findall(K, member(K-oui, Ps), Pr),
    sort(Ex0, Ex1), subtract(Ex1, Pr, Ex).
% les clés des compléments de relation d'un segment (règle 1), dans l'ordre des rangs
complements_de_rang(Ws, Ks) :- findall(K, complement_et_tete(Ws, _, K), Ks).
% K : la clé d'un complément de relation ; Q : la tête de cette relation (le mot qui précède le lien)
complement_et_tete(Ws, Q, K) :-
    append(Avant, [M|Reste], Ws), propre(M), \+ dans_une_suite(Avant),
    once(complement_de_relation(Avant, Q)),
    suite(Reste, S1), noms_de([M|S1], K).
% règle 2 : le nom de la notation, un mot commun de quatre lettres, une forme du nom (D-a)
% (v4 : les mots de Kn sont pris après séparation sur les espaces ET la ponctuation : BRUTUS, D.J. a pour mots BRUTUS, D, J ;
% les filtres d'avant le lot, noms_de_la_personne/3 et nom_de_la_personne/3, gardent leur lecture : une clé ne peut pas entrer)
protege(Kn, K) :- ( memberchk(K, Kn) ; mot_commun_avec_kn(Kn, K) ; forme_du_nom(Kn, K) ), !.
mot_commun_avec_kn([], _) :- !.
mot_commun_avec_kn([Kn], K) :-
    mots_de_kn(Kn, Bs0), sans_mots_du_possesseur(Kn, Bs0, Bs),
    partage_un_mot(K, Bs).
protege_seul(Kn, K, K-P) :- ( protege(Kn, K) -> P = oui ; P = non ).
% D-c : le complément de même rang de l'autre langue, quand il est protégé, protège celui-ci (c'est sa traduction)
protege_par(Kn, K, K2, K-P) :- ( ( protege(Kn, K) ; protege(Kn, K2) ) -> P = oui ; P = non ).
% les mots qui précèdent le nom propre : un lien (et son article éventuel), et avant lui un mot qui n'est pas un nom propre
complement_de_relation(Avant, Q) :-
    (   append(Av2, [Li], Avant)
    ;   append(Av2, [Li, Ar], Avant), article_de_complement(Ar)
    ),
    Li = mot(_, F, _, _, _, _, _, _, _), downcase_atom(F, W),
    memberchk(W, [of, de, du, des, 'd\'', 'd’', von, van, da, di]),
    last(Av2, Q), \+ propre(Q).
article_de_complement(mot(_, F, _, _, _, _, _, _, _)) :-
    downcase_atom(F, W), memberchk(W, [the, le, la, les, 'l\'', 'l’']).

% une forme du nom de la notation : le premier mot de K et celui de Kn ont un préfixe commun d'au moins 4 lettres qui couvre
% au moins la longueur du plus court moins 2 (NERO / NERON, HOMER / HOMERE, AUGUSTUS / AUGUSTE, FULVIA / FULVIE)
forme_du_nom([Kn], K) :-
    mots_de_kn(Kn, Bs0), sans_mots_du_possesseur(Kn, Bs0, Bs),          % R-P : le possesseur n'est pas un mot de Kn
    forme_du_premier_mot(Bs, K).
% D-d (R-K) : comme avant R-P, sur le nom entier, possesseur compris (docs/CAMPAGNE_B_RP.md, § 6)
forme_du_nom_entier([Kn], K) :- mots_de_kn(Kn, Bs), forme_du_premier_mot(Bs, K).
forme_du_premier_mot([B|_], K) :- premier_mot(K, A), meme_forme(A, B).

% R-K. Les mots clés « Nom (St) » d'une notation, dans une langue, qui nomment au moins deux personnes distinctes (des
% noms qui n'ont pas de mot commun de quatre lettres) sont ceux des membres d'un groupe (FOURTEEN HOLY HELPERS) ou des
% co-participants d'une scène, non ceux du référent : aucun n'est un nom de la notation dans cette langue (A5 : langue par
% langue). Seuls les mots clés dont le rôle est un titre de saint comptent (A3 précisé : « Ivo Luke (order) » ne compte pas
% et est ajouté comme avant) ; un mot clé dont la clé est une forme du nom de la notation (D-a ; D-d : SOPHIE pour SOPHIA)
% n'est pas une autre personne, ne compte pas et n'est jamais retiré. Une paire « A & B » (11H(COSMAS & DAMIAN)) n'est pas
% concernée par la règle : son traitement est une question ouverte ; une notation sans nom (un récit) non plus (A2 : la
% règle ne peut donc jamais vider une liste).
mots_cles_de_la_personne(N, Kn, Kc) :-
    findall(K, ( member(L2, [en, fr]), mots_cles_de_la_langue(N, L2, Kn, Ks), member(K, Ks) ), Kc0),
    sort(Kc0, Kc).
% les noms de la personne que les mots clés de la langue L2 apportent (R-K appliquée)
mots_cles_de_la_langue(N, L2, Kn, Kc) :-
    findall(Mc, iconclass:mot_cle(N, L2, Mc), Mcs), noms_des_mots_cles(Kn, Mcs, Kc).
% Mcs : les mots clés d'une notation dans une langue ; Kc : les noms de la personne qu'ils apportent
noms_des_mots_cles(Kn, Mcs, Kc) :-
    findall(K-S-A, mot_cle_nom(Kn, Mcs, K, S, A), Ms),
    findall(K, ( member(K-saint-_, Ms), \+ forme_du_nom_entier(Kn, K) ), Comptes0), sort(Comptes0, Comptes),
    (   nomme_plusieurs_personnes(Kn, Comptes) -> Groupe = oui ; Groupe = non ),
    findall(K, ( member(K-S-adm, Ms), ( Groupe == non ; S \== saint ; forme_du_nom_entier(Kn, K) ) ), Kc0),
    sort(Kc0, Kc).
% un mot clé « Nom (rôle) » : la clé K du nom, S = saint si le rôle est un titre de saint (A3), A = adm si c'est un nom de
% la personne (nom_de_la_personne/3)
mot_cle_nom(Kn, Mcs, K, S, A) :-
    member(Mc, Mcs), sub_atom(Mc, _, _, _, ' ('),
    sub_atom(Mc, 0, 1, _, Ini), char_type(Ini, upper(_)),
    raisonnement:tete_mot_cle(Mc, Nom), raisonnement:normaliser_nom(Nom, K),
    ( role_titre_de_saint(Mc) -> S = saint ; S = autre ),
    ( nom_de_la_personne(Mc, K, Kn) -> A = adm ; A = non ),
    ( S == saint ; A == adm ).
nomme_plusieurs_personnes(Kn, Ks) :-
    Kn = [K0], \+ paire([K0]),
    member(A, Ks), member(B, Ks), A @< B, \+ mot_partage(A, B), \+ mot_partage(B, A), !.
paire([K]) :- sub_atom(K, _, _, _, ' & ').

premier_segment(Ws, S) :- segments_(Ws, [], [S|_]), !.
premier_segment(Ws, Ws).

% --- R-P : le possesseur d'un nom relationnel ne nomme pas la personne (docs/CAMPAGNE_B_RP.md) -----------------------
%
% Le nom Kn d'une notation d'individu (ou de récit) est RELATIONNEL (§ 1) s'il a la forme « X'S R » (génitif, 'S ou S') ou
% « R OF X », « R DE X », « R D'X », où X est une suite de mots de nom propre (au moins un) et R une suite non vide de mots
% dont la tête est un nom commun (lemme nom de WordNet en minuscules, qui n'est pas lui-même la clé d'un individu) : SON,
% WIFE, DAUGHTERS, MARTYRS… Aucune liste de noms de relation n'est écrite. La tête de R est son dernier mot (« X'S R »),
% ou le mot qui précède le lien (« R OF X »). Kn est lu segment par segment (les virgules) : « AEDON, WIFE OF ZETHUS »,
% « SWIFT, GULLIVER'S TRAVELS ». Un mot de X n'est ni d'une classe fermée ni un nom commun (§ 6) ; un titre de saint
% n'entre pas dans X : « OF THE ROUND TABLE » n'a pas de X.
% X est le possesseur : ses mots ne sont pas des mots de Kn (règle 2, D-a, D-c, meme_personne/2) et ses clés sont
% retirées de la liste (sans_possesseur/4). R-K, D-d compris, s'applique comme avant R-P (§ 6).
% La traduction de R (§ 6) : un mot du même synset nominal, de WordNet (anglais) ou de WOLF (français). WOLF
% (ressources:wolf/2) doit être chargé dès qu'il est consulté : son absence lève une erreur, il n'y a pas de repli.

% relationnel(+Kn, -X, -Tete) : X, les mots du possesseur ; Tete, la tête de R ; échoue si Kn n'est pas relationnel
% (noms_relationnels:relationnel/4, avec la clé d'un individu telle que les définitions la connaissent : le type du libellé)
relationnel(Kn, X, Tete) :- noms_relationnels:relationnel(Kn, definitions:cle_d_individu, X, Tete).
nom_commun(Mot) :- noms_relationnels:nom_commun(Mot, definitions:cle_d_individu).

% U est le nom d'une notation d'individu (« 11H(JOHN) »)
:- table cle_d_individu/1.
cle_d_individu(U) :-
    atomic_list_concat(['(', U, ')'], P),
    libelles_lus:partie(N, en, 1, _, _, _, _), sub_atom(N, _, _, _, P),
    type_libelle(N, individu), !.

% les mots Ws d'un nom de notation Kn, sans ceux du possesseur (« FILIPPO'S », « SEBASTE, »)
sans_mots_du_possesseur(Kn, Ws0, Ws) :-
    (   relationnel(Kn, X, _) -> exclude(mot_du_possesseur(X), Ws0, Ws) ; Ws = Ws0 ).
mot_du_possesseur(X, W0) :-
    ( atom_concat(W1, ',', W0) -> true ; W1 = W0 ),
    ( genitif(W1, W2) -> true ; member(D, ['D\'', 'D’']), atom_concat(D, W2, W1) -> true ; W2 = W1 ),
    memberchk(W2, X).

% possesseur(+N, +Kn, -P) : P = p(Rs, KX, Compls) quand Kn est relationnel (Rs : les lemmes de la tête de R ; KX : la clé de
% X ; Compls : les clés que les libellés donnent à X), aucun sinon
possesseur(N, [Kn], p(Rs, KX, Compls)) :-
    relationnel(Kn, X, Tete), !,
    atomic_list_concat(X, ' ', KX),
    lemmes_de_r(Tete, Rs),
    complements_du_possesseur(N, Rs, Compls).
possesseur(_, _, aucun).

% sans_possesseur(+N, +Kn, +Ks0, -Ks) : quand Kn est relationnel, les clés qui nomment le possesseur X sont retirées de la
% liste (les deux langues) : X lui-même, une forme de X au sens de D-a, et le complément d'une relation dont la tête est R
% ou sa traduction (« fils de Filippe », avec sa variante « Filippe (Philippe) »). Une clé qui contient R ou sa traduction
% (« FILIPPO FILS ») est un nom relationnel : elle n'est jamais retirée. Condition : la liste garde une clé qui contient R
% ou sa traduction ; sinon rien n'est retiré. Retrait pur : aucune clé ajoutée ; une autre personne (PASIPHAE pour
% ORION'S DAUGHTERS) n'est pas touchée.
sans_possesseur(N, Kn, Ks0, Ks) :-
    possesseur(N, Kn, P),
    (   P = p(Rs, _, _), Kn = [K0],
        exclude(nomme_le_possesseur(P), Ks0, Ks1),
        garde_r(Rs, K0, Ks1)
    ->  Ks = Ks1
    ;   Ks = Ks0
    ).
% (le nom de la notation d'abord : il contient R et ne demande aucun lexique)
garde_r(Rs, Kn, Ks) :- ( memberchk(Kn, Ks) -> true ; member(K, Ks), contient_r(Rs, K) -> true ).

% la clé K nomme le possesseur et n'est pas un nom relationnel
nomme_le_possesseur(p(Rs, KX, Compls), K) :-
    (   K == KX -> true
    ;   premier_mot(K, A), premier_mot(KX, B), meme_forme(A, B) -> true
    ;   memberchk(K, Compls)
    ),
    \+ contient_r(Rs, K).

% le mot Q (tête d'une relation d'un libellé de langue L) est R ou sa traduction
tete_de_la_relation(L, Rs, mot(_, F, Lm, _, _, _, _, _, _)) :-
    downcase_atom(F, Fm), downcase_atom(Lm, Lmm),
    (   L == en, lemmes_nom(Fm, Ls) -> Cs = [Fm, Lmm|Ls] ; Cs = [Fm, Lmm] ),
    (   member(C, Cs), memberchk(C, Rs) -> true
    ;   member(C, Cs), mot_de_synset_de_r(L, Rs, C) -> true
    ).

% les clés que les libellés donnent au possesseur : dans chaque langue, le complément (du premier segment) d'une relation
% dont la tête est R ou sa traduction, et la variante entre parenthèses qui le suit. Le complément d'une autre relation
% (« the friend of Andrea ») n'en est pas : il relève de R-C.
complements_du_possesseur(N, Rs, Ks) :-
    findall(K, ( member(L, [en, fr]), complement_du_possesseur(N, L, Rs, C),
                 ( K = C ; variante_du_complement(N, L, C, K) ) ),
            Ks0),
    sort(Ks0, Ks).
complement_du_possesseur(N, L, Rs, C) :-
    segment_du_libelle(N, L, Ws), complement_et_tete(Ws, Q, C), tete_de_la_relation(L, Rs, Q).
% la variante V d'une partie « … C (V) » du libellé brut : par la convention d'Iconclass, une variante du mot qui la
% précède, ici une autre écriture du complément C (limite déclarée : § 6 ; contrôle : tests/plunit/test_rp_impl.pl)
variante_du_complement(N, L, C, K) :-
    libelles_lus:partie(N, L, 1, _, _, Ms, _),
    member(variante(V), Ms),
    iconclass:libelle(N, L, Brut),
    atomic_list_concat([' (', V, ')'], Suite), sub_atom(Brut, B, _, _, Suite), sub_atom(Brut, 0, B, _, Avant),
    raisonnement:normaliser_nom(Avant, A), finit_par_le_nom(A, C),
    raisonnement:normaliser_nom(V, K).
finit_par_le_nom(A, C) :-
    (   A == C -> true
    ;   atom_concat(Debut, C, A), sub_atom(Debut, _, 1, 0, D), memberchk(D, [' ', '\'', '’']) -> true
    ).

% les parties de gabarit d'une notation (« - miraculous activities and events », « - portrayed alone ») : un aspect
% exigé, par ses têtes
aspects(N, L, As) :-
    findall(aspect(T, Tetes, Ps), ( aspect_type(N, R, T), libelles_lus:partie(N, L, R, gabarit, Net, _, Ph),
                                    \+ lettres_doublees(Net),
                                    mots(Ph, Ws), segments(Ws, Ss),
                                    findall(Te, ( member(S, Ss), tete_d_aspect(T, L, S, Tt), lemme_de_tete(L, S, Tt, Te) ), Tetes0),
                                    sort(Tetes0, Tetes), Tetes \== [],
                                    ( Ss = [S1] -> tete_segment(L, S1, _, Av, Ap), modificateurs(Av, Ap, Ps) ; Ps = [] ) ),
            As).

% « - AA - », « - FF - » : la lettre doublée d'Iconclass, qui annonce la partie suivante (elle-même un aspect)
lettres_doublees(Net) :- atom_length(Net, Lg), Lg =< 3, upcase_atom(Net, Net).

% la tête d'un aspect de genre ou de mode est son mot de représentation (« portrayed alone » : portray)
tete_d_aspect(genre, _, S, T) :- member(T, S), lemme(T, W), ( libelles_iconclass:genre(W) ; libelles_iconclass:genre_mode(W) ), !.
tete_d_aspect(_, L, S, T) :- tete_segment(L, S, T, _, _).
% un segment entre guillemets (un titre de Ripa : « 'Solitudine' »)
cite(S) :- member(mot(_, F, _, _, _, _, _, _, _), S), memberchk(F, ['\'', '‘', '’', '"']), !.
% titres_cites(+Net, +Phrases, -Paires) : K-Occurrences pour chaque titre cité ; ses mots sont ceux que ses positions dans Net
% recoupent (positions en caractères, comme celles de la lecture), dans toutes les phrases de la partie (l'analyseur peut couper le
% libellé avant le titre) : un mot qu'il colle au guillemet (« Sapientia' ») est un mot du titre
titres_cites(Net, Ph, Paires) :-
    atom_string(Net, S),                         % une apostrophe entre deux lettres (« dell'Ingegno ») n'est pas un guillemet
    re_foldl(cite_, "(?<!\\w)'(?<t>(?:[^']|(?<=\\w)'(?=\\w))+)'(?!\\w)", S, [], Ps, [capture_type(range)]),
    findall(K-Os, ( member(De-Lg, Ps), sub_string(S, De, Lg, _, K1), raisonnement:normaliser_nom(K1, K),
                    Fin is De + Lg,
                    findall(o(1, P, I), ( nth1(P, Ph, phrase(Ms)), member(mot(I, _, _, _, _, _, _, D, F), Ms), D < Fin, F > De ), Os) ), Paires).
cite_(M, A, [T|A]) :- get_dict(t, M, T).

utile(F) :- F =.. [P|_], memberchk(P, [entite, nom, propriete, evenement, role, relation, modalite, polarite, alternative,
                                        coref]).

% « Mercury (planet) » : le type d'un nom
nom_et_type(Ms, Ph, Cs0, Cs) :-
    (   memberchk(type(T), Ms), mots(Ph, Ws), noms(Ws, [K|_])
    ->  Cs = [nom(r, [K]), tete(r, [T])]
    ;   Cs = Cs0
    ).

% les noms de la même notation dans l'autre langue (« Pierre » pour PETER) : variantes du même individu, filtrés comme
% ceux de la langue : noms_de_la_personne/3, puis R-C (le complément d'un nom de relation du libellé de l'autre langue)
autre_langue(N, L, Ka) :-
    ( L == en -> L2 = fr ; L2 = en ),
    (   libelles_lus:partie(N, L2, 1, _, _, Ms, Ph)
    ->  mots(Ph, Ws), avant_deux_points(Ws, Ws0), premier_segment(Ws0, Ws1), noms(Ws1, Ks0),
        findall(K, ( member(variante(V), Ms), raisonnement:normaliser_nom(V, K) ), Vs), append(Ks0, Vs, Ks),
        nom_de_la_notation(N, Kn),
        noms_de_la_personne(Kn, Ks, Ka1),
        % R-C ne retire que ce que le segment apporte : une variante de l'autre langue qui donne la même clé la garde (A1)
        sans_complements_de_relation(N, L2, Kn, Ws1, Vs, Ka1, Ka)
    ;   Ka = []
    ).

% R-P3 (§ 7) : les formes relationnelles de la personne dans la langue L, quand R-P s'applique (Kn relationnel). Elles sont
% partagées par toutes les notations de même nom, racine et descendantes (§ 7.1) : elles ne dépendent que de Kn. Retrait
% fait avant (sans_possesseur/4) : ces formes contiennent R, elles ne seraient pas retirées.
formes_de_la_personne(_, _, [], []).
formes_de_la_personne(_, L, [Kn], Fs) :-
    (   relationnel(Kn, _, _)
    ->  formes_partagees(Kn, En, Fr),
        ( L == en -> Fs = En ; Fs = Fr )
    ;   Fs = []
    ).
:- table formes_partagees/3.                  % calculées une fois par nom (toutes les notations du nom y contribuent)
formes_partagees(Kn, En, Fr) :- noms_relationnels:formes_du_nom(Kn, definitions:cle_d_individu, En, Fr).

% --- L'héritage (§ 3.4) : la personne du récit ou de l'individu dont la notation fait partie ------------------------

heritage(Type, _, _, []) :- memberchk(Type, [individu, recit, rubrique]), !.
heritage(_, N, L, Hs) :-
    (   arbre:ancetre(N, A), type_libelle(A, TA), memberchk(TA, [individu, recit]),
        definition(A, L, def(_, ExA, _, _, _)), memberchk(un_de([[nom(Ks)]]), ExA), Ks \== a_remplir
    ->  Hs = [personne(Ks)]
    ;   Hs = []
    ).
