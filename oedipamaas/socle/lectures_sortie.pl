/*  La sortie des lectures vers l'étape 2 (spécification de l'étape 1, § 12 et § 13 : E5). Un fichier lectures_index.pl par base :
      lectures_empreinte(CodeSha, EntreesSha).
      lecture_site(Notation, Langue, Site, Dimension, Valeurs).
      lecture_fait(Notation, Langue, Contexte, Atome, Mots).     Mots : [mot(site(Partie, Phrase, Rang), Lemme, Upos, Langue,
                                                                            Fonction, Parent)] ; Fonction : tete | modifieur |
                                                                            classifieur ; Parent : aucun
                                Atome : une conjonction est écrite atome par atome ; l'option union d'une coordination reste la
                                formule ou([...]) (le langage des requêtes n'a pas d'atome pour une alternative).
      lecture_exclu(Notation, Langue, Contexte, Justification).
      lecture_prefere(Notation, Langue, Contexte, Justification).
      lecture_statut(Notation, Langue, Statut, Raisons).

    sortie_ligne(+N, +L, -Termes)   les termes d'une ligne (sauf l'empreinte), d'après compiler/3 : la base et requetes_iconclass
                                    sont chargés par l'appelant. Le statut est celui de compiler/3 (la ligne seule ; les
                                    corrections sur l'ensemble de l'index, C8, C9, C14 et les lots 2 et 3, ne sont pas dans ce
                                    prédicat : outils/requetes/sortie_lectures.pl les reprend de requetes_index).
    ecrire_sortie(+Fichier, +Termes)  écrit le module lectures_index avec son empreinte (le code chargé, les fichiers de la base lus).

    Ce que la sortie ne porte pas encore : Parent vaut toujours aucun (l'adaptateur ne recopie aucune tête du libellé parent ; le
    nom hérité d'un ancêtre est porté par la variable personne, sans mot) ; les variables d'aspect n'ont pas de mot (Mots = []) ;
    les indices exclusion_non_attestee (P2) ne sont pas des exclusions et ne sont pas écrits.  */
:- module(lectures_sortie, [ sortie_ligne/3,     % +Notation, +Langue, -Termes
                             ecrire_sortie/2     % +Fichier, +Termes
                           ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(empreinte_code, []).
:- use_module(requetes_iconclass, []).
:- use_module(lectures_compilation, []).

% --- Une ligne ------------------------------------------------------------------------------------------------------------------

sortie_ligne(N, L, Termes) :-
    must_be(atom, N), must_be(oneof([en, fr]), L),
    requetes_iconclass:lectures_de_la_compilation(N, L, Compilation, Capture),
    Compilation = compilation(_, _, _, Suff, _, Statut, Raisons, _),
    formule_de(Suff, F),
    faits_de_la_ligne(Capture, F, Raisons, Faits, Phrases, Copies),
    maplist(a_plat, Faits, Fss), append(Fss, FaitsPlats),
    maplist(terme_de_sortie(N, L, Phrases, Copies), FaitsPlats, Tss),
    append(Tss, Ts0),
    append(Ts0, [lecture_statut(N, L, Statut, Raisons)], Termes).

% une conjonction dans un contexte, c'est autant de faits dans ce contexte ; une disjonction (l'option union) reste une formule
a_plat(fait_en(C, et(As)), Fs) :- !,
    findall(fait_en(C, A), member(A, As), Gs), maplist(a_plat, Gs, Fss), append(Fss, Fs).
a_plat(F, [F]).

formule_de(aucune, aucune) :- !.
formule_de(requete(_, F), F).

% faits_de_la_ligne(+Capture, +Suffisante, +Raisons, -Faits, -Phrases, -Copies) : les faits contextualisés de la ligne.
%   - compilation passée par les lectures : les faits, et à [] les conjoints de la suffisante qu'ils ne disent pas (les aspects).
%     Au-delà de la borne (la compilation d'avant est gardée), les faits seuls ;
%   - sinon (et pour une classe aux rubriques non lues, dont la compilation d'avant est gardée) : les conjoints de la suffisante, à [].
faits_de_la_ligne(capture(Ph, lus(FaitsC, FaitsP, _, Active, _, Copies)), F, Raisons, Faits, Ph, Copies) :-
    ( Active == oui -> true ; FaitsP \== [] ),
    \+ memberchk(rubriques_non_lues, Raisons),
    !,
    ( Active == oui -> append(FaitsC, FaitsP, Lus) ; Lus = FaitsP ),
    (   memberchk(trop_de_lectures(_), Raisons) -> Communs = []
    ;   lectures_compilation:compiler_lectures(Lus, compilation(S, _, _, _)),
        conjoints_de(S, DesFaits),
        conjoints_de(F, Cs),
        findall(fait_en([], C), ( member(C, Cs), \+ memberchk(C, DesFaits), \+ present(C, Lus) ), Communs)
    ),
    append(Communs, Lus, Faits).
faits_de_la_ligne(capture(Ph, _), F, _, Faits, Ph, []) :- !, faits_communs(F, Faits).
faits_de_la_ligne(aucune, F, _, Faits, non_captures, []) :- faits_communs(F, Faits).

faits_communs(F, Faits) :- conjoints_de(F, Cs), findall(fait_en([], C), member(C, Cs), Faits).

conjoints_de(aucune, []) :- !.
conjoints_de(et(Fs), Fs) :- !.
conjoints_de(F, [F]).

% C figure tel quel dans un des faits
present(C, Faits) :- member(fait_en(_, F), Faits), sous_terme(F, C), !.
sous_terme(T, C) :- T == C, !.
sous_terme(T, C) :- compound(T), ( is_list(T) -> member(A, T) ; T =.. [_|As], member(A, As) ), sous_terme(A, C), !.

% un site imbriqué (fait_en(Ctx, choix(...))) n'a pas de forme dans lecture_site/5 (pas de contexte d'ouverture) : le premier
% incrément n'en produit pas ; s'il en venait un, c'est une erreur, jamais une perte silencieuse
terme_de_sortie(_, _, _, _, fait_en(C, choix(S, D, Vs)), _) :-
    C \== [], !,
    throw(error(domain_error(site_de_contexte_vide, fait_en(C, choix(S, D, Vs))),
                context(sortie_ligne/3, 'lecture_site/5 n''a pas de contexte d''ouverture'))).
terme_de_sortie(N, L, _, _, fait_en([], choix(S, D, Vs)), [lecture_site(N, L, S, D, Vs)]) :- !.
terme_de_sortie(N, L, _, _, choix(S, D, Vs), [lecture_site(N, L, S, D, Vs)]) :- !.
terme_de_sortie(N, L, _, _, exclu(C, J), [lecture_exclu(N, L, C, J)]) :- !.
terme_de_sortie(N, L, _, _, prefere(C, J), [lecture_prefere(N, L, C, J)]) :- !.
terme_de_sortie(_, _, _, _, exclusion_non_attestee(_, _), []) :- !.
terme_de_sortie(N, L, Phrases0, Copies, fait_en(C, A), [lecture_fait(N, L, C, A, Mots)]) :-
    phrases_de(Phrases0, N, L, Phrases),
    mots_de_l_atome(Phrases, Copies, L, A, Mots).

% sans capture, les phrases sont relues (la même analyse que celle de la compilation)
phrases_de(non_captures, N, L, Ph) :- !, requetes_iconclass:partie(N, L, _, Ph).
phrases_de(Ph, _, _, Ph).

% --- Les mots d'un atome --------------------------------------------------------------------------------------------------------

mots_de_l_atome(Phrases, Copies, L, A, Mots) :-
    findall(Ph-I, ( variable_de(A, V), mot_de_la_variable(V, Copies, Ph-I) ), Ks0),
    list_to_set(Ks0, Ks),
    maplist(mot_de_sortie(Phrases, L), Ks, Mots).

variable_de(T, V) :- compound(T), ( T = v(V), atom(V) -> true ; is_list(T) -> member(X, T), variable_de(X, V) ; T =.. [_|As], member(X, As), variable_de(X, V) ).

% v(e_Phrase_Rang), v(v_Phrase_Rang) : le mot ; une variable locale (v(l_...)) : le mot qu'elle copie ; les autres (personne,
% variables d'aspect) n'ont pas de mot dans le libellé
mot_de_la_variable(V, Copies, Ph-I) :-
    (   memberchk(i(v(V), Ph0, I0), Copies) -> Ph = Ph0, I = I0
    ;   atomic_list_concat([P, APh, AI], '_', V), memberchk(P, [e, v]), atom_number(APh, Ph), atom_number(AI, I), integer(I) -> true
    ;   atom_concat('l_', _, V) -> throw(error(existence_error(copie, V), context(sortie_ligne/3, 'variable locale sans mot')))
    ).

mot_de_sortie(Phrases, L, Ph-I, mot(site(1, Ph, I), Lemme, Upos, L, Fonction, aucun)) :-
    nth1(Ph, Phrases, phrase(Ms)),
    memberchk(mot(I, _, Lemme, Upos, _, _, _, _, _), Ms), !,
    fonction(Ms, I, Fonction).
mot_de_sortie(_, _, Ph-I, _) :- existence_error(mot_du_libelle, Ph-I).

% classifieur : avant le dernier « : » ; tete : la tête du segment défini, ou conjointe d'une tête ; modifieur : le reste
fonction(Ms, I, F) :-
    findall(C, member(mot(C, ':', _, _, _, _, _, _, _), Ms), Cs),
    ( max_list(Cs, Coupe) -> true ; Coupe = 0 ),
    (   I < Coupe -> F = classifieur
    ;   est_tete(Ms, Coupe, I, []) -> F = tete
    ;   F = modifieur
    ).

est_tete(Ms, Coupe, I, Vus) :-
    \+ memberchk(I, Vus),
    memberchk(mot(I, _, _, _, _, H, R, _, _), Ms),
    (   ( H =:= 0 ; H =< Coupe ) -> true
    ;   sub_atom(R, 0, _, _, conj), est_tete(Ms, Coupe, H, [I|Vus])
    ).

% --- Le fichier -----------------------------------------------------------------------------------------------------------------

ecrire_sortie(Fichier, Termes) :-
    must_be(atom, Fichier), must_be(list, Termes), must_be(ground, Termes),
    maplist(controler_terme_de_sortie, Termes),
    empreinte(CodeSha, EntreesSha),
    setup_call_cleanup(
        open(Fichier, write, S, [encoding(utf8)]),
        (   format(S, ":- module(lectures_index, [lectures_empreinte/2, lecture_site/5, lecture_fait/5, lecture_exclu/4,~n", []),
            format(S, "                          lecture_prefere/4, lecture_statut/4]).~n:- encoding(utf8).~n", []),
            format(S, ":- dynamic lecture_site/5, lecture_fait/5, lecture_exclu/4, lecture_prefere/4, lecture_statut/4.~n", []),
            format(S, ":- discontiguous lecture_site/5, lecture_fait/5, lecture_exclu/4, lecture_prefere/4, lecture_statut/4.~n", []),
            format(S, "~q.~n", [lectures_empreinte(CodeSha, EntreesSha)]),
            forall(member(T, Termes), format(S, "~q.~n", [T]))
        ),
        close(S)).

controler_terme_de_sortie(T) :-
    ( nonvar(T), functor(T, N, A), memberchk(N/A, [lecture_site/5, lecture_fait/5, lecture_exclu/4, lecture_prefere/4, lecture_statut/4])
    -> true ; domain_error(terme_de_sortie, T) ).

% le code : les fichiers du dépôt chargés ; les entrées : les fichiers de la base chargés (la base est celle de libelles_lus)
empreinte(CodeSha, EntreesSha) :-
    (   module_property(libelles_lus, file(F)) -> true ; existence_error(module, libelles_lus) ),
    file_directory_name(F, Base),
    empreinte_code:racine_du_depot(Racine),
    empreinte_code:fichiers_du_code(Racine, [], Code),
    empreinte_code:entrees_de_base(Base, Entrees),
    ( Entrees == [] -> existence_error(entrees_de_la_base, Base) ; true ),
    empreinte_code:empreinte_globale(Code, CodeSha),
    empreinte_code:empreinte_globale(Entrees, EntreesSha).
