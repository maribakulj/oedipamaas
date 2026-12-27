% Tests unitaires de l'implémentation (I-3, I-5, témoins ; protocole 1.9) : la signature, la politique des familles et les témoins sur
% un graphe construit. Les tests d'après la spécification sont écrits à part.
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(process)).
:- use_module(library(crypto)).
:- use_module(library(zlib)).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(occurs)).
:- use_module('../../oedipamaas/socle/signature_famille').
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/marqueurs_recit', []).
:- use_module('../../oedipamaas/socle/oedipamaas', []).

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
test(les_variantes_d_un_nom_sont_un_seul_emplacement, [true(S1-S2 == S3-S3)]) :-
    sig(nom(v(x), [a]), S1), sig(nom(v(x), [a, b, c]), S2), sig(nom(v(y), [d, e]), S3).
% avec library(yall) chargée avant le module, les lambdas sont compilées : les variables capturées doivent être déclarées
test(yall_chargee_avant_le_module, [true(Exit-S == exit(0)-"signature(classe,type(v1,w))")]) :-
    source_file(user:sig(_, _), F), file_directory_name(F, D), atom_concat(D, '/../../oedipamaas/socle/signature_famille', M0),
    absolute_file_name(M0, M, [file_type(prolog), access(read)]),
    format(atom(G), "use_module(library(yall)), use_module(~q, []), signature_famille:signature(classe, requete(n, type(v(x), lion)), S), write(S)", [M]),
    process_create(path(swipl), ['-f', none, '-g', G, '-t', halt],
                   [stdout(pipe(O)), stderr(null), process(P), environment(['LANG'='C.UTF-8'])]),
    call_cleanup(read_string(O, _, S), close(O)), process_wait(P, Exit).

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
test(toute_langue_atomique_est_acceptee, [true(L-HF == "essai"-Att)]) :-
    sig(type(v(x), lion), S),
    avec_politique([famille_justifiee(S, essai)], sortie_noyau:politique_du_noyau(P)),
    get_dict(familles, P, [F]), get_dict(langue, F, L), get_dict(empreinte, F, HF),
    format(string(T), "','(~q,essai)", [S]), empreinte_signature(T, Att).
test(une_famille_par_langue_a_son_empreinte, [true(H1 \== H2)]) :-
    sig(type(v(x), lion), S),
    avec_politique([famille_justifiee(S, en), famille_justifiee(S, fr)], sortie_noyau:politique_du_noyau(P)),
    get_dict(familles, P, [F1, F2]), get_dict(empreinte, F1, H1), get_dict(empreinte, F2, H2).
test(langue_non_atomique_refusee, [throws(error(domain_error(famille_justifiee, _), _)), forall(member(L, [_, f(x), "en", 1]))]) :-
    avec_politique([famille_justifiee("s", L)], sortie_noyau:politique_du_noyau(_)).

% C1 : la forme fixée par la spécification v0.2.1 est celle de write_canonical ; une langue non ASCII la distingue
sha256_canonique(Terme, H) :-
    with_output_to(string(S), write_canonical(Terme)),
    crypto_data_hash(S, H0, [algorithm(sha256), encoding(utf8)]),
    string_concat("sha256:", H0, H).

test(empreintes_par_write_canonical_langue_non_ascii) :-
    sig(type(v(x), lion), S),
    with_output_to(string(Canonique), write_canonical((S, 'é'))),
    with_output_to(string(Autre), write_term((S, 'é'), [quoted(true), ignore_ops(true)])),
    assertion(Canonique \== Autre),                                   % le cas discrimine les deux écrivains
    avec_politique([famille_justifiee(S, 'é')], sortie_noyau:politique_du_noyau(P)),
    get_dict(familles, P, [F]), get_dict(empreinte, F, HF), get_dict(empreinte, P, H),
    sha256_canonique((S, 'é'), AttF), sha256_canonique([famille_justifiee(S, 'é')], Att),
    assertion(HF == AttF), assertion(H == Att).

% C2 : une langue non liée s'unifierait à toute langue approuvée
test(langue_de_requete_non_atomique_refusee, [forall(member(L, [_, f(x), "en", 1]))]) :-
    q(type(v(x), lion), Q), signature(scene, Q, S),
    forall(member(Politique, [[], [famille_justifiee(S, en)]]),
           avec_politique(Politique,
                          ( catch(( codage:famille_de_requete_justifiee(scene/1/[[type]], Q, L) -> R = oui ; R = non ),
                                  error(E, _), R = erreur(E)),
                            assertion(( R = erreur(E1), ( E1 == instantiation_error ; E1 = type_error(atom, _) ) ))
                          ))).

% C3 : une chaîne qui n'est pas une signature canonique est refusée ; celles que signature/3 écrit sont acceptées
test(signature_invalide_refusee,
     [ forall(member(S, [ "n'importe quoi", "", "signature(classe,type(v1,w)", "signature(classe,type(v1,lion))",
                          "signature(classe, type(v1,w))", "signature(classe,type(x,w))", "signature(classe,type(v2,w))",
                          "signature(classe,type(X,w))", "signature(Type,type(v1,w))", "signature(classe,machin(v1))",
                          "signature(classe,ou([type(v1,w)]))", "signature(classe,nom(v1,[a]))", "famille(classe,type(v1,w))",
                          "signature(classe,requete(n,type(v1,w)))", "signature(classe,et([type(v1,w),evenement(v1,w)]))" ]))
     ]) :-
    avec_politique([famille_justifiee(S, en)],
                   ( catch(( codage:familles_de_la_politique(_) -> R = oui ; R = non ), error(E, _), R = erreur(E)),
                     assertion(R == erreur(domain_error(signature_de_famille, famille_justifiee(S, en)))),
                     catch(( sortie_noyau:politique_du_noyau(_) -> R2 = oui ; R2 = non ), error(E2, _), R2 = erreur(E2)),
                     assertion(R2 = erreur(domain_error(signature_de_famille, _)))
                   )).
test(membres_hors_de_l_ordre_canonique_refuses) :-
    sig(et([type(v(x), a), propriete(v(x), b)]), S),
    term_string(signature(T, et([M1, M2])), S),
    with_output_to(string(Inverse), write_term(signature(T, et([M2, M1])), [quoted(true), ignore_ops(true)])),
    assertion(Inverse \== S),
    assertion(signature_valide(S)), assertion(\+ signature_valide(Inverse)).
test(signatures_ecrites_acceptees) :-
    findall(type(v(N), a), ( between(1, 12, I), atom_concat(x, I, N) ), Douze),
    Formules = [ type(v(x), lion), type(v(x), 7), nom(v(x), [a, b]), genre(portrait),
                 et([type(v(x), a), type(v(x), a)]), et([type(v(x), a)]), et([et([type(v(x), a)]), genre(g)]),
                 et([type(v(x), a), type(v(y), b), relation(v(x), de, v(y)), distincts(v(x), v(y))]),
                 et([evenement(v(e), x), role(v(e), agent, v(p)), type(v(p), b), nombre(v(p), 3)]),
                 et([propriete(v(x), rouge), nom(v(y), [n]), meme(v(x), v(y))]),
                 ou([type(v(x), a), et([type(v(x), b), ou([type(v(x), c), type(v(x), d)])])]),
                 et(Douze) ],
    maplist(sig, Formules, Ss),
    forall(member(S, Ss), assertion(signature_valide(S))).

% C4 : le validateur recalcule l'identité de la politique à partir de la liste
ligne_1_9(Politique, L) :-
    source_file(user:sig(_, _), F), file_directory_name(F, D),
    atom_concat(D, '/../donnees_flux/sortie_reference_texte.jsonl.gz', Ref),
    setup_call_cleanup(gzopen(Ref, read, S, [encoding(utf8)]), read_line_to_string(S, L0), close(S)),
    atom_json_dict(L0, J, []), marqueurs_recit:descripteur_m(Mr),
    Vs = J.versions.put(marqueurs_recit, Mr).put(k_rangs, "absents").put(second_rang, "sans_objet").put(politique, Politique),
    oedipamaas:ligne_en_erreur(_{raisonneur: noyau}, Vs, "d1", erreur_interne, null, "essai", L1),
    oedipamaas:atom_json_dict_ecrit(L1, L).          % la ligne telle qu'écrite en JSON puis relue

erreurs_de_politique(P, Champs) :-
    ligne_1_9(P, L), protocole:valider_sortie(L, Es), findall(C, member(erreur(C, _), Es), Champs).

deux_familles(P) :-
    sig(type(v(x), lion), S1), sig(et([type(v(x), a), type(v(x), b)]), S2),
    avec_politique([famille_justifiee(S1, en), famille_justifiee(S2, 'é')], sortie_noyau:politique_du_noyau(P)).

test(validateur_accepte_la_politique_calculee) :-
    sortie_noyau:politique_du_noyau(Vide), erreurs_de_politique(Vide, C0), assertion(C0 == []),
    deux_familles(P), erreurs_de_politique(P, C), assertion(C == []).
test(validateur_refuse_une_politique_falsifiee) :-
    deux_familles(P), get_dict(familles, P, [F1, F2]),
    atom_codes(Zeros, "0000000000000000000000000000000000000000000000000000000000000000"),
    atomics_to_string(["sha256:", Zeros], Faux),
    erreurs_de_politique(P.put(empreinte, Faux), C1),
    assertion(C1 == ['versions/politique/empreinte']),
    erreurs_de_politique(P.put(familles, [F1, F2.put(empreinte, Faux)]), C2),
    assertion(C2 == ['versions/politique/familles/2/empreinte']),
    erreurs_de_politique(P.put(identifiant, "familles-000000000000"), C3),
    assertion(C3 == ['versions/politique/identifiant']),
    erreurs_de_politique(P.put(identifiant, "aucune"), C4),
    assertion(C4 == ['versions/politique/identifiant']),
    % une entrée changée sans recalculer : l'empreinte de la liste, l'identifiant et celle de la famille ne dérivent plus
    erreurs_de_politique(P.put(familles, [F1.put(langue, "fr"), F2]), C5),
    assertion(memberchk('versions/politique/empreinte', C5)),
    assertion(memberchk('versions/politique/familles/1/empreinte', C5)),
    erreurs_de_politique(P.put(familles, [F2, F1]), C6),
    assertion(memberchk('versions/politique/familles', C6)).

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

% une contrainte a le type « contrainte » et n'entre pas dans le calcul de « mixte »
test(contrainte_hors_du_type_de_preuve) :-
    graphe("A painting.", G0), G = [distinct(e1, e2)|G0],
    satisfaction:empreinte(G, H),
    P = preuve(n, [noyau(v), connaissances(k), graphe(H), langues(en, en)], figuration, [v(x)-e1],
               [ j([1], type(v(x), painting), appui(e1, e1, p1, couverture(painting, 1, [[1]]))),
                 j([2], distincts(v(x), v(y)), contrainte(etablie(distinct(e1, e2)))) ], []),
    sortie_noyau:lire_la_source(source(G, "texte", "A painting."), Lu),
    sortie_noyau:avec_temoins(Lu, P, _{}, J), get_dict(temoins, J, [_, C]), get_dict(type_preuve, J, Ty),
    get_dict(type_appui, C, TC), get_dict(debut, C, D), get_dict(raison, C, R), get_dict(raison_type, C, RT),
    assertion(Ty-TC-D-RT == "mot_egal"-"contrainte"-null-null), assertion(string(R)).

% C5 : un passage hors du texte analysé est une erreur qui le nomme
test(passage_hors_bornes, [forall(member(D-F, [2-99, 10-2, -1-3, 20-25, 11-12]))]) :-
    graphe("A painting.", G0), exclude([X]>>(X = passage(_, _, _)), G0, G1), G = [passage(p1, D, F)|G1], preuve(G, P),
    sortie_noyau:lire_la_source(source(G, "texte", "A painting."), Lu),
    catch(( sortie_noyau:avec_temoins(Lu, P, _{}, _) -> R = oui ; R = non ), error(E, _), R = erreur(E)),
    assertion(R == erreur(domain_error(passage_hors_bornes, passage(p1, D, F)))).
test(passage_aux_bornes_du_texte) :-
    graphe("A painting.", G0), exclude([X]>>(X = passage(_, _, _)), G0, G1), G = [passage(p1, 0, 11)|G1], preuve(G, P),
    sortie_noyau:lire_la_source(source(G, "texte", "A painting."), Lu),
    sortie_noyau:avec_temoins(Lu, P, _{}, J), get_dict(temoins, J, [T]), get_dict(mot, T, M),
    assertion(M == "A painting.").

:- end_tests(temoins_impl).

% --- La désignation relationnelle (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 16) ------------------------------------------

% une suffisante à branche, sous la forme de l'index : le nombre, la tête et ses lemmes, les clés de la notation et du possesseur
avec_branche(Nb, Tete, Tetes, Ks, KsX, ou([nom(v(p), Ks), B])) :- branche(p, dr_x1, Nb, Tete, Tetes, Ks, KsX, B).
branche(P, X, Nb, Tete, Tetes, Ks, KsX,
        relationnelle(v(P), r(Nb, Tete, Tetes, Ks), v(X),
                      [type(v(P), Tete), ou([relation(v(P), '\'s', v(X)), relation(v(P), of, v(X))]), nom(v(X), KsX)])).

% les signatures de main (343dbcee) de requêtes sans branche, écrites par son module
signature_de_main(classe, type(v(x), lion), "signature(classe,type(v1,w))").
signature_de_main(scene, et([type(v(q), a), nom(v(p), [b, c]), relation(v(p), of, v(q))]),
                  "signature(scene,et([nom(v1,w),type(v2,w),relation(v1,w,v2)]))").
signature_de_main(scene, et([evenement(v(e), x), role(v(e), agent, v(p)), type(v(p), b), nombre(v(p), 3)]),
                  "signature(scene,et([evenement(v1,w),nombre(v2,3),type(v2,w),role(v1,agent,v2)]))").
signature_de_main(scene, ou([type(v(x), a), et([propriete(v(x), r), genre(g), meme(v(x), v(y)), type(v(y), b),
                                                 distincts(v(x), v(y))])]),
                  "signature(scene,ou([et([genre(w),distincts(v1,v2),meme(v1,v2),propriete(v1,w),type(v2,w)]),type(v1,w)]))").

:- begin_tests(signature_branche).

test(forme_ecrite, [true(S == "signature(individu,ou([nom(v1,w),relationnelle(v1,r(pluriel,w,w,w),v2,[type(v1,w),ou([relation(v1,w,v2),relation(v1,w,v2)]),nom(v2,w)])]))")]) :-
    avec_branche(pluriel, son, [son], ['SONS OF NOAH'], ['NOAH'], F), q(F, Q), signature(individu, Q, S),
    assertion(signature_valide(S)).
test(le_mot_de_la_tete_ne_compte_pas, [true(S1 == S2)]) :-
    avec_branche(pluriel, son, [son], ['SONS OF NOAH'], ['NOAH'], F1),
    avec_branche(pluriel, daughter, [daughter, girl], ['DAUGHTERS OF ORION', 'ORION\'S DAUGHTERS'], ['ORION', 'ORIONE'], F2),
    sig(F1, S1), sig(F2, S2).
test(le_nombre_et_la_branche_distinguent, [true(N == 3)]) :-
    avec_branche(pluriel, son, [son], [k], [x], F1), avec_branche(singulier, son, [son], [k], [x], F2),
    maplist(sig, [F1, F2, nom(v(p), [k])], Ss), sort(Ss, Distinctes), length(Distinctes, N).
% deux branches sur deux individus : ni l'ordre des membres ni le nom des variables ne comptent, le partage compte
test(deux_branches_ordre_et_noms, [true(S1 == S2)]) :-
    branche(p, dr_x1, pluriel, son, [son], [k], [x], B1), branche(q, dr_x2, singulier, wife, [wife], [l], [y], B2),
    branche(b, dr_a, singulier, wife, [wife], [m], [z], C1), branche(a, dr_b, pluriel, son, [son], [n], [t], C2),
    sig(et([ou([nom(v(p), [k]), B1]), ou([nom(v(q), [l]), B2]), relation(v(p), de, v(q))]), S1),
    sig(et([relation(v(a), de, v(b)), ou([nom(v(b), [m]), C1]), ou([nom(v(a), [n]), C2])]), S2),
    assertion(signature_valide(S1)),
    sig(et([ou([nom(v(p), [k]), B1]), ou([nom(v(q), [l]), B2]), relation(v(q), de, v(p))]), S3),
    assertion(S3 \== S1).
test(signature_de_branche_non_canonique_refusee,
     [ forall(member(Avant-Apres, ["r(pluriel,w,w,w)"-"r(pluriel,son,w,w)", "r(pluriel,w,w,w)"-"r(duel,w,w,w)",
                                   "v2,[type(v1,w)"-"v3,[type(v1,w)", "nom(v2,w)]"-"nom(v2,w),genre(w)]",
                                   "type(v1,w),ou"-"genre(w),ou"])) ]) :-
    avec_branche(pluriel, son, [son], [k], [x], F), sig(F, S),
    atomic_list_concat([A, B], Avant, S), atomics_to_string([A, Apres, B], Faux),
    assertion(\+ signature_valide(Faux)).
test(sans_branche_la_signature_de_main, [forall(signature_de_main(T, F, Attendue)), true(S == Attendue)]) :-
    q(F, Q), signature(T, Q, S).

:- end_tests(signature_branche).

% toutes les suffisantes de l'index qui portent une branche (§ 16 : 386 sur la base du lot) ; sans base, le test est sauté
index_des_requetes(RI) :-
    getenv('OEDIPAMAAS_BASE', Base), Base \== '',
    atom_concat(Base, '/requetes_index', RI), atom_concat(RI, '.pl', Pl), exists_file(Pl).
index_present :-
    index_des_requetes(_) -> true
    ;   format(user_error, "signature_index sauté : OEDIPAMAAS_BASE absent ou sans requetes_index.pl~n", []), fail.
charger_index :- index_des_requetes(RI), load_files(RI, []).

porte_une_branche(F) :- sub_term(T, F), compound(T), T = relationnelle(_, _, _, _), !.

:- begin_tests(signature_index, [condition(index_present), setup(charger_index)]).

test(les_suffisantes_a_branche_ont_une_signature) :-
    findall(Type-Q, ( requetes_index:requete_compilee(_, _, Type, Q, _, _, _, _), Q = requete(_, F), porte_une_branche(F) ), Qs),
    length(Qs, N), assertion(N == 386),
    findall(S, ( member(Type-Q, Qs), signature(Type, Q, S) ), Ss), length(Ss, NS), assertion(NS == N),
    sort(Ss, Distinctes), forall(member(S, Distinctes), assertion(signature_valide(S))).

:- end_tests(signature_index).
