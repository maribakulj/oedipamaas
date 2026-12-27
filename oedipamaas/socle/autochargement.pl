/*  Aucun autochargement sous le délai d'un document (docs/AUTOCHARGEMENT_DELAI.md).

    Le défaut. SWI-Prolog autocharge une bibliothèque au premier appel d'un prédicat non importé. Si call_with_time_limit/3 (le délai
    ou la garde d'un document) interrompt cet autochargement, le prédicat reste « inconnu » jusqu'à la fin du processus : les documents
    suivants passent en erreur, ou le lot est perdu.

    La solution. Avant le premier document, les prédicats que le code du dépôt peut appeler sont RÉSOLUS comme le ferait leur premier
    appel. Aucun but n'est appelé : les clauses sont lues (clause/2) et chaque but est résolu par predicate_property(M:But, defined), qui
    autocharge un prédicat non défini et autochargeable. Le parcours, pour chaque clause d'un prédicat défini localement dans un fichier
    sous la racine :
      - le corps est parcouru comme un but dans le module du prédicat ; M2:But change de module ; un but variable ne dit rien ;
      - les arguments des méta-prédicats (meta_predicate) sont parcourus : une spécification entière N comme une fermeture à N
        arguments ajoutés, ^ comme un but dont les V^ sont retirés, // comme un corps de DCG étendu de 2 arguments (approximation) ;
      - tout terme lambda, où qu'il soit dans la tête ou le corps, voit son corps parcouru comme un but, et son opérateur (>> ou /, à
        toutes les arités que library(yall) exporte) résolu : la lambda interprétée appelle yall:'>>'/N, qui serait autochargé à
        son premier appel.
    Les modules de données de la base (hors du dépôt) ne sont pas parcourus.

    Le témoin. Un appel à un prédicat non défini fait pendant qu'un délai de document est actif est compté et signalé sur la sortie
    d'erreur (user:exception/3 ci-dessous, qui échoue ensuite : SWI-Prolog traite l'appel comme d'habitude). Une interrogation
    predicate_property/2 sur un prédicat non défini passe par le même crochet mais n'est pas un appel : elle n'est pas comptée.

    Ne pas appeler resoudre_autochargements au chargement d'un module : charger des bibliothèques à ce moment pourrait changer la
    compilation des fichiers chargés ensuite (l'expansion de library(yall) est globale).  */
:- module(autochargement,
          [ resoudre_autochargements/0,
            resoudre_autochargements/1,      % +Racine (dossier absolu)
            autochargements_sous_delai/1     % -N
          ]).
:- encoding(utf8).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(lists)).
:- use_module(empreinte_code, [racine_du_depot/1]).

:- dynamic deja_resolu/0.        % resoudre_autochargements/0 a abouti dans ce processus
:- dynamic resolu/3.             % resolu(M, Nom, Arite) : les prédicats déjà résolus par le parcours en cours

% resoudre_autochargements : le parcours du dépôt, une fois par processus
resoudre_autochargements :-
    (   deja_resolu -> true
    ;   racine_du_depot(Racine),
        predicats_sous(Racine, Predicats),
        (   Predicats == []
        ->  throw(error(existence_error(predicats_du_depot, Racine),
                        context(resoudre_autochargements/0, 'aucun prédicat chargé depuis le dépôt : rien n''a été résolu')))
        ;   true
        ),
        resoudre_predicats(Predicats),
        assertz(deja_resolu)
    ).

% resoudre_autochargements(+Racine) : le même parcours, sans drapeau, limité aux prédicats dont le fichier source est sous Racine
resoudre_autochargements(Racine) :-
    must_be(atom, Racine),
    (   is_absolute_file_name(Racine) -> true ; domain_error(dossier_absolu, Racine) ),
    (   exists_directory(Racine) -> true ; existence_error(directory, Racine) ),
    predicats_sous(Racine, Predicats),
    resoudre_predicats(Predicats).

% les prédicats définis localement (ni importés, ni étrangers, au moins une clause) dont le fichier source est sous Racine
predicats_sous(Racine, Predicats) :-
    (   atom_concat(_, '/', Racine) -> Prefixe = Racine ; atom_concat(Racine, '/', Prefixe) ),
    findall(M:H, predicat_sous(Prefixe, M, H), Predicats).

predicat_sous(Prefixe, M, H) :-
    current_module(M),
    predicate_property(M:H, file(F)),
    sub_atom(F, 0, _, _, Prefixe),
    \+ predicate_property(M:H, imported_from(_)),
    \+ predicate_property(M:H, foreign),
    predicate_property(M:H, number_of_clauses(N)), N > 0.

resoudre_predicats(Predicats) :-
    setup_call_cleanup(retractall(resolu(_, _, _)),
                       maplist(parcourir_predicat, Predicats),
                       retractall(resolu(_, _, _))).

parcourir_predicat(M:H) :-
    forall(clause(M:H, Corps), parcourir_clause(M, H, Corps)).

parcourir_clause(M, Tete, Corps) :-
    but(Corps, M),
    lambdas_du_terme(Tete, M),
    lambdas_du_terme(Corps, M).

% but(+But, +Module) : résout But dans Module et parcourt ses méta-arguments, sans rien appeler
but(But, _) :- var(But), !.
but(M2:But, _) :- !, ( atom(M2) -> but(But, M2) ; true ).
but(But, M) :- lambda(But, Corps, Ajoutes), !, resoudre_operateur(M, But), fermeture(Corps, Ajoutes, M).
but(But, M) :- ( atom(But) ; compound(But), \+ is_dict(But) ), !, resoudre_but(M, But), meta_arguments(M, But).
but(_, _).

% fermeture(+Fermeture, +N, +Module) : la fermeture appelée avec N arguments de plus
fermeture(F, _, _) :- var(F), !.
fermeture(M2:F, N, _) :- !, ( atom(M2) -> fermeture(F, N, M2) ; true ).
fermeture(F, N, M) :- ( atom(F) ; compound(F), \+ is_dict(F) ), !, etendre(F, N, But), but(But, M).
fermeture(_, _, _).

etendre(F, 0, F) :- !.
etendre(F, N, But) :-
    length(Nouveaux, N),
    (   atom(F) -> compound_name_arguments(But, F, Nouveaux)
    ;   compound_name_arguments(F, Nom, Args0), append(Args0, Nouveaux, Args), compound_name_arguments(But, Nom, Args)
    ).

meta_arguments(M, But) :-
    (   compound(But),
        compound_name_arity(But, Nom, Arite),
        compound_name_arity(Tete, Nom, Arite),
        predicate_property(M:Tete, meta_predicate(Specification))
    ->  compound_name_arguments(But, _, Args),
        compound_name_arguments(Specification, _, Specs),
        maplist(meta_argument(M), Specs, Args)
    ;   true
    ).

meta_argument(M, Spec, Arg) :-
    (   integer(Spec) -> fermeture(Arg, Spec, M)
    ;   Spec == (^) -> sans_chapeaux(Arg, M)
    ;   Spec == (//) -> fermeture(Arg, 2, M)
    ;   true
    ).

sans_chapeaux(But, _) :- var(But), !.
sans_chapeaux(M2:But, _) :- !, ( atom(M2) -> sans_chapeaux(But, M2) ; true ).
sans_chapeaux(_^But, M) :- !, sans_chapeaux(But, M).
sans_chapeaux(But, M) :- but(But, M).

% lambda(+Terme, -Corps, -Ajoutes) : Terme est une lambda (les formes de library(yall), et \X^Corps de library(lambda)) ; Corps est
% appelé avec Ajoutes arguments de plus : ceux que les paramètres de la lambda ne prennent pas
lambda(Terme, Corps, Ajoutes) :-
    compound(Terme), \+ is_dict(Terme),
    compound_name_arguments(Terme, Nom, Arguments),
    lambda_(Nom, Arguments, Corps, Ajoutes).

lambda_('>>', [Parametres, Corps|Args], Corps, Ajoutes) :-
    nonvar(Parametres), liste_des_parametres(Parametres, Liste),
    length(Args, NArgs), length(Liste, NParametres), Ajoutes is max(0, NArgs - NParametres).
lambda_(/, [Libres, Corps|Args], Corps, Ajoutes) :-
    variables_libres(Libres), length(Args, Ajoutes).
lambda_(\, [Abstraction|Args], Corps, Ajoutes) :-
    nonvar(Abstraction), Abstraction = _^_,
    abstraction(Abstraction, 0, Corps, NParametres),
    length(Args, NArgs), Ajoutes is max(0, NArgs - NParametres).

liste_des_parametres(Libres/Liste, Liste) :- !, variables_libres(Libres), is_list(Liste).
liste_des_parametres(Liste, Liste) :- is_list(Liste).

variables_libres(Libres) :- nonvar(Libres), ( Libres = {_} -> true ; Libres == {} ).

abstraction(T, N, T, N) :- var(T), !.
abstraction(_^T, N0, Corps, N) :- !, N1 is N0 + 1, abstraction(T, N1, Corps, N).
abstraction(T, N, T, N).

% lambdas_du_terme(+Terme, +Module) : toute lambda de Terme, où qu'elle soit (une lambda rangée dans une variable puis appelée)
lambdas_du_terme(T, _) :- \+ compound(T), !.
lambdas_du_terme(M2:T, _) :- atom(M2), !, lambdas_du_terme(T, M2).
lambdas_du_terme(T, M) :-
    (   lambda(T, Corps, Ajoutes) -> resoudre_operateur(M, T), fermeture(Corps, Ajoutes, M) ; true ),
    compound_name_arguments(T, _, Args),
    maplist(lambdas_dans(M), Args).

lambdas_dans(M, T) :- lambdas_du_terme(T, M).

% l'opérateur d'une lambda : >> et / à toutes les arités de library(yall) (l'arité d'appel d'une lambda rangée n'est pas connue ici)
resoudre_operateur(M, Terme) :-
    compound_name_arity(Terme, Nom, Arite),
    (   ( Nom == '>>' ; Nom == (/) )
    ->  forall(between(2, 9, A), resoudre(M, Nom, A))
    ;   resoudre(M, Nom, Arite)
    ).

resoudre_but(M, But) :-
    (   atom(But) -> Nom = But, Arite = 0 ; compound_name_arity(But, Nom, Arite) ),
    resoudre(M, Nom, Arite).

% resoudre(+M, +Nom, +Arite) : ce que ferait le premier appel (autochargement d'un prédicat non défini), une fois par parcours
resoudre(M, Nom, Arite) :-
    (   resolu(M, Nom, Arite) -> true
    ;   assertz(resolu(M, Nom, Arite)),
        functor(Tete, Nom, Arite),
        catch(ignore(predicate_property(M:Tete, defined)), E, resolution_impossible(M:Nom/Arite, E))
    ).

% une erreur de résolution n'est jamais silencieuse : elle nomme le prédicat, et le parcours continue
resolution_impossible(_, E) :- ( E = unwind(_) ; E == '$aborted' ), !, throw(E).
resolution_impossible(PI, E) :-
    print_message(warning, format("résolution des autochargements : ~q non résolu : ~q", [PI, E])).

% --- Le témoin -----------------------------------------------------------------------------------------------------------

% autochargements_sous_delai(-N) : les appels à un prédicat non défini faits sous un délai de document actif, depuis le début du processus
autochargements_sous_delai(N) :-
    flag(autochargements_sous_delai, N0, N0), N = N0.

signaler_sous_delai(PI) :-
    flag(autochargements_sous_delai, N, N + 1),
    print_message(warning,
                  format("appel à un prédicat non défini sous le délai d'un document : ~q (le délai peut interrompre son autochargement)",
                         [PI])).

% interrogation(+Cadre) : le crochet (cadre de user:exception/3) a été appelé pour une interrogation predicate_property/2, et non pour un
% appel. SWI-Prolog passe par le même gestionnaire dans les deux cas ; l'appelant du gestionnaire les distingue. Les interrogations ne
% sont pas des appels : elles ne sont ni comptées ni signalées. Les compter signalerait des centaines de fois les gardes du noyau
% (predicate_property(K:retenu(_,_,_), defined)), et l'avertissement, dont l'impression interroge elle-même predicate_property/2 sur le
% prédicat en cours d'autochargement, rappellerait le crochet sans fin (constaté avec SWI-Prolog 11.0.3). Si une autre version de
% SWI-Prolog nommait autrement ces appelants, les interrogations seraient comptées : l'écart serait visible, pas silencieux.
interrogation(Cadre) :-
    prolog_frame_attribute(Cadre, parent, Gestionnaire),
    prolog_frame_attribute(Gestionnaire, parent, Appelant),
    prolog_frame_attribute(Appelant, predicate_indicator, Indicateur),
    memberchk(Indicateur, ['$syspreds':property_predicate/2, '$syspreds':define_or_generate/1]).

:- multifile user:exception/3.

% compte et signale un appel, puis échoue : le traitement ordinaire de SWI-Prolog s'applique (autochargement ou existence_error)
user:exception(undefined_predicate, PI, _) :-
    nb_current(delai_actif, true),
    prolog_current_frame(Cadre),
    \+ interrogation(Cadre),
    signaler_sous_delai(PI),
    fail.
