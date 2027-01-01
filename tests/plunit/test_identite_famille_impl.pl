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
:- use_module(libelles_d_essai, [libelle_d_essai/2]).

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
% V5 : les rôles se lisent à meme près
test(coargumentale_a_meme_pres, [true(Ps == [paire(v(x), v(y), coargumentale), paire(v(x1), v(y), coargumentale)])]) :-
    paires_libres(et([evenement(v(e), tuer), role(v(e), agent, v(x1)), role(v(e), patient, v(y)), type(v(x), a),
                      meme(v(x), v(x1))]), Ps).
test(coargumentale_a_meme_pres_des_deux_cotes, [true(N-Natures == 4-[coargumentale])]) :-
    paires_libres(et([evenement(v(e), tuer), role(v(e), agent, v(x1)), role(v(e), patient, v(y1)), type(v(x), a), type(v(y), b),
                      meme(v(x), v(x1)), meme(v(y), v(y1))]), Ps),
    length(Ps, N), findall(Nat, member(paire(_, _, Nat), Ps), Ns), sort(Ns, Natures).
test(deux_evenements_paire_simple, [true(Ps == [paire(v(x), v(y), simple)])]) :-
    paires_libres(et([evenement(v(e), tuer), evenement(v(f), fuir), role(v(e), agent, v(x)), role(v(f), agent, v(y))]), Ps).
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
% W3 : deux événements dans une sélection : aucun régime ; un seul événement, ou un par branche d'un « ou » : approuvable
deux_evenements(a, et([evenement(v(e), tenir), role(v(e), agent, v(x)), evenement(v(f), tenir), role(v(f), agent, v(x))])).
deux_evenements(b, et([type(v(x), homme), ou([evenement(v(e), tenir), type(v(x), lion)]), role(v(f), agent, v(x))])).
test(deux_evenements_sous_aucun_regime,
     [forall(( deux_evenements(_, F), member(E, [a2, classes_distinctes, coreference_comprise]) )),
      true(R == famille_a_deux_evenements_refusee)]) :-
    sig(F, S), ( E == a2 -> Entree = famille_justifiee(S, fr) ; Entree = famille_justifiee(S, fr, E) ), refus(Entree, R).
test(un_evenement_par_selection, [forall(member(F, [
        et([evenement(v(e), tenir), role(v(e), agent, v(x))]),
        ou([et([evenement(v(e), tenir), role(v(e), agent, v(x))]), et([evenement(v(f), porter), role(v(f), agent, v(x))])])]))]) :-
    sig(F, S), assertion(\+ deux_evenements_dans_une_selection(S)),
    avec_politique([famille_justifiee(S, fr)], codage:familles_de_la_politique(Es)), assertion(Es == [famille_justifiee(S, fr)]).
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
test(sans_strate_la_forme_de_la_politique, [true(Ks == [empreinte, familles, identifiant, strates, versions_attestees])]) :-
    sortie_noyau:politique_du_noyau(P), dict_pairs(P, _, Ps), findall(K, member(K-_, Ps), Ks0), msort(Ks0, Ks).

:- end_tests(identite_politique).

% --- Le statut (A.3) : CE1, au codage, sur un graphe construit ------------------------------------------------------------------

graphe_de(Entites, G) :-
    findall(F, ( member(e(E, W, P), Entites),
                 member(F, [entite(E, W, P), polarite(E, pos), modalite(E, affirme), portee(E, represente), enonciateur(E, auteur)]) ), Fs),
    findall(passage(P, 0, 5), member(e(_, _, P), Entites), Ps0), sort(Ps0, Ps),
    append([[texte("homme"), doc(fr, inconnu)], Fs, Ps], G).

coder_homme(Entites, Regime, Statut, Preuves) :-
    avec_homme(Entites, Regime, [], [code('R', Statut, Preuves, _)], _, true).
% avec_homme(+Entites, +Regime, +AutresLangues, -Resultat, -K, +But) : But s'exécute sous l'index et la politique d'essai ;
% AutresLangues : les langues, autres que fr, où la notation a un libellé non formalisé
:- meta_predicate avec_homme(+, +, +, -, -, 0).
avec_homme(Entites, Regime, Autres, Resultat, K, But) :-
    F = et([type(v(x), homme), type(v(y), homme)]), sig(F, S),
    ( Regime == aucune -> Pol = [] ; Pol = [famille_justifiee(S, fr, Regime)] ),
    graphe_de(Entites, G), k04(connaissances_essai, [fr, en], K),
    setup_call_cleanup(
        ( retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
          assertz(requetes_index:requete_compilee('R', fr, classe, requete('R', F), aucune, compilee, [], classe/1/[[type]])),
          libelle_d_essai('R', fr),
          findall(Rf, ( member(L, Autres), assertz(iconclass:libelle('R', L, 'un autre texte'), Rf) ), Refs),
          codage:reindexer ),
        avec_politique(Pol, ( codage:coder(fr, G, indexe, [k(K), normaliser(non)], Resultat), But )),
        ( maplist(erase, Refs), retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)), codage:reindexer )).

% le JSON du code, par la traduction : toutes les preuves acceptées
traduit(Entites, Regime, Autres, J) :-
    avec_homme(Entites, Regime, Autres, R, K, traduire(K, R, J)).
traduire(K, R, J) :-
    findall(H-"accepte", ( member(code(_, _, Det, _), R), member(P, Det), variant_sha1(P, H) ), Vs),
    sortie_noyau:codes_vers_json(fr, reglage(100000, 30000, [], Vs), R, kctx(K, "essai", "normal"), sortie([J], _, _, _)).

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

% le régime d'identité et le plafond des versions sont deux conditions indépendantes : leurs causes se cumulent
causes(1, un, classes_distinctes, [], "etablissable", ["coréférence"], ["version_non_etablie"]).
causes(2, un, classes_distinctes, [de], "etablissable", ["coréférence", "version_non_etablie(de)"], []).
causes(3, deux, classes_distinctes, [de], "etablissable", ["version_non_etablie(de)"], ["coréférence"]).
causes(4, deux, classes_distinctes, [], "etabli", [], ["coréférence", "version_non_etablie"]).

test(les_causes_se_cumulent, [forall(causes(_, Graphe, Regime, Autres, Statut, Dites, Tues))]) :-
    call(Graphe, E), traduit(E, Regime, Autres, J),
    get_dict(satisfaction, J, S), get_dict(exploitabilite, J, X), get_dict(raison, X, R),
    assertion(S.statut == Statut),
    forall(member(T, Dites), assertion(sub_string(R, _, _, _, T))),
    forall(member(T, Tues), assertion(\+ sub_string(R, _, _, _, T))).

:- end_tests(identite_statut).

% --- W1 : sous classes_distinctes, une preuve hors régime ne rachète rien, et son propre défaut arrête toujours le code ; sur deux hommes : (e1,e1), (e2,e2) hors régime, les autres dedans

dans_le_regime(preuve(_, _, _, S, _, _)) :- memberchk(v(x)-A, S), memberchk(v(y)-B, S), A \== B.
hors_regime(P) :- \+ dans_le_regime(P).

% le défaut est posé sur les preuves que Qui désigne : le vérificateur les rejette, leur clôture est postulée, elles dépendent d'un alias.
% Le K d'essai a sa propre clôture postulée : hors du défaut « cloture », elle est neutralisée
aucune(_) :- fail.
:- meta_predicate sous_defaut(+, 1, 0), sous_cloture(1, 0), sous_defaut_(+, 1, 0).
sous_defaut(cloture, Qui, But) :- !, sous_cloture(Qui, But).
sous_defaut(Defaut, Qui, But) :- sous_cloture(aucune, sous_defaut_(Defaut, Qui, But)).
sous_cloture(Qui, But) :-
    setup_call_cleanup(
        wrap_predicate(sortie_noyau:preuve_a_cloture_postulee(_, P), w1, _, call(Qui, P)),
        But, unwrap_predicate(sortie_noyau:preuve_a_cloture_postulee/2, w1)).
sous_defaut_(rejet, Qui, But) :-
    setup_call_cleanup(
        wrap_predicate(verificateur:verifier(_, _, _, _, P, V), w1, W, ( call(Qui, P) -> V = rejete(essai), fail ; W )),
        But, unwrap_predicate(verificateur:verifier/6, w1)).
% C_E : « indépendante observée » dès qu'une preuve sans le défaut est lue ; sinon « dépend »
sous_defaut_(alias, Qui, But) :-
    setup_call_cleanup(
        wrap_predicate(alias_refutes:qualification_alias_refutes(_, Ps, _, Q), w1, _,
                       ( member(P, Ps), \+ call(Qui, P) -> Q = independante_observee ; Q = depend(1, "alias(a,b)") )),
        But, unwrap_predicate(alias_refutes:qualification_alias_refutes/4, w1)).

% attendu(Defaut, Qui, Regime, Statut, Exploitable)
attendu(rejet, hors_regime, classes_distinctes, "rejete_par_le_verificateur", false).
attendu(rejet, hors_regime, coreference_comprise, "rejete_par_le_verificateur", false).
attendu(rejet, dans_le_regime, classes_distinctes, "rejete_par_le_verificateur", false).
attendu(cloture, hors_regime, classes_distinctes, "etabli", false).
attendu(cloture, hors_regime, coreference_comprise, "etabli", false).
attendu(cloture, dans_le_regime, classes_distinctes, "etabli", false).
attendu(alias, dans_le_regime, classes_distinctes, "etabli", false).      % CE-1 de la revue : les preuves hors régime ne compensent pas
attendu(alias, dans_le_regime, coreference_comprise, "etabli", true).
attendu(alias, hors_regime, classes_distinctes, "etabli", true).

:- begin_tests(identite_preuves_du_regime).

test(defaut_d_une_preuve, [forall(attendu(Defaut, Qui, Regime, Statut, Exploitable))]) :-
    deux(E), sous_defaut(Defaut, Qui, traduit(E, Regime, [], J)),
    get_dict(satisfaction, J, S), get_dict(preuves, S, Ps), get_dict(exploitabilite, J, X),
    length(Ps, N), assertion(N == 4),                                                  % toutes les preuves restent montrées
    assertion(S.statut == Statut), assertion(X.exploitable == Exploitable).

% un statut etabli reçu sans preuve du régime (politique changée entre codage et traduction) : une erreur, quel que soit K
test(etabli_sans_preuve_du_regime, [throws(error(erreur_interne(etabli_sans_preuve_du_regime('R', fr)), _))]) :-
    deux(E), avec_homme(E, classes_distinctes, [], [code('R', _, Ps, A)], K,
        ( include(hors_regime, Ps, Hors), assertion(Hors \== []),
          sortie_noyau:codes_vers_json(fr, reglage(100000, 30000, [], []), [code('R', etabli, Hors, A)],
                                       kctx(K, "essai", "normal"), _) )).

:- end_tests(identite_preuves_du_regime).

% --- la branche relationnelle (PR 132) : une conjonction d'atomes ordinaires, sous un « ou » -------------------------------------

requete_a_branche(ou([nom(v(p), Ks),
                      relationnelle(v(p), r(singulier, fils, [fils], Ks), v(dr_x1),
                                    [type(v(p), fils), relation(v(p), de, v(dr_x1)), nom(v(dr_x1), [noé])])])) :- Ks = ['cham'].

:- begin_tests(identite_branche_relationnelle).

test(paires_comme_la_conjonction, [true(P1-P2 == [paire(v(dr_x1), v(p), simple)]-[paire(v(dr_x1), v(p), simple)])]) :-
    requete_a_branche(F), F = ou([N, relationnelle(_, _, _, As)]),
    identite_famille:paires_de_formule(F, P1), identite_famille:paires_de_formule(ou([N, et(As)]), P2).

test(requete_bien_formee_acceptee, [true(Ps == [paire(v(dr_x1), v(p), simple)])]) :-
    requete_a_branche(F), identite_famille:paires_libres(F, Ps).

test(evenement_dans_la_branche, [true(Evs == [v(e)])]) :-
    identite_famille:evenements(relationnelle(v(p), r, v(x), [evenement(v(e), naître)]), Evs).

test(strate_a_branche_refusee, [error(domain_error(strate_sans_branche, _))]) :-
    categories:strate_normalisee(strate(s, fr, "signature(individu,relationnelle(v1,r,v2,[]))", [designation], 'A', "m", versions("k", "b", "r")), _).

:- end_tests(identite_branche_relationnelle).
