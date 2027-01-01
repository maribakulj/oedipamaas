:- encoding(utf8).
/*  Tests ajoutés après la vérification des 11 mutants survivants de la campagne de mutation de K
    (docs/SPECIFICATION_K.md, version 0.2). Les attendus viennent de la spécification, jamais du code testé.

    Les assistants de lancement (lance/2, alterer_manifeste/4, refus/2...) sont ceux de test_k_invariants.pl, chargé tel quel
    (aucune modification de ce fichier). Lancement :
        cd tests/plunit && swipl -g run_survivants -t halt test_k_mutants.pl
    (un run_tests/0 sans argument rejouerait aussi les 393 tests de test_k_invariants.pl, chargé pour ses assistants.)

    GÉNÉRATIF : graine fixe 20261206, ou OEDIPAMAAS_GRAINE_K_MUTANTS ; nombre d'itérations 300, ou OEDIPAMAAS_K_CAS_MUTANTS.
    Un échec écrit la graine et l'entrée sur la sortie d'erreur.

    Unités :
      k_survivants_cle         INV-N1 / § 4 : la clé de recherche commence par une NFC (mutant cle_nfc, VRAIE lacune de test)
      k_survivants_wolf        § 1 (K1 : jamais de filtrage en silence) : première ligne d'un WOLF sans en-tête (mutant wolf_entete) ;
                               INV-R3 : arité fausse refusée même si un second lecteur la voit (mutant wolf_arite, défense redondante)
      k_survivants_chargement  § 6.3, § 7.1 règle 6 : un mode inconnu partout cohérent est refusé (mutants charger_mode, charger_c3)
      k_survivants_compilateur § 7.1 règle 1, INV-C3, INV-Q1 : le compilateur ne fonde aucun appui sur un jugement non recevable (mutant recevabilite) */
:- use_module(library(plunit)).
:- use_module(library(unicode)).
:- use_module(library(random)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- ensure_loaded(test_k_invariants).
:- use_module('../../oedipamaas/k/cles', [cle_recherche/2]).
:- use_module('../../oedipamaas/k/compiler', [compiler/3]).

run_survivants :- run_tests([k_survivants_cle, k_survivants_wolf, k_survivants_chargement, k_survivants_compilateur]).

graine_m(S) :- ( getenv('OEDIPAMAAS_GRAINE_K_MUTANTS', A), atom_number(A, S0) -> S = S0 ; S = 20261206 ).
iterations_m(N) :- ( getenv('OEDIPAMAAS_K_CAS_MUTANTS', A), atom_number(A, N0) -> N = N0 ; N = 300 ).

codes_cle(Codes, CleCodes) :- atom_codes(A, Codes), cle_recherche(A, K), atom_codes(K, CleCodes).

% =====================================================================================================================
% § 4 : cle_recherche = NFC, puis pliage de casse complet, puis NFC. Le premier NFC compte : il réordonne les marques
% combinantes (ordre canonique) AVANT le pliage, qui change la classe de combinaison de U+0345.
% =====================================================================================================================
:- begin_tests(k_survivants_cle).

% Valeurs calculées à la main d'après le § 4 (et Unicode : CompositionExclusions, CaseFolding.txt) :
%   E U+0345 U+0301 -> NFC : U+0301 (ccc 230) passe avant U+0345 (ccc 240), E+U+0301 -> U+00C9 ; U+0345 reste
%                    -> pliage : U+00C9 -> U+00E9, U+0345 -> U+03B9 ; NFC : sans changement  => [E9, 3B9]
test(ypogegrammeni_avant_accent_est_reordonne_avant_le_pliage) :-
    codes_cle([0x45, 0x345, 0x301], K), K == [0xE9, 0x3B9].
%   alpha U+0345 U+0313 -> NFC : U+0313 avant U+0345, alpha+U+0313 -> U+1F00 ... + U+0345 -> U+1F80 (alpha psili ypogegrammeni)
%                    -> pliage complet (statut F) : U+1F80 -> U+1F00 U+03B9 ; NFC : sans changement  => [1F00, 3B9]
test(alpha_ypogegrammeni_psili_en_ordre_non_canonique) :-
    codes_cle([0x3B1, 0x345, 0x313], K), K == [0x1F00, 0x3B9].
% deux écritures canoniquement équivalentes ont la même clé (l'ordre non canonique ne change pas la clé)
test(l_ordre_non_canonique_et_l_ordre_canonique_ont_la_meme_cle) :-
    codes_cle([0x45, 0x345, 0x301], K1), codes_cle([0x45, 0x301, 0x345], K2), K1 == K2.
% négatif : le premier NFC n'est pas un retrait de diacritique ni un NFKC (§ 4) : e, é et la ligature restent distincts
test(pas_de_retrait_de_diacritique_apres_le_reordonnancement) :-
    codes_cle([0x45, 0x345, 0x301], K), codes_cle([0x45, 0x345], Ksans), K \== Ksans, \+ K = [0x65|_].
% « ① » (U+2460) a une décomposition de compatibilité (NFKC : « 1 ») mais aucun pliage de casse : la clé le garde (la ligature « fi », elle, se plie : § 4, statut F)
test(pas_de_nfkc) :- codes_cle([0x2460], K), K == [0x2460].
% limite : la chaîne vide, et l'idempotence de la clé
test(chaine_vide) :- codes_cle([], K), K == [].
test(la_cle_est_idempotente) :-
    codes_cle([0x45, 0x345, 0x301], K), atom_codes(A, K), cle_recherche(A, K2), atom_codes(K2, K2c), K2c == K.
% GÉNÉRATIF : cle(X) = cle(NFC(X)) = cle(NFD(X)) (conséquence directe du § 4 : la clé commence par NFC ; les NFC/NFD de référence
% sont ceux de la bibliothèque unicode, pas ceux de K)
test(la_cle_ne_depend_que_de_la_classe_d_equivalence_canonique) :-
    graine_m(S), iterations_m(N), set_random(seed(S)),
    forall(between(1, N, I),
           (   chaine_au_hasard(Cs), atom_codes(X, Cs), unicode_nfc(X, Xc), unicode_nfd(X, Xd),
               cle_recherche(X, K), cle_recherche(Xc, Kc), cle_recherche(Xd, Kd),
               (   K == Kc, K == Kd -> true
               ;   format(user_error, "propriété violée (graine ~w, itération ~w) sur ~q : cle(X)=~q cle(NFC)=~q cle(NFD)=~q~n", [S, I, Cs, K, Kc, Kd]), fail ) )).
chaine_au_hasard(Cs) :-
    Bases = [0x41, 0x45, 0x61, 0x65, 0x49, 0x3B1, 0x3B7, 0x3C9, 0x391, 0x130],
    Marques = [0x300, 0x301, 0x303, 0x308, 0x313, 0x314, 0x323, 0x342, 0x345, 0x345],
    random_between(1, 3, Nb), length(Bs, Nb), maplist({Bases}/[B]>>random_member(B, Bases), Bs),
    random_between(0, 4, Nm), length(Ms, Nm), maplist({Marques}/[M]>>random_member(M, Marques), Ms),
    append(Bs, Ms, Tous), random_permutation(Tous, Cs).

:- end_tests(k_survivants_cle).

% =====================================================================================================================
% WOLF : l'en-tête et l'arité
% =====================================================================================================================
wolf_entete_texte("# wolf\tfra\thttps://example.invalid/synthetique\tCeCILL-C\n").
entree_wolf_presente(R, Forme) :- termes_k(R, Ts), formes(Ts, wolf, Forme, L), L = [_|_].
% le refus cite le fichier WOLF (le message porte son nom : wn-data-fra.tab, le fichier WOLF de OMW)
cite_wolf(R) :- messages(R, M), sub_string(M, _, _, _, "wn-data-fra.tab"), !.
remplace_entete_par(Neuf, [remplace(wolf, H, Neuf)]) :- wolf_entete_texte(H).
:- begin_tests(k_survivants_wolf).


% § 6.3 : l'en-tête d'un WOLF est obligatoire ; toute autre première ligne est une erreur de lecture INV-R3, code 2, qui nomme le fichier
% (option A de la vérification des mutants). Jamais une première ligne de données perdue en silence (mutant wolf_entete).
test(temoin_avec_en_tete_la_premiere_ligne_de_donnees_est_lue) :-
    lance([], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu"),
    verifie(R, entree_wolf_presente(R, "machin"), "« machin » (première ligne de données) absente du K sain").
test(sans_en_tete_la_premiere_ligne_est_refusee_inv_r3) :-
    wolf_entete_texte(H), lance([remplace(wolf, H, "")], R),
    refus_de(R, 2, 'INV-R3'), verifie(R, cite_wolf(R), "le refus ne cite pas le fichier WOLF").
% limite : un fichier réduit à une seule ligne de données, sans en-tête
test(un_fichier_d_une_seule_ligne_sans_en_tete_est_refuse_inv_r3) :-
    lance([fichier(wolf, "90000002-n\tfra:lemma\tmachin\n")], R),
    refus_de(R, 2, 'INV-R3'), verifie(R, cite_wolf(R), "le refus ne cite pas le fichier WOLF").
% négatif : une première ligne qui n'est pas un en-tête (ici une ligne quelconque) est refusée
test(une_premiere_ligne_qui_n_est_pas_un_en_tete_est_refusee) :-
    wolf_entete_texte(H), lance([remplace(wolf, H, "ceci n'est pas un en-tete\n")], R),
    refus_de(R, 2, 'INV-R3'), verifie(R, cite_wolf(R), "le refus ne cite pas le fichier WOLF").

% INV-R3 / point 6 : une ligne à quatre colonnes n'est ni ignorée ni tronquée (le quatrième champ ne se perd pas en silence).
% Deux lecteurs la voient (l'import, puis le passage des sens ouverts) : chacun la refuse ; ces tests tombent quand les deux sont aveugles.
test(p6_wolf_ligne_a_quatre_colonnes_dans_l_extrait) :- refus([ajoute(wolf, "90000004-n\tfra:lemma\ta\tb\n")], 'INV-R3').
test(p6_wolf_ligne_a_quatre_colonnes_hors_de_l_extrait) :- refus([ajoute(wolf, "99999999-n\tfra:lemma\ta\tb\n")], 'INV-R3').
test(p6_wolf_ligne_a_quatre_colonnes_dont_le_dernier_champ_est_vide) :- refus([ajoute(wolf, "90000004-n\tfra:lemma\ta\t\n")], 'INV-R3').
test(p6_wolf_ligne_a_quatre_colonnes_en_premiere_donnee) :-
    wolf_entete_texte(H), string_concat(H, "90000002-n\tfra:lemma\tmachin\textra\n", Neuf), remplace_entete_par(Neuf, Mods), refus(Mods, 'INV-R3').
% témoin : trois colonnes exactement, un fichier sans quatrième champ, est lu
test(temoin_trois_colonnes_est_lu) :- sain([ajoute(wolf, "99999999-n\tfra:lemma\ta\n")]).

:- end_tests(k_survivants_wolf).

% =====================================================================================================================
% § 6.3, § 7.1 règle 6 : « un mode inconnu est refusé » au chargement
% =====================================================================================================================
mode_inconnu_partout(Ts0, Ts) :-
    maplist(mode_inconnu_terme, Ts0, Ts).
mode_inconnu_terme(mode_k(_), mode_k(mode_inconnu_du_test)) :- !.
mode_inconnu_terme(k_nomme(A, B, C, D, E, _), k_nomme(A, B, C, D, E, mode_inconnu_du_test)) :- !.
mode_inconnu_terme(T, T).
mode_du_manifeste_inconnu(Ms0, Ms) :- selectchk(mode(_), Ms0, Ms1), Ms = [mode(mode_inconnu_du_test)|Ms1].

:- begin_tests(k_survivants_chargement).

% k.pl (mode_k et k_nomme) et manifeste disent le même mode, inconnu, empreintes recalculées : aucune incohérence interne ne le trahit,
% seule la connaissance des modes le refuse. Le refus est une erreur INV-C3 (§ 6.3 : le chargeur revérifie INV-C3).
test(un_mode_inconnu_partout_coherent_est_refuse_au_chargement, [nondet]) :-
    base_run(R), alterer_manifeste(R, mode_inconnu_partout, mode_du_manifeste_inconnu, D),
    verifie(R, refus_nomme(D, 'INV-C3'), "mode inconnu cohérent dans k.pl, k_nomme et le manifeste : chargé, ou refusé sous une autre règle").
% témoin : la même altération, sans changer le mode, est chargée (le refus vient bien du mode)
test(temoin_meme_alteration_sans_changer_le_mode_est_chargee, [nondet]) :-
    base_run(R), alterer_manifeste(R, identite_termes, identite_termes, D),
    verifie(R, charge_au_chargement(D), "K recopié et recalculé refusé à tort").
% limite : le mode connu (attestees_seules) est accepté
test(le_mode_connu_est_accepte) :- base_run(R), verifie(R, charge_au_chargement(R.sortie), "mode connu refusé").

:- end_tests(k_survivants_chargement).

% =====================================================================================================================
% § 7.1 règle 1, INV-C3, INV-Q1 : « seules les relations attestées et non contestées sont des appuis, sur des jugements
% RECEVABLES ». Le compilateur reçoit ici des termes écrits à la main, dont une qualification qui prétend `attestee` sur un jugement
% non recevable (ce que le qualifier ne produit jamais : la défense du compilateur est la seconde, derrière lui).
% =====================================================================================================================
cfg_compil([config(pivot, wordnet30), config(perimetre_restreint, true), k_nomme(k_essai, [wolf], [attestee], [], p, attestees_seules)]).
termes_compil(Source, Methode, [E, C, R, Q, J]) :-
    % le concept visé est un terme de K (sa catégorie `n` fonde le groupe : donnée imposée par la décision du 07/12, catégorie du concept)
    C = concept('wn30:1-n', wolf, v, prov(f, ligne(1), 'wn30:1-n'), [categorie-n]),
    E = entree(wolf, v, 's1/lion', lion, prov(f, ligne(2), 's1/lion'), [langue-fr]),
    R = relation(r1, lexicalisation, [e(wolf, v, 's1/lion'), 'wn30:1-n'], lecture, ressource_externe, prov(f, ligne(2), 's1/lion')),
    Q = qualification(r1, attestee, normal, [j1], []),
    J = jugement(j1, r1, attestee, Source, Methode, p, v, '2026-12-06', 'essai', []).
appuis_de(Compile, Rel, Appuis) :- findall(A, ( member(A, Compile), compound(A), functor(A, lexicalisation_k, N), N1 is N - 1, arg(N1, A, Rel) ), Appuis).

:- begin_tests(k_survivants_compilateur).

% négatif : une attestation dont la méthode est `aucune`, ou la source anonyme, ne fonde aucun appui
test(un_jugement_a_methode_aucune_ne_fonde_aucun_appui, [nondet]) :-
    cfg_compil(C), termes_compil(personne(relectrice_a), aucune, Ts), compiler(C, Ts, K), appuis_de(K, r1, A), A == [].
test(un_jugement_a_source_anonyme_ne_fonde_aucun_appui, [nondet]) :-
    cfg_compil(C), termes_compil(personne(anonyme), relecture_de_test, Ts), compiler(C, Ts, K), appuis_de(K, r1, A), A == [].
test(un_jugement_a_source_vide_ne_fonde_aucun_appui, [nondet]) :-
    cfg_compil(C), termes_compil(personne(''), relecture_de_test, Ts), compiler(C, Ts, K), appuis_de(K, r1, A), A == [].
test(un_jugement_a_methode_vide_ne_fonde_aucun_appui, [nondet]) :-
    cfg_compil(C), termes_compil(personne(relectrice_a), '', Ts), compiler(C, Ts, K), appuis_de(K, r1, A), A == [].
% positif (témoin) : source et méthode nommées, la même attestation fonde l'appui
test(temoin_un_jugement_recevable_fonde_l_appui, [nondet]) :-
    cfg_compil(C), termes_compil(personne(relectrice_a), relecture_de_test, Ts), compiler(C, Ts, K), appuis_de(K, r1, A), A = [_].

:- end_tests(k_survivants_compilateur).
