:- encoding(utf8).
/*  Tests plunit de outils/comparaisons/rang_premiere_preuve.pl (a_pref_rang). Attendus écrits d'après le § 2.1 du protocole (« première preuve de rang 1
    sous rang_traduction_cumule »), docs/mesures/CAMPAGNE_C5_1912.md, § 3 (« la première preuve ... n'emploie que des sens de rang 1 ») et
    docs/POLITIQUE_PREFERENCE.md, §§ 7.2 et 7.3 (le rang d'un sens ; un sens sans rang n'est pas de rang 1).
        swipl -g run_tests -t halt outils/comparaisons/tests/test_rang_premiere_preuve.pl  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../rang_premiere_preuve').

% un rang de table : w -> rang (l'appui porte son mot) ; « sans » : pas de rang
rang_table(A, R) :- get_dict(w, A, W), table(W, R).
table("un", 1).
table("premier", 1).
table("deux", 2).
table("sans", null).

appui(W, _{lt: "en", cat: "n", w: W, t: "t", k: "p", s0: "100000200", o: "o1"}).
preuve(I, Mots, _{i: I, sigma: "s", j: Js, x: 0}) :- maplist(appui, Mots, Js).
% un code : les preuves dans l'ordre du noyau (listes de mots) ; ps : autant d'éléments
code(N, ListesDeMots, _{n: N, ps: Ps, ordre: Ord}) :-
    findall(P, ( nth1(I, ListesDeMots, Ms), preuve(I, Ms, P) ), Ord),
    findall(x, member(_, Ord), Ps).

:- begin_tests(indicateur).

test(tous_de_rang_1, [true(V-R == true-tous_de_rang_1)]) :- indicateur_des_rangs([1, 1, 1], V, R).
test(un_appui_de_rang_superieur, [true(V-R == false-un_appui_de_rang_superieur_a_1)]) :- indicateur_des_rangs([1, 2], V, R).
test(un_appui_sans_rang_n_est_jamais_de_rang_1, [true(V-R == false-appui_sans_rang)]) :- indicateur_des_rangs([1, null], V, R).
test(sans_rang_dit_avant_rang_superieur, [true(R == appui_sans_rang)]) :- indicateur_des_rangs([3, null], _, R).
test(aucun_appui_lexical_vacuite_non_tranchee, [true(V-R == null-sans_appui_lexical)]) :- indicateur_des_rangs([], V, R).
test(rang_nul_refuse, [throws(error(type_error(_, 0), _))]) :- indicateur_des_rangs([0], _, _).
test(rang_mal_type_refuse, [throws(error(type_error(_, "1"), _))]) :- indicateur_des_rangs(["1"], _, _).
test(liste_partielle_refusee, [throws(error(_, _))]) :- indicateur_des_rangs([1|_], _, _).

:- end_tests(indicateur).

:- begin_tests(premiere_preuve).

% la première preuve est la première de `ordre`, jamais une autre
test(seule_la_premiere_compte_faux, [true(V == false)]) :- code("A1", [["deux"], ["un"]], C), premiere_preuve(C, rang_table, V, _).
test(seule_la_premiere_compte_vrai, [true(V == true)]) :- code("A1", [["un"], ["deux"]], C), premiere_preuve(C, rang_table, V, _).
test(premiere_sans_appui, [true(V == null)]) :- code("A1", [[], ["un"]], C), premiere_preuve(C, rang_table, V, _).
test(code_sans_champ_ordre, [throws(error(existence_error(champ_du_code, ordre), _))]) :-
    premiere_preuve(_{n: "A1", ps: []}, rang_table, _, _).
test(code_sans_preuve, [throws(error(domain_error(code_conclu_avec_preuve, _), _))]) :-
    premiere_preuve(_{n: "A1", ps: [], ordre: []}, rang_table, _, _).
test(tete_qui_n_est_pas_la_preuve_1, [throws(error(domain_error(premiere_preuve_en_tete, 2), _))]) :-
    preuve(2, ["un"], P), premiere_preuve(_{n: "A1", ps: [x], ordre: [P]}, rang_table, _, _).

:- end_tests(premiere_preuve).

% --- la jointure ----------------------------------------------------------------------------------------------------------------------------------
couple(F, G, N, St, NP, _{langue: "fr", fiche: F, type_de_texte: G, notation: N, statut: St, nombre_preuves: NP}).
texte(F, G, Statut, Conds, Autres, t(fr, F, GA)-_{k: F, g: G, langue: "fr", v: _{statut: Statut}, conditionnels: Conds, autres: Autres}) :- atom_string(GA, G).

% deux textes terminés des deux côtés, un texte interrompu à l'exécution principale
principal(Textes, Couples) :-
    texte(1, "positif", "conditionnel", [], [], T1), texte(2, "positif", "conditionnel", [], [], T2), texte(3, "positif", "interrompu", [], [], T3),
    Textes = [T1, T2, T3],
    couple(1, "positif", "A1", "conditionnel", 2, C1), couple(1, "positif", "B2", "etabli", 1, C2), couple(2, "positif", "C3", "conditionnel", 1, C3),
    Couples = [C1, C2, C3].
sous_politique(StatutT2, Textes) :-
    code("A1", [["un"], ["deux"]], A1), code("B2", [["deux"]], B2a), B2 = B2a.put(st, "etabli"), code("C3", [["premier"]], C3),
    ( StatutT2 == "interrompu" -> C2s = [] ; C2s = [C3] ),
    texte(1, "positif", "conditionnel", [A1], [B2], T1), texte(2, "positif", StatutT2, C2s, [], T2), texte(3, "positif", "conditionnel", [C3], [], T3),
    Textes = [T3, T2, T1].

valeurs(Cs, Vs) :- maplist([C, N-V-R]>>( get_dict(notation, C, N), get_dict(a_pref_rang, C, V), get_dict(raison_a_pref_rang, C, R) ), Cs, Vs).

:- begin_tests(annotation).

test(valeurs_dans_l_ordre_des_couples,
     [true(Vs == ["A1"-true-tous_de_rang_1, "B2"-false-un_appui_de_rang_superieur_a_1, "C3"-true-tous_de_rang_1])]) :-
    principal(T, C), sous_politique("conditionnel", P), annoter_couples(T, C, P, rang_table, A, _), valeurs(A, Vs).
test(bilan_sans_ecart, [true(L-N == []-0)]) :-
    principal(T, C), sous_politique("conditionnel", P), annoter_couples(T, C, P, rang_table, _, B),
    L = B.textes_non_termines_sous_la_politique, N = B.nombre_preuves_differents.
test(determinisme_une_seule_solution, [true(N == 1)]) :-
    principal(T, C), sous_politique("conditionnel", P),
    aggregate_all(count, annoter_couples(T, C, P, rang_table, _, _), N).
test(texte_non_termine_sous_la_politique_null_et_dit,
     [true(Vs-L == ["A1"-true-tous_de_rang_1, "B2"-false-un_appui_de_rang_superieur_a_1, "C3"-null-texte_non_termine_sous_la_politique]-["fr|2|positif"])]) :-
    principal(T, C), sous_politique("interrompu", P), annoter_couples(T, C, P, rang_table, A, B), valeurs(A, Vs),
    L = B.textes_non_termines_sous_la_politique.
test(code_perdu_sous_la_politique, [throws(error(domain_error(memes_codes_sous_la_politique, _), _))]) :-
    principal(T, C0), sous_politique("conditionnel", P), couple(2, "positif", "Z9", "conditionnel", 1, Z), append(C0, [Z], C),
    annoter_couples(T, C, P, rang_table, _, _).
test(code_ajoute_sous_la_politique, [throws(error(domain_error(memes_codes_sous_la_politique, _), _))]) :-
    principal(T, [C1, _, C3]), sous_politique("conditionnel", P), annoter_couples(T, [C1, C3], P, rang_table, _, _).
test(statut_change_sous_la_politique, [throws(error(domain_error(memes_codes_sous_la_politique, _), _))]) :-
    principal(T, [C1, C2, C3]), sous_politique("conditionnel", P), annoter_couples(T, [C1, C2.put(statut, "conditionnel"), C3], P, rang_table, _, _).
test(texte_absent_sous_la_politique, [throws(error(domain_error(memes_textes_sous_la_politique, _), _))]) :-
    principal(T, C), sous_politique("conditionnel", [_|P]), annoter_couples(T, C, P, rang_table, _, _).
test(texte_en_trop_sous_la_politique, [throws(error(domain_error(memes_textes_sous_la_politique, _), _))]) :-
    principal(T, C), sous_politique("conditionnel", P), texte(9, "positif", "conditionnel", [], [], X), annoter_couples(T, C, [X|P], rang_table, _, _).
test(texte_en_double_sous_la_politique, [throws(error(domain_error(textes_distincts_sous_la_politique, _), _))]) :-
    principal(T, C), sous_politique("conditionnel", [X|P]), annoter_couples(T, C, [X, X|P], rang_table, _, _).
test(code_en_double_sous_la_politique, [throws(error(domain_error(codes_distincts_sous_la_politique, _), _))]) :-
    principal(T, C), sous_politique("conditionnel", [T3, T2, _]), code("A1", [["un"]], A1),
    texte(1, "positif", "conditionnel", [A1, A1], [], T1), annoter_couples(T, C, [T3, T2, T1], rang_table, _, _).
test(couple_deja_annote, [throws(error(permission_error(annoter, couple_deja_annote, "A1"), _))]) :-
    principal(T, [C1|C]), sous_politique("conditionnel", P), annoter_couples(T, [C1.put(a_pref_rang, true)|C], P, rang_table, _, _).
test(nombre_de_preuves_different_compte, [true(N == 1)]) :-
    principal(T, [C1|C]), sous_politique("conditionnel", P), annoter_couples(T, [C1.put(nombre_preuves, 7)|C], P, rang_table, _, B),
    N = B.nombre_preuves_differents.

:- end_tests(annotation).

% --- le rang lu par le prédicat du moteur (index factice : le module rangs_sens, tel que le charge preference.pl) ----------------------------------
index_factice :- assertz(rangs_sens:rang_sens(en, n, flibber, 100000200, 1, lemme)), assertz(rangs_sens:rang_sens(en, n, flibber, 100000100, 2, lemme)).
sans_index :- retractall(rangs_sens:rang_sens(_, _, _, _, _, _)).

:- begin_tests(rang_du_moteur, [setup(index_factice), cleanup(sans_index)]).

test(rang_1_noeud_en_chaine, [true(R == 1)]) :- rang_du_moteur(_{lt: "en", cat: "n", w: "flibber", s0: "100000200"}, R).
test(rang_2, [true(R == 2)]) :- rang_du_moteur(_{lt: "en", cat: "n", w: "flibber", s0: "100000100"}, R).
test(sens_sans_rang, [true(R == null)]) :- rang_du_moteur(_{lt: "en", cat: "n", w: "flibber", s0: "100000999"}, R).
test(autre_langue_sans_rang, [true(R == null)]) :- rang_du_moteur(_{lt: "fr", cat: "n", w: "flibber", s0: "100000200"}, R).
test(champ_absent, [throws(error(existence_error(champ_du_code, s0), _))]) :- rang_du_moteur(_{lt: "en", cat: "n", w: "flibber"}, _).

:- end_tests(rang_du_moteur).
