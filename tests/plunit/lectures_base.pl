/*  Outils communs aux tests de l'étape 1 qui demandent la base compilée (test_lectures_libelles_spec.pl,
    test_lectures_sortie_spec.pl). Ce n'est pas un fichier de tests.

    VARIABLES D'ENVIRONNEMENT
      OEDIPAMAAS_BASE                  la base compilée ; absente, les groupes sont SAUTÉS avec un avertissement
      OEDIPAMAAS_INDEX_AVANT_ETAPE1    le requetes_index.pl d'AVANT l'étape 1 (main df444a62 ; sha256 b1d6ca7d..., celui de
                                       /tmp/pr1_impl/base_avant) ; absent, les invariants métamorphiques sont SAUTÉS avec un
                                       avertissement ; un autre fichier fait ÉCHOUER le groupe (l'invariant deviendrait vide)

    Les lectures construites sont injectées dans libelles_lus:partie/7 (le temps d'un test), comme dans
    test_lot2_detecteurs_spec.pl : le prédicat est rendu dynamique AVANT que la base le charge.  */
:- module(lectures_base,
          [ base_disponible/0, charger_la_base/0, avec_lectures/2, mots_lus/3, inclus_dans/4, meme_requete/4,
            atomes_formule/2, nom_dans/2, type_dans/2, bien_formee_formule/1, avant_disponible/0, charger_avant/0, ancien/8 ]).
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).

:- dynamic libelles_lus:partie/7.
:- dynamic base_chargee/0, avant_charge/0, k_inclusion/1, ancien/8.
:- prolog_load_context(directory, D), asserta(dossier(D)).
:- meta_predicate avec_lectures(+, 0).

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
           ( directory_file_path(B, F, P), exists_file(P) )),
    directory_file_path(B, 'libelles_lus.pl', FL), exists_file(FL),
    directory_file_path(B, 'definitions_index.pl', FD), exists_file(FD),
    !.

avant_disponible :- base_disponible, getenv('OEDIPAMAAS_INDEX_AVANT_ETAPE1', P), P \== '', exists_file(P).

:- initialization(avertir).
avertir :-
    (   base_disponible -> true
    ;   format(user_error, "lectures_base : ATTENTION : OEDIPAMAAS_BASE absente ou incomplete : les groupes sur la base sont SAUTES~n", []) ),
    (   avant_disponible -> true
    ;   format(user_error, "lectures_base : ATTENTION : OEDIPAMAAS_INDEX_AVANT_ETAPE1 absente : les invariants metamorphiques sont SAUTES~n", []) ).

charger_la_base :-
    (   base_chargee -> true
    ;   getenv('OEDIPAMAAS_BASE', Base),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus, definitions_index, requetes_index]), charger_fichier(Base, F)),
        dossier(D),
        atom_concat(D, '/../../oedipamaas/socle/', S),
        forall(member(M, [requetes_iconclass, satisfaction, normalisation, inclusion, fidelite]),
               ( atomic_list_concat([S, M, '.pl'], Fm), use_module(Fm, []) )),
        atom_concat(D, '/../../outils/noyau/choix_k.pl', Fk), use_module(Fk, []),
        fidelite:charger_registre_de_la_base(Base),
        % le K et la normalisation de outils/requetes/comparer.pl (--k-convention d30 : sans elle, les sens de WOLF ne sont que des
        % hypothèses et toute inclusion en français est indéterminée)
        choix_k:valider_et_choisir_k(o{k_convention: d30}, KInfo), choix_k:k_module(KInfo, K),
        assertz(k_inclusion(K)),
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

% l'index d'avant : lu terme à terme dans ancien/8, après contrôle de son empreinte
sha256_avant('b1d6ca7d0a3e6a73364b77847733841fc3ae82b274eaf77fe358234f7aa16f12').

charger_avant :-
    (   avant_charge -> true
    ;   getenv('OEDIPAMAAS_INDEX_AVANT_ETAPE1', P),
        setup_call_cleanup(process_create(path(sha256sum), [P], [stdout(pipe(O))]), read_line_to_string(O, L), close(O)),
        sub_string(L, 0, 64, _, H0), atom_string(H, H0), sha256_avant(Att),
        (   H == Att -> true ; throw(error(index_d_avant_inattendu(P, H), _)) ),
        setup_call_cleanup(open(P, read, S, [encoding(utf8)]), lire_index(S), close(S)),
        assertz(avant_charge)
    ).
lire_index(S) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = requete_compilee(N, Lg, Ty, Su, Ne, St, Rs, Fa) -> assertz(ancien(N, Lg, Ty, Su, Ne, St, Rs, Fa)) ; true ),
        lire_index(S)
    ).

% --- Les lectures construites --------------------------------------------------------------------------------------------------

% mots_lus(+Mots, -Net, -Mots9) : w(Forme, Lemme, UPOS, Traits, Tete, Relation)
mots_lus(Ws, Net, Ms) :- mots_lus(Ws, 1, 0, Fs, Ms), atomic_list_concat(Fs, Net).
mots_lus([], _, _, [], []).
mots_lus([w(F, Lm, U, Tr, H, Dp)|Ws], I, Prec, [Txt|Fs], [mot(I, F, Lm, U, Tr, H, Dp, Deb, Fin)|Ms]) :-
    (   I == 1 -> Deb = 0, Txt = F
    ;   memberchk(F, [',', ';', ':', '.', ')']) -> Deb = Prec, Txt = F
    ;   Deb is Prec + 1, atom_concat(' ', F, Txt)
    ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1,
    mots_lus(Ws, I1, Fin, Fs, Ms).

% avec_lectures(+Lectures, :But) : Lectures = [lecture(N, Langue, Mots)] ; la partie propre de N dans la langue est remplacée,
% l'autre langue est retirée ; tout est restauré ensuite (et les tables du type du libellé oubliées, avant comme après)
avec_lectures(Lectures, But) :-
    findall(N, member(lecture(N, _, _), Lectures), Ns0), sort(Ns0, Ns),
    findall(partie(N, L, A, B, C, D, E), ( member(N, Ns), libelles_lus:partie(N, L, A, B, C, D, E) ), Anciennes),
    setup_call_cleanup(
        ( forall(member(N, Ns), retractall(libelles_lus:partie(N, _, _, _, _, _, _))),
          forall(member(lecture(N, L, Ws), Lectures),
                 ( mots_lus(Ws, Net, Ms), assertz(libelles_lus:partie(N, L, 1, propre, Net, [], [phrase(Ms)])) )),
          oublier_types(Ns) ),
        once(But),
        ( forall(member(N, Ns), retractall(libelles_lus:partie(N, _, _, _, _, _, _))),
          forall(member(P, Anciennes), assertz(libelles_lus:P)),
          oublier_types(Ns) )).
oublier_types(Ns) :- forall(member(N, Ns), abolish_table_subgoals(definitions:type_libelle(N, _))).

% --- Les requêtes ----------------------------------------------------------------------------------------------------------------

% inclus_dans(+Langue, +F1, +F2, -R) : F1 implique-t-elle F2 (inclusion.pl) ? R = oui | non(_) | indetermine(_)
inclus_dans(L, F1, F2, R) :-
    k_inclusion(K),
    inclusion:inclusion(K, normalisation:enrichir(L), requete(a, F1), requete(b, F2), [langue_requete(L)], R).

meme_requete(_, F1, F2, oui) :- F1 == F2, !.
meme_requete(L, F1, F2, R) :-
    inclus_dans(L, F1, F2, R1), inclus_dans(L, F2, F1, R2),
    ( R1 == oui, R2 == oui -> R = oui ; R = non(R1-R2) ).

atomes_formule(requete(_, F), As) :- !, atomes_formule(F, As).
atomes_formule(F, As) :- requetes:atomes(F, Ps), findall(A, member(_-A, Ps), As).
nom_dans(F, Nom) :- atomes_formule(F, As), member(nom(_, Ks), As), memberchk(Nom, Ks), !.
type_dans(F, T) :- atomes_formule(F, As), member(type(_, T), As), !.
bien_formee_formule(requete(I, F)) :- requetes:bien_formee(requete(I, F), []).
