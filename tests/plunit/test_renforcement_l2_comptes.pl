/*  F-28, L2 DURCI (décision L3-27 B) : chaque AFFICHAGE d'un compte de lignes « compilee » passe par la part renforcée, sans donnée.

    SPÉCIFICATION. docs/RENFORCEMENT_SUFFISANTE.md, § 5 ter, L2 : « Tout outil du dépôt qui publie un compte de lignes ou de codes `compilee` le donne en
    deux parts, équivalentes et renforcées (par règle pour les renforcées), avec le total, par le même prédicat (renforcement:part_compilee/2) » ;
    § 2 R7 (« Tout compte de `compilee` se donne en deux parts »). Décision L3-27 B (DECISIONS_ORCHESTRATEUR_LOT3.md, fin du fichier) : « les
    transitions (avant -> après) restent des transitions mais affichent la part renforcée ; le testeur durcit l2_inventaire (chaque affichage, pas une seule
    occurrence par fichier) ». Les attendus viennent de ces textes, jamais des sorties du code testé.

    Le test existant (test_renforcement_limites_spec.pl, groupe l2_inventaire) se contente d'une occurrence de part_compilee ou comptes_de_compilee par
    fichier : il n'est ni modifié ni affaibli. Ce fichier-ci s'y ajoute.

    LA RÈGLE TESTÉE. Dans tout fichier Prolog de outils/ (hors tests), chaque appel format/2,3 qui affiche un compte (une variable définie par
    aggregate_all(count|sum|max|min|bag|set, …), findall/bagof/setof puis length/2, ou une arithmétique sur de tels comptes) calculé sur le statut « compilee »
    (l'atome compilee dans le but compté, ou une variable de statut parcourue par member/memberchk sur une liste qui contient compilee) :
      - ou bien ne se produit pas : le compte est écrit par renforcement:afficher_comptes_de_compilee/2 (ou par ecrire_comptes_de_compilee/6 de
        mesurer_necessaire.pl, qui l'appelle), c'est-à-dire par comptes_de_compilee/2 -> part_compilee/2 : aucun format/2,3 n'affiche alors le compte ;
      - ou bien il est déclaré TRANSITION dans la liste fermée ci-dessous (transition/4), avec sa justification. Toute transition qui ne correspond à
        aucun affichage est une entrée périmée : elle est refusée aussi (la liste ne grossit pas en silence).
    Une variable de statut exclue par une garde « St == compilee -> … ; Autre » (la branche Autre) n'est pas un compte de compilee.

    LIMITES DÉCLARÉES (analyse statique, par clause) : (1) un compte calculé dans une clause et affiché dans une autre n'est pas suivi ; (2) un compte
    passé par la tête de clause n'est pas suivi ; (3) un format dont la chaîne n'est pas un texte littéral est signalé sous « ? » ; (4) seuls les outils
    Prolog sont lus ici (les outils Python ont leurs tests, test_renforcement_limites_impl.pl, groupe l2_python).

    LE DÉTECTEUR est lui-même testé : clauses synthétiques (positifs, négatifs, limites), et deux mutants SUR LE TEXTE RÉEL (un compte de compilee affiché
    directement dans compiler_tout.pl, puis dans mesurer_necessaire.pl), écrits sous un fichier temporaire : le dépôt n'est pas touché.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(prolog_source)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(solution_sequences)).
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(l2c_dossier_des_tests(D)).

l2c_racine_du_depot(R) :- l2c_dossier_des_tests(D), atom_concat(D, '/../..', R0), absolute_file_name(R0, R).

% ================================================================================================================================
% La liste fermée des transitions (justifiées)
% ================================================================================================================================
% transition(+Fichier, +Predicat, +FragmentDuFormat, +Justification)
%
% Chacune est un affichage de compte sur plusieurs statuts, ou sur un état « avant -> après » : ce n'est pas un compte de lignes « compilee » que L2 sépare
% en deux parts. (Les comptes de compilee seuls passent par comptes_de_compilee/2 : ils ne figurent pas ici.)
% Les TRANSITIONS DE COMPILEE (compilee -> partielle, partielle -> compilee) ne figurent pas non plus : elles affichent la part renforcée dans le même format (décision L3-27 B),
% et le détecteur les accepte à ce titre (voir « LA PART RENFORCÉE DITE AVEC LE COMPTE » plus bas), sans liste.

l2c_transition('outils/requetes/compiler_tout.pl', main/0, "lot 2 : ~d lignes portent",
               "compte par RAISON du lot 2 (négation, génitif, absolue, repère, adversaire) sur les trois statuts compilee, partielle et non_prise_en_charge : \c
               ce n'est pas un compte de compilee mais le nombre de lignes qui portent une raison ; une raison du lot 2 rend la ligne partielle, la part \c
               renforcée n'y a pas de sens. Compte inchangé, hors du périmètre de comptes_de_compilee/2 (qui compte les lignes compilee).").
l2c_transition('outils/requetes/compiler_tout.pl', comptes_du_lot3/2, "lot 3 : ~d lignes portent relation_generalisee(_, ~w) (tous statuts)",
               "compte par RAISON du lot 3 (relation_generalisee(_, lieu) et (_, instrument)) sur les trois statuts compilee, partielle et non_prise_en_charge, comme le compte \c
               par raison du lot 2 (décision L3-27 : les comptes par raison, tous statuts, sont des transitions déclarées) : ce n'est pas un compte de compilee mais le nombre \c
               de lignes qui portent une raison ; la part renforcée n'y a pas de sens. Compte inchangé, hors du périmètre de comptes_de_compilee/2.").
l2c_transition('outils/requetes/mesurer_necessaire.pl', effets_/2, "(a) ~w : lignes compilee ou partielle dont Q_n devient aucune",
               "transition avant -> après de la nécessaire (Q_n devient aucune) sur les lignes compilee OU partielle réunies : le compte mêle deux statuts, \c
               il ne dit pas un nombre de lignes compilee ; la décision L3-27 B garde les transitions comme transitions.").
l2c_transition('outils/requetes/mesurer_necessaire.pl', effets_/2, "(b) ~w : sur ~d lignes compilee/partielle",
               "transition avant -> après des clés d'index de Q_n sur les lignes compilee OU partielle réunies : un décompte de clés (ajoutées, retirées, \c
               clauses DNF), non un compte de lignes compilee.").
l2c_transition('outils/requetes/mesurer_necessaire.pl', _, "dont lignes compilee ou partielle",
               "sous-compte « dont » des lignes compilee OU partielle parmi les nécessaires vidées (par cause principale) : mêle deux statuts, \c
               n'est pas un compte de lignes compilee.").

% ================================================================================================================================
% Le détecteur (statique)
% ================================================================================================================================

% les termes d'un fichier (sans commentaires), lus comme les lit l'inventaire de test_renforcement_branchements.pl
l2c_termes_du_fichier(Abs, Termes) :-
    setup_call_cleanup(prolog_open_source(Abs, In), l2c_lire(In, Termes), prolog_close_source(In)).
l2c_lire(In, Termes) :-
    prolog_read_source_term(In, T, _, [syntax_errors(error)]),
    (   T == end_of_file -> Termes = [] ; Termes = [T|R], l2c_lire(In, R) ).

% les clauses (Nom/Arite, Corps) d'une liste de termes ; les variables du corps sont liées à '$VAR'(N) (l'identité des variables survit à findall/3)
l2c_clauses(Termes, Cls) :-
    l2c_clauses_avec_tete(Termes, Cls0), findall(NA-Corps, member(cl(NA, _, Corps), Cls0), Cls).
% cl(Nom/Arite, Tete, Corps) : la tête et le corps partagent leurs variables (liées à '$VAR'(N))
l2c_clauses_avec_tete(Termes, Cls) :-
    findall(cl(NA, H1, Corps),
            ( member(T, Termes), T = (H :- B0), nonvar(H), \+ H = (:- _), \+ H = (_ --> _), l2c_tete(H, NA),
              copy_term(H-B0, H1-Corps, _), numbervars(H1-Corps, 0, _) ),
            Cls).
l2c_tete(M:H, NA) :- !, atom(M), nonvar(H), l2c_tete(H, NA).
l2c_tete(H, N/A) :- callable(H), functor(H, N, A).

l2c_est_var(X) :- nonvar(X), X = '$VAR'(_).

% les définitions de comptes d'un corps : def(Var, Genre, Objet, Origine)
l2c_definitions(Corps, Defs) :-
    findall(def(V, G, O, T),
            ( sub_term(T, Corps), nonvar(T), l2c_definition(T, V, G, O) ),
            Defs0),
    sort(Defs0, Defs).
% Genre : « but » (un nombre : count, sum, max, min), « collecte » (une liste : findall, bagof, setof, bag, set), « liste » (length d'une variable), « expr » (is)
l2c_definition(aggregate_all(Spec, But, V), V, Genre, But) :- l2c_est_var(V), nonvar(Spec), l2c_spec_de_compte(Spec, Genre).
l2c_definition(findall(_, But, V), V, collecte, But) :- l2c_est_var(V).
l2c_definition(bagof(_, But, V), V, collecte, But) :- l2c_est_var(V).
l2c_definition(setof(_, But, V), V, collecte, But) :- l2c_est_var(V).
l2c_definition(length(L, V), V, liste, L) :- l2c_est_var(V), l2c_est_var(L).
l2c_definition(V is E, V, expr, E) :- l2c_est_var(V).
l2c_spec_de_compte(count, but).
l2c_spec_de_compte(sum(_), but).
l2c_spec_de_compte(max(_), but).
l2c_spec_de_compte(min(_), but).
l2c_spec_de_compte(bag(_), collecte).
l2c_spec_de_compte(set(_), collecte).

% une variable est un compte de « compilee » : au moins une de ses définitions l'est (transitivement). Un but ou une collecte compte sur compilee : l'atome compilee dans le but,
% une variable de statut qui parcourt une liste contenant compilee (l2c_but_sur_compilee/3), ou une COLLECTE déjà faite sur compilee (findall imbriqué : la liste d'abord
% filtrée sur compilee, puis recomptée ou refiltrée ; une variable de COMPTE (count, sum…) citée dans un but est un seuil, non une collecte : elle ne compte pas)
l2c_compte_de_compilee(V, Corps, Defs, Vus) :-
    \+ memberchk(V, Vus),
    member(def(V0, Genre, Objet, Origine), Defs), V0 == V,
    (   memberchk(Genre, [but, collecte])
    ->  (   l2c_but_sur_compilee(Objet, Origine, Corps) -> true
        ;   sub_term(W, Objet), l2c_est_var(W), W \== V,
            member(def(W0, collecte, _, DefW), Defs), W0 == W, l2c_visible(DefW, Origine, Corps),
            l2c_compte_de_compilee(W, Corps, Defs, [V|Vus])
        )
    ;   Genre == liste -> l2c_compte_de_compilee(Objet, Corps, Defs, [V|Vus])
    ;   Genre == expr, sub_term(W, Objet), l2c_est_var(W), l2c_compte_de_compilee(W, Corps, Defs, [V|Vus])
    ), !.

% le but compté porte sur le statut compilee : l'atome compilee dans le but, ou une variable de statut du but qui parcourt une liste contenant compilee
l2c_but_sur_compilee(But, Origine, Corps) :-
    (   sub_term(S, But), S == compilee -> true
    ;   sub_term(W, But), l2c_est_var(W),
        sub_term(M, Corps), nonvar(M), ( M = member(W2, L) ; M = memberchk(W2, L) ), W2 == W, nonvar(L), sub_term(C, L), C == compilee,
        l2c_visible(M, Origine, Corps),
        \+ l2c_exclu_par_garde(W, Origine, Corps)
    ), !.
% PORTÉE. Une variable porte le même nom dans deux sous-buts qui ne se partagent rien (deux findall, deux forall d'une même clause) : sa définition ou son parcours (X) n'est
% visible depuis un but (U) que si tout but à portée fermée (findall, bagof, setof, aggregate_all, forall, \+) qui contient X contient aussi U. Sans cela, un findall imbriqué
% suivi à travers un nom réutilisé affiche de faux comptes de compilee.
l2c_visible(X, U, Corps) :-
    \+ ( sub_term(S, Corps), l2c_a_portee_fermee(S), S \== X, l2c_contient(S, X), \+ l2c_contient(S, U) ).
l2c_a_portee_fermee(S) :-
    nonvar(S), compound(S), functor(S, N, A), memberchk(N/A, [findall/3, findall/4, bagof/3, setof/3, aggregate_all/3, aggregate_all/4, forall/2, (\+)/1]).
l2c_contient(S, X) :- sub_term(Y, S), Y == X, !.

% « ( W == compilee -> … ; Else ) » : le compte est dans Else, où W n'est pas compilee
l2c_exclu_par_garde(W, Origine, Corps) :-
    sub_term(I, Corps), nonvar(I), I = (Cond -> _ ; Else), nonvar(Cond), ( Cond = (W1 == compilee) ; Cond = (W1 = compilee) ), W1 == W,
    sub_term(O, Else), O == Origine, !.

% l2c_affichages(+Corps, -Affichages) : les format/2,3 du corps, avec leur chaîne et les variables de leurs arguments
l2c_affichages(Corps, As) :-
    findall(Fmt-Args, ( sub_term(F, Corps), nonvar(F), l2c_format(F, Fmt, Args) ), As0), sort(As0, As).
l2c_format(format(Fmt, Args), Fmt, Args) :- is_list(Args).
l2c_format(format(_, Fmt, Args), Fmt, Args) :- is_list(Args).

l2c_texte(Fmt, T) :- ( string(Fmt) -> T = Fmt ; atom(Fmt) -> atom_string(Fmt, T) ; T = "?" ).

% ------------------------------------------------------------------------------------------------------------------------------------------------------------------
% LA PART RENFORCÉE DITE AVEC LE COMPTE (décision L3-27 B : « les transitions restent des transitions mais affichent la part renforcée »)
% ------------------------------------------------------------------------------------------------------------------------------------------------------------------
% Un format qui affiche un compte de compilee n'est PAS une violation si, dans le MÊME format, la part renforcée de ces lignes est dite par le prédicat de L2, c'est-à-dire :
%   (i)  une variable de PART : la sortie d'un appel à renforcement:part_compilee/2, renforcement:comptes_de_compilee/2 (sa part renforcée, 2e composante de comptes/3), ou d'un
%        prédicat de TEXTE DE PART du même fichier (un prédicat dont une clause appelle l'un de ces prédicats et rend, en dernier argument, la sortie d'un format(string(_), …)) ;
%   (ii) un compte de lignes compilee dont le but porte sur le motif renforcee(_) (le nombre de lignes renforcées parmi les compilee, calculé sur les parts rendues par part_compilee/2) ;
%   (iii) une arithmétique (is) sur une variable de part.
% ET si ce format affiche aussi un compte de compilee qui n'est pas lui-même une variable de part (le total, ou le compte de la transition) : un format qui ne dit que la part, ou que
% le nombre de renforcées, sans le total, reste une violation ; un format qui dit un compte sans part aussi.
% LIMITE DÉCLARÉE : le test ne prouve pas que le compte et la part portent sur les MÊMES lignes (analyse statique par clause) ; il prouve que le format dit une part issue de L2.

% l2c_predicats_de_part(+ClsAvecTete, -NomsArites) : part_compilee/2, comptes_de_compilee/2 et les prédicats de texte de part (point fixe)
l2c_predicats_de_part(Cls, Ps) :- l2c_point_fixe_de_part(Cls, [part_compilee/2, comptes_de_compilee/2], Ps).
l2c_point_fixe_de_part(Cls, Ps0, Ps) :-
    findall(NA, ( member(cl(NA, H, Corps), Cls), \+ memberchk(NA, Ps0), l2c_texte_de_part(H, Corps, Ps0) ), Nouveaux0), sort(Nouveaux0, Nouveaux),
    (   Nouveaux == [] -> Ps = Ps0 ; append(Ps0, Nouveaux, Ps1), l2c_point_fixe_de_part(Cls, Ps1, Ps) ).
l2c_texte_de_part(H, Corps, Ps) :-
    compound(H), H =.. [_|Args], last(Args, Sortie), l2c_est_var(Sortie),
    sub_term(F, Corps), nonvar(F), F = format(Dest, _, _), nonvar(Dest), Dest = string(S), S == Sortie,
    l2c_appelle_un_de(Corps, Ps).
l2c_appelle_un_de(Corps, Ps) :- sub_term(T, Corps), nonvar(T), callable(T), functor(T, N, A), memberchk(N/A, Ps), !.

% l2c_sorties_de_part(+Corps, +Ps, -Sorties) : les variables de part (forme (i)) : la sortie des appels aux prédicats de Ps
l2c_sorties_de_part(Corps, Ps, Sorties) :-
    findall(V, ( sub_term(T, Corps), nonvar(T), callable(T), functor(T, N, A), memberchk(N/A, Ps), l2c_sortie_de_l_appel(T, N, V), l2c_est_var(V) ), Vs0),
    sort(Vs0, Sorties).
l2c_sortie_de_l_appel(T, comptes_de_compilee, V) :- !, arg(2, T, A2), ( A2 = comptes(_, V, _) -> true ; V = A2 ).
l2c_sortie_de_l_appel(T, _, V) :- functor(T, _, A), arg(A, T, V).

% l2c_est_part(+V, +Corps, +Defs, +Contexte) : V est une variable de part (formes (i), (ii) et (iii)) ; Contexte = ctx(Ps, Sorties)
l2c_est_part(V, Corps, Defs, Ctx) :- l2c_est_part(V, Corps, Defs, Ctx, []).
l2c_est_part(V, _, _, ctx(_, Sorties), _) :- memberchk(V, Sorties), !.
l2c_est_part(V, Corps, Defs, Ctx, Vus) :-
    Ctx = ctx(Ps, _),
    \+ memberchk(V, Vus),
    member(def(V0, Genre, Objet, Origine), Defs), V0 == V,
    (   Genre == but, l2c_compte_de_compilee(V, Corps, Defs, []),
        sub_term(T, Objet), nonvar(T), T = renforcee(_),                                                            % (ii) : un compte du motif renforcee(_)…
        sub_term(X, Objet), l2c_est_var(X), member(def(X0, collecte, _, DefX), Defs), X0 == X, l2c_visible(DefX, Origine, Corps),
        l2c_appelle_un_de(DefX, Ps)                                                                                    % … sur une collecte construite avec la part rendue par L2
    ;   Genre == expr, sub_term(W, Objet), l2c_est_var(W), l2c_est_part(W, Corps, Defs, Ctx, [V|Vus])                 % (iii)
    ), !.

% l2c_violation_de_clause(+Ps, +cl(NA, Tete, Corps), -Violation) : Violation = affichage(NA, FormatTexte)
l2c_violation_de_clause(Ps, cl(NA, _, Corps), affichage(NA, Texte)) :-
    l2c_definitions(Corps, Defs), Defs \== [],
    l2c_sorties_de_part(Corps, Ps, Sorties), Ctx = ctx(Ps, Sorties),
    l2c_affichages(Corps, As), member(Fmt-Args, As),
    findall(V, ( member(V, Args), l2c_est_var(V), l2c_compte_de_compilee(V, Corps, Defs, []) ), Comptes), Comptes \== [],
    \+ (   member(W, Args), l2c_est_var(W), l2c_est_part(W, Corps, Defs, Ctx),                                            % une part est dite…
            member(T, Comptes), \+ l2c_est_part(T, Corps, Defs, Ctx) ),                                                  % … avec un compte qui n'est pas lui-même une part
    l2c_texte(Fmt, Texte).

% l2c_violations(+Termes, -Violations) : triées, sans doublon
l2c_violations(Termes, Vs) :-
    l2c_clauses_avec_tete(Termes, Cls), l2c_predicats_de_part(Cls, Ps),
    findall(V, ( member(Cl, Cls), l2c_violation_de_clause(Ps, Cl, V) ), Vs0), sort(Vs0, Vs).

% une violation est-elle déclarée transition ? (Fichier : relatif au dépôt)
l2c_transition_de(Fichier, affichage(NA, Texte), Fragment) :-
    l2c_transition(Fichier, NA0, Fragment, _), ( var(NA0) -> true ; NA0 == NA ), sub_string(Texte, _, _, _, Fragment).

l2c_fichiers_des_outils(Fs) :-
    l2c_racine_du_depot(R), directory_file_path(R, outils, Dir),
    findall(F, directory_member(Dir, F, [recursive(true), extensions([pl])]), Fs0), sort(Fs0, Fs).
l2c_relatif(Abs, Rel) :- l2c_racine_du_depot(R), atom_concat(R, '/', P), atom_concat(P, Rel, Abs).

% toutes les violations des outils : v(FichierRelatif, Affichage)
l2c_violations_des_outils(Vs) :-
    l2c_fichiers_des_outils(Fs),
    findall(v(Rel, V), ( member(F, Fs), l2c_termes_du_fichier(F, Ts), l2c_violations(Ts, Vs0), member(V, Vs0), l2c_relatif(F, Rel) ), Vs).

% ================================================================================================================================
% Les tests
% ================================================================================================================================

:- begin_tests(l2_comptes_affiches).

test(le_detecteur_lit_tous_les_outils_prolog) :-
    l2c_fichiers_des_outils(Fs), assertion(Fs \== []),
    l2c_racine_du_depot(R), directory_file_path(R, 'outils/requetes/compiler_tout.pl', CT), assertion(memberchk(CT, Fs)),
    directory_file_path(R, 'outils/requetes/mesurer_necessaire.pl', MN), assertion(memberchk(MN, Fs)),
    forall(member(F, Fs), ( l2c_termes_du_fichier(F, Ts), assertion(Ts \== []) )).
test(aucun_affichage_d_un_compte_de_compilee_hors_des_transitions_declarees) :-
    % LE TEST DURCI : chaque format/2,3 qui affiche un compte de lignes compilee est déclaré transition (liste fermée), sinon l'outil doit passer
    % par comptes_de_compilee/part_compilee (afficher_comptes_de_compilee)
    l2c_violations_des_outils(Vs),
    findall(v(F, A), ( member(v(F, A), Vs), \+ l2c_transition_de(F, A, _) ), Hors),
    (   Hors == [] -> true
    ;   forall(member(v(F, affichage(NA, T)), Hors), format(user_error, "affichage d'un compte de compilee hors comptes_de_compilee : ~w ~q : ~s~n", [F, NA, T])),
        fail ).
test(chaque_transition_declaree_correspond_a_un_affichage_reel) :-
    % liste fermée sans entrée périmée : une transition qui ne désigne plus rien (ligne retirée, ou passée par comptes_de_compilee) doit être retirée
    l2c_violations_des_outils(Vs),
    findall(F-Fr, ( l2c_transition(F, _, Fr, _), \+ ( member(v(F, A), Vs), l2c_transition_de(F, A, Fr) ) ), Perimees),
    assertion(Perimees == []).
test(chaque_transition_a_une_justification_et_un_fichier_existant) :-
    forall(l2c_transition(F, _, Fr, J),
           (   l2c_racine_du_depot(R), directory_file_path(R, F, Abs), assertion(exists_file(Abs)),
               assertion(string(Fr)), assertion(Fr \== ""),
               assertion(string(J)), string_length(J, N), assertion(N >= 80) )).
test(compiler_tout_n_a_aucun_affichage_direct_d_un_compte_de_compilee_hors_transition) :-
    % le premier outil concerné (R7) : seule la transition du lot 2 (compte par raison) y est tolérée
    l2c_racine_du_depot(R), directory_file_path(R, 'outils/requetes/compiler_tout.pl', F), l2c_termes_du_fichier(F, Ts), l2c_violations(Ts, Vs),
    forall(member(A, Vs), assertion(l2c_transition_de('outils/requetes/compiler_tout.pl', A, _))),
    % et le contrôle de présence : l'affichage par renforcement existe
    read_file_to_string(F, S, [encoding(utf8)]),
    assertion(sub_string(S, _, _, _, "renforcement:afficher_comptes_de_compilee(user_error")).
test(mesurer_necessaire_affiche_les_comptes_de_compilee_par_ecrire_comptes_de_compilee) :-
    % outil de mesure : chaque affichage d'un compte de compilee est celui de ecrire_comptes_de_compilee/6 (qui appelle comptes_de_compilee/2 et
    % afficher_comptes_de_compilee/2) ; le compte brut n'y sert qu'à la vérification du total (Attendu)
    l2c_racine_du_depot(R), directory_file_path(R, 'outils/requetes/mesurer_necessaire.pl', F), read_file_to_string(F, S, [encoding(utf8)]),
    assertion(sub_string(S, _, _, _, "renforcement:comptes_de_compilee(")),
    assertion(sub_string(S, _, _, _, "renforcement:afficher_comptes_de_compilee(")),
    findall(x, sub_string(S, _, _, _, "ecrire_comptes_de_compilee(S, "), Appels), length(Appels, N), assertion(N >= 3).

:- end_tests(l2_comptes_affiches).

% ================================================================================================================================
% Le détecteur : clauses synthétiques
% ================================================================================================================================

% clauses d'essai, lues d'un texte (le texte est du Prolog : ses variables sont celles de la clause)
l2c_lire_texte(Texte, Termes) :-
    split_string(Texte, "", "", [T]), term_string(Cl, T), Termes = [Cl].

l2c_affiches(Texte, Vs) :- l2c_lire_texte(Texte, Ts), l2c_violations(Ts, Vs).

% plusieurs clauses (un fichier d'essai) : une liste de textes, un terme chacun
l2c_affiches_de(Textes, Vs) :- maplist([Tx, Cl]>>term_string(Cl, Tx), Textes, Ts), l2c_violations(Ts, Vs).

:- begin_tests(l2_detecteur).

test(positif_aggregate_all_count_sur_compilee_affiche_par_format3) :-
    l2c_affiches("p(S, Ls) :- aggregate_all(count, member(l(_, compilee), Ls), K), format(S, \"compilee : ~d~n\", [K])", Vs),
    assertion(Vs = [affichage(p/2, "compilee : ~d~n")]).
test(positif_aggregate_all_count_sur_compilee_affiche_par_format2) :-
    l2c_affiches("p(Ls) :- aggregate_all(count, member(l(_, compilee), Ls), K), format(\"~w\", [K])", Vs),
    assertion(Vs = [affichage(p/1, "~w")]).
test(positif_length_d_un_findall_sur_compilee) :-
    l2c_affiches("p(S, Ls) :- findall(N, member(l(N, compilee), Ls), Ns), length(Ns, K), format(S, \"~d\", [K])", Vs),
    assertion(Vs = [affichage(p/2, "~d")]).
test(positif_length_d_un_findall_dont_le_but_a_un_membre_de_liste) :-
    l2c_affiches("p(S, Ls) :- findall(1, ( member(l(St), Ls), memberchk(St, [compilee, partielle]) ), Cp), length(Cp, K), format(S, \"~d\", [K])", Vs),
    assertion(Vs = [affichage(p/2, "~d")]).
test(positif_compte_derive_par_arithmetique) :-
    l2c_affiches("p(S, Ls) :- aggregate_all(count, member(l(compilee), Ls), A), aggregate_all(count, member(l(partielle), Ls), B), T is A + B, format(S, \"~d\", [T])", Vs),
    assertion(Vs = [affichage(p/2, "~d")]).
test(positif_statut_variable_parcourant_une_liste_qui_contient_compilee) :-
    l2c_affiches("p(S, Ls) :- forall(member(St, [compilee, partielle]), ( aggregate_all(count, member(l(St), Ls), K), format(S, \"~w ~d\", [St, K]) ))", Vs),
    assertion(Vs = [affichage(p/2, "~w ~d")]).
test(positif_plusieurs_affichages_dans_un_meme_fichier_sont_tous_vus) :-
    % le durcissement : une occurrence « propre » ne couvre pas les autres
    l2c_affiches("p(S, Ls) :- aggregate_all(count, member(l(compilee), Ls), A), format(S, \"un ~d\", [A]), format(S, \"deux ~d\", [A])", Vs),
    assertion(Vs = [affichage(p/2, "deux ~d"), affichage(p/2, "un ~d")]).
test(positif_meme_avec_comptes_de_compilee_ailleurs_dans_la_clause) :-
    % la présence de renforcement:comptes_de_compilee dans la clause ne rachète pas un affichage direct (c'est le défaut de l'inventaire par fichier)
    l2c_affiches("p(S, Ls) :- renforcement:comptes_de_compilee(Ls, C), renforcement:afficher_comptes_de_compilee(S, C), aggregate_all(count, member(l(compilee), Ls), K), format(S, \"~d\", [K])", Vs),
    assertion(Vs = [affichage(p/2, "~d")]).
test(positif_atome_comme_chaine_de_format) :-
    l2c_affiches("p(S, Ls) :- aggregate_all(count, member(l(compilee), Ls), K), format(S, 'compilee ~d', [K])", Vs),
    assertion(Vs = [affichage(p/2, "compilee ~d")]).
test(negatif_compte_sur_un_autre_statut) :-
    l2c_affiches("p(S, Ls) :- aggregate_all(count, member(l(partielle), Ls), K), format(S, \"~d\", [K])", Vs), assertion(Vs == []).
test(negatif_compte_sans_statut) :-
    l2c_affiches("p(S, Ls) :- length(Ls, K), format(S, \"~d\", [K])", Vs), assertion(Vs == []).
test(negatif_le_compte_de_compilee_n_est_pas_affiche) :-
    % le compte sert à une vérification (Attendu), il n'est pas dans un format
    l2c_affiches("p(S, Ls) :- aggregate_all(count, member(l(compilee), Ls), K), K > 0, format(S, \"fait\", [])", Vs), assertion(Vs == []).
test(negatif_affichage_par_afficher_comptes_de_compilee) :-
    l2c_affiches("p(S, Ls) :- renforcement:comptes_de_compilee(Ls, C), renforcement:afficher_comptes_de_compilee(S, C)", Vs), assertion(Vs == []).
test(negatif_total_derive_de_comptes_de_compilee_sans_but_sur_compilee) :-
    % la somme des deux parts rendues par comptes_de_compilee : le but compté ne mentionne pas compilee
    l2c_affiches("p(S, Ls) :- renforcement:comptes_de_compilee(Ls, comptes(E, R, _)), aggregate_all(sum(N), member(_-N, E), TE), aggregate_all(sum(N), member(_-N, R), TR), T is TE + TR, format(S, \"~d\", [T])", Vs),
    assertion(Vs == []).
test(negatif_la_chaine_compilee_dans_un_texte_n_est_pas_un_compte) :-
    l2c_affiches("p(S) :- format(S, \"lignes compilee ou partielle~n\", [])", Vs), assertion(Vs == []).
test(limite_la_branche_autre_d_une_garde_St_egal_compilee_est_exclue) :-
    l2c_affiches("p(S, Ls) :- forall(member(St, [compilee, partielle]), ( St == compilee -> true ; aggregate_all(count, member(l(St), Ls), K), format(S, \"~w ~d\", [St, K]) ))", Vs),
    assertion(Vs == []).
test(limite_la_branche_alors_d_une_garde_St_egal_compilee_n_est_pas_exclue) :-
    l2c_affiches("p(S, Ls) :- forall(member(St, [compilee, partielle]), ( St == compilee -> aggregate_all(count, member(l(St), Ls), K), format(S, \"~w ~d\", [St, K]) ; true ))", Vs),
    assertion(Vs = [affichage(p/2, "~w ~d")]).
test(limite_une_clause_sans_corps_ou_une_directive_est_ignoree) :-
    l2c_violations([(:- use_module(library(lists))), fait(a), (p --> [a])], Vs), assertion(Vs == []).
test(limite_l_argument_non_variable_n_est_pas_un_compte) :-
    l2c_affiches("p(S, Ls) :- aggregate_all(count, member(l(compilee), Ls), _), format(S, \"~d\", [3])", Vs), assertion(Vs == []).

:- end_tests(l2_detecteur).

% ================================================================================================================================
% Le détecteur : la part renforcée dite avec le compte, et le findall imbriqué (clauses synthétiques)
% ================================================================================================================================

:- begin_tests(l2_detecteur_part_et_imbrication).

% --- la part renforcée dite dans le même format (décision L3-27 B) ---
l2c_texte_de_part("texte_part(Ls, T) :- renforcement:comptes_de_compilee(Ls, comptes(E, R, _)), aggregate_all(sum(N), member(_-N, E), A), aggregate_all(sum(N), member(_-N, R), B), format(string(T), \"~d dont ~d\", [A, B])").

test(positif_transition_qui_dit_la_part_par_un_predicat_de_texte_de_part) :-
    l2c_texte_de_part(TP),
    l2c_affiches_de([TP, "p(S, Z) :- findall(C, member(z(C, compilee), Z), Ls), length(Ls, K), findall(C, member(z(C, _), Z), Tous), texte_part(Tous, P), format(S, \"~d ; ~w\", [K, P])"], Vs),
    assertion(Vs == []).
test(negatif_la_meme_transition_sans_la_part_dans_le_format) :-
    l2c_texte_de_part(TP),
    l2c_affiches_de([TP, "p(S, Z) :- findall(C, member(z(C, compilee), Z), Ls), length(Ls, K), findall(C, member(z(C, _), Z), Tous), texte_part(Tous, _), format(S, \"~d\", [K])"], Vs),
    assertion(Vs == [affichage(p/2, "~d")]).
test(negatif_la_part_est_dite_dans_un_autre_format_de_la_clause) :-
    % la part doit être dans LE MÊME format que le compte
    l2c_texte_de_part(TP),
    l2c_affiches_de([TP, "p(S, Z) :- findall(C, member(z(C, compilee), Z), Ls), length(Ls, K), texte_part(Ls, P), format(S, \"compte ~d\", [K]), format(S, \"part ~w\", [P])"], Vs),
    assertion(Vs == [affichage(p/2, "compte ~d")]).
test(negatif_un_predicat_local_qui_ne_passe_pas_par_comptes_de_compilee_n_est_pas_un_texte_de_part) :-
    l2c_affiches_de(["texte_part(Ls, T) :- aggregate_all(count, member(l(compilee), Ls), A), format(string(T), \"~d\", [A])",
                     "p(S, Z) :- findall(C, member(z(C, compilee), Z), Ls), length(Ls, K), texte_part(Ls, P), format(S, \"~d ; ~w\", [K, P])"], Vs),
    % (le prédicat local lui-même affiche un compte de compilee brut : violation aussi)
    assertion(Vs == [affichage(p/2, "~d ; ~w"), affichage(texte_part/2, "~d")]).
test(negatif_un_predicat_qui_ecrit_sur_un_flux_et_dont_le_dernier_argument_est_une_entree_n_est_pas_un_texte_de_part) :-
    % ecrire_comptes_de_compilee/6 de mesurer_necessaire.pl : écrit sur S, son dernier argument est un compte d'entrée, non une part rendue
    l2c_affiches_de(["ecrire(S, Ls, N) :- renforcement:comptes_de_compilee(Ls, C), renforcement:afficher_comptes_de_compilee(S, C), N = 1",
                     "p(S, Z) :- findall(C, member(z(C, compilee), Z), Ls), length(Ls, K), ecrire(S, Ls, N), format(S, \"~d ; ~w\", [K, N])"], Vs),
    assertion(Vs == [affichage(p/2, "~d ; ~w")]).
test(positif_part_rendue_par_part_compilee_dans_le_but_et_nombre_de_renforcees) :-
    % la forme du lot 3 : les parts d'avant, le nombre de renforcées, le total
    l2c_affiches("p(S, Cs) :- findall(R-Part, ( member(compilation(_, _, _, _, _, compilee, Rs, _), Cs), renforcement:part_compilee(Rs, Part) ), L3), length(L3, NP), aggregate_all(count, member(_-renforcee(_), L3), NR), format(S, \"~d dont ~d renforcees\", [NP, NR])", Vs),
    assertion(Vs == []).
test(positif_pourcentage_derive_du_nombre_de_renforcees) :-
    l2c_affiches("p(S, Cs) :- findall(R-Part, ( member(compilation(_, _, _, _, _, compilee, Rs, _), Cs), renforcement:part_compilee(Rs, Part) ), L3), length(L3, NP), aggregate_all(count, member(_-renforcee(_), L3), NR), Pc is 100.0 * NR / NP, format(S, \"~d : ~1f %\", [NP, Pc])", Vs),
    assertion(Vs == []).
test(negatif_le_motif_renforcee_sans_part_compilee_n_est_pas_une_part_de_L2) :-
    % la part « équivalente » posée à la main : le nombre de renforcées ne vient pas de part_compilee/2
    l2c_affiches("p(S, Cs) :- findall(R-Part, ( member(compilation(_, _, _, _, _, compilee, Rs, _), Cs), Part = equivalente ), L3), length(L3, NP), aggregate_all(count, member(_-renforcee(_), L3), NR), format(S, \"~d dont ~d renforcees\", [NP, NR])", Vs),
    assertion(Vs == [affichage(p/2, "~d dont ~d renforcees")]).
test(negatif_le_nombre_de_renforcees_seul_sans_le_total) :-
    l2c_affiches("p(S, Cs) :- findall(R-Part, ( member(compilation(_, _, _, _, _, compilee, Rs, _), Cs), renforcement:part_compilee(Rs, Part) ), L3), aggregate_all(count, member(_-renforcee(_), L3), NR), format(S, \"~d renforcees\", [NR])", Vs),
    assertion(Vs == [affichage(p/2, "~d renforcees")]).
test(negatif_le_pourcentage_seul_sans_le_total) :-
    l2c_affiches("p(S, Cs) :- findall(R-Part, ( member(compilation(_, _, _, _, _, compilee, Rs, _), Cs), renforcement:part_compilee(Rs, Part) ), L3), length(L3, NP), aggregate_all(count, member(_-renforcee(_), L3), NR), Pc is 100.0 * NR / NP, format(S, \"~1f %\", [Pc])", Vs),
    assertion(Vs == [affichage(p/2, "~1f %")]).
test(limite_declaree_la_part_d_une_autre_liste_est_acceptee) :-
    % LIMITE DÉCLARÉE : le détecteur ne prouve pas que compte et part portent sur les mêmes lignes ; il prouve que le format dit une part issue de L2
    l2c_texte_de_part(TP),
    l2c_affiches_de([TP, "p(S, Z, Autres) :- findall(C, member(z(C, compilee), Z), Ls), length(Ls, K), texte_part(Autres, P), format(S, \"~d ; ~w\", [K, P])"], Vs),
    assertion(Vs == []).

% --- le findall imbriqué (comptes_du_lot3/2 : un compte reconstruit par une collecte refiltrée) ---
test(positif_findall_imbrique_la_collecte_filtree_sur_compilee_puis_recomptee) :-
    l2c_affiches("p(S, Cs) :- findall(N-L, member(compilation(N, L, _, _, _, compilee, _, _), Cs), A), findall(L, member(_-L, A), B), length(B, K), format(S, \"~d\", [K])", Vs),
    assertion(Vs == [affichage(p/2, "~d")]).
test(positif_findall_imbrique_a_trois_niveaux_et_compte_par_aggregate_all) :-
    l2c_affiches("p(S, Cs) :- findall(N-L, member(compilation(N, L, _, _, _, compilee, _, _), Cs), A), findall(L, member(_-L, A), B), findall(X, member(X, B), C), aggregate_all(count, member(_, C), K), format(S, \"~d\", [K])", Vs),
    assertion(Vs == [affichage(p/2, "~d")]).
test(negatif_findall_imbrique_sur_un_autre_statut) :-
    l2c_affiches("p(S, Cs) :- findall(N-L, member(compilation(N, L, _, _, _, partielle, _, _), Cs), A), findall(L, member(_-L, A), B), length(B, K), format(S, \"~d\", [K])", Vs),
    assertion(Vs == []).
test(negatif_un_compte_cite_dans_un_but_est_un_seuil_et_non_une_collecte) :-
    l2c_affiches("p(S, Cs) :- aggregate_all(count, member(compilation(_, _, _, _, _, compilee, _, _), Cs), K), aggregate_all(count, ( member(X, Cs), X = K ), V), format(S, \"~d\", [V])", Vs),
    assertion(Vs == []).
test(limite_un_nom_reutilise_dans_un_autre_forall_n_est_pas_une_collecte_visible) :-
    % la variable A de la seconde clause du forall n'est pas la collecte du premier : portée fermée (le défaut des 2 faux comptes de mesurer_necessaire.pl)
    l2c_affiches("p(S, Cs) :- forall(member(L, [en, fr]), findall(N, member(compilation(N, L, _, _, _, compilee, _, _), Cs), A)), forall(member(L, [en, fr]), ( findall(N, member(compilation(N, L, _, _, _, partielle, _, _), A), B), length(B, K), format(S, \"~d\", [K]) ))", Vs),
    assertion(Vs == []).
test(temoin_de_la_limite_precedente_sans_portee_fermee_la_collecte_est_visible) :-
    l2c_affiches("p(S, Cs) :- findall(N, member(compilation(N, _, _, _, _, compilee, _, _), Cs), A), forall(member(L, [en, fr]), ( findall(N, member(compilation(N, L, _, _, _, partielle, _, _), A), B), length(B, K), format(S, \"~d\", [K]) ))", Vs),
    assertion(Vs == [affichage(p/2, "~d")]).
test(limite_un_statut_variable_parcouru_dans_un_autre_findall_n_est_pas_visible) :-
    % le cas « nécessaires vidées » de mesurer_necessaire.pl : St est parcouru par memberchk(St, [compilee, partielle]) dans le SECOND findall seulement
    l2c_affiches("p(S, Ms) :- findall(C-St, member(m(C, St), Ms), Vs), findall(C, member(C-_, Vs), C0), length(C0, T), format(S, \"un ~d\", [T]), findall(1, ( member(m(_, St), Ms), memberchk(St, [compilee, partielle]) ), Cp), length(Cp, NCp), format(S, \"deux ~d\", [NCp])", Vs),
    assertion(Vs == [affichage(p/2, "deux ~d")]).

:- end_tests(l2_detecteur_part_et_imbrication).

% ================================================================================================================================
% Le détecteur sur le TEXTE RÉEL muté (fichier temporaire ; le dépôt n'est pas touché)
% ================================================================================================================================

l2c_viole_apres_remplacement(Rel, Ancien, Nouveau, Vs) :-
    l2c_racine_du_depot(R), directory_file_path(R, Rel, Abs),
    read_file_to_string(Abs, S, [encoding(utf8)]),
    (   sub_string(S, B, _, A, Ancien) -> true ; throw(erreur_de_test(texte_a_remplacer_absent(Ancien))) ),
    sub_string(S, 0, B, _, Avant), sub_string(S, _, A, 0, Apres),
    string_concat(Avant, Nouveau, T1), string_concat(T1, Apres, T),
    tmp_file(l2c_mutant, Base), atom_concat(Base, '.pl', F),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), write(O, T), close(O)),
    setup_call_cleanup(true, ( l2c_termes_du_fichier(F, Ts), l2c_violations(Ts, Vs) ), delete_file(F)).

:- begin_tests(l2_detecteur_sur_texte_reel).

test(temoin_le_texte_reel_non_mute_ne_donne_que_les_transitions_declarees_de_compiler_tout) :-
    % exactement deux affichages, tous deux des comptes PAR RAISON sur trois statuts (lot 2 et lot 3) ; les transitions compilee -> partielle, qui disent la part renforcée,
    % ne sont pas des violations
    l2c_racine_du_depot(R), directory_file_path(R, 'outils/requetes/compiler_tout.pl', F), l2c_termes_du_fichier(F, Ts), l2c_violations(Ts, Vs),
    Vs = [affichage(comptes_du_lot3/2, T3), affichage(main/0, T2)],
    assertion(sub_string(T3, _, _, _, "lot 3 : ~d lignes portent relation_generalisee")),
    assertion(sub_string(T2, _, _, _, "lot 2 : ~d lignes portent")).
test(temoin_la_transition_du_lot_3_dit_la_part_renforcee_et_n_est_pas_une_violation) :-
    l2c_racine_du_depot(R), directory_file_path(R, 'outils/requetes/compiler_tout.pl', F), l2c_termes_du_fichier(F, Ts), l2c_violations(Ts, Vs),
    \+ ( member(affichage(_, T), Vs), sub_string(T, _, _, _, "passent a partielle") ),
    read_file_to_string(F, S, [encoding(utf8)]),
    assertion(sub_string(S, _, _, _, "lignes compilee passent a partielle")),
    assertion(sub_string(S, _, _, _, "renforcement:part_compilee(RsAvant, Part)")).
test(mutant_lot_3_la_transition_sans_sa_part_renforcee_est_signalee) :-
    % le compte de la transition reste, sa part (renforcées, pourcentage) est retirée du format : le détecteur la voit (le findall imbriqué est suivi)
    l2c_viole_apres_remplacement('outils/requetes/compiler_tout.pl', "[NP, ParLangue, NRenf, PartRenf]", "[NP, ParLangue, 0, 0.0]", Vs),
    assertion(( member(affichage(comptes_du_lot3/2, T), Vs), sub_string(T, _, _, _, "lignes compilee passent a partielle") )).
test(mutant_lot_3_la_part_n_est_plus_rendue_par_part_compilee_est_signalee) :-
    l2c_viole_apres_remplacement('outils/requetes/compiler_tout.pl', "renforcement:part_compilee(RsAvant, Part)", "Part = equivalente", Vs),
    assertion(( member(affichage(comptes_du_lot3/2, T), Vs), sub_string(T, _, _, _, "lignes compilee passent a partielle") )).
test(mutant_lot_3_le_findall_imbrique_seul_sans_part_est_signale_comme_compte_de_compilee) :-
    % le compte par findall imbriqué : sans la part, le format n'est plus accepté même si le compte vient d'une collecte reconstruite
    l2c_viole_apres_remplacement('outils/requetes/compiler_tout.pl',
        "format(user_error, \"lot 3 : ~d lignes compilee passent a partielle (roles-langue : nombre) : ~q ; dont ~d renforcees avant (part renforcee : ~1f %)~n\", [NP, ParLangue, NRenf, PartRenf])",
        "format(user_error, \"lot 3 : ~d lignes compilee passent a partielle (roles-langue : nombre) : ~q~n\", [NP, ParLangue])",
        Vs),
    assertion(( member(affichage(comptes_du_lot3/2, T), Vs), sub_string(T, _, _, _, "lignes compilee passent a partielle") )).
test(mutant_compiler_tout_un_compte_de_compilee_affiche_a_la_place_de_la_part_renforcee) :-
    % on remplace l'affichage des deux parts par un format de compte brut
    l2c_viole_apres_remplacement('outils/requetes/compiler_tout.pl',
        "renforcement:afficher_comptes_de_compilee(user_error, Comptes)",
        "( aggregate_all(count, member(compilation(_, _, _, _, _, compilee, _, _), Cs), NCmp), format(user_error, \"compilee : ~d~n\", [NCmp]) ), Comptes = Comptes",
        Vs),
    assertion(memberchk(affichage(main/0, "compilee : ~d~n"), Vs)),
    \+ ( member(V, Vs), l2c_transition_de('outils/requetes/compiler_tout.pl', V, _), V = affichage(_, "compilee : ~d~n") ).
test(mutant_mesurer_necessaire_un_compte_brut_remplace_ecrire_comptes_de_compilee) :-
    l2c_viole_apres_remplacement('outils/requetes/mesurer_necessaire.pl',
        "ecrire_comptes_de_compilee(S, \"  statut compilee :\", \"    \", L, CsC, KC0)",
        "format(S, \"  statut compilee : ~d~n\", [KC0])",
        Vs),
    assertion(memberchk(affichage(_, "  statut compilee : ~d~n"), Vs)).
test(mutant_mesurer_necessaire_la_famille_affiche_le_compte_brut) :-
    l2c_viole_apres_remplacement('outils/requetes/mesurer_necessaire.pl',
        "ecrire_comptes_de_compilee(S, \"    dont compilee :\", \"      \", L, CsC, KC0)",
        "format(S, \"    dont compilee : ~d~n\", [KC0])",
        Vs),
    assertion(memberchk(affichage(_, "    dont compilee : ~d~n"), Vs)).

test(mutant_mesurer_necessaire_sans_la_garde_le_compte_par_statut_est_un_compte_de_compilee) :-
    % la branche « statut ~w : ~d » n'est pas un compte de compilee GRÂCE à la garde « St == compilee -> … ; Autre » : sans elle (garde sur un autre statut),
    % le même format affiche le compte du statut compilee et le détecteur le voit
    l2c_viole_apres_remplacement('outils/requetes/mesurer_necessaire.pl', "(   St == compilee", "(   St == partielle", Vs),
    assertion(memberchk(affichage(_, "  statut ~w : ~d~n"), Vs)).
test(temoin_mesurer_necessaire_non_mute_ne_montre_pas_le_compte_par_statut) :-
    l2c_racine_du_depot(R), directory_file_path(R, 'outils/requetes/mesurer_necessaire.pl', F), l2c_termes_du_fichier(F, Ts), l2c_violations(Ts, Vs),
    assertion(\+ memberchk(affichage(_, "  statut ~w : ~d~n"), Vs)).

:- end_tests(l2_detecteur_sur_texte_reel).
