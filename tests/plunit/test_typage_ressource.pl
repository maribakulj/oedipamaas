:- encoding(utf8).
/*  La ressource BASE/typage_libelles.pl (docs/ETAPE2_SENS_LIBELLES.md, § 6.2) : écriture canonique (termes triés, mêmes octets),
    empreinte (« une ressource périmée est refusée (index_perime), sans repli »), termes clos et de la forme attendue.
    Interface : typage_ressource (ecrire_ressource/2, charger_ressource/1, decharger_ressource/0) ; l'empreinte est écrite par
    empreinte_code, comme le font les maillons de la chaîne. La ressource écrite est calculée sur la base synthétique
    (aide_typage_base.pl). Graine : OEDIPAMAAS_GRAINE_TYPAGE (20261224). */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module('aide_typage').
:- use_module('aide_typage_base').
:- use_module('../../oedipamaas/typage/ressource', []).
:- use_module('../../oedipamaas/socle/empreinte_code', []).

:- dynamic ressource_/1.
ressource_essai(R) :- ressource_(R), !.
ressource_essai(R) :- installer_base([]), lire_config_defaut(C), calculer(C, R), assertz(ressource_(R)).

% une base temporaire : la ressource, une entrée (iconclass.pl) et l'empreinte du code chargé
base(Base) :-
    ressource_essai(R), dossier_temporaire(Base),
    directory_file_path(Base, 'iconclass.pl', E), ecrire_fichier(E, [iconclass(essai)]),
    directory_file_path(Base, 'typage_libelles.pl', F),
    typage_ressource:ecrire_ressource(F, R),
    empreinte(Base).

empreinte(Base) :-
    empreinte_code:racine_du_depot(Racine),
    empreinte_code:fichiers_du_code(Racine, [], Fichiers),
    directory_file_path(Base, 'iconclass.pl', E), empreinte_code:sha256_fichier(E, H),
    empreinte_code:ecrire_empreinte_produit(Base, typage_libelles, Racine, Fichiers, ['iconclass.pl'-H], []).

charger(Base) :- typage_ressource:charger_ressource(Base).
decharger :- typage_ressource:decharger_ressource.

% refusée par index_perime, et rien n'est chargé (aucun repli)
refusee(Base) :-
    decharger,
    catch(( charger(Base), Obt = chargee ), error(index_perime([typage_libelles-_|_], _), _), Obt = perimee),
    assertion(Obt == perimee),
    assertion(rien_de_charge).

rien_de_charge :- \+ fait_charge(_).
fait_charge(F) :-
    member(N/A, [version_typage/1, point/6, domaine_initial/3, exclusion/4, domaine/3, temoin/2, premisse/2]),
    functor(F, N, A), current_predicate(typage_libelles:N/A), call(typage_libelles:F).

ajouter(Base, Nom, Texte) :-
    directory_file_path(Base, Nom, F),
    setup_call_cleanup(open(F, append, S), format(S, "~w~n", [Texte]), close(S)).

:- begin_tests(typage_ressource, [cleanup(decharger)]).

test(chargee_quand_a_jour) :-
    base(B), decharger, charger(B),
    assertion(typage_libelles:version_typage(v(_, _, borne_cas(64)))),
    ressource_essai(ressource(_, Ps, _, Es, Ds, _, _, _, _, _, _)),
    findall(P, typage_libelles:point(P, _, _, _, _, _), L1), length(L1, N1), length(Ps, N2), assertion(N1 == N2),
    findall(exclusion(P, V, C, Pr), typage_libelles:exclusion(P, V, C, Pr), E1), length(E1, M1), length(Es, M2), assertion(M1 == M2),
    findall(P, typage_libelles:domaine(P, _, _), D1), length(D1, K1), length(Ds, K2), assertion(K1 == K2).

test(entree_modifiee_refusee) :- base(B), ajouter(B, 'iconclass.pl', 'iconclass(change).'), refusee(B).

test(produit_modifie_refuse) :- base(B), ajouter(B, 'typage_libelles.pl', '% une ligne de plus'), refusee(B).

test(sans_empreinte_refusee) :-
    base(B), empreinte_code:fichier_empreinte_produit(B, typage_libelles, E), delete_file(E), refusee(B).

test(code_modifie_refuse) :-
    base(B),
    empreinte_code:racine_du_depot(Racine),
    empreinte_code:fichiers_du_code(Racine, [], [Rel-_|R]),
    directory_file_path(B, 'iconclass.pl', En), empreinte_code:sha256_fichier(En, H),
    empreinte_code:ecrire_empreinte_produit(B, typage_libelles, Racine,
        [Rel-'0000000000000000000000000000000000000000000000000000000000000000'|R], ['iconclass.pl'-H], []),
    refusee(B).

% cas limite : un terme non clos ou inconnu est refusé, même avec une empreinte à jour
test(terme_non_clos_refuse) :-
    base(B), ajouter(B, 'typage_libelles.pl', 'domaine(p(x), _, fixe).'), empreinte(B), decharger,
    catch(( charger(B), Obt = chargee ), error(E, _), Obt = refus(E)),
    assertion(Obt \== chargee), assertion(rien_de_charge).

test(terme_inconnu_refuse) :-
    base(B), ajouter(B, 'typage_libelles.pl', 'intrus(a).'), empreinte(B), decharger,
    catch(( charger(B), Obt = chargee ), error(E, _), Obt = refus(E)),
    assertion(Obt \== chargee), assertion(rien_de_charge).

% aucune directive de la ressource n'est exécutée (lecture contrôlée, comme definitions_index)
test(directive_jamais_executee) :-
    base(B),
    ajouter(B, 'typage_libelles.pl', ':- assertz(user:typage_intrus).'), empreinte(B), decharger,
    catch(ignore(charger(B)), error(_, _), true),
    assertion(\+ catch(user:typage_intrus, _, fail)).

% écriture canonique : les listes permutées et répétées donnent les mêmes octets, triés et clos
test(ecriture_canonique) :-
    graine(G), set_random(seed(G)), ressource_essai(R),
    R =.. [ressource, V|Listes],
    maplist(permuter, Listes, Listes1),
    Listes1 = [L1|Reste], append(L1, L1, L1d), R2 =.. [ressource, V, L1d|Reste],
    dossier_temporaire(D),
    directory_file_path(D, 'a.pl', A), directory_file_path(D, 'b.pl', Bf),
    typage_ressource:ecrire_ressource(A, R), typage_ressource:ecrire_ressource(Bf, R2),
    read_file_to_string(A, SA, []), read_file_to_string(Bf, SB, []),
    assertion(SA == SB).

test(ecriture_refuse_un_terme_non_clos, [throws(error(_, _))]) :-
    ressource_essai(ressource(V, Ps, I, E, D, M, Ap, T, Pr, K, S)),
    dossier_temporaire(Dir), directory_file_path(Dir, 'c.pl', F),
    typage_ressource:ecrire_ressource(F, ressource(V, Ps, I, E, [domaine(_, [1], fixe)|D], M, Ap, T, Pr, K, S)).

:- end_tests(typage_ressource).
