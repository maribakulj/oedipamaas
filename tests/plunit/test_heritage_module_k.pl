:- encoding(utf8).
/*  Ce que « le module K définit » veut dire quand `user` ou `system` portent les mêmes prédicats (protocole 1.8).

    SPÉCIFICATION (docs/USAGES_SORTIE.md, § 3 règle 5 et § 3 bis, et le contrat de la correction), seule source des attendus :
      - sortie_noyau:k_rangs(K, P) : "publies" si le module K définit rang_relation/2 (même sans aucun fait), "absents" sinon
        (K == none compris) ;
      - sortie_noyau:second_rang(K, V), d'après regle_pivot_dbnary/1 et pivot_rang_2/1 de K:manifeste/1 : règle
        pivot_sens_a_sens_0_2 avec cache ou sans terme pivot_rang_2 : "non_calcule" ; avec visible_marque : "passage_unique" ;
        autre règle, pas de terme de règle, K sans manifeste ou K == none : "sans_objet" ; valeur inconnue ou terme répété :
        domain_error ;
      - « défini par K » suit la règle de C_E : un prédicat que K définit lui-même OU QU'IL IMPORTE D'UN AUTRE MODULE est
        celui de K, même si `user` l'importe depuis K ; seul l'héritage de `user` ou de `system` ne compte pas. La règle vaut
        pour rang_relation/2 (k_rangs) comme pour manifeste/1 (second_rang), chaque prédicat jugé pour lui-même.
    LIMITE DÉCLARÉE, figée par le groupe heritage_k_limite (écrite dans la spécification, non souhaitée) : un K qui importerait
    explicitement un prédicat que `user` importe aussi, du même module, est tenu pour héritier.

    INTERFACES lues dans le code : sortie_noyau:k_rangs/2 et second_rang/2 ; connaissances_k:charger/1 ;
    swipl oedipamaas/k/construire.pl --config C --sortie D (depuis la racine du dépôt).

    Les K sont des modules synthétiques écrits dans un dossier temporaire ; `user` et `system` sont nettoyés après chaque cas.
    Le groupe heritage_k_reel construit un K d'après la configuration de la CI (règle 0.2) et interroge, dans un processus à
    part, le module connaissances_k importé dans `user` : le chemin réel du défaut.

    Exécution :
      cd tests/plunit && LANG=C.UTF-8 LC_ALL=C.UTF-8 OEDIPAMAAS_K_SAUTER=1 swipl -g run_tests -t halt test_heritage_module_k.pl
    OEDIPAMAAS_RACINE : racine du code testé (défaut : ce dépôt). Graine : OEDIPAMAAS_GRAINE_HERITAGE (défaut 20261226) ;
    nombre de cas : OEDIPAMAAS_CAS_HERITAGE (défaut 300).  */

:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(yall)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- use_module(library(gensym)).

:- dynamic dossier_des_tests/1.
:- prolog_load_context(directory, D), assertz(dossier_des_tests(D)).

racine_testee(R) :-
    (   getenv('OEDIPAMAAS_RACINE', R0) -> true ; dossier_des_tests(D), atom_concat(D, '/../..', R0) ),
    absolute_file_name(R0, R, [file_type(directory), access(read)]).
sous_racine(Rel, F) :- racine_testee(R), directory_file_path(R, Rel, F).

:- sous_racine('oedipamaas/socle/sortie_noyau.pl', F), use_module(F, []),
   format(user_error, "test_heritage_module_k : code testé ~w~n", [F]).

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_HERITAGE', A), atom_number(A, G) -> true ; G = 20261226 ).
nombre_de_cas(N) :- ( getenv('OEDIPAMAAS_CAS_HERITAGE', A), atom_number(A, N) -> true ; N = 300 ).

% ------------------------------------------------------------------------------------------------------------------
% Les manifestes et leurs attendus, écrits d'après la spécification

r02(regle_pivot_dbnary(pivot_sens_a_sens_0_2)).
r01(regle_pivot_dbnary(pivot_traduction_anglaise_0_1)).
cache(pivot_rang_2(cache)).
marque(pivot_rang_2(visible_marque)).

% combo(Nom, TermesDuPivot, AttenduDeSecondRang) ; `erreur` : domain_error
combo(r02_cache, [R, P], "non_calcule") :- r02(R), cache(P).
combo(r02_sans_pivot_rang_2, [R], "non_calcule") :- r02(R).
combo(r02_marque, [R, P], "passage_unique") :- r02(R), marque(P).
combo(r02_marque_ordre_inverse, [P, R], "passage_unique") :- r02(R), marque(P).
combo(r01_cache, [R, P], "sans_objet") :- r01(R), cache(P).
combo(r01_marque, [R, P], "sans_objet") :- r01(R), marque(P).
combo(r01_sans_pivot_rang_2, [R], "sans_objet") :- r01(R).
combo(sans_regle_cache, [P], "sans_objet") :- cache(P).
combo(sans_regle_marque, [P], "sans_objet") :- marque(P).
combo(aucun_terme_du_pivot, [], "sans_objet").
combo(regle_inconnue, [regle_pivot_dbnary(regle_essai_inconnue), P], erreur) :- cache(P).
combo(pivot_rang_2_inconnu_en_02, [R, pivot_rang_2(valeur_essai_inconnue)], erreur) :- r02(R).
combo(pivot_rang_2_inconnu_en_01, [R, pivot_rang_2(valeur_essai_inconnue)], erreur) :- r01(R).
combo(pivot_rang_2_inconnu_sans_regle, [pivot_rang_2(valeur_essai_inconnue)], erreur).
combo(regle_repetee_identique, [R, R, P], erreur) :- r02(R), cache(P).
combo(regle_repetee_differente, [R, S, P], erreur) :- r02(R), r01(S), cache(P).
combo(pivot_rang_2_repete_identique, [R, P, P], erreur) :- r02(R), cache(P).
combo(pivot_rang_2_repete_different, [R, P, Q], erreur) :- r02(R), cache(P), marque(Q).

% le manifeste complet : les termes du pivot, entourés d'autres termes
manifeste_de(Termes, M) :- append([empreinte_k(essai)|Termes], [mode(attestees_seules)], M).

% ------------------------------------------------------------------------------------------------------------------
% Les modules synthétiques

:- dynamic dossier_temporaire/1.
dossier_k(D) :- dossier_temporaire(D), !.
dossier_k(D) :- tmp_file(heritage_k, D), make_directory(D), assertz(dossier_temporaire(D)).

% creer_k(+Manifeste, +Rangs, -K, -Fichier) : Manifeste = sans | termes(T) ; Rangs = sans | vide | faits.
% Le module n'exporte que ce qu'il définit ; il est chargé sans rien importer dans `user`.
creer_k(Man, Rangs, K, Fichier) :-
    gensym(k_heritage_essai_, K), dossier_k(D), format(atom(Fichier), "~w/~w.pl", [D, K]),
    ( Man = termes(_) -> ExpM = [manifeste/1] ; ExpM = [] ),
    ( Rangs == sans -> ExpR = [] ; ExpR = [rang_relation/2] ),
    append([ExpM, ExpR, [temoin_essai/0]], Exports),
    setup_call_cleanup(
        open(Fichier, write, S, [encoding(utf8)]),
        (   format(S, ":- module(~q, ~q).~ntemoin_essai.~n", [K, Exports]),
            ( Man = termes(T) -> manifeste_de(T, M), portray_clause(S, manifeste(M)) ; true ),
            ( Rangs == sans -> true ; format(S, ":- dynamic rang_relation/2.~n", []) ),
            ( Rangs == faits -> format(S, "rang_relation(r_essai, 2).~n", []) ; true )
        ),
        close(S)),
    user:use_module(Fichier, []).

% importer_dans_user(+Fichier, +Quoi) : l'import du défaut ; `tout` est un use_module sans liste
importer_dans_user(F, tout) :- user:use_module(F).
importer_dans_user(F, manifeste) :- user:use_module(F, [manifeste/1]).
importer_dans_user(F, rang) :- user:use_module(F, [rang_relation/2]).

% definir_dans(+Module, +Manifeste, +Rangs) : définition locale dans `user` ou dans `system`
definir_dans(M, Man, Rangs) :-
    ( Man = termes(T) -> manifeste_de(T, L), assertz(M:manifeste(L)) ; true ),
    ( Rangs == sans -> true ; dynamic(M:rang_relation/2) ),
    ( Rangs == faits -> assertz(M:rang_relation(r_essai, 2)) ; true ).

porte(Mod, H) :- member(Mod, [user, system]), member(H, [manifeste(_), rang_relation(_, _)]).
propre :- \+ ( porte(M, H), predicate_property(M:H, defined) ).
% abolish retire l'import (sans toucher le module d'origine) comme la définition locale
nettoyer :- forall(member(M, [user, system]), ( abolish(M:manifeste/1), abolish(M:rang_relation/2) )).
preparer :- ( propre -> true ; throw(error(user_contamine, _)) ).

% observe(+K, -Rangs, -SecondRang)
observe(K, Rangs, Second) :-
    sortie_noyau:k_rangs(K, Rangs),
    catch(sortie_noyau:second_rang(K, Second), error(domain_error(_, _), _), Second = erreur).

verifier(K, Rangs, Second) :-
    observe(K, R, S),
    assertion(R-S == Rangs-Second).

% ------------------------------------------------------------------------------------------------------------------
% K définit les deux prédicats : mêmes réponses, que `user` les importe ou non

:- begin_tests(heritage_k_definit).

test(sans_import, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, K, _),
    verifier(K, "publies", V).

test(importe_tout_dans_user, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, K, F),
    importer_dans_user(F, tout),
    assertion(predicate_property(user:manifeste(_), imported_from(K))),
    verifier(K, "publies", V).

test(importe_manifeste_seul, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, K, F),
    importer_dans_user(F, manifeste),
    verifier(K, "publies", V).

test(importe_rang_relation_seul, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, K, F),
    importer_dans_user(F, rang),
    verifier(K, "publies", V).

% interrogé avant puis après l'import : ni l'ordre ni un résultat déjà calculé ne changent la réponse
test(meme_reponse_avant_et_apres_import, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, K, F),
    verifier(K, "publies", V),
    importer_dans_user(F, tout),
    verifier(K, "publies", V).

% cas limite : rang_relation/2 défini sans aucun fait
test(rang_relation_sans_fait, [forall(member(Import, [aucun, tout, rang])), setup(preparer), cleanup(nettoyer)]) :-
    r02(R), cache(P),
    creer_k(termes([R, P]), vide, K, F),
    ( Import == aucun -> true ; importer_dans_user(F, Import) ),
    verifier(K, "publies", "non_calcule").

% `user` a les siens, différents : ce sont ceux de K qui comptent
test(user_definit_les_siens, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, K, _),
    r02(R), marque(P), definir_dans(user, termes([R, P]), faits),
    verifier(K, "publies", V).

test(user_importe_d_un_autre_k, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, K, _),
    r02(R), marque(P), creer_k(termes([R, P]), faits, Autre, F2),
    importer_dans_user(F2, tout),
    verifier(K, "publies", V),
    verifier(Autre, "publies", "passage_unique").

:- end_tests(heritage_k_definit).

% ------------------------------------------------------------------------------------------------------------------
% K ne définit pas : ce qu'il résout par `user` ou `system` n'est pas à lui

:- begin_tests(heritage_k_herite).

% même une valeur inconnue ou un terme répété, hérités, ne sont pas ceux de K : "sans_objet", sans erreur
test(user_definit, [forall(combo(_, T, _)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(sans, sans, K, _),
    definir_dans(user, termes(T), faits),
    assertion(predicate_property(K:manifeste(_), defined)),
    assertion(predicate_property(K:rang_relation(_, _), defined)),
    verifier(K, "absents", "sans_objet").

test(user_importe_d_un_autre_module, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(sans, sans, K, _),
    creer_k(termes(T), faits, Autre, F2),
    importer_dans_user(F2, tout),
    assertion(predicate_property(K:manifeste(_), defined)),
    verifier(K, "absents", "sans_objet"),
    verifier(Autre, "publies", V),
    verifier(K, "absents", "sans_objet").

test(system_definit, [forall(member(N, [r02_cache, r02_marque, regle_inconnue])), setup(preparer), cleanup(nettoyer)]) :-
    combo(N, T, _), !,
    creer_k(sans, sans, K, _),
    definir_dans(system, termes(T), faits),
    assertion(predicate_property(K:manifeste(_), defined)),
    assertion(predicate_property(K:rang_relation(_, _), defined)),
    verifier(K, "absents", "sans_objet").

test(user_definit_rang_relation_sans_fait, [setup(preparer), cleanup(nettoyer)]) :-
    creer_k(sans, sans, K, _),
    definir_dans(user, sans, vide),
    verifier(K, "absents", "sans_objet").

test(rien_nulle_part, [setup(preparer), cleanup(nettoyer)]) :-
    creer_k(sans, sans, K, _),
    verifier(K, "absents", "sans_objet").

% K mixtes : chaque prédicat est jugé pour lui-même
test(k_definit_le_rang_seul_user_le_manifeste, [forall(member(Rg, [vide, faits])), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(sans, Rg, K, F),
    r02(R), cache(P), definir_dans(user, termes([R, P]), sans),
    verifier(K, "publies", "sans_objet"),
    importer_dans_user(F, rang),
    verifier(K, "publies", "sans_objet").

test(k_definit_le_manifeste_seul_user_le_rang, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), sans, K, F),
    definir_dans(user, sans, faits),
    verifier(K, "absents", V),
    importer_dans_user(F, manifeste),
    verifier(K, "absents", V).

:- end_tests(heritage_k_herite).

% ------------------------------------------------------------------------------------------------------------------
% K importe d'un autre module X (ni `user` ni `system`) : le prédicat importé est celui de K

% creer_importeur(+Sources, +ManLocal, +RangsLocal, +Reexport, -K, -Fichier) : Sources = [src(Fx, Quoi)], Quoi = tout | manifeste
% | rang (la liste d'import de K) ; ManLocal, RangsLocal : ce que K définit lui-même ; Reexport = oui : K réexporte ce qu'il importe.
liste_d_import(manifeste, [manifeste/1]).
liste_d_import(rang, [rang_relation/2]).
ecrire_import(S, Reexport, src(F, Quoi)) :-
    ( Reexport == oui -> Dir = reexport ; Dir = use_module ),
    ( Quoi == tout -> G =.. [Dir, F] ; liste_d_import(Quoi, L), G =.. [Dir, F, L] ),
    portray_clause(S, (:- G)).

creer_importeur(Sources, Man, Rangs, Reexport, K, Fichier) :-
    gensym(k_importeur_essai_, K), dossier_k(D), format(atom(Fichier), "~w/~w.pl", [D, K]),
    ( Man = termes(_) -> ExpM = [manifeste/1] ; ExpM = [] ),
    ( Rangs == sans -> ExpR = [] ; ExpR = [rang_relation/2] ),
    append([ExpM, ExpR, [temoin_essai/0]], Exports),
    setup_call_cleanup(
        open(Fichier, write, S, [encoding(utf8)]),
        (   format(S, ":- module(~q, ~q).~n", [K, Exports]),
            maplist(ecrire_import(S, Reexport), Sources),
            format(S, "temoin_essai.~n", []),
            ( Man = termes(T) -> manifeste_de(T, M), portray_clause(S, manifeste(M)) ; true ),
            ( Rangs == sans -> true ; format(S, ":- dynamic rang_relation/2.~n", []) ),
            ( Rangs == faits -> format(S, "rang_relation(r_essai, 2).~n", []) ; true )
        ),
        close(S)),
    user:use_module(Fichier, []).

% le montage est bien celui qu'on veut tester : K voit H, implémenté dans X, et `user` ne le voit pas de X
vient_de(K, X, H) :-
    assertion(predicate_property(K:H, implementation_module(X))),
    assertion(\+ predicate_property(user:H, implementation_module(X))).

:- begin_tests(heritage_k_importe).

test(les_deux_de_x, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, X, Fx),
    creer_importeur([src(Fx, tout)], sans, sans, non, K, _),
    vient_de(K, X, manifeste(_)), vient_de(K, X, rang_relation(_, _)),
    verifier(K, "publies", V).

% X définit les deux, K n'importe que manifeste/1 et n'a pas de rang_relation/2
test(manifeste_seul_de_x_sans_rang, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, X, Fx),
    creer_importeur([src(Fx, manifeste)], sans, sans, non, K, _),
    vient_de(K, X, manifeste(_)),
    assertion(\+ predicate_property(K:rang_relation(_, _), defined)),
    verifier(K, "absents", V).

test(manifeste_seul_de_x_rang_local, [forall((combo(_, T, V), member(Rg, [vide, faits]))), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, X, Fx),
    creer_importeur([src(Fx, manifeste)], sans, Rg, non, K, _),
    vient_de(K, X, manifeste(_)),
    verifier(K, "publies", V).

% X a un manifeste que K n'importe pas : il n'est pas celui de K, même avec une valeur inconnue
test(rang_seul_de_x_sans_manifeste, [forall(combo(_, T, _)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, X, Fx),
    creer_importeur([src(Fx, rang)], sans, sans, non, K, _),
    vient_de(K, X, rang_relation(_, _)),
    assertion(\+ predicate_property(K:manifeste(_), defined)),
    verifier(K, "publies", "sans_objet").

% le manifeste local de K compte, pas celui de X (différent) resté hors de la liste d'import
test(rang_seul_de_x_manifeste_local, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    r02(R), marque(P),
    creer_k(termes([R, P]), faits, X, Fx),
    creer_importeur([src(Fx, rang)], termes(T), sans, non, K, _),
    vient_de(K, X, rang_relation(_, _)),
    verifier(K, "publies", V).

% cas limite : rang_relation/2 importé sans aucun fait
test(rang_de_x_sans_fait, [setup(preparer), cleanup(nettoyer)]) :-
    creer_k(sans, vide, X, Fx),
    creer_importeur([src(Fx, tout)], sans, sans, non, K, _),
    vient_de(K, X, rang_relation(_, _)),
    verifier(K, "publies", "sans_objet").

test(deux_modules_sources, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), sans, X1, F1),
    creer_k(sans, faits, X2, F2),
    creer_importeur([src(F1, tout), src(F2, tout)], sans, sans, non, K, _),
    vient_de(K, X1, manifeste(_)), vient_de(K, X2, rang_relation(_, _)),
    verifier(K, "publies", V).

% `user` et `system` ont les leurs, ou `user` en importe d'un AUTRE module : ceux que K tire de X restent les siens
test(user_ou_system_ont_les_leurs,
     [forall((combo(_, T, V), member(Ou, [user, system, user_d_un_autre]))), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, X, Fx),
    creer_importeur([src(Fx, tout)], sans, sans, non, K, _),
    r02(R), marque(P),
    (   Ou == user_d_un_autre
    ->  creer_k(termes([R, P]), faits, _, Fy), importer_dans_user(Fy, tout)
    ;   definir_dans(Ou, termes([R, P]), faits)
    ),
    vient_de(K, X, manifeste(_)), vient_de(K, X, rang_relation(_, _)),
    verifier(K, "publies", V).

:- end_tests(heritage_k_importe).

% ------------------------------------------------------------------------------------------------------------------
% LA LIMITE ÉCRITE dans la spécification (docs/USAGES_SORTIE.md, § de k_rangs), figée ici : ce n'est PAS un comportement
% souhaité. K importe explicitement de X un prédicat que `user` importe aussi de X : K est tenu pour héritier, et la sortie le
% dit « absents » / « sans_objet » sans erreur. Si la règle est un jour affinée, ces attendus changent AVEC la spécification.

:- begin_tests(heritage_k_limite).

% même les manifestes fautifs (valeur inconnue, terme répété) donnent "sans_objet" sans erreur : ils ne sont pas lus
test(k_et_user_importent_de_x, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, _, Fx),
    creer_importeur([src(Fx, tout)], sans, sans, non, K, _),
    verifier(K, "publies", V),
    importer_dans_user(Fx, tout),
    verifier(K, "absents", "sans_objet").

test(user_n_importe_que_le_manifeste_de_x, [forall(combo(_, T, _)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, _, Fx),
    creer_importeur([src(Fx, tout)], sans, sans, non, K, _),
    importer_dans_user(Fx, manifeste),
    verifier(K, "publies", "sans_objet").

test(user_n_importe_que_le_rang_de_x, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, _, Fx),
    creer_importeur([src(Fx, tout)], sans, sans, non, K, _),
    importer_dans_user(Fx, rang),
    verifier(K, "absents", V).

% K réexporte X et `user` importe K : `user` tient alors ces prédicats de X, comme K ; la limite écrite s'applique aussi
test(k_reexporte_x_et_user_importe_k, [forall(combo(_, T, V)), setup(preparer), cleanup(nettoyer)]) :-
    creer_k(termes(T), faits, X, Fx),
    creer_importeur([src(Fx, tout)], sans, sans, oui, K, F),
    vient_de(K, X, manifeste(_)),
    verifier(K, "publies", V),
    importer_dans_user(F, tout),
    assertion(predicate_property(user:manifeste(_), implementation_module(X))),
    verifier(K, "absents", "sans_objet").

:- end_tests(heritage_k_limite).

% ------------------------------------------------------------------------------------------------------------------
% K == none

:- begin_tests(heritage_k_none).

test(user_propre, [setup(preparer), cleanup(nettoyer)]) :- verifier(none, "absents", "sans_objet").

test(user_definit, [setup(preparer), cleanup(nettoyer)]) :-
    r02(R), marque(P), definir_dans(user, termes([R, P]), faits),
    verifier(none, "absents", "sans_objet").

test(user_importe, [setup(preparer), cleanup(nettoyer)]) :-
    r02(R), cache(P), creer_k(termes([R, P]), faits, _, F),
    importer_dans_user(F, tout),
    verifier(none, "absents", "sans_objet").

test(system_definit, [setup(preparer), cleanup(nettoyer)]) :-
    r02(R), cache(P), definir_dans(system, termes([R, P]), faits),
    verifier(none, "absents", "sans_objet").

:- end_tests(heritage_k_none).

% ------------------------------------------------------------------------------------------------------------------
% Propriété générale : la réponse pour K ne dépend que de ce que K définit, quel que soit l'état de `user`

% l'attendu de second_rang d'après la spécification, pour les termes d'un manifeste de K (ou `sans`)
spec_second_rang(sans, "sans_objet").
spec_second_rang(termes(T), V) :-
    findall(R, member(regle_pivot_dbnary(R), T), Rs),
    findall(P, member(pivot_rang_2(P), T), Ps),
    (   ( Rs = [_, _|_] ; Ps = [_, _|_]
        ; member(R1, Rs), \+ memberchk(R1, [pivot_sens_a_sens_0_2, pivot_traduction_anglaise_0_1])
        ; member(P1, Ps), \+ memberchk(P1, [cache, visible_marque])
        )
    ->  V = erreur
    ;   Rs == [pivot_sens_a_sens_0_2], Ps == [visible_marque] -> V = "passage_unique"
    ;   Rs == [pivot_sens_a_sens_0_2] -> V = "non_calcule"
    ;   V = "sans_objet"
    ).
spec_k_rangs(sans, "absents") :- !.
spec_k_rangs(_, "publies").

tirer_manifeste(M) :-
    random_member(Forme, [sans, termes, termes, termes, termes, termes]),
    (   Forme == sans -> M = sans
    ;   random_member(Rs, [[], [pivot_sens_a_sens_0_2], [pivot_sens_a_sens_0_2], [pivot_sens_a_sens_0_2],
                           [pivot_traduction_anglaise_0_1], [regle_essai_inconnue],
                           [pivot_sens_a_sens_0_2, pivot_sens_a_sens_0_2]]),
        random_member(Ps, [[], [cache], [cache], [visible_marque], [visible_marque], [valeur_essai_inconnue],
                           [cache, visible_marque]]),
        maplist([X, regle_pivot_dbnary(X)]>>true, Rs, TR),
        maplist([X, pivot_rang_2(X)]>>true, Ps, TP),
        append(TR, TP, T0), random_permutation(T0, T),
        M = termes(T)
    ).

% l'état de `user` compatible avec K (on n'importe de K que ce qu'il définit)
tirer_user(Man, Rangs, U) :-
    findall(I, importable(Man, Rangs, I), Is),
    tirer_manifeste(M2), random_member(R2, [sans, vide, faits]),
    append(Is, [rien, local(M2, R2), autre(M2, R2)], Choix),
    random_member(U, Choix).
importable(termes(_), _, importe(manifeste)).
importable(_, R, importe(rang)) :- R \== sans.
importable(termes(_), R, importe(tout)) :- R \== sans.

mettre_dans_user(rien, _).
mettre_dans_user(importe(Q), F) :- importer_dans_user(F, Q).
mettre_dans_user(local(M, R), _) :- definir_dans(user, M, R).
mettre_dans_user(autre(M, R), _) :- creer_k(M, R, _, F2), importer_dans_user(F2, tout).

un_cas(G, I) :-
    tirer_manifeste(Man), random_member(Rangs, [sans, vide, faits]),
    tirer_user(Man, Rangs, U),
    spec_k_rangs(Rangs, AttR), spec_second_rang(Man, AttS),
    setup_call_cleanup(
        preparer,
        (   creer_k(Man, Rangs, K, F),
            mettre_dans_user(U, F),
            observe(K, R, S)
        ),
        nettoyer),
    (   R-S == AttR-AttS -> true
    ;   format(user_error, "graine ~w, cas ~w : K(~q, ~q), user ~q : obtenu ~q, attendu ~q~n",
               [G, I, Man, Rangs, U, R-S, AttR-AttS]),
        fail
    ).

% Même propriété, K tirant chaque prédicat de nulle part, de lui-même ou d'un module source ; `user` n'importe jamais la
% source (ce serait la limite écrite)
tirer_origine(O) :- random_member(O, [local, importe]).

un_cas_importe(G, I) :-
    tirer_manifeste(Man), random_member(Rangs, [sans, vide, faits]),
    tirer_origine(OM), tirer_origine(OR),
    tirer_manifeste(M2), random_member(R2, [sans, vide, faits]),
    random_member(U, [rien, local(M2, R2), autre(M2, R2)]),
    spec_k_rangs(Rangs, AttR), spec_second_rang(Man, AttS),
    setup_call_cleanup(
        preparer,
        (   ( OM == importe, Man \== sans -> creer_k(Man, sans, _, FM), SM = [src(FM, tout)], ML = sans ; SM = [], ML = Man ),
            ( OR == importe, Rangs \== sans -> creer_k(sans, Rangs, _, FR), SR = [src(FR, tout)], RL = sans ; SR = [], RL = Rangs ),
            append(SM, SR, Sources),
            creer_importeur(Sources, ML, RL, non, K, F),
            mettre_dans_user(U, F),
            observe(K, R, S)
        ),
        nettoyer),
    (   R-S == AttR-AttS -> true
    ;   format(user_error, "graine ~w, cas importé ~w : K(~q ~w, ~q ~w), user ~q : obtenu ~q, attendu ~q~n",
               [G, I, Man, OM, Rangs, OR, U, R-S, AttR-AttS]),
        fail
    ).

:- begin_tests(heritage_k_propriete).

test(la_reponse_ne_depend_que_de_k) :-
    graine(G), nombre_de_cas(N), set_random(seed(G)),
    findall(I, ( between(1, N, I), \+ un_cas(G, I) ), Echecs),
    length(Echecs, NE),
    ( NE =:= 0 -> true ; format(user_error, "~w cas en échec sur ~w (graine ~w)~n", [NE, N, G]) ),
    assertion(Echecs == []).

test(les_predicats_importes_sont_ceux_de_k) :-
    graine(G), nombre_de_cas(N), set_random(seed(G)),
    findall(I, ( between(1, N, I), \+ un_cas_importe(G, I) ), Echecs),
    length(Echecs, NE),
    ( NE =:= 0 -> true ; format(user_error, "~w cas importés en échec sur ~w (graine ~w)~n", [NE, N, G]) ),
    assertion(Echecs == []).

:- end_tests(heritage_k_propriete).

% ------------------------------------------------------------------------------------------------------------------
% Le chemin réel : connaissances_k, qui exporte manifeste/1 et rang_relation/2, importé dans `user` sans liste

% construire_k_ci(+Rang2, -Dossier) : la configuration de la CI, règle 0.2, pivot_rang_2 donné, sans jugement
construire_k_ci(Rang2, Sortie) :-
    dossier_k(D), format(atom(Cfg), "~w/cfg_~w", [D, Rang2]), make_directory(Cfg),
    sous_racine('oedipamaas/k/configs/ci.pl', Src),
    read_file_to_string(Src, Texte, [encoding(utf8)]),
    directory_file_path(Cfg, 'ci.pl', C),
    setup_call_cleanup(
        open(C, write, S, [encoding(utf8)]),
        format(S, "~s~nconfig(regle_pivot_dbnary, pivot_sens_a_sens_0_2).~nconfig(pivot_rang_2, ~w).~n", [Texte, Rang2]),
        close(S)),
    directory_file_path(Cfg, 'jugements_ci.pl', J),
    setup_call_cleanup(open(J, write, S2), true, close(S2)),
    format(atom(Sortie), "~w/k_~w", [D, Rang2]),
    sous_racine('oedipamaas/k/construire.pl', Constr),
    lancer([Constr, '--config', C, '--sortie', Sortie], _).

lancer(Args, Out) :-
    racine_testee(R),
    process_create(path(swipl), Args, [cwd(R), stdout(pipe(O)), stderr(pipe(E)), process(P),
                                       environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
    read_string(O, _, Out), read_string(E, _, Err), close(O), close(E), process_wait(P, Statut),
    ( Statut == exit(0) -> true ; throw(error(processus(Args, Statut, Out, Err), _)) ).

% interroger(+DossierK, +Import, -Reponse) : un processus neuf ; Import = avec | sans (l'import dans `user`)
interroger(K, Import, Reponse) :-
    sous_racine('oedipamaas/socle/sortie_noyau.pl', Sortie),
    sous_racine('oedipamaas/k/connaissances_k.pl', Ck),
    ( Import == avec -> Liste = "user:use_module(~q)" ; Liste = "user:use_module(~q, [])" ),
    format(string(U), Liste, [Ck]),
    format(atom(But),
           "use_module(~q, []), ~s, connaissances_k:charger(~q), sortie_noyau:k_rangs(connaissances_k, R), sortie_noyau:second_rang(connaissances_k, S), writeq(R-S), write('.'), nl",
           [Sortie, U, K]),
    lancer(['-g', But, '-t', halt], Out),
    term_string(Reponse, Out).

:- begin_tests(heritage_k_reel).

test(connaissances_k_importe_dans_user,
     [forall(member(Rang2-Attendu, [cache-"non_calcule", visible_marque-"passage_unique"]))]) :-
    construire_k_ci(Rang2, D),
    interroger(D, sans, Sans),
    assertion(Sans == "publies"-Attendu),
    interroger(D, avec, Avec),
    assertion(Avec == "publies"-Attendu).

:- end_tests(heritage_k_reel).

% le dossier temporaire est retiré à la fin du processus
:- initialization(at_halt(( dossier_temporaire(D), exists_directory(D) -> delete_directory_and_contents(D) ; true ))).
