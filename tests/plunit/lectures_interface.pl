/*  INTERFACE des tests de l'étape 1 (lectures multiples). Écrite d'abord comme hypothèse (SPEC v0.3), avant d'avoir vu
    l'implémentation ; la SPEC v0.4, § 13, la FIXE (« Interfaces, à tenir telles quelles ») et fixe le format du fichier de sortie
    (E5). Tout ce qui est nom ou format est ICI : on ne touche jamais aux attendus des test_lectures_*.pl pour s'en rapprocher.
    La SPEC v0.5 (§ 14) livre les modules non branchés : les tests de libellés et de sortie d'acceptation, qui supposaient le
    branchement, ne sont pas livrés avec eux ; les prédicats de sortie (I6 à I8) restent ici pour le jour du branchement.

    FIXÉ (§ 2, § 13) : module oedipamaas/socle/lectures.pl ; choix/3, fait_en/2, exclu/2, prefere/2 (à côté de exclu/2, hors du
    calcul) ; lectures_admissibles/2, faits_de_la_lecture/3 ; Site = site(Partie, Phrase, Rang) ; raisons
    aucune_lecture_admissible/1, lectures_en_desaccord/1, trop_de_lectures/1 ; un site imbriqué se déclare par
    fait_en(Ctx, choix(...)) ; variable locale v(l_Partie_Phrase_Rang_K) ;
    lectures_compilation:compiler_lectures(+Faits, -compilation(Suff, Nec, Statut, Raisons)) ;
    lectures_sortie:sortie_ligne/3 et ecrire_sortie/2 ;
    fichier de sortie (E5) : lectures_empreinte(CodeSha, EntreesSha) ; lecture_site(Notation, Langue, Site, Dimension, Valeurs) ;
    lecture_fait(Notation, Langue, Contexte, Atome, Mots), Mots = [mot(Site, Lemme, Upos, Langue, Fonction, Parent)] ;
    lecture_exclu/4, lecture_prefere/4 ; lecture_statut(Notation, Langue, Statut, Raisons).

    RESTE DE L'HYPOTHÈSE (le § 13 donne le nom et l'arité, pas la forme) :
      I3  lectures_admissibles/2 rend des listes de Site=Valeur des seuls sites ouverts ; faits_de_la_lecture/3 rend les faits (avec
          ou sans fait_en/2).
      I6  lectures_sortie:sortie_ligne(+N, +Langue, -ligne(N, Langue, Statut, Raisons, Suffisante, Necessaire, Sites, Atomes)),
          Sites = [site(Site, Dimension, Restantes, Ecartees)], Restantes = [option(Valeur, Formules)],
          Ecartees = [ecartee(Valeur, Formules, justif(P, S, Prov))]. Les champs de chaque atome ne sont plus vérifiés sur cette
          forme mais sur le fichier (E5), qui est fixé.
      I7  ecrire_sortie(+Fichier, +Lignes), Lignes = [N-Langue].
      I8  lecture_exclu(N, Langue, Contexte, Justification), lecture_prefere de même (ordre des arguments de exclu/2).

    Aucun repli : un module absent ou un prédicat absent fait ÉCHOUER le test qui l'appelle (existence_error), il n'est pas sauté.  */
:- module(lectures_interface,
          [ admissibles/2, faits_lecture/3, compiler_forme/5, site_sous/5, variable_locale/3,
            sortie_de/3, ecrire_fichier_sortie/2, termes_sortie/2, termes_du_fichier/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pcre)).

:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle/', S),
   forall(member(M, [lectures, lectures_compilation, lectures_sortie]),
          ( atomic_list_concat([S, M, '.pl'], F),
            (   exists_file(F) -> use_module(F, [])
            ;   format(user_error, "lectures_interface : module absent : ~w (les tests qui l'appellent echouent)~n", [F]) ) )).

% I3
admissibles(Faits, As) :- lectures:lectures_admissibles(Faits, As).
faits_lecture(Faits, Affectation, Liste) :-
    lectures:faits_de_la_lecture(Faits, Affectation, L0),
    maplist(sans_enveloppe, L0, Liste).
sans_enveloppe(fait_en(_, F), F) :- !.
sans_enveloppe(F, F).

% I2
site_sous([], S, D, Vs, choix(S, D, Vs)) :- !.
site_sous(Ctx, S, D, Vs, fait_en(Ctx, choix(S, D, Vs))).

% I5
variable_locale(site(P, Ph, R), K, v(Nom)) :- format(atom(Nom), "l_~w_~w_~w_~w", [P, Ph, R, K]).

% I4
compiler_forme(Faits, Suff, Nec, Statut, Raisons) :-
    lectures_compilation:compiler_lectures(Faits, compilation(S0, N0, Statut, Raisons)),
    formule(S0, Suff), formule(N0, Nec).
formule(requete(_, F), F) :- !.
formule(F, F).

% I6
sortie_de(N, L, Ligne) :- lectures_sortie:sortie_ligne(N, L, Ligne).

% I7
% nom distinct de lectures_sortie:ecrire_sortie/2 : module absent, l'appel remonterait à user et bouclerait
ecrire_fichier_sortie(Fichier, Lignes) :- lectures_sortie:ecrire_sortie(Fichier, Lignes).
% les termes (clauses, hors directives) d'un fichier de sortie
termes_du_fichier(Fichier, Ts) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire(S, Ts), close(S)).
lire(S, Ts) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ts = []
    ;   T = (:- _) -> lire(S, Ts)
    ;   Ts = [T|Ts1], lire(S, Ts1) ).
% écrit la sortie des lignes [N-Langue] dans un fichier temporaire et la relit
termes_sortie(Lignes, Ts) :-
    tmp_file_stream(text, F, S), close(S),
    setup_call_cleanup(true, ( ecrire_fichier_sortie(F, Lignes), termes_du_fichier(F, Ts) ), delete_file(F)).
