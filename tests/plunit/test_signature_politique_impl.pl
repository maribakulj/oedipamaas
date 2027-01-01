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
:- use_module(library(prolog_wrap)).
:- use_module('../../oedipamaas/socle/signature_famille').
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/marqueurs_recit', []).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module(familles_d_essai, []).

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
test(yall_chargee_avant_le_module, [true(Exit-S == exit(0)-"signature(classe,type(v1,w1))")]) :-   % v0.3 : w1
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

% C2 : une langue non liée s'unifierait à toute langue approuvée. v0.3 (R2) : le contrôle ne s'applique que si la liste n'est pas vide ;
% liste vide, échec sans contrôle (comme avant la politique par signature).
test(langue_de_requete_non_atomique_refusee, [forall(member(L, [_, f(x), "en", 1]))]) :-
    q(type(v(x), lion), Q), signature(scene, Q, S),
    avec_politique([famille_justifiee(S, en)],
                   ( catch(( codage:famille_de_requete_justifiee(scene/1/[[type]], Q, L) -> R = oui ; R = non ),
                           error(E, _), R = erreur(E)),
                     assertion(( R = erreur(E1), ( E1 == instantiation_error ; E1 = type_error(atom, _) ) ))
                   )).
test(liste_vide_langue_non_controlee, [forall(member(L, [_, f(x), "en", 1]))]) :-
    q(type(v(x), lion), Q),
    assertion(\+ codage:famille_de_requete_justifiee(scene/1/[[type]], Q, L)),
    avec_politique([], assertion(\+ codage:famille_de_requete_justifiee(scene/1/[[type]], Q, L))).

% C3 : une chaîne qui n'est pas une signature canonique est refusée ; celles que signature/3 écrit sont acceptées
test(signature_invalide_refusee,
     [ forall(member(S, [ "n'importe quoi", "", "signature(classe,type(v1,w)", "signature(classe,type(v1,lion))",
                          "signature(classe, type(v1,w))", "signature(classe,type(x,w))", "signature(classe,type(v2,w))",
                          "signature(classe,type(X,w))", "signature(Type,type(v1,w))", "signature(classe,machin(v1))",
                          "signature(classe,ou([type(v1,w)]))", "signature(classe,nom(v1,[a]))", "famille(classe,type(v1,w))",
                          "signature(classe,requete(n,type(v1,w)))", "signature(classe,et([type(v1,w),evenement(v1,w)]))",
                          % v0.3 : l'ancienne forme « w », des indices non canoniques, un nom et un mot d'un même indice
                          "signature(classe,type(v1,w))", "signature(classe,type(v1,w2))",
                          "signature(classe,et([type(v1,w2),type(v2,w1)]))", "signature(classe,et([nom(v1,w1),type(v1,w1)]))" ]))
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
% v0.3, C6 : la signature garde la partition d'égalité des emplacements de mots (CE1) et les mots de relation (CE2)
justifiee(Approuvee, Posee) :-
    signature(classe, requete(a, Approuvee), S),
    familles_d_essai:entree_de_signature(S, fr, Entree),          % 1.10 : arité 3 (coreference_comprise) s'il y a des paires libres
    avec_politique([Entree],
                   codage:famille_de_requete_justifiee(classe/1/[[type]], requete(p, Posee), fr)).

test(ce1_partition_des_mots) :-
    Deux = et([type(v(x), homme), type(v(y), pomme)]), Un = et([type(v(x), homme), type(v(y), homme)]),
    sig(Deux, S1), sig(Un, S2), assertion(S1 \== S2),
    assertion(S1 == "signature(scene,et([type(v1,w1),type(v2,w2)]))"),
    assertion(S2 == "signature(scene,et([type(v1,w1),type(v2,w1)]))"),
    assertion(justifiee(Deux, Deux)), assertion(justifiee(Deux, et([type(v(a), chat), type(v(b), pain)]))),
    assertion(\+ justifiee(Deux, Un)), assertion(\+ justifiee(Un, Deux)).
test(ce2_mots_de_relation) :-
    De = et([type(v(x), a), type(v(y), b), relation(v(x), de, v(y))]),
    Tient = et([type(v(x), a), type(v(y), b), relation(v(x), tient, v(y))]),
    sig(De, S1), sig(Tient, S2), assertion(S1 \== S2),
    assertion(sub_string(S1, _, _, _, "relation(v1,de,v2)")),
    assertion(justifiee(De, De)), assertion(\+ justifiee(De, Tient)).
test(partition_des_mots_et_des_noms) :-
    % un même mot à deux foncteurs est un même indice ; des variantes sont un ensemble ; deux ensembles différents, deux indices
    sig(et([genre(a), type(v(x), a)]), S1), assertion(S1 == "signature(scene,et([genre(w1),type(v1,w1)]))"),
    sig(et([nom(v(x), [b, a]), nom(v(y), [a, b, a])]), S2), assertion(S2 == "signature(scene,et([nom(v1,w1),nom(v2,w1)]))"),
    sig(et([nom(v(x), [a, b]), nom(v(y), [a])]), S3), assertion(S3 == "signature(scene,et([nom(v1,w1),nom(v2,w2)]))"),
    % un nom n'est pas égal au mot d'un autre atome
    sig(et([nom(v(x), [a]), type(v(x), a)]), S4), assertion(S4 == "signature(scene,et([nom(v1,w1),type(v1,w2)]))"),
    maplist([S]>>assertion(signature_valide(S)), [S1, S2, S3, S4]).
test(invariance_avec_mots_partages) :-
    % étiquetage canonique conjoint des variables et des mots : ordre, noms de variables et mots quelconques sans effet
    sig(ou([et([type(v(x), a), relation(v(x), de, v(y)), type(v(y), b)]), et([type(v(z), b), relation(v(z), de, v(t)), type(v(t), a)])]), S1),
    sig(ou([et([type(v(p), d), type(v(q), c), relation(v(q), de, v(p))]), et([relation(v(r), de, v(s)), type(v(s), c), type(v(r), d)])]), S2),
    sig(ou([et([type(v(x), a), relation(v(x), de, v(y)), type(v(y), b)]), et([type(v(z), a), relation(v(z), de, v(t)), type(v(t), b)])]), S3),
    assertion(S1 \== S3),
    sig(ou([et([type(v(x), b), relation(v(x), de, v(y)), type(v(y), a)]), et([type(v(z), a), relation(v(z), de, v(t)), type(v(t), b)])]), S4),
    assertion(S4 == S1), assertion(S2 == S1).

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

:- use_module(connaissances_essai, []).
:- use_module(adaptation_04, [k04/3]).

% v0.3, R-1 : sous « etablie », une preuve avec hypothèse est une incohérence du moteur (le contrôle est dans codage, pas dans le moteur)
preuve_nue(Hs, preuve(n, [noyau(v)], figuration, [v(x)-e1], [j([], type(v(x), lion), appui)], Hs)).

statut_lionne(St, Ps, Statut) :-
    Q = requete(n, type(v(x), lion)),
    codage:statut_plafonne(aucun_k, [], essai, Q, St, classe/1/[[type]], etablie, Ps, [], Statut, _).

:- begin_tests(r1_etablie_sans_hypothese).

test(hypothese_sous_etablie_leve_une_erreur,
     [ forall(member(St, [compilee, non_compilee, partielle])),
       throws(error(erreur_interne(etablie_avec_hypotheses(n, [hyp(designation, x)])), _)) ]) :-
    preuve_nue([], P0), preuve_nue([hyp(designation, x)], P1),
    statut_lionne(St, [P0, P1], _).
test(preuve_reelle_inchangee_et_erreur_avec_hypothese) :-
    k04(connaissances_essai, [fr, essai], K),
    G = [texte("x"), doc(fr, inconnu), passage(p_1, 0, 1), entite(e1, lion, p_1), polarite(e1, pos),
         modalite(e1, affirme), portee(e1, represente), enonciateur(e1, auteur)],
    Q = requete(n, type(v(x), lion)),
    satisfaction:satisfaire(K, G, Q, [langue_requete(essai)], resultat(Ss, Ps, _)),
    assertion(Ss == etablie), assertion(Ps = [preuve(_, _, _, _, _, [])|_]),
    codage:statut_plafonne(K, G, essai, Q, compilee, classe/1/[[type]], etablie, Ps, [], S0, D0),
    assertion(S0 == etablissable), assertion(D0 == Ps),
    Ps = [preuve(I, V, Rg, S, Js, [])|R],
    Fausse = [preuve(I, V, Rg, S, Js, [hyp(lecture_sens, x)])|R],
    catch(( codage:statut_plafonne(K, G, essai, Q, compilee, classe/1/[[type]], etablie, Fausse, [], S1, _) -> Issue = S1 ; Issue = echec ),
          error(E, _), Issue = erreur(E)),
    assertion(Issue == erreur(erreur_interne(etablie_avec_hypotheses(I, [hyp(lecture_sens, x)])))).

:- end_tests(r1_etablie_sans_hypothese).

% v0.3, R1 : croiser.pl relit la famille par term_string ; la famille « reference » n'est jamais justifiée et échoue sans erreur
:- begin_tests(r1_croiser_famille).

% croiser.pl chargé comme un module d'essai, sans son main (la seule directive retirée, présente une fois et une seule)
charger_croiser :- current_module(croiser_essai), current_predicate(croiser_essai:requetes_compilee/6), !.
charger_croiser :-
    source_file(user:sig(_, _), F), file_directory_name(F, D), atom_concat(D, '/../../outils/croise/croiser.pl', C0),
    absolute_file_name(C0, C),
    read_file_to_string(C, Texte, [encoding(utf8)]),
    atomic_list_concat(Morceaux, ':- initialization(main, main).', Texte),
    assertion(Morceaux = [_, _]), Morceaux = [Avant, Apres],
    atomics_to_string([":- module(croiser_essai, []).\n", Avant, Apres], Module),
    setup_call_cleanup(open_string(Module, S), load_files(C, [stream(S), silent(true)]), close(S)).

test(famille_relue_comme_un_terme) :-
    charger_croiser,
    C = c{statut: "compilee", famille: "classe/1/[[type]]", raisons: "[]", suffisante: "requete('R',type(v(x),lion))",
          necessaire: "aucune"},
    croiser_essai:requetes_compilee(C, Su, _, St, Fa, _),
    assertion(St == compilee), assertion(Fa == classe/1/[[type]]),
    signature(classe, Su, Sig),
    avec_politique([famille_justifiee(Sig, fr)], assertion(codage:famille_de_requete_justifiee(Fa, Su, fr))).
test(reference_jamais_justifiee_sans_erreur) :-
    Q = requete(n, type(v(x), lion)), signature(classe, Q, Sig),
    avec_politique([famille_justifiee(Sig, fr)], assertion(\+ codage:famille_de_requete_justifiee(reference, Q, fr))),
    assertion(\+ codage:famille_de_requete_justifiee(reference, Q, fr)).

:- end_tests(r1_croiser_famille).

% v0.3, R3 : toutes les lignes d'un lot et le manifeste portent la même versions.politique
:- begin_tests(r3_politique_du_lot).

deux_politiques(Vide, Autre) :-
    sortie_noyau:politique_du_noyau(Vide), sig(type(v(x), lion), S),
    avec_politique([famille_justifiee(S, en)], sortie_noyau:politique_du_noyau(Autre)).
ligne(P, _{versions: _{politique: P}, codes: []}).
manifeste(N, P, _{documents: N, versions: _{politique: P}}).
ecarts(Lignes, M, Es) :- maplist(protocole:politique_portee, Lignes, Ps), protocole:valider_politique_du_lot(Ps, M, Es).

test(lot_coherent) :-
    deux_politiques(P, _), ligne(P, L1), ligne(P, L2), manifeste(2, P, M), ecarts([L1, L2], M, Es), assertion(Es == []).
test(lot_coherent_apres_json) :-
    deux_politiques(_, P), ligne(P, L0), oedipamaas:atom_json_dict_ecrit(L0, L), manifeste(1, P, M0),
    oedipamaas:atom_json_dict_ecrit(M0, M), ecarts([L], M, Es), assertion(Es == []).
test(ligne_d_une_autre_politique, [true(Champs == ['versions/politique'])]) :-
    deux_politiques(P, Q), ligne(P, L1), ligne(Q, L2), manifeste(2, P, M), ecarts([L1, L2], M, Es),
    findall(C, member(erreur(C, _), Es), Champs).
test(manifeste_d_une_autre_politique, [true(N == 1)]) :-
    deux_politiques(P, Q), ligne(P, L), manifeste(1, Q, M), ecarts([L], M, Es), length(Es, N).
test(ligne_sans_politique, [true(N == 1)]) :-
    deux_politiques(P, _), manifeste(1, P, M), ecarts([_{versions: _{}}], M, Es), length(Es, N).
test(aucune_ligne_pour_des_documents, [true(N == 1)]) :-
    deux_politiques(P, _), manifeste(3, P, M), protocole:valider_politique_du_lot([], M, Es), length(Es, N).
test(lot_vide) :-
    deux_politiques(P, _), manifeste(0, P, M), protocole:valider_politique_du_lot([], M, Es), assertion(Es == []).

% la commande simple : le compte cumule les politiques des lignes ; le contrôle du manifeste refuse le lot qui en a deux
test(la_commande_refuse_un_lot_a_deux_politiques) :-
    deux_politiques(P, Q), ligne(P, L1), ligne(Q, L2),
    oedipamaas:compte_initial(C0),
    oedipamaas:compter_ligne(L1, m(erreur), C0, C00), oedipamaas:compter_ligne(L1, m(erreur), C00, C1),
    get_dict(politiques, C1, Ps1), assertion(length(Ps1, 1)),
    oedipamaas:compter_ligne(L2, m(erreur), C1, C2), get_dict(politiques, C2, Ps2), assertion(length(Ps2, 2)),
    manifeste(3, P, M),
    catch(( oedipamaas:verifier_manifeste(M, Ps2) -> R = accepte ; R = echec ), error(manifeste_non_conforme(Es), _), R = refuse(Es)),
    assertion(R = refuse(_)), R = refuse(Es),
    assertion(memberchk(erreur('versions/politique', _), Es)).

:- end_tests(r3_politique_du_lot).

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

% les signatures de main (652be28, C6) de requêtes sans branche, écrites par son module
signature_de_main(classe, type(v(x), lion), "signature(classe,type(v1,w1))").
signature_de_main(scene, et([type(v(q), a), nom(v(p), [b, c]), relation(v(p), of, v(q))]),
                  "signature(scene,et([nom(v1,w1),type(v2,w2),relation(v1,of,v2)]))").
signature_de_main(scene, et([evenement(v(e), x), role(v(e), agent, v(p)), type(v(p), b), nombre(v(p), 3)]),
                  "signature(scene,et([evenement(v1,w1),nombre(v2,3),type(v2,w2),role(v1,agent,v2)]))").
signature_de_main(scene, ou([type(v(x), a), et([propriete(v(x), r), genre(g), meme(v(x), v(y)), type(v(y), b),
                                                 distincts(v(x), v(y))])]),
                  "signature(scene,ou([et([genre(w1),distincts(v1,v2),meme(v1,v2),propriete(v1,w2),type(v2,w3)]),type(v1,w4)]))").

:- begin_tests(signature_branche).

test(forme_ecrite, [true(S == "signature(individu,ou([nom(v1,w1),relationnelle(v1,r(pluriel,w2,[w2],w1),v2,[type(v1,w2),ou([relation(v1,'\\'s',v2),relation(v1,of,v2)]),nom(v2,w3)])]))")]) :-
    avec_branche(pluriel, son, [son], ['SONS OF NOAH'], ['NOAH'], F), q(F, Q), signature(individu, Q, S),
    assertion(signature_valide(S)).
% § 17.3 : les mots ne comptent pas, mais le nombre d'éléments distincts de Tetes compte
test(le_mot_de_la_tete_ne_compte_pas, [true(S1 == S2)]) :-
    avec_branche(pluriel, son, [son], ['SONS OF NOAH'], ['NOAH'], F1),
    avec_branche(pluriel, daughter, [daughter], ['DAUGHTERS OF ORION', 'ORION\'S DAUGHTERS'], ['ORION', 'ORIONE'], F2),
    avec_branche(pluriel, daughter, [daughter, girl], ['DAUGHTERS OF ORION', 'ORION\'S DAUGHTERS'], ['ORION', 'ORIONE'], F3),
    sig(F1, S1), sig(F2, S2), sig(F3, S3), assertion(S3 \== S1).
test(le_nombre_et_la_branche_distinguent, [true(N == 3)]) :-
    avec_branche(pluriel, son, [son], [k], [x], F1), avec_branche(singulier, son, [son], [k], [x], F2),
    maplist(sig, [F1, F2, nom(v(p), [k])], Ss), sort(Ss, Distinctes), length(Distinctes, N).
% l'en-tête suit la partition (C6) : des clés Ks autres que celles du nom de notation donnent une autre signature
test(les_cles_de_l_en_tete_suivent_la_partition, [true(S1 \== S2)]) :-
    avec_branche(pluriel, son, [son], [k], [x], F1), branche(p, dr_x1, pluriel, son, [son], [k], [x], B),
    sig(F1, S1), sig(ou([nom(v(p), [autre]), B]), S2).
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
     [ forall(member(Avant-Apres, ["r(pluriel,w2,[w2],w1)"-"r(pluriel,son,[w2],w1)", "r(pluriel,w2,[w2],w1)"-"r(duel,w2,[w2],w1)",
                                   "r(pluriel,w2,[w2],w1)"-"r(pluriel,w,[w],w)", "v2,[type(v1,w2)"-"v3,[type(v1,w2)",
                                   "nom(v2,w3)]"-"nom(v2,w3),genre(w4)]", "type(v1,w2),ou"-"genre(w2),ou"])) ]) :-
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

% v0.3.1, CE9 : sous « etablie » et « etablie_sous_hypotheses », les preuves sont une liste non vide
statut_sans_base(St, Ss, Ps, Statut) :-
    Q = requete(n, type(v(x), lion)),
    codage:statut_plafonne(aucun_k, [], essai, Q, St, classe/1/[[type]], Ss, Ps, [], Statut, _).

:- begin_tests(ce9_etablie_sans_preuve).

test(liste_vide_leve_une_erreur,
     [ forall(( member(St, [compilee, non_compilee, partielle]), member(Ss, [etablie, etablie_sous_hypotheses]) )),
       throws(error(erreur_interne(etablie_sans_preuve), _)) ]) :-
    statut_sans_base(St, Ss, [], _).
% le montage de CE9 : la famille approuvée, liste vide ; jamais « etabli »
test(liste_vide_famille_approuvee,
     [ forall(member(Ss, [etablie, etablie_sous_hypotheses])), throws(error(erreur_interne(etablie_sans_preuve), _)) ]) :-
    signature(classe, requete(n, type(v(x), lion)), S),
    avec_politique([famille_justifiee(S, essai)], statut_sans_base(compilee, Ss, [], _)).
test(non_liste_erreur_de_type,
     [ forall(( member(St, [compilee, partielle]), member(Ss, [etablie, etablie_sous_hypotheses]),
                member(Ps, [pas_une_liste, f(x), "[]"]) )),
       error(type_error(list, Ps)) ]) :-
    statut_sans_base(St, Ss, Ps, _).
test(liste_non_liee_ou_partielle_erreur,
     [ forall(( member(Ss, [etablie, etablie_sous_hypotheses]), member(Ps, [_, [a|_]]) )), error(instantiation_error) ]) :-
    statut_sans_base(compilee, Ss, Ps, _).

:- end_tests(ce9_etablie_sans_preuve).

% CE9, voie conditionnel_par_derivation : « l'arche flotte » (l'agent n'est pas dit ; R2, hypothétique). Le lot établit la suffisante sur le
% graphe augmenté ; satisfaire/5, que seule etablie_verifiee/7 appelle ici, est remplacé pour rendre une satisfaction sans preuve.
:- dynamic requetes_index:requete_compilee/8.

index_arche :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    Q = requete('H', et([type(v(x), arche), evenement(v(e), flotter), role(v(e), agent, v(x))])),
    assertz(requetes_index:requete_compilee('H', essai, classe, Q, aucune, compilee, [], f)),
    codage:reindexer.
vider_index_arche :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    codage:reindexer.

coder_arche(R) :-
    G = [ texte("x"), doc(fr, inconnu), passage(p_1, 0, 1), passage(p_2, 0, 1),
          entite(e1, arche, p_1), polarite(e1, pos), modalite(e1, affirme), portee(e1, represente), enonciateur(e1, auteur),
          evenement(v1, flotter, p_2), polarite(v1, pos), modalite(v1, affirme), portee(v1, represente), enonciateur(v1, auteur),
          role(v1, theme, e1) ],
    k04(connaissances_essai, [fr, essai], K),
    codage:coder(essai, G, indexe, [k(K), derivations(oui)], R).

sans_preuve(Ss, Ps, Goal) :-
    setup_call_cleanup(
        wrap_predicate(satisfaction:satisfaire(_, _, _, _, Res), ce9_derivation, _, Res = resultat(Ss, Ps, complet)),
        once(Goal),
        unwrap_predicate(satisfaction:satisfaire/5, ce9_derivation)).

:- begin_tests(ce9_derivation_sans_preuve, [setup(index_arche), cleanup(vider_index_arche)]).

% témoin : sans remplacement, la voie dérivée donne son code, avec des preuves
test(temoin_conditionnel_par_derivation) :-
    coder_arche(R), assertion(R = [code('H', conditionnel_par_derivation, derivation(_, [_|_]), _)]).
% l'erreur remonte de coder/5 : ni code sans preuve, ni repli silencieux vers sans_suffisante
test(liste_vide_leve_une_erreur,
     [ forall(member(Ss, [etablie, etablie_sous_hypotheses])), throws(error(erreur_interne(etablie_sans_preuve), _)) ]) :-
    sans_preuve(Ss, [], coder_arche(_)).
test(non_liste_erreur_de_type,
     [ forall(member(Ss, [etablie, etablie_sous_hypotheses])), error(type_error(list, pas_une_liste)) ]) :-
    sans_preuve(Ss, pas_une_liste, coder_arche(_)).

:- end_tests(ce9_derivation_sans_preuve).

% v0.3.1, R3 : un lot à deux politiques est refusé avant le renommage. Le lot est celui de la commande (entrées refusées : ni base ni
% K compilé) ; la seconde politique est injectée dans la ligne du deuxième document au moment de la compter.
:- begin_tests(r3_refus_avant_le_renommage).

socle_de(F, Chemin) :-
    source_file(user:sig(_, _), Ici), file_directory_name(Ici, D),
    atomic_list_concat([D, '/../../oedipamaas/socle/', F], Chemin0), absolute_file_name(Chemin0, Chemin).

ecrire_fichier(F, Texte) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), write(S, Texte), close(S)).
lire_fichier(F, Texte) :- read_file_to_string(F, Texte, [encoding(utf8)]).

% lot_factice(-Base, -Entree, -Sortie, -Manifeste, -Dossier)
lot_factice(B, E, S, M, D) :-
    tmp_file(r3, D), make_directory(D),
    directory_file_path(D, base, B), make_directory(B),
    directory_file_path(B, 'requetes_index.pl', R), ecrire_fichier(R, "% vide"),
    directory_file_path(D, 'entree.jsonl', E), ecrire_fichier(E, "{\"id\": \"a\"}\n{\"id\": \"b\"}\n{\"id\": \"c\"}\n"),
    directory_file_path(D, 'sortie.jsonl', S), directory_file_path(D, 'sortie.manifeste.json', M).

% chargeur(+Dossier, +Module, +Injecter, -Script) : un point d'entrée de Module (oedipamaas | lot_parallele) ; avec Injecter == oui, la
% ligne du document « b » porte une autre politique quand elle est comptée
injection(non, "").
injection(oui, ":- use_module(library(prolog_wrap)).\n\c
:- wrap_predicate(oedipamaas:compter_ligne(L, _, _, _), essai_r3, W, ( injecter(L), W )).\n\c
injecter(L) :- get_dict(document, L, Id), format(atom(A), '~w', [Id]), A == b, !,\n\c
    get_dict(versions, L, V0), put_dict(politique, V0, _{identifiant: \"autre\", empreinte: \"sha256:0\", familles: []}, V),\n\c
    b_set_dict(versions, L, V).\n\c
injecter(_).\n").

chargeur(D, Module, Injecter, Script) :-
    atom_concat(Module, '.pl', Nom), socle_de(Nom, Source),
    injection(Injecter, Injection),
    directory_file_path(D, 'chargeur.pl', Script),
    format(string(Src), ":- use_module(~q).~n~s:- initialization(main, main).~nmain :- current_prolog_flag(argv, A), ~w:main(A).~n",
           [Source, Injection, Module]),
    ecrire_fichier(Script, Src).

lancer_lot(Script, Args, Code, Erreurs) :-
    process_create(path(swipl), [Script|Args],
                   [stdout(pipe(O)), stderr(pipe(Er)), process(P), environment(['LANG'='C.UTF-8'])]),
    set_stream(O, encoding(utf8)), set_stream(Er, encoding(utf8)),
    read_string(O, _, _), read_string(Er, _, Erreurs), close(O), close(Er),
    process_wait(P, exit(Code)).

voie(oedipamaas, []).
voie(lot_parallele, ['--fils', '2']).

% témoin : le même lot, sans injection, réussit et remplace l'ancienne sortie et l'ancien manifeste
test(lot_a_une_politique_accepte, [forall(voie(Module, Sup))]) :-
    lot_factice(B, E, S, M, D), ecrire_fichier(S, "ancienne sortie\n"), ecrire_fichier(M, "ancien manifeste\n"),
    chargeur(D, Module, non, Script),
    lancer_lot(Script, ['--base', B, '--entree', E, '--sortie', S|Sup], Code, _),
    assertion(Code == 0),
    lire_fichier(S, TS), lire_fichier(M, TM),
    assertion(TS \== "ancienne sortie\n"), assertion(TM \== "ancien manifeste\n"),
    delete_directory_and_contents(D).
test(lot_refuse_avant_le_renommage, [forall(voie(Module, Sup))]) :-
    lot_factice(B, E, S, M, D), ecrire_fichier(S, "ancienne sortie\n"), ecrire_fichier(M, "ancien manifeste\n"),
    chargeur(D, Module, oui, Script),
    lancer_lot(Script, ['--base', B, '--entree', E, '--sortie', S|Sup], Code, Err),
    assertion(Code \== 0),
    assertion(sub_string(Err, _, _, _, "manifeste_non_conforme")),
    lire_fichier(S, TS), lire_fichier(M, TM),
    assertion(TS == "ancienne sortie\n"), assertion(TM == "ancien manifeste\n"),
    atom_concat(S, '.partiel', Partiel), assertion(exists_file(Partiel)),
    delete_directory_and_contents(D).

:- end_tests(r3_refus_avant_le_renommage).
