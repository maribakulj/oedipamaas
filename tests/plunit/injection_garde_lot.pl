/*  Auxiliaire de test_garde_parallele_chaine_ci.pl (pas un test) : la commande publique, en série (socle/commande.pl) ou en lot
    parallèle (socle/commande_parallele.pl), avec des fautes injectées de l'extérieur dans un document désigné. Le code de production
    n'a aucun crochet pour les fautes ; le point d'essai `lot_parallele:avant_document/2` (tests seulement, docs/LOT_PARALLELE.md)
    sert à perdre un fils.

    Variables d'environnement :
      ARBRE     racine du dépôt ;
      MODE      serie | parallele ;
      FAUTES    liste de termes faute(Point, Id, Action) :
                  Point  : usages (usages_du_document/4), declaration (avec_declaration/3), lecture (lecture_du_document/4),
                           document (document_du_calcul/9), validation (valider_ligne/4), titre (declaration_de_titre/2),
                           fils (le fils qui code le document est tué, à chaque tentative : lot parallèle seulement) ;
                  Action : lever | echouer ;
                une faute de `validation` n'agit qu'une fois par processus : la ligne de remplacement de la garde repasse par
                valider_ligne/4. Les autres sont permanentes, comme les contre-exemples de la revue ;
      JOURNAL   fichier : injecte(Point, Id, Pid) à chaque faute déclenchée, et pilote(Pid) au démarrage.  */
:- use_module(library(prolog_wrap)).
:- use_module(library(lists)).
:- initialization(main, main).

:- dynamic faute/3, deja/2.

main :-
    getenv('ARBRE', A), getenv('MODE', Mode), getenv('FAUTES', Texte),
    term_to_atom(Fautes, Texte),
    forall(member(F, Fautes), assertz(F)),
    ( Mode == parallele -> Point = lot_parallele ; Point = oedipamaas ),
    atomic_list_concat([A, '/oedipamaas/socle/', Point], Fichier), use_module(Fichier),
    ( Point == oedipamaas -> true ; atom_concat(A, '/oedipamaas/socle/oedipamaas', F0), use_module(F0, []) ),
    current_prolog_flag(pid, Pid), noter(pilote(Pid)),
    forall(faute(P, _, _), poser(P)),
    current_prolog_flag(argv, Argv),
    Point:main(Argv).

noter(E) :-
    getenv('JOURNAL', J),
    setup_call_cleanup(open(J, append, S, [encoding(utf8)]), format(S, "~q.~n", [E]), close(S)).

poser(P) :- deja(pose, P), !.
poser(P) :- assertz(deja(pose, P)), envelopper(P).

envelopper(usages) :-
    wrap_predicate(oedipamaas:usages_du_document(Doc, _, _, _), injection_lot, W, user:agir(usages, Doc, W)).
envelopper(declaration) :-
    wrap_predicate(oedipamaas:avec_declaration(Doc, _, _), injection_lot, W, user:agir(declaration, Doc, W)).
envelopper(titre) :-
    wrap_predicate(oedipamaas:declaration_de_titre(Doc, _), injection_lot, W, user:agir(titre, Doc, W)).
envelopper(lecture) :-
    wrap_predicate(oedipamaas:lecture_du_document(_, Doc, _, _), injection_lot, W, user:agir(lecture, Doc, W)).
envelopper(document) :-
    wrap_predicate(oedipamaas:document_du_calcul(_, _, Doc, _, _, _, _, _, _), injection_lot, W, user:agir(document, Doc, W)).
envelopper(validation) :-
    wrap_predicate(oedipamaas:valider_ligne(_, _, L0, _), injection_lot, W, user:agir(validation, L0, W)).
envelopper(fils) :-
    use_module(library(unix)),
    assertz((lot_parallele:avant_document(Nom, _) :- user:tuer_si_vise(Nom))).

tuer_si_vise(Nom) :-
    (   faute(fils, Id, _), format(string(S), "~q (", [Id]), sub_string(Nom, 0, _, _, S)
    ->  current_prolog_flag(pid, P), noter(injecte(fils, Id, P)), unix:kill(P, kill), sleep(5)
    ;   true
    ).

agir(Point, Sujet, W) :-
    (   is_dict(Sujet), ( get_dict(id, Sujet, Id) -> true ; get_dict(document, Sujet, Id) ),
        faute(Point, Id, Action),
        \+ ( Point == validation, deja(Point, Id) )
    ->  assertz(deja(Point, Id)),
        current_prolog_flag(pid, P), noter(injecte(Point, Id, P)),
        fauter(Action, Point)
    ;   call(W)
    ).

% le contexte est clos : le message ne dépend pas d'une pile remplie au moment de la capture
fauter(lever, Point) :- throw(error(domain_error(injection_lot, Point), context(injection/0, point))).
fauter(echouer, _) :- fail.
