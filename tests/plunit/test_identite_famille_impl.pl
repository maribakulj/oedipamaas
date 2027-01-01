% Tests unitaires de l'implémentation du régime d'identité des familles (protocole 1.10 ; identite_famille.pl, codage.pl). Les tests
% d'après la spécification sont écrits à part.
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../oedipamaas/socle/identite_famille').
:- use_module('../../oedipamaas/socle/signature_famille', [signature/3]).
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module(connaissances_essai, []).
:- use_module(adaptation_04, [k04/3]).

sig(F, S) :- signature(classe, requete(n, F), S).

avec_politique(Entrees, Goal) :-
    setup_call_cleanup(assertz(codage:familles_justifiees(Entrees), Ref), once(Goal), erase(Ref)).

% une preuve d'essai de la forme preuve/6 : Atomes justifiés (appuis quelconques) et substitution
preuve(Atomes, Sigma, preuve(p, [], regime, Sigma, Js, [])) :-
    findall(j([], A, appui(o, r, passage, lien)), member(A, Atomes), Js).

:- begin_tests(identite_paires).

test(deux_types_une_paire_simple, [true(Ps == [paire(v(x), v(y), simple)])]) :-
    paires_libres(et([type(v(x), homme), type(v(y), pomme)]), Ps).
test(deux_noms_qui_se_recouvrent, [true(Ps == [paire(v(x), v(y), simple)])]) :-              % CE8
    paires_libres(et([nom(v(x), [a, b]), nom(v(y), [b, c])]), Ps).
test(une_variable_aucune_paire, [true(Ps == [])]) :-
    paires_libres(et([type(v(x), a), type(v(x), b)]), Ps).
test(deux_roles_coargumentale, [true(Ps == [paire(v(x), v(y), coargumentale)])]) :-
    paires_libres(et([evenement(v(e), tuer), role(v(e), agent, v(x)), role(v(e), patient, v(y))]), Ps).
test(distincts_supprime_la_paire, [true(Ps == [])]) :-
    paires_libres(et([evenement(v(e), tuer), role(v(e), agent, v(x)), role(v(e), patient, v(y)), distincts(v(x), v(y))]), Ps).
test(relation_paire_simple, [true(Ps == [paire(v(x), v(y), simple)])]) :-
    paires_libres(et([type(v(x), a), type(v(y), b), relation(v(x), de, v(y))]), Ps).
test(meme_supprime_la_paire, [true(Ps == [])]) :-
    paires_libres(et([type(v(x), a), type(v(y), b), meme(v(x), v(y))]), Ps).
test(fermeture_de_meme_et_distincts, [true(Ps == [])]) :-
    paires_libres(et([type(v(x), a), type(v(y), b), type(v(z), c), meme(v(x), v(y)), distincts(v(y), v(z))]), Ps).
test(paire_libre_dans_une_branche_seulement, [true(Ps == [paire(v(x), v(y), simple)])]) :-
    paires_libres(et([type(v(x), a), ou([type(v(x), c), type(v(y), b)])]), Ps).
test(variables_de_deux_branches, [true(Ps == [])]) :-
    paires_libres(ou([type(v(x), a), type(v(y), b)]), Ps).
test(trois_variables_trois_paires, [true(N == 3)]) :-
    paires_libres(et([type(v(x), a), type(v(y), b), type(v(z), c)]), Ps), length(Ps, N).
test(signature_variables_de_la_forme_ecrite, [true(Ps == [paire(v1, v2, simple)])]) :-
    sig(et([type(v(x), a), type(v(y), b)]), S), paires_libres_de_signature(S, Ps).
test(signature_invalide, [throws(error(domain_error(signature_de_famille, "n"), _))]) :-
    paires_libres_de_signature("n", _).
test(requete_mal_formee, [throws(error(requete_mal_formee(identite, _), _))]) :-
    paires_libres(ou([type(v(x), a)]), _).
% les sélections croissent en 2^n : la borne lève, jamais un résultat partiel
test(borne_des_selections, [throws(error(resource_error(selections_de_la_requete), _))]) :-
    findall(ou([type(V, a), type(W, b)]),
            ( between(1, 40, I), atom_concat(x, I, X), atom_concat(y, I, Y), V = v(X), W = v(Y) ), Ous),
    paires_libres(et(Ous), _).

:- end_tests(identite_paires).

:- begin_tests(identite_preuve).

f_deux(et([type(v(x), homme), type(v(y), pomme)])).

test(meme_classe_hors_regime_distinct) :-
    f_deux(F), F = et(As), preuve(As, [v(x)-e1, v(y)-e1], P),
    assertion(\+ preuve_dans_le_regime(classes_distinctes, F, P)),
    assertion(preuve_dans_le_regime(coreference_comprise, F, P)),
    assertion(preuve_dans_le_regime(sans_objet, F, P)).
test(classes_differentes_dans_le_regime) :-
    f_deux(F), F = et(As), preuve(As, [v(x)-e1, v(y)-e2], P),
    assertion(preuve_dans_le_regime(classes_distinctes, F, P)).
test(variable_non_liee_ne_joue_pas) :-
    f_deux(F), F = et([A|_]), preuve([A], [v(x)-e1], P),
    assertion(preuve_dans_le_regime(classes_distinctes, F, P)).
test(identites_de_la_preuve, [true(Is == [identite(v(x), v(y), simple, meme)])]) :-
    f_deux(F), F = et(As), preuve(As, [v(x)-e1, v(y)-e1], P), paires_libres(F, Ps), identites_de_preuve(Ps, P, Is).
test(regime_inconnu, [throws(error(type_error(oneof(_), autre), _))]) :-
    f_deux(F), F = et(As), preuve(As, [], P), preuve_dans_le_regime(autre, F, P).

:- end_tests(identite_preuve).

% --- La politique (A.2) ----------------------------------------------------------------------------------------------------------

:- begin_tests(identite_politique).

sig_une(S) :- sig(type(v(x), lion), S).
sig_deux(S) :- sig(et([type(v(x), homme), type(v(y), pomme)]), S).
sig_coarg(S) :- sig(et([evenement(v(e), tuer), role(v(e), agent, v(x)), role(v(e), patient, v(y))]), S).

refus(Entree, Cause) :-
    catch(( avec_politique([Entree], codage:familles_de_la_politique(_)), R = accepte ), error(domain_error(Cause0, _), _), R = Cause0),
    Cause = R.

test(arite_2_sans_paire_libre, [true(R == accepte)]) :- sig_une(S), refus(famille_justifiee(S, fr), R).
test(arite_2_avec_paire_libre, [true(R == famille_a_regime_exige_par_les_paires_libres)]) :- sig_deux(S), refus(famille_justifiee(S, fr), R).
test(arite_3_sans_paire_libre, [true(R == famille_a_regime_refuse_sans_paire_libre)]) :-
    sig_une(S), refus(famille_justifiee(S, fr, classes_distinctes), R).
test(coargumentale_sous_aucun_regime, [forall(member(E, [a2, classes_distinctes, coreference_comprise])),
                                       true(R == famille_a_distinction_coargumentale_representee)]) :-
    sig_coarg(S), ( E == a2 -> Entree = famille_justifiee(S, fr) ; Entree = famille_justifiee(S, fr, E) ), refus(Entree, R).
test(regime_inconnu, [forall(member(Regime, [absent, sans_objet, autre, 1])), true(R == regime_d_identite_connu)]) :-
    sig_deux(S), refus(famille_justifiee(S, fr, Regime), R).
test(deux_regimes_pour_la_meme_famille, [true(C == famille_a_un_seul_regime)]) :-
    sig_deux(S),
    catch(( avec_politique([famille_justifiee(S, fr, classes_distinctes), famille_justifiee(S, fr, coreference_comprise)],
                           codage:familles_de_la_politique(_)), C = accepte ), error(domain_error(C, _), _), true).
test(le_regime_change_l_empreinte_et_est_ecrit, [true(Rs-N == ["classes_distinctes", "coreference_comprise"]-2)]) :-
    sig_deux(S),
    findall(R-I, ( member(Regime, [classes_distinctes, coreference_comprise]),
                   avec_politique([famille_justifiee(S, fr, Regime)], sortie_noyau:politique_du_noyau(P)),
                   P.familles = [F], R = F.regime_identite, I = P.identifiant ), L),
    findall(R, member(R-_, L), Rs), findall(I, member(_-I, L), Is), sort(Is, Us), length(Us, N).
test(sans_strate_la_forme_de_la_politique, [true(Ks == [empreinte, familles, identifiant, strates])]) :-
    sortie_noyau:politique_du_noyau(P), dict_pairs(P, _, Ps), findall(K, member(K-_, Ps), Ks0), msort(Ks0, Ks).

:- end_tests(identite_politique).

% --- Le statut (A.3) : CE1, au codage, sur un graphe construit ------------------------------------------------------------------

graphe_de(Entites, G) :-
    findall(F, ( member(e(E, W, P), Entites),
                 member(F, [entite(E, W, P), polarite(E, pos), modalite(E, affirme), portee(E, represente), enonciateur(E, auteur)]) ), Fs),
    findall(passage(P, 0, 5), member(e(_, _, P), Entites), Ps0), sort(Ps0, Ps),
    append([[texte("homme"), doc(fr, inconnu)], Fs, Ps], G).

coder_homme(Entites, Regime, Statut, Preuves) :-
    F = et([type(v(x), homme), type(v(y), homme)]), sig(F, S),
    ( Regime == aucune -> Pol = [] ; Pol = [famille_justifiee(S, fr, Regime)] ),
    graphe_de(Entites, G), k04(connaissances_essai, [fr, en], K),
    setup_call_cleanup(
        ( retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
          assertz(requetes_index:requete_compilee('R', fr, classe, requete('R', F), aucune, compilee, [], classe/1/[[type]])),
          codage:reindexer ),
        avec_politique(Pol, codage:coder(fr, G, indexe, [k(K), normaliser(non)], [code('R', Statut, Preuves, _)])),
        ( retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)), codage:reindexer )).

un([e(e1, homme, p_1)]).
deux([e(e1, homme, p_1), e(e2, homme, p_2)]).

:- begin_tests(identite_statut).

test(sans_politique_etablissable, [true(S == etablissable)]) :- un(E), coder_homme(E, aucune, S, _).
test(classes_distinctes_sur_une_entite, [true(S == etablissable)]) :- un(E), coder_homme(E, classes_distinctes, S, _).
test(coreference_comprise_sur_une_entite, [true(S == etabli)]) :- un(E), coder_homme(E, coreference_comprise, S, _).
% D.3 : une preuve sur une entité, une autre sur deux : etabli, et toutes les preuves rendues, les mêmes que sans politique
test(classes_distinctes_sur_deux_entites, [true(S == etabli)]) :-
    deux(E), coder_homme(E, aucune, _, Ps0), coder_homme(E, classes_distinctes, S, Ps), assertion(Ps =@= Ps0).
test(les_preuves_sont_inchangees) :-
    un(E), coder_homme(E, aucune, _, P0), coder_homme(E, classes_distinctes, _, P1), assertion(P0 =@= P1),
    assertion(P0 \== []).

:- end_tests(identite_statut).
