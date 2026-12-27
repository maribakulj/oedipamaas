/*  F-28, R3 FINAL (décision L3-27 C) : le contrôle R3 des raisons FINALES d'une liste de compilations, sans donnée.

    SPÉCIFICATION. docs/RENFORCEMENT_SUFFISANTE.md, § 2 R3 (une note renforcee(R) hors registre est une erreur nommée, jamais un repli) et la
    décision L3-27 C (/home/user/donnees/etudes/compilation_A_1412/lot3_detecteurs/DECISIONS_ORCHESTRATEUR_LOT3.md, fin du fichier) :
      - renforcement:controler_compilations(+Liste) applique renforcement:controler_raisons/1 aux raisons de chaque compilation/8 ; une raison
        renforcee(R) avec R hors registre lève error(renforcement(regle_hors_registre(R)), _) ; un élément qui n'est pas compilation/8 est une
        erreur de type ; une liste sans renforcee hors registre réussit sans rien lier ;
      - outils/requetes/compiler_tout.pl : ce contrôle porte sur la liste FINALE (après la dernière étape d'ensemble : corriger_voisinage,
        corriger_defauts, corriger_lot2, puis celles des lots suivants) et PRÉCÈDE l'ouverture du fichier de l'index ;
      - requetes_iconclass:compiler_avec_voisins/3 : il suit la dernière étape d'ensemble et précède le rendu.
    Les attendus viennent de cette spécification, jamais des sorties du code testé. Le code n'est lu que pour ses noms et ses signatures.

    LES GROUPES.
      r3final_unitaire        controler_compilations/1 : liste vide, registre vide sans renforcee, renforcee(hors_registre), non-compilation (type),
                              plusieurs lignes dont une fautive, règle inscrite (registre d'essai injecté), réussite sans liaison.
      r3final_statique        TEST STATIQUE (lecture des termes du source, comme test_renforcement_branchements.pl) de main/0 de compiler_tout.pl et de
                              compiler_avec_voisins/3. Formulé pour résister aux étapes d'ensemble à venir (lot 3 : corriger_lot3, appositions…) :
                                (1) le contrôle est un appel inconditionnel (conjoint de tête du corps), unique ;
                                (2) aucun appel à une étape d'ensemble (fidelite:corriger_*, fidelite:lever_*, fusion_apposition:*) n'a lieu APRÈS lui ;
                                (3) la liste qu'il contrôle est la sortie de la dernière étape d'ensemble ;
                                (4) aucune autre liste de la chaîne n'est lue (member/2) après lui : la liste ÉCRITE (ou rendue) est la liste contrôlée ;
                                (5) main/0 : le contrôle précède tout open/3,4 (et un open existe : le test n'est pas vide).
      r3final_detecteur       le DÉTECTEUR lui-même (clauses synthétiques, positifs, négatifs, limites) : il tue les trois mutants (a) appel supprimé,
                              (b) appel déplacé avant la dernière étape, (c) appel déplacé après l'open ; et il laisse passer une étape d'ensemble
                              future placée AVANT le contrôle.

    MUTANTS SUR COPIE. Les tests statiques lisent les sources sous la racine OEDIPAMAAS_RACINE_SOURCES_R3 si elle est donnée (sinon la racine du
    dépôt) : un rejeu sur une COPIE mutée (brouillon de l'ingénieur de tests) s'obtient sans toucher au dépôt. Seuls
    outils/requetes/compiler_tout.pl et oedipamaas/socle/requetes_iconclass.pl y sont lus.

    GÉNÉRATEUR. La propriété « une liste de compilations dont aucune raison n'est une note hors registre réussit ; dès qu'une l'est, l'erreur nomme la
    première règle hors registre » est tirée à graine : OEDIPAMAAS_GRAINE_R3 (défaut 20261217), écrite sur la sortie d'erreur à chaque tirage.  */
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(error)).
:- use_module(library(prolog_source)).
:- use_module(library(filesex)).
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(r3f_dossier_des_tests(D)).

% ================================================================================================================================
% Aides
% ================================================================================================================================

r3f_racine_du_depot(R) :- r3f_dossier_des_tests(D), atom_concat(D, '/../..', R0), absolute_file_name(R0, R).
% la racine des SOURCES lues par les tests statiques : le dépôt, ou une copie mutée (OEDIPAMAAS_RACINE_SOURCES_R3)
r3f_racine_des_sources(R) :-
    (   getenv('OEDIPAMAAS_RACINE_SOURCES_R3', R0), R0 \== '' -> absolute_file_name(R0, R) ; r3f_racine_du_depot(R) ).

r3f_termes_du_source(Rel, Termes) :-
    r3f_racine_des_sources(R), directory_file_path(R, Rel, Abs),
    setup_call_cleanup(prolog_open_source(Abs, In), r3f_lire_termes(In, Termes), prolog_close_source(In)).
r3f_lire_termes(In, Termes) :-
    prolog_read_source_term(In, T, _, [syntax_errors(error)]),
    (   T == end_of_file -> Termes = [] ; Termes = [T|R], r3f_lire_termes(In, R) ).

r3f_clauses_de(Termes, Nom/Arite, Clauses) :-
    findall((H :- B), ( member(T, Termes), ( T = (H :- B) -> true ; H = T, B = true ), \+ H = (:- _),
                        nonvar(H), functor(H, Nom, Arite) ), Clauses).

r3f_graine(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_R3', T), atom_number(T, G0), integer(G0) -> G = G0 ; G = 20261217 ).

% ================================================================================================================================
% Le détecteur d'ordre (statique)
% ================================================================================================================================
% Un corps de clause est « aplati » : chaque appel qualifié M:G devient '$q'(M, Nom, Args) (un seul nœud, sans doublon avec G). Les sous-termes sont
% énumérés par sub_term/2 : un parcours en profondeur, dans l'ordre du texte ; la position d'un nœud est son rang dans cette énumération.

r3f_aplatir(T0, T) :- var(T0), !, T = T0.
r3f_aplatir(M:G0, T) :- atom(M), nonvar(G0), callable(G0), \+ G0 = (_:_), !,
    G0 =.. [N|As0], maplist(r3f_aplatir, As0, As), T = '$q'(M, N, As).
r3f_aplatir(T0, T) :- compound(T0), !, T0 =.. [F|As0], maplist(r3f_aplatir, As0, As), T =.. [F|As].
r3f_aplatir(T, T).

% r3f_appel(+Noeud, -Module, -Nom, -Args) : le nœud est un appel (qualifié : Module ; sinon none)
r3f_appel(N, M, Nom, As) :- nonvar(N), N = '$q'(M, Nom, As), !.
r3f_appel(N, none, Nom, As) :- nonvar(N), compound(N), N \= '$q'(_, _, _), compound_name_arguments(N, Nom, As).

% r3f_pret(+Corps0, -Corps) : une copie aplatie dont les variables sont liées à '$VAR'(N) : l'identité des variables (==) survit à findall/3, qui copie
r3f_pret(Corps0, Corps) :- copy_term(Corps0, C1, _), r3f_aplatir(C1, Corps), numbervars(Corps, 0, _).

r3f_noeuds(Corps, Ns) :- findall(T, sub_term(T, Corps), Ns).
% r3f_appels(+Noeuds, -Appels) : Appels = liste de a(Rang, Module, Nom, Args)
r3f_appels(Ns, Appels) :-
    findall(a(I, M, Nom, As), ( nth0(I, Ns, T), r3f_appel(T, M, Nom, As) ), Appels).

r3f_conjoints((A, B), L) :- !, r3f_conjoints(A, LA), r3f_conjoints(B, LB), append(LA, LB, L).
r3f_conjoints(G, [G]).

% une étape d'ensemble : une transformation de la liste des compilations (fidelite:corriger_*, fidelite:lever_*, tout fusion_apposition:*).
% Une étape à venir (lot 3 : corriger_lot3, corriger_appositions, fusion_apposition:…) y entre sans changer le test. Les appels de fidelite qui
% LISENT seulement (fidelite:atomes_sans_position/2…) n'en sont pas.
r3f_etape_d_ensemble(M, Nom) :-
    (   M == fidelite, atom(Nom), ( sub_atom(Nom, 0, _, _, corriger_) ; sub_atom(Nom, 0, _, _, lever_) )
    ;   M == fusion_apposition
    ), !.
r3f_etape_d_ensemble(none, Nom) :-       % appel non qualifié (prédicat importé)
    atom(Nom), ( sub_atom(Nom, 0, _, _, corriger_) ; sub_atom(Nom, 0, _, _, lever_) ), !.

% r3f_violations(+Mode, +Corps, -Violations) : Mode = main (compiler_tout.pl : écrit l'index) | rendu (compiler_avec_voisins/3 : rend la compilation).
% Violations : liste de termes (vide = conforme).
r3f_violations(Mode, Corps0, Vs) :-
    r3f_pret(Corps0, Corps), r3f_noeuds(Corps, Ns), r3f_appels(Ns, Appels),
    findall(I-X, ( member(a(I, M, controler_compilations, [X]), Appels), ( M == renforcement ; M == none ) ), Cs),
    findall(V,
            (   r3f_violation(Mode, Corps, Appels, Cs, V) ),
            Vs).

r3f_violation(_, _, _, [], controle_absent).
r3f_violation(_, _, _, Cs, controle_multiple(N)) :- length(Cs, N), N > 1.
r3f_violation(_, Corps, _, [_-X], controle_conditionnel) :-          % (1) un conjoint de tête du corps
    r3f_conjoints(Corps, Cj),
    \+ ( member(G, Cj), nonvar(G), r3f_appel(G, M, controler_compilations, [X2]), ( M == renforcement ; M == none ), X2 == X ).
r3f_violation(_, _, Appels, [IC-_], etape_apres_controle(Nom)) :-    % (2) aucune étape d'ensemble après le contrôle
    member(a(I, M, Nom, _), Appels), I > IC, r3f_etape_d_ensemble(M, Nom).
r3f_violation(_, _, Appels, [_-X], liste_controlee_n_est_pas_la_sortie_de_la_derniere_etape) :-       % (3)
    findall(I-Sortie, ( member(a(I, M, Nom, As), Appels), r3f_etape_d_ensemble(M, Nom), last(As, Sortie) ), Etapes),
    (   Etapes == [] -> true       % aucune étape : rien à comparer ici (le cas est signalé par le test, qui exige au moins une étape)
    ;   last(Etapes, _-Derniere), Derniere \== X ).
r3f_violation(main, Corps, _, [_-X], liste_ecrite_n_est_pas_la_liste_controlee) :-                    % (4) la liste ÉCRITE dans l'index
    r3f_ecritures(Corps, Ys), member(Y, Ys), Y \== X.
r3f_violation(main, Corps, _, [_-_], ecriture_absente) :- r3f_ecritures(Corps, []).
r3f_violation(main, _, Appels, [IC-_], open_avant_le_controle) :-   % (5)
    member(a(I, none, open, As), Appels), length(As, Ar), memberchk(Ar, [3, 4]), I < IC.
r3f_violation(main, _, Appels, [_-_], pas_d_open) :-
    \+ ( member(a(_, none, open, As), Appels), length(As, Ar), memberchk(Ar, [3, 4]) ).
r3f_violation(rendu, _, Appels, [IC-X], rendu_absent) :-
    \+ ( member(a(I, none, member, [_, Y]), Appels), I > IC, Y == X ).

% r3f_ecritures(+CorpsAplati, -Listes) : les listes que le corps ÉCRIT dans l'index : forall(member(_, Liste), G) où G contient le format « requete_compilee( »
r3f_ecritures(Corps, Ys) :-
    findall(Y, ( sub_term(F, Corps), nonvar(F), F = forall(M, G), nonvar(M), M = member(_, Y), Y = '$VAR'(_),
                 sub_term(S, G), ( string(S) ; atom(S) ), sub_string(S, _, _, _, "requete_compilee(") ), Ys).

% r3f_nom_des_etapes(+Corps, -Noms) : les étapes d'ensemble du corps, dans l'ordre du texte (pour le test qui exige qu'il y en ait)
r3f_nom_des_etapes(Corps0, Noms) :-
    r3f_pret(Corps0, Corps), r3f_noeuds(Corps, Ns), r3f_appels(Ns, Appels),
    findall(Nom, ( member(a(_, M, Nom, _), Appels), r3f_etape_d_ensemble(M, Nom) ), Noms).

r3f_corps_unique(Rel, NA, Corps) :-
    r3f_termes_du_source(Rel, Ts), r3f_clauses_de(Ts, NA, Cls),
    assertion(Cls = [_]), Cls = [(_ :- Corps)].

% ================================================================================================================================
% Compilations d'essai
% ================================================================================================================================


:- begin_tests(r3final_unitaire).

test(liste_vide_reussit) :- renforcement:controler_compilations([]).
test(registre_vide_et_aucune_renforcee_reussit) :-
    \+ renforcement:regle_de_renforcement(_, _, _),         % pré-condition de ce test : le registre est vide à ce jour (spécification : R2)
    renforcement:controler_compilations([compilation('11H', en, classe, requete(x, y), aucune, compilee, [], f), compilation('11I', en, classe, requete(x, y), aucune, partielle, [adjectif_perdu(a)], f), compilation('11J', en, classe, requete(x, y), aucune, invalide, [exception(e)], f)]).
test(la_note_hors_registre_leve_l_erreur_nommee) :-
    catch(renforcement:controler_compilations([compilation(n1, en, classe, requete(x, y), aucune, compilee, [renforcee(hors_registre)], f)]), E, true),
    assertion(nonvar(E)), assertion(E = error(renforcement(regle_hors_registre(hors_registre)), _)).
test(la_note_hors_registre_leve_l_erreur_quel_que_soit_le_statut, [forall(member(St, [compilee, partielle, non_prise_en_charge, invalide]))]) :-
    catch(renforcement:controler_compilations([compilation(n1, en, classe, requete(x, y), aucune, St, [renforcee(r_x)], f)]), E, true),
    assertion(E = error(renforcement(regle_hors_registre(r_x)), _)).
test(une_regle_non_atome_est_hors_registre) :-
    % R3 (renforcement.pl, énoncé de controler_raisons/1) : R non atome compris
    catch(renforcement:controler_compilations([compilation(n1, en, classe, requete(x, y), aucune, compilee, [renforcee(f(x))], f)]), E, true),
    assertion(E = error(renforcement(regle_hors_registre(f(x))), _)).
test(la_note_hors_registre_est_trouvee_parmi_d_autres_raisons) :-
    catch(renforcement:controler_compilations([compilation(n1, en, classe, requete(x, y), aucune, compilee, [adjectif_perdu(a), renforcee(r_au_fond), exception(z)], f)]), E, true),
    assertion(E = error(renforcement(regle_hors_registre(r_au_fond)), _)).
test(plusieurs_lignes_dont_une_fautive_leve_l_erreur_de_la_fautive, [forall(member(Place, [premiere, milieu, derniere]))]) :-
    Bonne1 = compilation(a, en, classe, requete(x, y), aucune, compilee, [adjectif_perdu(a)], f), Bonne2 = compilation(b, en, classe, requete(x, y), aucune, partielle, [], f), Fautive = compilation(c, en, classe, requete(x, y), aucune, compilee, [renforcee(la_fautive)], f),
    (   Place == premiere -> Ls = [Fautive, Bonne1, Bonne2]
    ;   Place == milieu -> Ls = [Bonne1, Fautive, Bonne2]
    ;   Ls = [Bonne1, Bonne2, Fautive] ),
    catch(renforcement:controler_compilations(Ls), E, true),
    assertion(E = error(renforcement(regle_hors_registre(la_fautive)), _)).
test(la_meme_liste_sans_la_fautive_reussit) :-
    % témoin du précédent
    renforcement:controler_compilations([compilation(a, en, classe, requete(x, y), aucune, compilee, [adjectif_perdu(a)], f), compilation(b, en, classe, requete(x, y), aucune, partielle, [], f)]).
test(une_regle_inscrite_est_acceptee_et_une_autre_est_refusee) :-
    % registre d'essai injecté (le registre est dynamique, § 5 bis) puis retiré
    setup_call_cleanup(assertz(renforcement:regle_de_renforcement(r_essai_r3, 'docs/RENFORCEMENT_SUFFISANTE.md', 'revue d essai')),
        (   renforcement:controler_compilations([compilation(a, en, classe, requete(x, y), aucune, compilee, [renforcee(r_essai_r3)], f)]),
            catch(renforcement:controler_compilations([compilation(a, en, classe, requete(x, y), aucune, compilee, [renforcee(r_essai_r3)], f), compilation(b, en, classe, requete(x, y), aucune, compilee, [renforcee(r_autre)], f)]), E, true),
            assertion(E = error(renforcement(regle_hors_registre(r_autre)), _)) ),
        retractall(renforcement:regle_de_renforcement(r_essai_r3, _, _))).
test(le_controle_ne_lie_rien) :-
    L = [compilation(a, en, classe, requete(x, y), aucune, compilee, [adjectif_perdu(_)], f), compilation(b, en, classe, requete(x, y), aucune, partielle, [x(_Y)], f)],
    copy_term(L, L0),
    renforcement:controler_compilations(L),
    assertion(L =@= L0), assertion(L == L).
test(un_element_qui_n_est_pas_une_compilation_est_une_erreur_de_type,
     [forall(member(X, [foo, 3, "chaine", f(a), compilation(a, en, c, s, n, compilee, []), compilation(a, en, c, s, n, compilee, [], f, extra), [x]]))]) :-
    % compilation/8 : un terme d'une autre arité, un atome, un nombre, une liste n'en sont pas
    catch(renforcement:controler_compilations([compilation(a, en, classe, requete(x, y), aucune, compilee, [], f), X]), E, true),
    assertion(nonvar(E)), assertion(E = error(type_error(_, _), _)).
test(un_element_qui_n_est_pas_une_compilation_est_refuse_meme_seul_ou_en_tete) :-
    catch(renforcement:controler_compilations([foo]), E1, true), assertion(E1 = error(type_error(_, _), _)),
    catch(renforcement:controler_compilations([foo, compilation(a, en, classe, requete(x, y), aucune, compilee, [renforcee(r_x)], f)]), E2, true), assertion(E2 = error(_, _)).
test(un_element_variable_n_est_pas_accepte) :-
    % limite : la spécification dit « un élément qui n'est pas compilation/8 est une erreur de type » ; une variable n'est pas compilation/8. On exige
    % une erreur (de type ou d'instanciation : la spécification ne tranche pas laquelle), jamais une réussite ni un échec silencieux
    catch(renforcement:controler_compilations([compilation(a, en, classe, requete(x, y), aucune, compilee, [], f), _]), E, true),
    assertion(nonvar(E)), assertion(( E = error(type_error(_, _), _) ; E = error(instantiation_error, _) )).
test(une_liste_qui_n_est_pas_une_liste_est_une_erreur, [forall(member(X, [foo, 3, f(a)]))]) :-
    catch(renforcement:controler_compilations(X), E, true),
    assertion(nonvar(E)), assertion(E = error(type_error(_, _), _)).
test(les_raisons_ne_sont_pas_une_liste_est_une_erreur_de_type) :-
    % controler_raisons/1 est appliquée telle quelle aux raisons : des raisons qui ne sont pas une liste sont une erreur de type
    catch(renforcement:controler_compilations([compilation(a, en, c, s, n, compilee, pas_une_liste, f)]), E, true),
    assertion(nonvar(E)), assertion(E = error(type_error(list, pas_une_liste), _)).

% propriété générale à graine : des listes tirées
r3f_raison_au_hasard(Rs) :-
    random_member(R, [adjectif_perdu(a), exception(e), [], echec, 'note', renforcee(r_inscrite_r3)]), ( R == [] -> Rs = [] ; Rs = [R] ).
r3f_ligne_au_hasard(i, compilation(n, en, classe, requete(x, y), aucune, St, Rs, f)) :-         % honnête : renforcee de règle inscrite seulement, ou aucune
    random_member(St, [compilee, partielle, non_prise_en_charge, invalide]), r3f_raison_au_hasard(Rs).
r3f_ligne_au_hasard(f, compilation(n, en, classe, requete(x, y), aucune, St, [renforcee(Regle)], f)) :-         % fautive
    random_member(St, [compilee, partielle, non_prise_en_charge, invalide]), random_member(Regle, [r_hors_1, r_hors_2, f(z)]).

test(propriete_a_graine_une_liste_honnete_reussit_une_fautive_nomme_la_premiere_regle_hors_registre) :-
    r3f_graine(G), set_random(seed(G)), format(user_error, "graine R3 final : ~w~n", [G]),
    setup_call_cleanup(assertz(renforcement:regle_de_renforcement(r_inscrite_r3, 'docs/RENFORCEMENT_SUFFISANTE.md', 'revue d essai')),
        forall(between(1, 200, _),
               (   random_between(0, 6, Nb), length(Tags0, Nb), maplist([T]>>( random_member(T, [i, i, i, f]) ), Tags0),
                   maplist(r3f_ligne_au_hasard, Tags0, Ls),
                   findall(Regle, ( member(compilation(_, en, classe, requete(x, y), aucune, _, [renforcee(Regle)], f), Ls), Regle \== r_inscrite_r3 ), Hors),
                   catch(( renforcement:controler_compilations(Ls) -> R = reussi ; R = echec ), E, R = leve(E)),
                   (   Hors == [] -> Attendu = reussi ; Hors = [Premiere|_], Attendu = leve(Premiere) ),
                   (   Attendu == reussi -> R == reussi
                   ;   Attendu = leve(P), R = leve(Er), Er = error(renforcement(regle_hors_registre(P2)), _), P2 == P ),
                   true )),
        retractall(renforcement:regle_de_renforcement(r_inscrite_r3, _, _))).

:- end_tests(r3final_unitaire).

% ================================================================================================================================
% Statique : le contrôle final dans compiler_tout.pl et compiler_avec_voisins/3
% ================================================================================================================================

:- begin_tests(r3final_statique).

test(compiler_tout_main_controle_la_liste_finale_avant_d_ouvrir_l_index) :-
    r3f_corps_unique('outils/requetes/compiler_tout.pl', main/0, Corps),
    r3f_violations(main, Corps, Vs), assertion(Vs == []),
    r3f_nom_des_etapes(Corps, Etapes),
    % l'ordre des étapes d'ensemble connues du lot 2 est lui aussi dit (le contrôle est après toutes) : voisinage, défauts, lot 2
    assertion(Etapes \== []),
    assertion(( nth0(I1, Etapes, corriger_voisinage), nth0(I2, Etapes, corriger_defauts), nth0(I3, Etapes, corriger_lot2), I1 < I2, I2 < I3 )).
test(compiler_avec_voisins_controle_la_liste_finale_avant_le_rendu) :-
    r3f_corps_unique('oedipamaas/socle/requetes_iconclass.pl', compiler_avec_voisins/3, Corps),
    r3f_violations(rendu, Corps, Vs), assertion(Vs == []),
    r3f_nom_des_etapes(Corps, Etapes),
    assertion(Etapes \== []),
    assertion(( nth0(I1, Etapes, corriger_voisinage), nth0(I2, Etapes, corriger_defauts), nth0(I3, Etapes, corriger_lot2), I1 < I2, I2 < I3 )).
test(le_controle_de_main_est_l_appel_qualifie_de_renforcement) :-
    % le nom attendu est renforcement:controler_compilations/1, celui de la spécification (et non un homonyme local)
    r3f_corps_unique('outils/requetes/compiler_tout.pl', main/0, Corps0), r3f_aplatir(Corps0, Corps), r3f_noeuds(Corps, Ns),
    assertion(( member('$q'(renforcement, controler_compilations, [_]), Ns) )).
test(le_controle_de_compiler_avec_voisins_est_l_appel_qualifie_de_renforcement) :-
    r3f_corps_unique('oedipamaas/socle/requetes_iconclass.pl', compiler_avec_voisins/3, Corps0), r3f_aplatir(Corps0, Corps), r3f_noeuds(Corps, Ns),
    assertion(( member('$q'(renforcement, controler_compilations, [_]), Ns) )).
test(controler_compilations_est_exporte_par_renforcement) :-
    assertion(( predicate_property(renforcement:controler_compilations(_), defined), predicate_property(renforcement:controler_compilations(_), exported) )).
test(requetes_iconclass_n_appelle_pas_controler_compilations_hors_de_compiler_avec_voisins) :-
    % le contrôle final n'est pas répété ailleurs (compiler/3 a son contrôle de raisons ; ce test borne le branchement du lot)
    r3f_termes_du_source('oedipamaas/socle/requetes_iconclass.pl', Ts),
    findall(NA, ( member(T, Ts), ( T = (H :- B) -> true ; H = T, B = true ), \+ H = (:- _), nonvar(H), functor(H, N, A), NA = N/A,
                  r3f_aplatir(B, B1), r3f_noeuds(B1, Ns), member(X, Ns), nonvar(X), X = '$q'(renforcement, controler_compilations, _) ), NAs0),
    sort(NAs0, NAs),
    assertion(NAs == [compiler_avec_voisins/3]).

:- end_tests(r3final_statique).

% ================================================================================================================================
% Le détecteur : clauses synthétiques (positifs, négatifs, limites ; mutants a, b, c)
% ================================================================================================================================

% (variables singletons voulues : ces corps sont des modèles de clauses)
:- style_check(-singleton).
% le corps de main du lot 2, réduit à ses appels (sa forme : étapes, contrôle, ouverture de l'index, puis une lecture de comptes)
corps_main_lot2(( renforcement:controler_registre,
                  fidelite:corriger_voisinage(Cs0, U, Cs1),
                  ( Sans == true -> Cs14 = Cs1 ; fidelite:corriger_defauts(Cs1, Cs14) ),
                  fidelite:corriger_lot2(Cs14, Cs),
                  renforcement:controler_compilations(Cs),
                  atom_concat(Base, '/requetes_index.pl', Sortie),
                  setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                                     forall(member(C, Cs), format(S, "requete_compilee(~q).~n", [C])), close(S)),
                  fidelite:atomes_sans_position(Cs, SansPosition),
                  format(user_error, "~q~n", [SansPosition]),
                  _ = Cs0-U ) ).

% mutant (a) : l'appel est supprimé
mutant_a(( renforcement:controler_registre,
           fidelite:corriger_voisinage(Cs0, U, Cs1),
           ( Sans == true -> Cs14 = Cs1 ; fidelite:corriger_defauts(Cs1, Cs14) ),
           fidelite:corriger_lot2(Cs14, Cs),
           atom_concat(Base, '/requetes_index.pl', Sortie),
           setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                              forall(member(C, Cs), format(S, "requete_compilee(~q).~n", [C])), close(S)),
           _ = Cs0-U-Sans )).
% mutant (b) : l'appel est déplacé avant la dernière étape (corriger_lot2)
mutant_b(( renforcement:controler_registre,
           fidelite:corriger_voisinage(Cs0, U, Cs1),
           ( Sans == true -> Cs14 = Cs1 ; fidelite:corriger_defauts(Cs1, Cs14) ),
           renforcement:controler_compilations(Cs14),
           fidelite:corriger_lot2(Cs14, Cs),
           atom_concat(Base, '/requetes_index.pl', Sortie),
           setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                              forall(member(C, Cs), format(S, "requete_compilee(~q).~n", [C])), close(S)),
           _ = Cs0-U )).
% mutant (b') : le contrôle est avant corriger_lot2 et la liste contrôlée est celle de la dernière étape... impossible : variante où l'étape est
% déplacée APRÈS le contrôle sans changer les variables (la liste contrôlée reste la sortie de l'étape précédente)
mutant_b2(( renforcement:controler_registre,
            fidelite:corriger_voisinage(Cs0, U, Cs1),
            renforcement:controler_compilations(Cs1),
            ( Sans == true -> Cs14 = Cs1 ; fidelite:corriger_defauts(Cs1, Cs14) ),
            fidelite:corriger_lot2(Cs14, Cs),
            atom_concat(Base, '/requetes_index.pl', Sortie),
            setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                               forall(member(C, Cs), format(S, "requete_compilee(~q).~n", [C])), close(S)),
            _ = Cs0-U )).
% mutant (c) : l'appel est déplacé après l'ouverture de l'index
mutant_c(( renforcement:controler_registre,
           fidelite:corriger_voisinage(Cs0, U, Cs1),
           ( Sans == true -> Cs14 = Cs1 ; fidelite:corriger_defauts(Cs1, Cs14) ),
           fidelite:corriger_lot2(Cs14, Cs),
           atom_concat(Base, '/requetes_index.pl', Sortie),
           setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                              forall(member(C, Cs), format(S, "requete_compilee(~q).~n", [C])), close(S)),
           renforcement:controler_compilations(Cs),
           _ = Cs0-U )).
% variante (c') : le contrôle est dans l'ouverture elle-même (avant l'écriture, mais l'index est déjà ouvert : le fichier existe)
mutant_c2(( renforcement:controler_registre,
            fidelite:corriger_voisinage(Cs0, U, Cs1),
            ( Sans == true -> Cs14 = Cs1 ; fidelite:corriger_defauts(Cs1, Cs14) ),
            fidelite:corriger_lot2(Cs14, Cs),
            atom_concat(Base, '/requetes_index.pl', Sortie),
            setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                               ( renforcement:controler_compilations(Cs), forall(member(C, Cs), format(S, "requete_compilee(~q).~n", [C])) ), close(S)),
            _ = Cs0-U )).
% mutant : l'appel est conditionnel (jamais exécuté, ou seulement parfois)
mutant_conditionnel(( renforcement:controler_registre,
                      fidelite:corriger_voisinage(Cs0, U, Cs1),
                      ( Sans == true -> Cs14 = Cs1 ; fidelite:corriger_defauts(Cs1, Cs14) ),
                      fidelite:corriger_lot2(Cs14, Cs),
                      ( Sans == true -> true ; renforcement:controler_compilations(Cs) ),
                      atom_concat(Base, '/requetes_index.pl', Sortie),
                      setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                                         forall(member(C, Cs), format(S, "requete_compilee(~q).~n", [C])), close(S)),
                      _ = Cs0-U )).
% mutant : une étape à venir (lot 3) placée APRÈS le contrôle, dont la sortie est écrite
mutant_etape_future_apres(( renforcement:controler_registre,
                            fidelite:corriger_voisinage(Cs0, U, Cs1),
                            ( Sans == true -> Cs14 = Cs1 ; fidelite:corriger_defauts(Cs1, Cs14) ),
                            fidelite:corriger_lot2(Cs14, Cs),
                            renforcement:controler_compilations(Cs),
                            fidelite:corriger_lot3(Cs, Cs3),
                            atom_concat(Base, '/requetes_index.pl', Sortie),
                            setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                                               forall(member(C, Cs3), format(S, "requete_compilee(~q).~n", [C])), close(S)),
                            _ = Cs0-U )).
% une étape à venir, d'un module qu'on ne connaît pas par son nom, après le contrôle : la liste ÉCRITE n'est plus la liste contrôlée
mutant_etape_inconnue_apres(( renforcement:controler_registre,
                              fidelite:corriger_voisinage(Cs0, U, Cs1),
                              ( Sans == true -> Cs14 = Cs1 ; fidelite:corriger_defauts(Cs1, Cs14) ),
                              fidelite:corriger_lot2(Cs14, Cs),
                              renforcement:controler_compilations(Cs),
                              autre_module:rectifier(Cs, Cs3),
                              atom_concat(Base, '/requetes_index.pl', Sortie),
                              setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                                                 forall(member(C, Cs3), format(S, "requete_compilee(~q).~n", [C])), close(S)),
                              _ = Cs0-U )).
% témoins : une étape à venir AVANT le contrôle (le contrôle porte sur sa sortie)
temoin_etape_future_avant(( renforcement:controler_registre,
                            fidelite:corriger_voisinage(Cs0, U, Cs1),
                            ( Sans == true -> Cs14 = Cs1 ; fidelite:corriger_defauts(Cs1, Cs14) ),
                            fidelite:corriger_lot2(Cs14, Cs),
                            fusion_apposition:fusionner_appositions(Cs, Cs3),
                            fidelite:corriger_lot3(Cs3, Cs4),
                            renforcement:controler_compilations(Cs4),
                            atom_concat(Base, '/requetes_index.pl', Sortie),
                            setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                                               forall(member(C, Cs4), format(S, "requete_compilee(~q).~n", [C])), close(S)),
                            fidelite:atomes_sans_position(Cs4, Sp),
                            format(user_error, "~q~n", [Sp]),
                            _ = Cs0-U )).
% témoin : sans le contrôle de la liste finale mais en ajoutant l'étape future avant le contrôle de l'AVANT-dernière liste (mauvaise liste contrôlée)
mutant_mauvaise_liste_controlee(( renforcement:controler_registre,
                                  fidelite:corriger_voisinage(Cs0, U, Cs1),
                                  fidelite:corriger_lot2(Cs1, Cs),
                                  renforcement:controler_compilations(Cs1),
                                  atom_concat(Base, '/requetes_index.pl', Sortie),
                                  setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                                                     forall(member(C, Cs), format(S, "requete_compilee(~q).~n", [C])), close(S)),
                                  _ = Cs0-U-Base )).

:- style_check(+singleton).

:- begin_tests(r3final_detecteur).

test(le_modele_du_lot_2_est_conforme) :-
    corps_main_lot2(C), r3f_violations(main, C, Vs), assertion(Vs == []).
test(mutant_a_appel_supprime_est_tue) :-
    mutant_a(C), r3f_violations(main, C, Vs), assertion(memberchk(controle_absent, Vs)).
test(mutant_b_deplace_avant_corriger_lot2_est_tue) :-
    mutant_b(C), r3f_violations(main, C, Vs), assertion(Vs \== []),
    assertion(memberchk(etape_apres_controle(corriger_lot2), Vs)).
test(mutant_b2_deplace_avant_corriger_defauts_est_tue) :-
    mutant_b2(C), r3f_violations(main, C, Vs),
    assertion(memberchk(etape_apres_controle(corriger_defauts), Vs)),
    assertion(memberchk(etape_apres_controle(corriger_lot2), Vs)).
test(mutant_c_deplace_apres_open_est_tue) :-
    mutant_c(C), r3f_violations(main, C, Vs), assertion(memberchk(open_avant_le_controle, Vs)).
test(mutant_c2_dans_l_ouverture_est_tue) :-
    % le contrôle est exécuté après l'ouverture du fichier : l'index est déjà créé (écrit vide) quand l'erreur part
    mutant_c2(C), r3f_violations(main, C, Vs), assertion(Vs \== []).
test(mutant_conditionnel_est_tue) :-
    mutant_conditionnel(C), r3f_violations(main, C, Vs), assertion(memberchk(controle_conditionnel, Vs)).
test(mutant_etape_future_apres_le_controle_est_tue) :-
    mutant_etape_future_apres(C), r3f_violations(main, C, Vs),
    assertion(memberchk(etape_apres_controle(corriger_lot3), Vs)).
test(mutant_etape_inconnue_apres_le_controle_est_tuee_par_la_liste_ecrite) :-
    % un nom d'étape qu'on ne connaît pas : l'étape n'est pas vue comme telle, mais la liste ÉCRITE (Cs3) n'est pas la liste contrôlée (Cs)
    mutant_etape_inconnue_apres(C), r3f_violations(main, C, Vs),
    assertion(\+ memberchk(etape_apres_controle(rectifier), Vs)),
    assertion(memberchk(liste_ecrite_n_est_pas_la_liste_controlee, Vs)).
test(mutant_mauvaise_liste_controlee_est_tue) :-
    mutant_mauvaise_liste_controlee(C), r3f_violations(main, C, Vs),
    assertion(memberchk(liste_controlee_n_est_pas_la_sortie_de_la_derniere_etape, Vs)).
test(une_etape_future_avant_le_controle_est_acceptee) :-
    temoin_etape_future_avant(C), r3f_violations(main, C, Vs), assertion(Vs == []),
    r3f_nom_des_etapes(C, Es), assertion(Es == [corriger_voisinage, corriger_defauts, corriger_lot2, fusionner_appositions, corriger_lot3]).
test(un_appel_de_lecture_de_fidelite_apres_le_controle_est_accepte) :-
    % limite : fidelite:atomes_sans_position/2 vient après le contrôle dans main du lot 2 ; ce n'est pas une étape d'ensemble
    corps_main_lot2(C), r3f_violations(main, C, Vs), assertion(\+ memberchk(etape_apres_controle(atomes_sans_position), Vs)),
    r3f_nom_des_etapes(C, Es), assertion(\+ memberchk(atomes_sans_position, Es)).
test(le_mode_rendu_exige_la_lecture_de_la_liste_controlee_apres_le_controle) :-
    Bon = ( fidelite:corriger_voisinage(Cs0, U, Cs1), fidelite:corriger_lot2(Cs1, Cs), renforcement:controler_compilations(Cs),
            ( member(C, Cs), C = compilation(n, l, _, _, _, _, _, _) -> true ; throw(erreur) ), _ = Cs0-U ),
    r3f_violations(rendu, Bon, V1), assertion(V1 == []),
    Avant = ( fidelite:corriger_voisinage(Cs0, U, Cs1), fidelite:corriger_lot2(Cs1, Cs), renforcement:controler_compilations(Cs),
              ( member(C, Cs1), C = compilation(n, l, _, _, _, _, _, _) -> true ; throw(erreur) ), _ = Cs0-U ),
    r3f_violations(rendu, Avant, V2), assertion(V2 \== []),
    Apres = ( fidelite:corriger_voisinage(Cs0, U, Cs1), fidelite:corriger_lot2(Cs1, Cs),
              ( member(C, Cs), C = compilation(n, l, _, _, _, _, _, _) -> true ; throw(erreur) ),
              renforcement:controler_compilations(Cs), _ = Cs0-U ),
    r3f_violations(rendu, Apres, V3), assertion(V3 \== []),
    Sans = ( fidelite:corriger_voisinage(Cs0, U, Cs1), fidelite:corriger_lot2(Cs1, Cs),
             ( member(C, Cs), C = compilation(n, l, _, _, _, _, _, _) -> true ; throw(erreur) ), _ = Cs0-U ),
    r3f_violations(rendu, Sans, V4), assertion(memberchk(controle_absent, V4)).
test(le_mode_rendu_voit_une_etape_ajoutee_apres_le_controle) :-
    Mauvais = ( fidelite:corriger_voisinage(Cs0, U, Cs1), fidelite:corriger_lot2(Cs1, Cs), renforcement:controler_compilations(Cs),
                fusion_apposition:fusionner(Cs, Cs3),
                ( member(C, Cs3), C = compilation(n, l, _, _, _, _, _, _) -> true ; throw(erreur) ), _ = Cs0-U ),
    r3f_violations(rendu, Mauvais, V), assertion(memberchk(etape_apres_controle(fusionner), V)).
test(un_corps_sans_open_est_refuse_en_mode_main) :-
    % limite : un test qui ne verrait aucun open serait vide ; il le dit
    C = ( fidelite:corriger_lot2(A, B), renforcement:controler_compilations(B), _ = A ),
    r3f_violations(main, C, Vs), assertion(memberchk(pas_d_open, Vs)).
test(un_controle_non_qualifie_est_aussi_reconnu) :-
    % limite : le prédicat importé (use_module de renforcement) s'appelle sans qualification
    C = ( fidelite:corriger_lot2(A, B), controler_compilations(B), open(f, write, S, []),
          forall(member(X, B), format(S, "requete_compilee(~q).~n", [X])), _ = A ),
    r3f_violations(main, C, Vs), assertion(Vs == []).
test(un_homonyme_d_un_autre_module_ne_compte_pas) :-
    C = ( fidelite:corriger_lot2(A, B), ailleurs:controler_compilations(B), open(f, write, S, []), _ = A-S ),
    r3f_violations(main, C, Vs), assertion(memberchk(controle_absent, Vs)).
test(deux_controles_sont_signales) :-
    C = ( fidelite:corriger_lot2(A, B), renforcement:controler_compilations(B), renforcement:controler_compilations(B), open(f, write, S, []), _ = A-S ),
    r3f_violations(main, C, Vs), assertion(memberchk(controle_multiple(2), Vs)).

:- end_tests(r3final_detecteur).
