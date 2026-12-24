/*  La ressource BASE/typage_libelles.pl (docs/ETAPE2_SENS_LIBELLES.md, § 6.2) : son écriture canonique et sa lecture
    contrôlée. Module générique.

    ecrire_ressource(+Fichier, +Ressource)
        Ressource = ressource(Version, Points, DomainesInitiaux, Exclusions, Domaines, MemePoints, Appariements, Temoins,
        Premisses, Contradictions, Suspensions) : des listes de faits (ou, pour Version, le terme v/3). Chaque liste est triée par l'ordre
        standard (sans doublon) ; tout terme doit être clos et de la forme attendue. Écrite sous un nom temporaire puis
        renommée ; deux calculs donnent les mêmes octets.

    charger_ressource(+Base)
        Charge BASE/typage_libelles.pl dans le module typage_libelles, après contrôle : son empreinte
        BASE/typage_libelles.code.empreinte (socle/empreinte_code.pl : code et entrées) doit être à jour, sinon
        error(index_perime([typage_libelles-Raison], Texte), _) ; chaque terme doit être de la forme attendue et clos, sinon
        domain_error. Aucune dérogation, aucun repli.
    decharger_ressource */
:- module(typage_ressource, [ ecrire_ressource/2, charger_ressource/1, decharger_ressource/0 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(filesex)).
:- use_module('../socle/empreinte_code', [racine_du_depot/1, controler_produit/4, maillons_en_chaine/2]).

% les prédicats de la ressource, dans l'ordre d'écriture (celui du § 6.2)
predicats([ version_typage/1, point/6, domaine_initial/3, exclusion/4, domaine/3, meme_point/3, appariement/4, temoin/2,
            premisse/2, contradiction/3, suspension/3 ]).

forme(version_typage(v(_, empreintes(Es), borne_cas(B)))) :- is_list(Es), integer(B), B > 0.
forme(point(p(N, L, A), N, L, A, Cat, W)) :- atom(N), atom(L), atom(Cat), atom(W), ancre(A).
forme(domaine_initial(p(_, _, _), Vs, Inv)) :- is_list(Vs), ( Inv == ouvert -> true ; Inv = clos(_) ).
forme(exclusion(p(_, _, _), _, C, Pr)) :- contrainte(C), is_list(Pr).
forme(domaine(p(_, _, _), R, E)) :- is_list(R), memberchk(E, [fixe, ouvert, vide, inchange]).
forme(meme_point(p(_, _, _), p(_, _, _), prefixe_herite(_))).
forme(appariement(_, p(_, _, _), p(_, _, _), vitale(As))) :- is_list(As).
forme(temoin(comp(p(_, _, _)), A)) :- is_list(A).
forme(premisse(_, F)) :- ( F = attestee(_) -> true ; F = postulat(_, _) -> true ; F = hypothese(_, _, _) ).
forme(contradiction(comp(p(_, _, _)), Cs, Pr)) :- is_list(Cs), is_list(Pr).
forme(suspension(p(_, _, _), C, Vs)) :- C = cls(_), contrainte(C), is_list(Vs), Vs \== [], maplist(verbe, Vs).

verbe(verbe_de_changement(N, L, W, S)) :- atom(N), atom(L), atom(W), integer(S).

ancre(cle(K)) :- !, atom(K).
ancre(A) :- atom(A), !.
ancre(As) :- is_list(As), As \== [], maplist(atom, As).

contrainte(cat).
contrainte(trad(p(_, _, _))).
contrainte(cls(p(_, _, _))).
contrainte(cls(L)) :- is_list(L), L = [_, _|_].
contrainte(ac(comp(_), S)) :- is_list(S).

verifier(T) :- ( ground(T), forme(T) -> true ; domain_error(fait_de_typage_libelles, T) ).

ecrire_ressource(Fichier, ressource(V, Ps, DIs, Es, Ds, Ms, As, Ts, Prs, Cs, Sus)) :-
    must_be(atom, Fichier),
    Listes = [[version_typage(V)], Ps, DIs, Es, Ds, Ms, As, Ts, Prs, Cs, Sus],
    maplist([L0, L]>>( must_be(list, L0), maplist(typage_ressource:verifier, L0), sort(L0, L) ), Listes, Triees),
    predicats(Preds),
    maplist([N/A, Faits]>>forall(member(F, Faits), functor(F, N, A)), Preds, Triees),
    current_prolog_flag(pid, Pid), format(atom(Tmp), "~w.~w.tmp", [Fichier, Pid]),
    setup_call_cleanup(
        open(Tmp, write, S, [encoding(utf8)]),
        ( format(S, ":- module(typage_libelles, ~q).~n:- encoding(utf8).~n", [Preds]),
          forall(member(N/A, Preds), format(S, ":- dynamic ~q.~n", [N/A])),
          forall(( member(L, Triees), member(F, L) ), format(S, "~q.~n", [F])) ),
        close(S)),
    rename_file(Tmp, Fichier).

charger_ressource(Base) :-
    must_be(atom, Base),
    directory_file_path(Base, 'typage_libelles.pl', F),
    ( exists_file(F) -> true ; existence_error(file, F) ),
    racine_du_depot(Racine),
    controler_produit(Base, Racine, typage_libelles, Verdict),
    (   Verdict == ok -> true
    ;   Verdict = perime(R),
        maillons_en_chaine([typage_libelles-R], Ch),
        format(string(Texte), "typage_libelles.pl n'a pas été produit par le code et les entrées présents : ~s ; la recalculer : swipl outils/typage/calculer_typage.pl ~w", [Ch, Base]),
        throw(error(index_perime([typage_libelles-R], Texte), context(charger_ressource/1, Texte)))
    ),
    controler_termes(F),
    decharger_ressource,
    load_files(F, [silent(true), imports([])]).

decharger_ressource :-
    (   module_property(typage_libelles, file(F)) -> unload_file(F) ; true ).

controler_termes(F) :-
    predicats(Preds),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), controler_flux(S, Preds, 0), close(S)).

controler_flux(S, Preds, N) :-
    read_term(S, T, [syntax_errors(error)]),
    (   T == end_of_file
    ->  ( N > 0 -> true ; domain_error(ressource_non_vide, typage_libelles) )
    ;   N == 0
    ->  ( T == (:- module(typage_libelles, Preds)) -> true ; domain_error(en_tete_de_typage_libelles, T) ),
        controler_flux(S, Preds, 1)
    ;   T == (:- encoding(utf8)) -> controler_flux(S, Preds, N)
    ;   T = (:- dynamic PI), memberchk(PI, Preds) -> controler_flux(S, Preds, N)
    ;   verifier(T), controler_flux(S, Preds, N)
    ).
