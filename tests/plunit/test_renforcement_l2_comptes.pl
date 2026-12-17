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

l2c_transition('outils/requetes/compiler_tout.pl', main/0, "lot 2 : ~d lignes portent",
               "compte par RAISON du lot 2 (négation, génitif, absolue, repère, adversaire) sur les trois statuts compilee, partielle et non_prise_en_charge : \c
               ce n'est pas un compte de compilee mais le nombre de lignes qui portent une raison ; une raison du lot 2 rend la ligne partielle, la part \c
               renforcée n'y a pas de sens. Compte inchangé, hors du périmètre de comptes_de_compilee/2 (qui compte les lignes compilee).").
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
    findall(NA-Corps,
            ( member(T, Termes), T = (H :- B0), nonvar(H), \+ H = (:- _), \+ H = (_ --> _), l2c_tete(H, NA),
              copy_term(B0, Corps, _), numbervars(Corps, 0, _) ),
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
l2c_definition(aggregate_all(Spec, But, V), V, but, But) :- l2c_est_var(V), nonvar(Spec), l2c_spec_de_compte(Spec).
l2c_definition(findall(_, But, V), V, but, But) :- l2c_est_var(V).
l2c_definition(bagof(_, But, V), V, but, But) :- l2c_est_var(V).
l2c_definition(setof(_, But, V), V, but, But) :- l2c_est_var(V).
l2c_definition(length(L, V), V, liste, L) :- l2c_est_var(V), l2c_est_var(L).
l2c_definition(V is E, V, expr, E) :- l2c_est_var(V).
l2c_spec_de_compte(count).
l2c_spec_de_compte(sum(_)).
l2c_spec_de_compte(max(_)).
l2c_spec_de_compte(min(_)).
l2c_spec_de_compte(bag(_)).
l2c_spec_de_compte(set(_)).

% une variable est un compte de « compilee » : au moins une de ses définitions l'est (transitivement)
l2c_compte_de_compilee(V, Corps, Defs, Vus) :-
    \+ memberchk(V, Vus),
    member(def(V0, Genre, Objet, Origine), Defs), V0 == V,
    (   Genre == but -> l2c_but_sur_compilee(Objet, Origine, Corps)
    ;   Genre == liste -> l2c_compte_de_compilee(Objet, Corps, Defs, [V|Vus])
    ;   Genre == expr, sub_term(W, Objet), l2c_est_var(W), l2c_compte_de_compilee(W, Corps, Defs, [V|Vus])
    ), !.

% le but compté porte sur le statut compilee : l'atome compilee dans le but, ou une variable de statut du but qui parcourt une liste contenant compilee
l2c_but_sur_compilee(But, Origine, Corps) :-
    (   sub_term(S, But), S == compilee -> true
    ;   sub_term(W, But), l2c_est_var(W),
        sub_term(M, Corps), nonvar(M), ( M = member(W2, L) ; M = memberchk(W2, L) ), W2 == W, nonvar(L), sub_term(C, L), C == compilee,
        \+ l2c_exclu_par_garde(W, Origine, Corps)
    ), !.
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

% l2c_violations_clause(+NA-Corps, -Violation) : Violation = affichage(NA, FormatTexte, Variable)
l2c_violation_de_clause(NA-Corps, affichage(NA, Texte)) :-
    l2c_definitions(Corps, Defs), Defs \== [],
    l2c_affichages(Corps, As), member(Fmt-Args, As),
    member(V, Args), l2c_est_var(V),
    l2c_compte_de_compilee(V, Corps, Defs, []),
    l2c_texte(Fmt, Texte).

% l2c_violations(+Termes, -Violations) : triées, sans doublon
l2c_violations(Termes, Vs) :-
    l2c_clauses(Termes, Cls),
    findall(V, ( member(Cl, Cls), l2c_violation_de_clause(Cl, V) ), Vs0), sort(Vs0, Vs).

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
    l2c_racine_du_depot(R), directory_file_path(R, 'outils/requetes/compiler_tout.pl', F), l2c_termes_du_fichier(F, Ts), l2c_violations(Ts, Vs),
    assertion(Vs = [affichage(main/0, _)]).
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
