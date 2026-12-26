% Tests unitaires de l'implémentation (I-3, I-5, témoins ; protocole 1.9) : la signature, la politique des familles et les témoins sur
% un graphe construit. Les tests d'après la spécification sont écrits à part.
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module('../../oedipamaas/socle/signature_famille').
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).

q(F, requete(n, F)).
sig(F, S) :- q(F, Q), signature(scene, Q, S).

avec_politique(Entrees, Goal) :-
    setup_call_cleanup(assertz(codage:familles_justifiees(Entrees), Ref), once(Goal), erase(Ref)).

:- begin_tests(signature_impl).

test(les_mots_seuls_sont_abstraits, [true(S1 == S2)]) :-
    sig(type(v(x), lion), S1), sig(type(v(y), chien), S2).
test(le_partage_d_une_variable_distingue, [true(N == 4)]) :-
    maplist(sig, [ type(v(x), lion), et([type(v(x), lion), type(v(y), agneau)]), et([type(v(x), a), type(v(x), b)]),
                   ou([type(v(x), a), et([type(v(x), b), ou([type(v(x), c), type(v(x), d)])])]) ], Ss),
    sort(Ss, Distinctes), length(Distinctes, N).
test(ordre_et_noms, [true(S1 == S2)]) :-
    sig(et([type(v(p), b), role(v(e), agent, v(p)), evenement(v(e), x), type(v(q), a)]), S1),
    sig(et([type(v(m), zz), type(v(n), a), evenement(v(k), y), role(v(k), agent, v(n))]), S2).
test(beaucoup_de_variables_indiscernables, [true(string(S))]) :-
    findall(type(v(N), a), ( between(1, 12, I), atom_concat(x, I, N) ), As), sig(et(As), S).
test(requete_mal_formee, [throws(error(requete_mal_formee(signature, _), _))]) :-
    sig(ou([type(v(x), lion)]), _).

:- end_tests(signature_impl).

:- begin_tests(politique_impl).

test(vide_empreinte_calculee) :-
    empreinte_signature("[]", E), sortie_noyau:politique_du_noyau(P),
    get_dict(identifiant, P, I), get_dict(familles, P, Fs), get_dict(empreinte, P, H),
    assertion(I-Fs-H == "aucune"-[]-E).
test(ancienne_forme_refusee, [throws(error(domain_error(famille_justifiee, _), _))]) :-
    avec_politique([scene/1/[[type]]], sortie_noyau:politique_du_noyau(_)).
test(une_langue_ne_vaut_pas_pour_l_autre, [nondet]) :-
    q(type(v(x), lion), Q), signature(scene, Q, S),
    avec_politique([famille_justifiee(S, en)],
                   ( codage:famille_de_requete_justifiee(scene/1/[[type]], Q, en),
                     \+ codage:famille_de_requete_justifiee(scene/1/[[type]], Q, fr) )).
test(deux_listes_de_meme_taille, [true(H1 \== H2)]) :-
    sig(type(v(x), lion), S),
    avec_politique([famille_justifiee(S, en)], sortie_noyau:politique_du_noyau(P1)),
    avec_politique([famille_justifiee(S, fr)], sortie_noyau:politique_du_noyau(P2)),
    get_dict(empreinte, P1, H1), get_dict(empreinte, P2, H2).

:- end_tests(politique_impl).

:- begin_tests(temoins_impl).

graphe(T, G) :-
    G = [ texte(T), doc(en, description),
          passage(p1, 2, 10), entite(e1, painting, p1), polarite(e1, pos), modalite(e1, affirme), portee(e1, represente),
          enonciateur(e1, auteur) ].
preuve(G, preuve(n, [noyau(v), connaissances(k), graphe(H), langues(en, en)], figuration, [v(x)-e1],
                 [j([], type(v(x), painting), appui(e1, e1, p1, couverture(painting, 1, [[1]])))], [])) :-
    satisfaction:empreinte(G, H).

test(decalages_dans_le_champ) :-
    graphe("A painting.", G), preuve(G, P),
    sortie_noyau:lire_la_source(source(G, "texte", "  \nA painting.\n"), Lu),
    sortie_noyau:avec_temoins(Lu, P, _{}, J),
    get_dict(temoins, J, [T]), get_dict(type_preuve, J, Ty), get_dict(sans_lien_lexical, J, Sans),
    get_dict(champ, T, C), get_dict(debut, T, D), get_dict(fin, T, F), get_dict(mot, T, M), get_dict(type_appui, T, A),
    get_dict(portee, T, Po), get_dict(negation, Po, Neg),
    assertion(C-D-F-M-A == "texte"-5-13-"painting"-"mot_egal"),
    assertion(Ty-Sans-Neg == "mot_egal"-false-false).
test(passage_absent_null_avec_raison) :-
    graphe("A painting.", G0), exclude([F]>>(F = passage(_, _, _)), G0, G), preuve(G, P),
    sortie_noyau:lire_la_source(source(G, "texte", "A painting."), Lu),
    sortie_noyau:avec_temoins(Lu, P, _{}, J), get_dict(temoins, J, [T]),
    get_dict(debut, T, D), get_dict(champ, T, C), get_dict(raison, T, R),
    assertion(D-C == null-null), assertion(string(R)).
test(preuve_sans_texte_de_figure, [throws(error(domain_error(preuve_sans_texte_de_figure, _), _))]) :-
    graphe("A painting.", G), preuve(G, P),
    sortie_noyau:avec_temoins(sans_source, P, _{}, _).
test(graphe_d_une_autre_preuve, [throws(error(domain_error(graphe_de_la_preuve, _), _))]) :-
    graphe("A painting.", G), preuve(G, P), graphe("A painting!", G2),
    sortie_noyau:lire_la_source(source(G2, "texte", "A painting!"), Lu),
    sortie_noyau:avec_temoins(Lu, P, _{}, _).

:- end_tests(temoins_impl).
